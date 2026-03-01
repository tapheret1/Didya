const admin = require("firebase-admin");
const { initializeApp } = require("firebase-admin/app");
const { getFirestore } = require("firebase-admin/firestore");
const { getMessaging } = require("firebase-admin/messaging");
const functions = require("firebase-functions");

initializeApp();

const db = getFirestore();
const messaging = getMessaging();

// Google Play API for receipt validation (S-01)
const { google } = require("googleapis");

// ─── Premium Activation (Server-Side) ────────────────────────────────
// S-01 FIX: Validate receipt via Google Play Developer API.
// Client sends purchaseToken + productId; function validates against
// Google Play, then activates premium. Admin SDK bypasses rules.

// Rate limit constants (Firestore-backed, persistent across instances)
const RATE_LIMIT_WINDOW_MS = 60 * 1000; // 1 minute
const RATE_LIMIT_MAX = 5; // Max 5 attempts per minute per user

exports.activatePremium = functions.https.onCall(async (data, context) => {
  // 1) Authentication check
  if (!context.auth) {
    throw new functions.https.HttpsError(
      "unauthenticated",
      "Must be logged in to activate premium."
    );
  }

  // 2) App Check enforcement (C-01 FIX) — warn only, don't block
  if (!context.app) {
    functions.logger.warn("App Check token missing for activatePremium", {
      uid: context.auth.uid,
    });
  }

  const uid = context.auth.uid;

  // 3) Rate limiting (Firestore-backed — persistent across instances)
  const rateLimitRef = db.collection("_rateLimits").doc(uid);
  await db.runTransaction(async (txn) => {
    const doc = await txn.get(rateLimitRef);
    const attempts = doc.exists ? doc.data().attempts || [] : [];
    const now = Date.now();
    const recent = attempts.filter((t) => now - t < RATE_LIMIT_WINDOW_MS);
    if (recent.length >= RATE_LIMIT_MAX) {
      throw new functions.https.HttpsError(
        "resource-exhausted",
        "Too many attempts. Please wait."
      );
    }
    recent.push(now);
    txn.set(rateLimitRef, { attempts: recent });
  });

  // 4) Input validation
  const { purchaseToken, productId } = data;
  if (!purchaseToken || !productId) {
    throw new functions.https.HttpsError(
      "invalid-argument",
      "purchaseToken and productId are required."
    );
  }

  const validProducts = ["didya_premium_monthly", "didya_premium_yearly"];
  if (!validProducts.includes(productId)) {
    throw new functions.https.HttpsError(
      "invalid-argument",
      `Invalid productId: ${productId}`
    );
  }

  // 5) Google Play Receipt Validation
  try {
    const auth = new google.auth.GoogleAuth({
      scopes: ["https://www.googleapis.com/auth/androidpublisher"],
    });
    const androidPublisher = google.androidpublisher({
      version: "v3",
      auth: auth,
    });

    const result = await androidPublisher.purchases.subscriptions.get({
      packageName: "com.peganyx.didya",
      subscriptionId: productId,
      token: purchaseToken,
    });

    const subscription = result.data;

    // paymentState: 0=pending, 1=received, 2=free trial, 3=deferred
    if (
      subscription.paymentState === undefined ||
      (subscription.paymentState !== 1 && subscription.paymentState !== 2)
    ) {
      functions.logger.warn(
        `❌ Invalid payment state for ${uid}: ${subscription.paymentState}`
      );
      throw new functions.https.HttpsError(
        "failed-precondition",
        "Payment not completed."
      );
    }

    // Use expiry from Google response (trustworthy source)
    const expiresAt = new Date(
      parseInt(subscription.expiryTimeMillis, 10)
    );

    if (expiresAt.getTime() < Date.now()) {
      throw new functions.https.HttpsError(
        "failed-precondition",
        "Subscription has expired."
      );
    }

    // 6) M-05 FIX: Check if token already used by another account
    const existingUser = await db
      .collection("users")
      .where("purchaseToken", "==", purchaseToken)
      .limit(1)
      .get();

    if (!existingUser.empty && existingUser.docs[0].id !== uid) {
      functions.logger.warn(
        `❌ Token replay: ${uid} tried to use token owned by ${existingUser.docs[0].id}`
      );
      throw new functions.https.HttpsError(
        "already-exists",
        "This purchase is already associated with another account."
      );
    }

    // 7) Activate premium (Admin SDK bypasses security rules)
    await db.collection("users").doc(uid).update({
      isPremium: true,
      premiumExpiresAt: expiresAt,
      purchaseToken: purchaseToken,
    });

    functions.logger.info(
      `✅ Premium activated for ${uid} (${productId}) until ${expiresAt}`
    );

    return { success: true, expiresAt: expiresAt.toISOString() };
  } catch (err) {
    if (err instanceof functions.https.HttpsError) throw err;

    functions.logger.error(
      `❌ Receipt validation failed for ${uid}: ${err.message}`
    );
    throw new functions.https.HttpsError(
      "internal",
      "Receipt validation failed. Please try again."
    );
  }
});

// Backward-compatible alias for the roadmap name used in todo.md.
exports.verifyPurchase = exports.activatePremium;

// ─── Public Profile Sync (R-02) ──────────────────────────────────────
// When user updates displayName or avatarUrl, sync to publicProfiles/{uid}.
// publicProfiles only contains non-PII fields, safe for friends to read.

exports.syncPublicProfile = functions.firestore
  .document("users/{uid}")
  .onWrite(async (change, context) => {
    const uid = context.params.uid;

    // If doc deleted, remove public profile
    if (!change.after.exists) {
      await db.collection("publicProfiles").doc(uid).delete();
      return null;
    }

    const data = change.after.data();
    await db.collection("publicProfiles").doc(uid).set({
      displayName: data.displayName || "",
      avatarUrl: data.avatarUrl || null,
    });

    return null;
  });


// --- Seed Public Profiles (REMOVED — C-01 FIX) ---
// One-time migration function has been run and removed.
// It had no admin guard, allowing any authenticated user to trigger it.

// ─── Streak Auto-Update (R-01) ───────────────────────────────────────
// When a task transitions to 'done', increment the recipient's streak.
// Client cannot write 'streak' directly (blocked by Firestore rules).

exports.onTaskStatusChange = functions.firestore
  .document("tasks/{taskId}")
  .onUpdate(async (change, context) => {
    const before = change.before.data();
    const after = change.after.data();

    // Only process when status changes to 'done'
    if (before.status === "done" || after.status !== "done") return null;

    const recipientId = after.recipientId;
    if (!recipientId) return null;

    // M-02 FIX: Prevent streak inflation by checking streakCredited flag
    if (after.streakCredited === true) {
      functions.logger.info(
        `ℹ️ Streak already credited for task ${context.params.taskId} — skipping`
      );
      return null;
    }

    try {
      // M-02b FIX: Streak cooldown — max 1 increment per 24 hours per user
      const userDoc = await db.collection("users").doc(recipientId).get();
      if (userDoc.exists) {
        const lastStreakAt = userDoc.data().lastStreakAt?.toDate?.();
        if (lastStreakAt) {
          const ONE_DAY_MS = 24 * 60 * 60 * 1000;
          if (Date.now() - lastStreakAt.getTime() < ONE_DAY_MS) {
            functions.logger.info(
              `⏰ Streak cooldown for ${recipientId} — last streak ${lastStreakAt.toISOString()}`
            );
            // Still mark as credited so it doesn't retry
            await change.after.ref.update({ streakCredited: true });
            return null;
          }
        }
      }

      await db.collection("users").doc(recipientId).update({
        streak: admin.firestore.FieldValue.increment(1),
        lastStreakAt: new Date(),
      });
      // Mark streak as credited on this task to prevent re-counting
      await change.after.ref.update({ streakCredited: true });
      functions.logger.info(`🔥 Streak incremented for ${recipientId}`);
    } catch (err) {
      functions.logger.error(
        `❌ Streak increment failed for ${recipientId}: ${err.message}`
      );
    }
    return null;
  });


// Channel mapping per buzz level
const BUZZ_CHANNELS = {
  gentle: {
    channelId: "didya_buzz_gentle",
    priority: "default",
    vibrate: [0, 200, 100, 200],
  },
  normal: {
    channelId: "didya_buzz",
    priority: "high",
    vibrate: [0, 400, 200, 400, 200, 400],
  },
  urgent: {
    channelId: "didya_buzz_urgent",
    priority: "max",
    vibrate: [0, 500, 200, 500, 200, 500, 200, 500],
  },
};

// H-03: Sanitize user-supplied text before sending in notifications
// Strips dangerous Unicode (RTL overrides, zero-width chars, control chars)
function sanitizeText(text, maxLen = 500) {
  if (!text || typeof text !== "string") return "";
  return text
    .replace(/[\u200B-\u200F\u202A-\u202E\uFEFF\u00AD]/g, "") // zero-width & RTL overrides
    .replace(/[\x00-\x08\x0B\x0C\x0E-\x1F\x7F]/g, "")        // control chars (keep \n \r \t)
    .trim()
    .slice(0, maxLen);
}

function parseDateInput(value) {
  if (!value) return null;
  if (value instanceof Date) return value;
  if (typeof value?.toDate === "function") return value.toDate();
  const parsed = new Date(value);
  return Number.isNaN(parsed.getTime()) ? null : parsed;
}

function normalizeDay(date) {
  return new Date(date.getFullYear(), date.getMonth(), date.getDate());
}

function dateKey(date) {
  return `${date.getFullYear()}-${date.getMonth() + 1}-${date.getDate()}`;
}

function safeAvatarUrl(value) {
  return typeof value === "string" && value.length <= 2048 ? value : null;
}

function getBuzzConfig(value) {
  if (typeof value === "string") {
    const normalized = value.toLowerCase().trim();
    if (normalized === "gentle") return { index: 0, key: "gentle" };
    if (normalized === "urgent") return { index: 2, key: "urgent" };
  }

  const index = Number.isInteger(value) ? value : Number.parseInt(value, 10);
  const clamped = Number.isNaN(index) ? 1 : Math.max(0, Math.min(2, index));
  return {
    index: clamped,
    key: ["gentle", "normal", "urgent"][clamped],
  };
}

function buildBuzzText(levelKey, senderName, taskContent) {
  switch (levelKey) {
    case "gentle":
      return {
        title: "Gentle buzz",
        body: `${senderName} nudged you about: ${taskContent}`,
      };
    case "urgent":
      return {
        title: "Urgent buzz",
        body: `${senderName} really needs you to finish: ${taskContent}`,
      };
    default:
      return {
        title: "Buzz reminder",
        body: `${senderName} reminded you about: ${taskContent}`,
      };
  }
}

async function enforceActionRateLimit(
  key,
  maxAttempts = 10,
  windowMs = 60 * 1000
) {
  const rateLimitRef = db.collection("_rateLimits").doc(key);
  await db.runTransaction(async (txn) => {
    const doc = await txn.get(rateLimitRef);
    const attempts = doc.exists ? doc.data().attempts || [] : [];
    const now = Date.now();
    const recent = attempts.filter((t) => now - t < windowMs);

    if (recent.length >= maxAttempts) {
      throw new functions.https.HttpsError(
        "resource-exhausted",
        "Too many attempts. Please wait."
      );
    }

    recent.push(now);
    txn.set(rateLimitRef, { attempts: recent, updatedAt: new Date() });
  });
}

async function areUsersFriends(userA, userB) {
  if (!userA || !userB) return false;
  const [forwardSnap, reverseSnap] = await db.getAll(
    db.collection("friends").doc(userA).collection("items").doc(userB),
    db.collection("friends").doc(userB).collection("items").doc(userA)
  );
  return forwardSnap.exists && reverseSnap.exists;
}

async function getProfileData(uid) {
  const [publicSnap, userSnap] = await db.getAll(
    db.collection("publicProfiles").doc(uid),
    db.collection("users").doc(uid)
  );

  const publicData = publicSnap.exists ? publicSnap.data() : {};
  const userData = userSnap.exists ? userSnap.data() : {};

  return {
    displayName:
      sanitizeText(publicData.displayName || userData.displayName, 100) || "",
    avatarUrl: safeAvatarUrl(publicData.avatarUrl || userData.avatarUrl),
    phoneNumber:
      typeof userData.phoneNumber === "string" ? userData.phoneNumber : null,
    email: typeof userData.email === "string" ? userData.email : null,
  };
}

function getTaskCompletionDate(task) {
  const proofDate = parseDateInput(task?.proof?.capturedAt);
  return proofDate || parseDateInput(task?.createdAt);
}

function calculateStreakSummary(tasks) {
  const uniqueDates = [];
  const seen = new Set();

  for (const task of tasks) {
    const completedAt = getTaskCompletionDate(task);
    if (!completedAt) continue;

    const normalized = normalizeDay(completedAt);
    const key = dateKey(normalized);
    if (seen.has(key)) continue;

    seen.add(key);
    uniqueDates.push(normalized);
  }

  if (uniqueDates.length === 0) {
    return {
      currentStreak: 0,
      bestStreak: 0,
      totalCompleted: tasks.length,
      lastCompletedAt: null,
    };
  }

  uniqueDates.sort((a, b) => b.getTime() - a.getTime());
  const today = normalizeDay(new Date());
  let currentStreak = 0;

  for (let i = 0; i < uniqueDates.length; i += 1) {
    const expected = new Date(today);
    expected.setDate(today.getDate() - i);

    if (uniqueDates[i].getTime() === expected.getTime()) {
      currentStreak += 1;
      continue;
    }

    if (i === 0) {
      const yesterday = new Date(today);
      yesterday.setDate(today.getDate() - 1);

      if (uniqueDates[i].getTime() === yesterday.getTime()) {
        currentStreak = 1;
        for (let j = 1; j < uniqueDates.length; j += 1) {
          const backfill = new Date(today);
          backfill.setDate(today.getDate() - j - 1);
          if (uniqueDates[j].getTime() === backfill.getTime()) {
            currentStreak += 1;
          } else {
            break;
          }
        }
      }
    }

    break;
  }

  const ascending = [...uniqueDates].sort((a, b) => a.getTime() - b.getTime());
  let bestStreak = 1;
  let running = 1;
  const oneDayMs = 24 * 60 * 60 * 1000;

  for (let i = 1; i < ascending.length; i += 1) {
    const diffDays = Math.round(
      (ascending[i].getTime() - ascending[i - 1].getTime()) / oneDayMs
    );
    if (diffDays === 1) {
      running += 1;
    } else {
      bestStreak = Math.max(bestStreak, running);
      running = 1;
    }
  }

  bestStreak = Math.max(bestStreak, running);

  return {
    currentStreak,
    bestStreak,
    totalCompleted: tasks.length,
    lastCompletedAt: uniqueDates[0],
  };
}

exports.sendReminder = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError(
      "unauthenticated",
      "Must be logged in to send reminders."
    );
  }

  if (!context.app) {
    functions.logger.warn("App Check token missing for sendReminder", {
      uid: context.auth.uid,
    });
  }

  const senderId = context.auth.uid;
  await enforceActionRateLimit(`${senderId}_sendReminder`, 15, 60 * 1000);

  const recipientId =
    typeof data?.recipientId === "string" ? data.recipientId.trim() : "";
  const content = sanitizeText(data?.content, 500);
  const template = sanitizeText(data?.template, 100) || null;
  const backgroundColor =
    typeof data?.backgroundColor === "string" &&
    data.backgroundColor.length <= 32
      ? data.backgroundColor
      : "#FFB5C5";
  const scheduledAt = parseDateInput(data?.scheduledAt);
  const deadline = parseDateInput(data?.deadline);

  if (!recipientId) {
    throw new functions.https.HttpsError(
      "invalid-argument",
      "recipientId is required."
    );
  }

  if (recipientId === senderId) {
    throw new functions.https.HttpsError(
      "invalid-argument",
      "You cannot send a reminder to yourself."
    );
  }

  if (!content) {
    throw new functions.https.HttpsError(
      "invalid-argument",
      "content is required."
    );
  }

  if (deadline && deadline.getTime() <= Date.now()) {
    throw new functions.https.HttpsError(
      "invalid-argument",
      "deadline must be in the future."
    );
  }

  if (scheduledAt && deadline && deadline.getTime() <= scheduledAt.getTime()) {
    throw new functions.https.HttpsError(
      "invalid-argument",
      "deadline must be after scheduledAt."
    );
  }

  const isFriend = await areUsersFriends(senderId, recipientId);
  if (!isFriend) {
    throw new functions.https.HttpsError(
      "permission-denied",
      "You can only send reminders to connected friends."
    );
  }

  const [senderProfile, recipientProfile] = await Promise.all([
    getProfileData(senderId),
    getProfileData(recipientId),
  ]);

  const senderName = senderProfile.displayName || "Someone";
  const recipientName =
    sanitizeText(data?.recipientName, 100) ||
    recipientProfile.displayName ||
    "Friend";
  const now = new Date();
  const status =
    scheduledAt && scheduledAt.getTime() > now.getTime() ? "scheduled" : "pending";

  const taskRef = db.collection("tasks").doc();
  const batch = db.batch();

  batch.set(taskRef, {
    senderId,
    senderName,
    senderAvatar: senderProfile.avatarUrl,
    recipientId,
    recipientName,
    recipientAvatar: recipientProfile.avatarUrl,
    content,
    template,
    backgroundColor,
    createdAt: now,
    scheduledAt,
    deadline,
    status,
    buzzedAt: null,
    proof: null,
    reaction: null,
    rating: null,
    reviewText: null,
    recurringRule: null,
    isVideoProof: false,
    deadlineReminderSent: false,
    streakCredited: false,
  });

  let notificationId = null;
  if (status === "pending") {
    const notificationRef = db.collection("notifications").doc();
    notificationId = notificationRef.id;
    batch.set(notificationRef, {
      recipientId,
      type: "new_task",
      title: "New reminder",
      body: `${senderName} assigned: ${content}`,
      senderId,
      senderName,
      senderAvatar: senderProfile.avatarUrl,
      taskId: taskRef.id,
      createdAt: now,
      read: false,
    });
  }

  await batch.commit();

  functions.logger.info(
    `📝 Reminder created by ${senderId} for ${recipientId} (${taskRef.id}, ${status})`
  );

  return {
    success: true,
    taskId: taskRef.id,
    notificationId,
    status,
  };
});

exports.sendBuzz = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError(
      "unauthenticated",
      "Must be logged in to send buzzes."
    );
  }

  if (!context.app) {
    functions.logger.warn("App Check token missing for sendBuzz", {
      uid: context.auth.uid,
    });
  }

  const senderId = context.auth.uid;
  await enforceActionRateLimit(`${senderId}_sendBuzz`, 20, 60 * 1000);

  const taskId = typeof data?.taskId === "string" ? data.taskId.trim() : "";
  if (!taskId) {
    throw new functions.https.HttpsError(
      "invalid-argument",
      "taskId is required."
    );
  }

  const buzz = getBuzzConfig(data?.buzzLevel);
  const notificationRef = db.collection("notifications").doc();

  await db.runTransaction(async (txn) => {
    const taskRef = db.collection("tasks").doc(taskId);
    const taskSnap = await txn.get(taskRef);

    if (!taskSnap.exists) {
      throw new functions.https.HttpsError("not-found", "Task not found.");
    }

    const task = taskSnap.data();
    if (task.senderId !== senderId) {
      throw new functions.https.HttpsError(
        "permission-denied",
        "Only the sender can buzz this task."
      );
    }

    if (!["pending", "buzzed"].includes(task.status)) {
      throw new functions.https.HttpsError(
        "failed-precondition",
        "Only active tasks can be buzzed."
      );
    }

    const senderName = sanitizeText(task.senderName, 100) || "Someone";
    const taskContent = sanitizeText(task.content) || "your task";
    const buzzCopy = buildBuzzText(buzz.key, senderName, taskContent);

    txn.update(taskRef, {
      status: "buzzed",
      buzzedAt: new Date(),
      buzzLevel: buzz.index,
    });

    txn.set(notificationRef, {
      recipientId: task.recipientId,
      type: "buzz",
      buzzLevel: buzz.key,
      title: buzzCopy.title,
      body: buzzCopy.body,
      senderId,
      senderName,
      senderAvatar: safeAvatarUrl(task.senderAvatar),
      taskId,
      createdAt: new Date(),
      read: false,
    });
  });

  functions.logger.info(
    `🔔 Buzz sent by ${senderId} for task ${taskId} (${buzz.key})`
  );

  return {
    success: true,
    taskId,
    buzzLevel: buzz.key,
    notificationId: notificationRef.id,
  };
});

exports.sendPushNotification = functions.firestore
  .document("notifications/{notificationId}")
  .onCreate(async (snap, context) => {
    const data = snap.data();
    if (!data) return null;

    const { recipientId, title, body, type, taskId, senderName, buzzLevel } =
      data;

    if (!recipientId) {
      functions.logger.warn("No recipientId in notification");
      return null;
    }

    // H-02b FIX: Server-side rate limit — max 20 notifications per sender per minute
    // Wrapped in try/catch: rate limiting is best-effort; push delivery is critical.
    if (data.senderId) {
      try {
        const oneMinAgo = new Date(Date.now() - 60 * 1000);
        const recentNotifs = await db
          .collection("notifications")
          .where("senderId", "==", data.senderId)
          .where("createdAt", ">", oneMinAgo)
          .limit(21)
          .get();

        if (recentNotifs.size > 20) {
          functions.logger.warn(
            `🚫 Rate limit: sender ${data.senderId} exceeded 20 notifs/min — dropping`
          );
          return null;
        }
      } catch (rateLimitErr) {
        functions.logger.warn(
          `⚠️ Rate limit check failed (non-blocking): ${rateLimitErr.message}`
        );
      }
    }

    // Look up the recipient's FCM token
    const userDoc = await db.collection("users").doc(recipientId).get();
    if (!userDoc.exists) {
      functions.logger.warn(`User doc ${recipientId} not found`);
      return null;
    }

    const fcmToken = userDoc.data()?.fcmToken;
    if (!fcmToken) {
      functions.logger.warn(`No FCM token for user ${recipientId}`);
      return null;
    }

    // Get channel config based on buzz level
    const buzzConfig = BUZZ_CHANNELS[buzzLevel] || null;
    const channelId =
      type === "buzz" && buzzConfig
        ? buzzConfig.channelId
        : "didya_notifications";
    const priority =
      type === "buzz" && buzzConfig ? buzzConfig.priority : "high";

    functions.logger.info(
      `Sending push: type=${type}, buzzLevel=${buzzLevel || "N/A"}, channel=${channelId}, to=${recipientId}`
    );

    // Build the FCM message (H-03: sanitize user-supplied text)
    const safeTitle = sanitizeText(title, 200) || "Didya";
    const safeBody = sanitizeText(body) || "You have a new notification";
    const safeSenderName = sanitizeText(senderName, 100);

    const message = {
      token: fcmToken,
      notification: {
        title: safeTitle,
        body: safeBody,
      },
      data: {
        type: type || "general",
        taskId: taskId || "",
        senderName: safeSenderName,
        buzzLevel: buzzLevel || "",
        click_action: "FLUTTER_NOTIFICATION_CLICK",
      },
      android: {
        priority: "high",
        notification: {
          channelId: channelId,
          priority: priority,
          sound: "default",
          defaultVibrateTimings: buzzLevel !== "urgent",
          // Urgent gets custom aggressive vibration
          ...(buzzLevel === "urgent" && {
            vibrateTimingsMillis: [0, 500, 200, 500, 200, 500, 200, 500],
          }),
        },
      },
    };

    try {
      const response = await messaging.send(message);
      functions.logger.info(
        `✅ Push sent (${type}/${buzzLevel || "default"}) to ${recipientId}: ${response}`
      );
      return response;
    } catch (error) {
      functions.logger.error(
        `❌ Push FAILED for user: ${error.code}`
      );
      if (
        error.code === "messaging/registration-token-not-registered" ||
        error.code === "messaging/invalid-registration-token"
      ) {
        await db
          .collection("users")
          .doc(recipientId)
          .update({ fcmToken: null });
      }
      return null;
    }
  });

// ─── Deadline Reminder ───────────────────────────────────────────────
// F-07 FIX: Reduced from every 1 minute to every 5 minutes (80% cost reduction).
// Also: batch-reads user docs instead of N+1 sequential reads.

const REMINDER_OFFSET_MS = 15 * 60 * 1000; // 15 minutes

exports.checkDeadlineReminders = functions.pubsub
  .schedule("every 5 minutes")
  .timeZone("Asia/Ho_Chi_Minh")
  .onRun(async (_context) => {
    const now = Date.now();
    const maxLookahead = new Date(now + REMINDER_OFFSET_MS);

    const tasksSnap = await db
      .collection("tasks")
      .where("status", "==", "pending")
      .where("deadlineReminderSent", "!=", true)
      .where("deadline", "<=", maxLookahead)
      .get();

    if (tasksSnap.empty) return null;

    functions.logger.info(
      `⏰ checkDeadlineReminders: ${tasksSnap.size} candidate tasks`
    );

    // Filter valid tasks and collect unique recipient IDs
    const validTasks = [];
    const recipientIds = new Set();

    for (const taskDoc of tasksSnap.docs) {
      const task = taskDoc.data();

      const deadline = task.deadline?.toDate?.() || null;
      if (!deadline) continue;

      // Skip tasks whose deadline has already passed
      if (deadline.getTime() < now) continue;

      const recipientId = task.recipientId;
      if (!recipientId) continue;

      validTasks.push({ doc: taskDoc, task, recipientId });
      recipientIds.add(recipientId);
    }

    if (validTasks.length === 0) return null;

    // Batch-read all unique user docs (eliminates N+1 pattern)
    const userDocs = {};
    const userRefs = [...recipientIds].map((uid) =>
      db.collection("users").doc(uid)
    );

    // Firestore getAll supports up to 500 docs per call
    const userSnaps = await db.getAll(...userRefs);
    for (const snap of userSnaps) {
      if (snap.exists) {
        userDocs[snap.id] = snap.data();
      }
    }

    // Send reminders
    const promises = [];

    for (const { doc: taskDoc, task, recipientId } of validTasks) {
      const userData = userDocs[recipientId];
      if (!userData) continue;

      const fcmToken = userData.fcmToken;
      if (!fcmToken) continue;

      functions.logger.info(
        `📢 Sending deadline reminder for "${task.content}" to ${recipientId}`
      );

      // NEW-04 FIX: Sanitize user-supplied text in deadline reminders
      const safeSender = sanitizeText(task.senderName, 100) || "Someone";
      const safeContent = sanitizeText(task.content) || "a task";

      const message = {
        token: fcmToken,
        notification: {
          title: "⏰ 15 minutes left!",
          body: `${safeSender} reminds you: ${safeContent}`,
        },
        data: {
          type: "deadline_reminder",
          taskId: taskDoc.id,
          senderName: task.senderName || "",
          click_action: "FLUTTER_NOTIFICATION_CLICK",
        },
        android: {
          priority: "high",
          notification: {
            channelId: "didya_deadline",
            priority: "high",
            sound: "default",
          },
        },
      };

      const p = messaging
        .send(message)
        .then((res) => {
          functions.logger.info(
            `✅ Deadline reminder sent for "${task.content}": ${res}`
          );
          return taskDoc.ref.update({ deadlineReminderSent: true });
        })
        .catch((err) => {
          functions.logger.error(
            `❌ Deadline reminder FAILED for "${task.content}": ${err.message}`
          );
          // Clean up invalid tokens
          if (
            err.code === "messaging/registration-token-not-registered" ||
            err.code === "messaging/invalid-registration-token"
          ) {
            return db
              .collection("users")
              .doc(recipientId)
              .update({ fcmToken: null });
          }
        });

      promises.push(p);
    }

    await Promise.all(promises);
    return null;
  });

exports.activateScheduledTasks = functions.pubsub
  .schedule("every 1 minutes")
  .timeZone("Asia/Ho_Chi_Minh")
  .onRun(async (_context) => {
    let activated = 0;

    while (true) {
      const now = new Date();
      const tasksSnap = await db
        .collection("tasks")
        .where("status", "==", "scheduled")
        .where("scheduledAt", "<=", now)
        .limit(200)
        .get();

      if (tasksSnap.empty) break;

      const batch = db.batch();
      for (const taskDoc of tasksSnap.docs) {
        const task = taskDoc.data();
        const deadline = parseDateInput(task.deadline);
        const recipientId = task.recipientId || "";
        const senderId = task.senderId || "";
        const senderName = sanitizeText(task.senderName, 100) || "Someone";
        const recipientName = sanitizeText(task.recipientName, 100) || "Friend";
        const content = sanitizeText(task.content) || "a reminder";

        if (deadline && deadline.getTime() <= now.getTime()) {
          batch.update(taskDoc.ref, {
            status: "expired",
            expiredAt: now,
          });

          if (senderId) {
            const notificationRef = db.collection("notifications").doc();
            batch.set(notificationRef, {
              recipientId: senderId,
              type: "task_expired",
              title: "Task expired",
              body: `${recipientName} did not complete: ${content}`,
              senderId: recipientId,
              senderName: recipientName,
              senderAvatar: safeAvatarUrl(task.recipientAvatar),
              taskId: taskDoc.id,
              createdAt: now,
              read: false,
            });
          }

          activated += 1;
          continue;
        }

        batch.update(taskDoc.ref, { status: "pending" });

        if (recipientId) {
          const notificationRef = db.collection("notifications").doc();
          batch.set(notificationRef, {
            recipientId,
            type: "new_task",
            title: "New reminder",
            body: `${senderName} assigned: ${content}`,
            senderId,
            senderName,
            senderAvatar: safeAvatarUrl(task.senderAvatar),
            taskId: taskDoc.id,
            createdAt: now,
            read: false,
          });
        }

        activated += 1;
      }

      await batch.commit();

      if (tasksSnap.size < 200) break;
    }

    if (activated > 0) {
      functions.logger.info(`⏱ activateScheduledTasks processed ${activated} task(s)`);
    }

    return null;
  });

exports.expireOverdueTasks = functions.pubsub
  .schedule("every 5 minutes")
  .timeZone("Asia/Ho_Chi_Minh")
  .onRun(async (_context) => {
    let expired = 0;

    while (true) {
      const now = new Date();
      const tasksSnap = await db
        .collection("tasks")
        .where("status", "in", ["pending", "buzzed"])
        .where("deadline", "<=", now)
        .limit(200)
        .get();

      if (tasksSnap.empty) break;

      const batch = db.batch();
      for (const taskDoc of tasksSnap.docs) {
        const task = taskDoc.data();
        const senderId = task.senderId || "";
        const recipientId = task.recipientId || "";
        const recipientName = sanitizeText(task.recipientName, 100) || "Friend";
        const content = sanitizeText(task.content) || "a reminder";

        batch.update(taskDoc.ref, {
          status: "expired",
          expiredAt: now,
        });

        if (senderId) {
          const notificationRef = db.collection("notifications").doc();
          batch.set(notificationRef, {
            recipientId: senderId,
            type: "task_expired",
            title: "Task expired",
            body: `${recipientName} did not complete: ${content}`,
            senderId: recipientId,
            senderName: recipientName,
            senderAvatar: safeAvatarUrl(task.recipientAvatar),
            taskId: taskDoc.id,
            createdAt: now,
            read: false,
          });
        }

        expired += 1;
      }

      await batch.commit();

      if (tasksSnap.size < 200) break;
    }

    if (expired > 0) {
      functions.logger.info(`⌛ expireOverdueTasks expired ${expired} task(s)`);
    }

    return null;
  });

exports.onUserCreated = functions.firestore
  .document("users/{uid}")
  .onCreate(async (snap, context) => {
    const uid = context.params.uid;
    const data = snap.data() || {};

    await Promise.all([
      snap.ref.set(
        {
          streak: typeof data.streak === "number" ? data.streak : 0,
          isPremium: false,
          premiumExpiresAt: null,
          purchaseToken: null,
          anniversaries: Array.isArray(data.anniversaries)
            ? data.anniversaries
            : [],
        },
        { merge: true }
      ),
      db.collection("streaks").doc(uid).set(
        {
          currentStreak: 0,
          bestStreak: 0,
          totalCompleted: 0,
          lastCompletedAt: null,
          updatedAt: new Date(),
        },
        { merge: true }
      ),
    ]);

    functions.logger.info(`👤 Initialized defaults for user ${uid}`);
    return null;
  });

exports.updateStreaks = functions.pubsub
  .schedule("5 0 * * *")
  .timeZone("Asia/Ho_Chi_Minh")
  .onRun(async (_context) => {
    const usersSnap = await db.collection("users").get();
    if (usersSnap.empty) return null;

    let updated = 0;

    for (const userDoc of usersSnap.docs) {
      const tasksSnap = await db
        .collection("tasks")
        .where("recipientId", "==", userDoc.id)
        .where("status", "==", "done")
        .get();

      const summary = calculateStreakSummary(
        tasksSnap.docs.map((taskDoc) => taskDoc.data())
      );

      await Promise.all([
        userDoc.ref.set({ streak: summary.currentStreak }, { merge: true }),
        db.collection("streaks").doc(userDoc.id).set(
          {
            currentStreak: summary.currentStreak,
            bestStreak: summary.bestStreak,
            totalCompleted: summary.totalCompleted,
            lastCompletedAt: summary.lastCompletedAt,
            updatedAt: new Date(),
          },
          { merge: true }
        ),
      ]);

      updated += 1;
    }

    functions.logger.info(`🔥 updateStreaks refreshed ${updated} user(s)`);
    return null;
  });
