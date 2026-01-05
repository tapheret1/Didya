import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Supported app languages
enum AppLanguage {
  vi, // Vietnamese
  en, // English (default)
}

const _langKey = 'app_language';

/// Current language provider — persisted in SharedPreferences
final appLanguageProvider =
    StateNotifierProvider<AppLanguageNotifier, AppLanguage>(
      (ref) => AppLanguageNotifier(),
    );

class AppLanguageNotifier extends StateNotifier<AppLanguage> {
  AppLanguageNotifier() : super(AppLanguage.en) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(_langKey);
    if (code == 'vi') state = AppLanguage.vi;
    _cachedLang = state;
  }

  Future<void> setLanguage(AppLanguage lang) async {
    state = lang;
    _cachedLang = lang;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_langKey, lang.name);
  }
}

/// Convenience accessor — use `S(ref)` in widgets
AppStrings S(dynamic ref) {
  final lang =
      ref is WidgetRef
          ? ref.watch(appLanguageProvider)
          : (ref as Ref).watch(appLanguageProvider);
  _cachedLang = lang;
  return AppStrings.of(lang);
}

/// Cached language for global access (without ref)
AppLanguage _cachedLang = AppLanguage.en;

/// Global accessor — use `SG` anywhere without ref (non-reactive)
// ignore: non_constant_identifier_names
AppStrings get SG => AppStrings.of(_cachedLang);

/// All user-facing strings, organized by screen/feature
class AppStrings {
  final AppLanguage _lang;
  const AppStrings._(this._lang);

  factory AppStrings.of(AppLanguage lang) => AppStrings._(lang);

  // ═══ Common ═══
  String get appName => 'Didya';
  String get ok => _pick('OK', 'OK');
  String get cancel => _pick('Hủy', 'Cancel');
  String get confirm => _pick('Xác nhận', 'Confirm');
  String get save => _pick('Lưu', 'Save');
  String get delete => _pick('Xóa', 'Delete');
  String get back => _pick('Quay lại', 'Back');
  String get continueText => _pick('Tiếp tục', 'Continue');
  String get loading => _pick('Đang tải...', 'Loading...');
  String get error => _pick('Lỗi', 'Error');
  String get success => _pick('Thành công', 'Success');

  // ═══ Auth — Login ═══
  String get loginTitle => _pick('Đăng nhập', 'Sign In');
  String get loginSubtitle => _pick(
    'Nhập SĐT và mật khẩu để tiếp tục',
    'Enter your phone and password',
  );
  String get password => _pick('Mật khẩu', 'Password');
  String get loginButton => _pick('Đăng nhập', 'Sign In');
  String get noAccount =>
      _pick('Chưa có tài khoản? ', "Don't have an account? ");
  String get register => _pick('Đăng ký', 'Sign Up');
  String get phoneNotRegistered =>
      _pick('Số điện thoại chưa đăng ký!', 'Phone number not registered!');
  String get wrongPassword => _pick('Sai mật khẩu!', 'Wrong password!');
  String get tooManyAttempts => _pick(
    'Quá nhiều lần thử, vui lòng đợi',
    'Too many attempts, please wait',
  );
  String loginError(String e) => _pick('Lỗi đăng nhập: $e', 'Login error: $e');
  String get forgotPassword => _pick('Quên mật khẩu?', 'Forgot password?');
  String get forgotPasswordTitle => _pick('Đặt lại mật khẩu', 'Reset Password');
  String get forgotPasswordSubtitle => _pick(
    'Nhập số điện thoại để nhận mã OTP xác thực',
    'Enter your phone number to receive an OTP',
  );
  String get newPassword => _pick('Mật khẩu mới', 'New Password');
  String get newPasswordHint =>
      _pick('Ít nhất 6 ký tự', 'At least 6 characters');
  String get confirmPassword => _pick('Xác nhận mật khẩu', 'Confirm Password');
  String get resetPasswordButton => _pick('Đặt lại mật khẩu', 'Reset Password');
  String get passwordResetSuccess => _pick(
    'Đặt lại mật khẩu thành công! Hãy đăng nhập lại.',
    'Password reset successfully! Please sign in again.',
  );
  String get phoneNotFound =>
      _pick('Số điện thoại không tồn tại!', 'Phone number not found!');

  // ═══ Auth — Registration ═══
  String get phoneInputTitle =>
      _pick('Nhập số điện thoại', 'Enter your phone number');
  String get phoneInputSubtitle =>
      _pick('Mình sẽ gửi mã OTP để xác thực nè', "We'll send an OTP to verify");
  String get selectCountry => _pick('Chọn quốc gia', 'Select Country');
  String get searchCountry => _pick('Tìm quốc gia...', 'Search country...');
  String otpCannotSend(String e) =>
      _pick('Không thể gửi OTP: $e', 'Cannot send OTP: $e');

  // ═══ Settings ═══
  String get settings => _pick('Cài đặt', 'Settings');
  String get sectionNotifications => _pick('Thông báo', 'Notifications');
  String get notificationTitle => _pick('Thông báo', 'Notifications');
  String get notificationSubtitle =>
      _pick('Nhận thông báo từ bạn bè', 'Receive notifications from friends');
  String get soundTitle => _pick('Âm thanh', 'Sound');
  String get soundSubtitle =>
      _pick('Phát âm thanh khi có thông báo', 'Play sound on notification');
  String get vibrationTitle => _pick('Rung', 'Vibration');
  String get vibrationSubtitle =>
      _pick('Rung khi có thông báo', 'Vibrate on notification');
  String get sectionAccount => _pick('Tài khoản', 'Account');
  String get editProfile => _pick('Chỉnh sửa hồ sơ', 'Edit Profile');
  String get editProfileSub =>
      _pick('Thay đổi tên, avatar', 'Change name, avatar');
  String get inviteCode => _pick('Mã mời của tôi', 'My Invite Code');
  String get inviteCodeSub =>
      _pick('Chia sẻ để kết bạn', 'Share to add friends');
  String get blockedList => _pick('Danh sách chặn', 'Blocked List');
  String get blockedListSub =>
      _pick('Chưa có người dùng nào bị chặn', 'No blocked users');
  String get sectionApp => _pick('Ứng dụng', 'App');
  String get premium => _pick('Premium', 'Premium');
  String get premiumSub =>
      _pick('Nâng cấp để mở khóa tính năng', 'Upgrade to unlock features');
  String get stats => _pick('Thống kê', 'Statistics');
  String get statsSub =>
      _pick('Xem thống kê hoạt động', 'View activity statistics');
  String get widgetSettings => _pick('Cài đặt Widget', 'Widget Settings');
  String get widgetSettingsSub =>
      _pick('Tùy chỉnh widget màn hình chính', 'Customize home screen widget');
  String get clearCache => _pick('Xóa cache', 'Clear Cache');
  String get clearCacheSub => _pick('Giải phóng dung lượng', 'Free up storage');
  String get aboutApp => _pick('Về Didya', 'About Didya');
  String get sectionDanger => _pick('Nguy hiểm', 'Danger Zone');
  String get logout => _pick('Đăng xuất', 'Log Out');
  String get logoutSub => _pick('Thoát khỏi tài khoản', 'Sign out of account');
  String get deleteAccount => _pick('Xóa tài khoản', 'Delete Account');
  String get deleteAccountSub => _pick(
    'Xóa vĩnh viễn tài khoản và dữ liệu',
    'Permanently delete account and data',
  );
  String get language => _pick('Ngôn ngữ', 'Language');
  String get languageSub =>
      _pick('Tiếng Việt / English', 'Vietnamese / English');

  // ═══ Settings — Dialogs & Snackbars ═══
  String get notifEnabled =>
      _pick('Đã bật thông báo!', 'Notifications enabled!');
  String get notifSettingsGuide => _pick(
    'Vào Cài đặt > Ứng dụng > Didya để bật thông báo',
    'Go to Settings > Apps > Didya to enable notifications',
  );
  String get notifCannotEnable =>
      _pick('Không thể bật thông báo', 'Cannot enable notifications');
  String get notifDisableGuide => _pick(
    'Vào Cài đặt hệ thống để tắt thông báo',
    'Go to system settings to disable notifications',
  );
  String get logoutConfirmTitle => _pick('Đăng xuất?', 'Log out?');
  String get logoutConfirmMsg =>
      _pick('Bạn sẽ cần đăng nhập lại', 'You will need to sign in again');
  String get deleteConfirmTitle => _pick('Xóa tài khoản?', 'Delete account?');
  String get deleteConfirmMsg => _pick(
    'Hành động này không thể hoàn tác!',
    'This action cannot be undone!',
  );
  String get cacheCleared => _pick('Đã xóa cache!', 'Cache cleared!');

  // ═══ Camera ═══
  String get photo => _pick('Ảnh', 'Photo');
  String get video => _pick('Video', 'Video');
  String get videoRecorded => _pick('Video đã quay', 'Video recorded');
  String get cannotCapture =>
      _pick('Không thể chụp ảnh', 'Cannot capture photo');
  String get sendingProof =>
      _pick('Đang gửi bằng chứng...', 'Sending proof...');
  String get proofSent => _pick('Đã gửi bằng chứng! ✌️', 'Proof sent! ✌️');
  String get uploadFailed => _pick('Tải lên thất bại', 'Upload failed');

  // ═══ Streaks ═══
  String get streakFreeze => _pick('Streak Freeze', 'Streak Freeze');
  String get streakFreezeDesc => _pick(
    'Bảo vệ chuỗi khi bạn quên 1 ngày',
    'Protect your streak when you miss a day',
  );
  String get activateFreeze => _pick('Kích hoạt Freeze', 'Activate Freeze');
  String freezeCooldown(int days) =>
      _pick('Cooldown: còn $days ngày', 'Cooldown: $days days left');
  String freezeWait(int days) => _pick(
    'Còn $days ngày nữa mới dùng lại được',
    '$days days until available again',
  );
  String get freezeActivated =>
      _pick('Streak Freeze đã kích hoạt! ❄️', 'Streak Freeze activated! ❄️');

  // ═══ Recurring Tasks ═══
  String get recurringToggle => _pick('Lặp lại tự động', 'Auto-repeat');
  String get daily => _pick('Hàng ngày', 'Daily');
  String get weekly => _pick('Hàng tuần', 'Weekly');
  String get monthly => _pick('Hàng tháng', 'Monthly');

  // ═══ Confirm Send ═══
  String get confirmSend => _pick('Xác nhận gửi', 'Confirm Send');

  // ═══ Home Screen ═══
  String get you => _pick('Bạn', 'You');
  String get viewAll => _pick('Xem tất cả', 'View All');
  String get remindSomeone => _pick('Nhắc ai đó ngay', 'Remind someone now');
  String get overdue => _pick('Đã quá hạn', 'Overdue');
  String get justNow => _pick('Vừa xong', 'Just now');
  String get expired => _pick('Quá hạn', 'Expired');

  // ═══ Create Reminder ═══
  String get createReminder => _pick('Tạo nhắc nhở', 'Create Reminder');
  String get sendLoveThroughMsg =>
      _pick('Gửi yêu thương qua lời nhắn', 'Send love through messages');
  String get choosePaperColor => _pick('CHỌN MÀU GIẤY', 'CHOOSE PAPER COLOR');

  // ═══ Message Composer ═══
  String get composeReminder => _pick('Soạn lời nhắc', 'Compose Reminder');
  String get quickTemplates => _pick('MẪU NHANH', 'QUICK TEMPLATES');
  String get fontSection => _pick('PHÔNG CHỮ', 'FONT');
  String get bgColorSection => _pick('MÀU NỀN', 'BACKGROUND COLOR');
  String get removeSticker => _pick('Xóa sticker ✕', 'Remove sticker ✕');
  String get takeMedicine => _pick('Uống thuốc', 'Take medicine');
  String get eatLunch => _pick('Ăn trưa', 'Eat lunch');
  String get sleepEarly => _pick('Ngủ sớm', 'Sleep early');
  String get pickUp => _pick('Đón em', 'Pick up');
  String get callMom => _pick('Gọi cho mẹ', 'Call mom');
  String get drinkWater => _pick('Uống nước', 'Drink water');
  String get exercise => _pick('Tập thể dục', 'Exercise');
  String get study => _pick('Học bài', 'Study');
  String get fontDefault => _pick('Mặc định', 'Default');
  String get fontHandwritten => _pick('Viết tay', 'Handwritten');
  String get fontBold => _pick('In đậm', 'Bold');

  // ═══ Select Recipient ═══
  String get selectRecipientTitle => _pick('Gửi cho ai nè?', 'Who to send to?');
  String get noFriends => _pick('Chưa có bạn bè', 'No friends yet');
  String get connectFriendsFirst =>
      _pick('Hãy kết nối với bạn bè trước nhé!', 'Connect with friends first!');
  String get yourFriends => _pick('Bạn bè của bạn', 'Your friends');
  String get friends => _pick('Bạn bè', 'Friends');
  String get nextStep => _pick('Tiếp theo', 'Next');

  // ═══ Time Picker ═══
  String get todayLabel => _pick('Hôm nay', 'Today');
  String get tomorrowLabel => _pick('Ngày mai', 'Tomorrow');
  String get timePickerTitle => _pick('Cài Đặt Thời Gian', 'Set Time');
  String get whenToSend => _pick('Khi nào gửi?', 'When to send?');
  String get sendNow => _pick('Gửi ngay', 'Send now');
  String get scheduleTime => _pick('Hẹn giờ', 'Schedule');
  String get deadlineTitle => _pick('Hạn chốt (Deadline)', 'Deadline');
  String get widgetTurnsRed => _pick(
    'Widget sẽ chuyển đỏ khi gần hết hạn!',
    'Widget turns red when near deadline!',
  );
  String get continueBtn => _pick('Tiếp tục', 'Continue');
  String get plus30min => _pick('+30 phút', '+30 min');
  String get plus1hour => _pick('+ 1 giờ', '+1 hour');
  String get endOfToday => _pick('Hết hôm nay', 'End of today');

  // ═══ Send Success ═══
  String get sendSuccess =>
      _pick('Gửi thành công rồi nè!', 'Sent successfully!');
  String get sendAnother => _pick('Gửi tiếp cái nữa', 'Send another');
  String get goHome => _pick('Về Home', 'Go Home');

  // ═══ Confirm Send Screen ═══
  String get confirmAndSend => _pick('Xác nhận & Gửi', 'Confirm & Send');
  String get messageLabel => _pick('LỜI NHẮN', 'MESSAGE');
  String get sendTo => _pick('Gửi cho', 'Send to');
  String get atTime => _pick('LÚC', 'AT');
  String get deadlineLabel => _pick('HẠN', 'DEADLINE');
  String get sendNowBtn => _pick('Gửi ngay thôi!', 'Send now!');

  // ═══ Streaks Screen ═══
  String get streaksTitle => _pick('Chuỗi kỷ lục', 'Streaks');
  String get daysLabel => _pick('NGÀY', 'DAYS');
  String get streakOnFire =>
      _pick('Tuyệt vời! Bạn đang cháy!', 'Awesome! You are on fire!');
  String get startStreak =>
      _pick('Hãy bắt đầu chuỗi nào!', 'Start your streak!');
  String get nextGoal => _pick('MỤC TIÊU TIẾP THEO', 'NEXT GOAL');
  String get allGoalsReached =>
      _pick('🏆 Đã đạt tất cả!', '🏆 All goals reached!');
  String get badges => _pick('Huy hiệu', 'Badges');
  String get widgetSkins => _pick('Kho Áo Widget (Skins)', 'Widget Skins');
  String get keepGoing => _pick('Tiếp tục cố gắng!', 'Keep going!');

  // ═══ Camera Proof ═══
  String get photoLabel => _pick('Ảnh', 'Photo');
  String get flashOff => _pick('Tắt', 'Off');
  String get flashAuto => _pick('Tự động', 'Auto');
  String get flashOn => _pick('Bật', 'On');
  String get flip => _pick('Lật', 'Flip');
  String get retry => _pick('Thử lại', 'Retry');
  String get startingCamera =>
      _pick('Đang khởi động camera...', 'Starting camera...');
  String get review => _pick('Xem lại', 'Review');
  String get videoRecordedLabel => _pick('Video đã quay', 'Video recorded');
  String get uploading => _pick('Đang tải lên...', 'Uploading...');
  String get confirmSendProof => _pick('Xác nhận gửi', 'Confirm send');

  // ═══ Connect Friend ═══
  String get scanQr => _pick('Quét mã QR', 'Scan QR code');
  String get friendScanToConnect =>
      _pick('Bạn bè quét mã này để kết nối', 'Friends scan this to connect');
  String get yourInviteCode => _pick('MÃ MỜI CỦA BẠN', 'YOUR INVITE CODE');
  String get expiresIn7Days => _pick('Hết hạn sau 7 ngày', 'Expires in 7 days');
  String get enterFriendCode => _pick('Nhập mã bạn bè', "Enter friend's code");
  String get addFriend => _pick('Kết bạn', 'Add friend');
  String get currentFriends => _pick('Bạn bè hiện tại', 'Current friends');
  String get loadFriendsError =>
      _pick('Lỗi tải bạn bè', 'Error loading friends');
  String get noFriendsYet => _pick('Chưa có bạn bè', 'No friends yet');
  String get connected => _pick('Đã kết nối', 'Connected');
  String get removeFriend => _pick('Xóa bạn bè?', 'Remove friend?');
  String get close => _pick('Hủy', 'Cancel');
  String get removeBtn => _pick('Xóa', 'Remove');

  // ═══ Notifications Inbox ═══
  String get todaySection => _pick('Hôm nay', 'Today');
  String get earlierSection => _pick('Trước đó', 'Earlier');
  String get notifications => _pick('Thông báo', 'Notifications');
  String get beingBuzzed => _pick('Đang bị buzz!', 'Being buzzed!');
  String get quietHere => _pick('Yên ắng quá!', 'Quiet here!');
  String get cannotLoadNotifs =>
      _pick('Không thể tải thông báo', 'Cannot load notifications');
  String get checkConnection =>
      _pick('Kiểm tra kết nối mạng nhé', 'Check your internet connection');

  // ═══ Edit Profile ═══
  String get chooseAvatar => _pick('Chọn ảnh đại diện', 'Choose avatar');
  String get takePhoto => _pick('Chụp ảnh', 'Take photo');
  String get gallery => _pick('Thư viện ảnh', 'Photo gallery');
  String get editProfileTitle => _pick('Chỉnh sửa hồ sơ', 'Edit Profile');
  String get tapToChangeAvatar =>
      _pick('Nhấn để đổi ảnh đại diện', 'Tap to change avatar');
  String get displayName => _pick('Tên hiển thị', 'Display name');
  String get enterYourName => _pick('Nhập tên của bạn', 'Enter your name');
  String get phoneNumber => _pick('Số điện thoại', 'Phone number');
  String get saveChanges => _pick('Lưu thay đổi', 'Save changes');

  // ═══ Empty Task ═══
  String get allDone => _pick('Hết task rồi nè!', 'All done!');
  String get allClear =>
      _pick('All clear! Bạn giỏi ghê.', 'All clear! You are amazing.');

  // ═══ OTP Screen ═══
  String get otpGuideTitle =>
      _pick('Hướng dẫn xác thực OTP', 'OTP Verification Guide');
  String get understood => _pick('Đã hiểu', 'Got it');
  String get enterOtp => _pick('Nhập mã OTP', 'Enter OTP code');
  String get verifying => _pick('Đang xác thực...', 'Verifying...');
  String get resend => _pick('Gửi lại', 'Resend');

  // ═══ Create Password ═══
  String get createAccount => _pick('Tạo tài khoản', 'Create Account');
  String get enterNameAndPassword => _pick(
    'Nhập tên và mật khẩu để hoàn tất',
    'Enter name and password to complete',
  );
  String get hintDisplayName => _pick('Tên hiển thị', 'Display name');
  String get hintPassword =>
      _pick('Mật khẩu (tối thiểu 6 ký tự)', 'Password (min 6 characters)');
  String get hintConfirmPassword =>
      _pick('Xác nhận mật khẩu', 'Confirm password');

  // ═══ Onboarding ═══
  String get onboardingHeadline =>
      _pick('Nhắc nhau kiểu mới', 'A new way to remind');

  // ═══ Permission ═══
  String get unlockPowers => _pick('Mở khoá quyền năng', 'Unlock Powers');
  String get enableNotifs => _pick('Bật thông báo', 'Enable notifications');
  String get connectContacts => _pick('Kết nối bạn bè', 'Connect friends');
  String get approveAll => _pick('OK, Duyệt luôn', 'OK, Approve all');

  // ═══ Photo Review ═══
  String get retake => _pick('Chụp lại', 'Retake');
  String get sendProof => _pick('Gửi bằng chứng', 'Send proof');
  String get photoSharedNote => _pick(
    'Ảnh sẽ chỉ được chia sẻ với nhóm của bạn',
    'Photo will only be shared with your group',
  );

  // ═══ View Proof ═══
  String get completed => _pick('Đã hoàn thành', 'Completed');

  // ═══ Task Cards ═══
  String get noMoreTasks => _pick('Hết task rồi! 🎉', 'No more tasks! 🎉');
  String get greatJob => _pick(
    'Giỏi quá! Không còn task nào cần làm.',
    'Great job! No tasks remaining.',
  );
  String get goBack => _pick('Quay lại', 'Go back');
  String get expiredLabel => _pick('HẾT HẠN', 'EXPIRED');
  String get takeProof => _pick('CHỤP BẰNG CHỨNG', 'TAKE PROOF');
  String get rejectBtn => _pick('Từ chối', 'Reject');
  String get skipTask => _pick('Bỏ qua task?', 'Skip task?');
  String get busy => _pick('Đang bận', 'Busy');
  String get alreadyDone => _pick('Đã làm rồi', 'Already done');
  String get wontDo => _pick('Không làm đâu', "Won't do");
  String get fiveRejectsWarning => _pick('5 lần = -1 🔥', '5 times = -1 🔥');

  // ═══ Widget Center ═══
  String get controlCenter => _pick('Trung tâm Điều khiển', 'Control Center');
  String get addWidget => _pick('Thêm widget', 'Add widget');
  String get waitingForProof =>
      _pick('Chờ ảnh bằng chứng', 'Waiting for proof');
  String get currentStatus => _pick('Trạng thái hiện tại', 'Current status');
  String get waitingForPhoto =>
      _pick('Đang chờ bạn chụp ảnh xác nhận', 'Waiting for confirmation photo');
  String get todoSection => _pick('Cần làm', 'To do');
  String get noNewReminders =>
      _pick('Không có nhắc nhở mới', 'No new reminders');
  String get dontForgetCheck =>
      _pick('Đừng quên kiểm tra nhé', "Don't forget to check");
  String get allDoneWidget =>
      _pick('Bạn đã hoàn thành hết rồi 🎉', 'All done! 🎉');
  String get friendsSection => _pick('BẠN BÈ', 'FRIENDS');
  String get connectFriendNow => _pick('Kết bạn ngay', 'Connect now');
  String get add => _pick('Thêm', 'Add');

  // ═══ Unlock Gift ═══
  String get unlock => _pick('Mở khóa', 'Unlock');
  String get giftTitle => _pick('Quà Tặng!', 'Gift!');
  String get useNow => _pick('Dùng ngay', 'Use now');
  String get later => _pick('Để sau', 'Later');

  // ═══ Buzz ═══
  String get youGotBuzzed => _pick('BẠN BỊ BUZZ!', 'YOU GOT BUZZED!');
  String get doItNow => _pick('LÀM NGAY', 'DO IT NOW');
  String get waitTime => _pick('Thời gian chờ đợi', 'Wait time');
  String get takeProofNow => _pick('CHỤP BẰNG CHỨNG NGAY', 'TAKE PROOF NOW');

  // ═══ Send Buzz ═══
  String get gentleLevel => _pick('Nhẹ nhàng', 'Gentle');
  String get gentleDesc => _pick('Nhắc thầm thôi', 'A gentle reminder');
  String get livelyLevel => _pick('Sôi nổi', 'Lively');
  String get livelyDesc => _pick('Nhắc rõ ràng', 'A clear reminder');
  String get epicLevel => _pick('Chấn động', 'Epic');
  String get epicDesc => _pick('Nhắc không thoát!', "Can't escape!");
  String get buzzReminder => _pick('Buzz nhắc nhở', 'Buzz reminder');
  String get buzzGently =>
      _pick('Buzz nhẹ một cái nha?', 'Send a gentle buzz?');
  String get selectLabel => _pick('CHỌN', 'SELECT');
  String get sendLabel => _pick('Phóng liền!', 'Send!');
  String get buzzDisclaimer => _pick(
    'Chỉ gửi thông báo nhắc nhở, không spam.',
    'Only sends a reminder notification, no spam.',
  );

  // ═══ Onboarding Photo Proof ═══
  String get funAndTrust => _pick('vui mà tin', 'Fun and trust');

  // ═══ Friend Profile ═══
  String get userNotFound =>
      _pick('Không tìm thấy người dùng', 'User not found');
  String get defaultUser => _pick('Người dùng', 'User');
  String get completedTasks => _pick('Hoàn thành', 'Completed');
  String get towardsLabel => _pick('Tiến tới ', 'Towards ');
  String get topRankReached =>
      _pick('Đã đạt rank cao nhất!', 'Top rank reached!');

  // ═══ Completion History ═══
  String get dataLoadError => _pick('Lỗi tải dữ liệu', 'Error loading data');
  String get noJournal => _pick('Chưa có nhật ký', 'No journal entries');
  String get completionHistoryTitle => _pick('Nhật ký', 'Journal');
  String get all => _pick('Tất cả', 'All');
  String get sent => _pick('Đã gửi', 'Sent');
  String get received => _pick('Đã nhận', 'Received');
  String get completedStatus => _pick('Hoàn thành', 'Completed');
  String get buzzedStatus => _pick('Đã buzz', 'Buzzed');
  String get waitingStatus => _pick('Đang chờ', 'Waiting');

  // ═══ History ═══
  String get noMemories => _pick('Chưa có kỷ niệm', 'No memories yet');
  String get historyTitle => _pick('Kỷ niệm', 'Memories');
  String get detail => _pick('Chi tiết', 'Detail');
  String get completedLabel => _pick('Hoàn thành!', 'Completed!');

  // ═══ Premium ═══
  String get cancelPremium => _pick('Hủy Premium?', 'Cancel Premium?');
  String get no => _pick('Không', 'No');
  String get cancelPremiumBtn => _pick('Hủy Premium', 'Cancel Premium');
  String get premiumActive =>
      _pick('Đã kích hoạt Premium', 'Premium activated');
  String get upgradeNow => _pick('Nâng cấp ngay!', 'Upgrade now!');
  String get unlockAllFeatures => _pick(
    'Mở khóa tất cả tính năng độc quyền',
    'Unlock all exclusive features',
  );
  String get monthlyPlan => _pick('Hàng tháng', 'Monthly');
  String get perMonth => _pick('/tháng', '/month');
  String get yearlyPlan => _pick('Hàng năm', 'Yearly');
  String get popular => _pick('Phổ biến', 'Popular');
  String get exclusiveThemes =>
      _pick('6+ theme widget độc quyền', '6+ exclusive widget themes');
  String get anniversarySection => _pick('Kỷ niệm ∞', 'Anniversary');
  String get unlimitedAnniversaries =>
      _pick('Không giới hạn ngày kỷ niệm', 'Unlimited anniversaries');
  String get statsFeature => _pick('Thống kê', 'Stats');
  String get autoRepeatFeature => _pick(
    'Gửi task tự động hàng ngày/tuần',
    'Auto-repeat tasks daily/weekly',
  );
  String get protectStreak =>
      _pick('Bảo vệ streak 1 lần/tuần', 'Protect streak 1x/week');
  String get ratingReview => _pick('Đánh giá & Review', 'Rating & Review');
  String get ratingReviewDesc => _pick(
    'Đánh giá sender bằng sao + nhận xét',
    'Rate sender with stars + review',
  );
  String get videoProofDesc => _pick(
    'Quay video bằng chứng thay vì ảnh',
    'Record video proof instead of photo',
  );
  String get adminPremiumForever =>
      _pick('Admin Premium — Vĩnh viễn', 'Admin Premium — Forever');
  String get subscribePremium => _pick('Đăng ký Premium', 'Subscribe Premium');
  String get restorePurchase =>
      _pick('Khôi phục giao dịch', 'Restore purchase');

  // ═══ Stats Screen ═══
  String get notSignedIn => _pick('Chưa đăng nhập', 'Not signed in');
  String get statsTitle => _pick('Thống kê', 'Stats');
  String get totalTasks => _pick('Tổng task', 'Total tasks');
  String get pendingTasks => _pick('Đang chờ', 'Pending');
  String get thisWeek => _pick('Tuần này', 'This week');
  String get completionRate => _pick('Tỉ lệ hoàn thành', 'Completion rate');
  String get last7Days =>
      _pick('Hoàn thành 7 ngày qua', 'Last 7 days completions');
  String get topFriend => _pick('Bạn siêng nhất', 'Top friend');
  String get avgRating => _pick('Đánh giá trung bình', 'Average rating');

  // ═══ Profile Screen ═══
  String get profileTitle => _pick('Hồ sơ', 'Profile');
  String get upgradePremium => _pick('Nâng cấp Premium ✨', 'Upgrade Premium ✨');
  String get premiumFeatures => _pick(
    'Theme độc quyền • Thống kê • Streak Shield',
    'Exclusive themes • Stats • Streak Shield',
  );
  String get changeWidgetSkin =>
      _pick('Thay áo cho Widget', 'Change Widget Skin');
  String get playLabel => _pick('Phát', 'Play');
  String get sentToYou => _pick('gửi cho bạn', 'sent to you');
  String get remaining => _pick('còn lại', 'remaining');
  String get takePhotoNow => _pick('📸 Chụp ngay', '📸 Take photo now');
  String get addPlus => _pick('Thêm +', 'Add +');
  String get viewProfile => _pick('Xem trang cá nhân', 'View profile');
  String get muteNotifs => _pick('Tắt thông báo', 'Mute notifications');
  String get unfriend => _pick('Hủy kết bạn', 'Unfriend');
  String get notifyDayBefore =>
      _pick('Thông báo trước 1 ngày', 'Notify 1 day before');
  String get addAnniversary => _pick('Thêm ngày kỷ niệm', 'Add anniversary');
  String get hintAnniversaryName =>
      _pick('Tên ngày kỷ niệm', 'Anniversary name');
  String get themeMinimal => _pick('Tối giản', 'Minimal');
  String get themeNature => _pick('Thiên nhiên', 'Nature');
  String get themeTet => _pick('Tết', 'Tết');
  String get themeSummer => _pick('Mùa hè', 'Summer');
  String get themeCute => _pick('Dễ thương', 'Cute');
  String get themeRetro => _pick('Retro', 'Retro');
  String get themeY2K => _pick('Y2K', 'Y2K');
  String get themeValentine => _pick('Valentine', 'Valentine');
  String get themeDefault => _pick('Mặc định', 'Default');
  String get themeDidyaRose => _pick('Didya Rose', 'Didya Rose');
  String get themeDidyaRoseDesc =>
      _pick('Màu chính thức của Didya ✨', 'Official Didya colors ✨');

  // ═══ Widget Guide ═══
  String get widgetGuideTitle => _pick('Hướng dẫn thêm Widget', 'Widget Guide');
  String get step1Title =>
      _pick('Ấn giữ màn hình chính', 'Long press home screen');
  String get step1Desc =>
      _pick('Cho đến khi các icon rung lắc', 'Until icons start shaking');
  String get step2Title => _pick('Tìm kiếm "Didya"', 'Search "Didya"');
  String get step2Desc => _pick('Trong thư viện widget', 'In widget library');
  String get step3Title => _pick('Kéo ra màn hình home', 'Drag to home screen');
  String get step3Desc =>
      _pick('Đặt ở nơi bạn dễ thấy nhất', 'Place where you can see it easily');
  String get createWidgetNow => _pick('Tạo widget ngay', 'Create widget now');
  String get alreadyAdded => _pick('Mình đã thêm xong', "I've already added");
  String get cantSeeWidget => _pick('Chưa thấy widget?', "Can't see widget?");
  String get cantSeeWidgetTitle =>
      _pick('Không thấy Widget?', "Can't see Widget?");
  String get restartPhone => _pick(
    'Khởi động lại điện thoại và thử lại',
    'Restart your phone and try again',
  );
  String get searchDidya => _pick(
    'Tìm kiếm "Didya" trong danh sách widget',
    'Search "Didya" in widget list',
  );

  // ═══ Widget Style ═══
  String get skipBtn => _pick('Bỏ qua', 'Skip');
  String get changeWidgetTitle =>
      _pick('Thay Áo Widget ✨', 'Change Widget Style ✨');
  String get eachStyleUnique =>
      _pick('Mỗi phong cách, một dấu ấn riêng', 'Each style, a unique touch');
  String get seasonLabel => _pick('MÙA', 'SEASON');
  String get nowLabel => _pick('Bây giờ', 'Now');
  String get chooseStyle => _pick('Chọn phong cách', 'Choose style');
  String get saveStyle => _pick('Lưu phong cách', 'Save style');
  String get themeCuteDesc =>
      _pick('Pastel, bo tròn, bông bông', 'Pastel, round, bubbly');
  String get themeMinimalDesc =>
      _pick('Trắng đen, sạch sẽ, tinh tế', 'Black & white, clean, elegant');
  String get themeRetroDesc =>
      _pick('Pixel art, 8-bit, hoài cổ', 'Pixel art, 8-bit, nostalgic');
  String get themeY2kDesc =>
      _pick('Tím hồng, neon glow, trendy', 'Purple pink, neon glow, trendy');
  String get themeNatureDesc =>
      _pick('Xanh lá, hơi thở tự nhiên', 'Green, natural breath');
  String get themeTetDesc =>
      _pick('Đỏ vàng, hoa mai, may mắn', 'Red gold, plum blossoms, lucky');
  String get themeValentineDesc =>
      _pick('Hồng rose, lãng mạn, yêu thương', 'Rose pink, romantic, love');
  String get themeSummerDesc =>
      _pick('Cam teal, rực rỡ, năng động', 'Orange teal, vibrant, energetic');
  String get basicSection => _pick('🎯 Cơ bản', '🎯 Basic');
  String get seasonalSection => _pick('🎋 Theo mùa', '🎋 Seasonal');

  // ═══ Additional Translations ═══
  String get codeCopied => _pick('Đã sao chép mã!', 'Code copied!');
  String get copyInviteCode => _pick('Sao chép mã mời', 'Copy invite code');
  String get codeCopiedShort => _pick('Đã sao chép!', 'Copied!');
  String removedFriend(String name) => _pick('Đã xóa $name', 'Removed $name');
  String get statusCompleted => _pick('Đã hoàn thành', 'Completed');
  String get statusWaitingFriends =>
      _pick('Đang chờ bạn bè', 'Waiting for friends');
  String deletedTask(String content) =>
      _pick('Đã xóa task "$content"', 'Deleted task "$content"');
  String get overdueLabel => _pick('Đã quá hạn', 'Overdue');
  String get statusDone => _pick('Đã hoàn thành', 'Completed');
  String get statusExpired => _pick('Đã hết hạn', 'Expired');
  String get statusRejected => _pick('Đã từ chối', 'Rejected');
  String get allGoalsReachedShort =>
      _pick('Đã đạt tất cả!', 'All goals reached!');
  String daysRemaining(int n) => _pick('Còn $n ngày nữa', '$n days left');
  String get goalReached => _pick('Đã đạt mục tiêu!', 'Goal reached!');
  String earnedDate(int d, int m, int y) =>
      _pick('Đạt được $d/$m/$y', 'Earned $d/$m/$y');
  String get notifDisabled =>
      _pick('Đã tắt thông báo', 'Notifications disabled');
  String unfriended(String name) =>
      _pick('Đã hủy kết bạn với $name', 'Unfriended $name');
  String savedTheme(String name) =>
      _pick('Đã lưu giao diện "$name"', 'Saved theme "$name"');
  String get aboutDescLines => _pick(
    'Ứng dụng nhắc nhở bằng ảnh giữa bạn bè.',
    'A photo-reminder app between friends.',
  );
  String get closeBtn => _pick('Đóng', 'Close');
  String get permNotifDesc => _pick(
    'Để tụi mình nhắc bạn đúng giờ, không lo não cá vàng.',
    'So we can remind you on time, no more goldfish brain.',
  );
  String get skipForNow => _pick('Để sau nha', 'Skip for now');
  String get restoringPurchase =>
      _pick('Đang khôi phục giao dịch...', 'Restoring purchase...');
  String get premiumCancelled => _pick('Đã hủy Premium', 'Premium cancelled');
  String get profileUpdated =>
      _pick('Đã cập nhật hồ sơ! ✨', 'Profile updated! ✨');
  String get yourTurnNow => _pick('Đến lượt bạn nè!', 'Your turn!');
  String waitingForPerson(String name) =>
      _pick('Đang chờ $name...', 'Waiting for $name...');
  String get photoTaken => _pick('Đã chụp', 'Done');
  String sentReaction(String r) =>
      _pick('Đã gửi reaction $r!', 'Sent reaction $r!');
  String get starRating => _pick('đánh giá sao', 'star rating');
  String get ratingSubmitted => _pick('Đã gửi đánh giá!', 'Rating submitted!');
  String get expiredExclaim => _pick('Đã hết hạn!', 'Expired!');
  String rejectedTask(String content) =>
      _pick('Đã từ chối: $content', 'Rejected: $content');
  String sendReminderTo(String name) =>
      _pick('Gửi nhắc nhở cho $name', 'Send reminder to $name');
  String get selectFriendToRemind =>
      _pick('Chọn bạn để gửi nhắc nhở', 'Select friend to send reminder');
  String get takePhotoNowShort => _pick('Chụp ngay', 'Take now');
  String get understoodBtn => _pick('Đã hiểu', 'Got it');
  String buzzedPerson(String name) => _pick('Đã buzz $name!', 'Buzzed $name!');
  String buzzedMessage(String sender, String msg) =>
      _pick('$sender vừa Buzz bạn: "$msg"', '$sender just Buzzed you: "$msg"');
  String get hurryUp => _pick('Nhanh lên nào!', 'Hurry up!');
  String get busyReason => _pick('đang bận', 'busy');
  String get alreadyDoneReason => _pick('đã làm rồi', 'already done');
  String ratingNotifTitle(String stars) =>
      _pick('Đánh giá mới! $stars', 'New rating! $stars');
  String get completedViewProof =>
      _pick('Đã hoàn thành! Xem thành quả 👀', 'Completed! View proof 👀');
  String get photoSharedWithGroup => _pick(
    'Ảnh sẽ chỉ được chia sẻ với nhóm của bạn',
    'Photo will only be shared with your group',
  );
  String get skipLater => _pick('Để sau', 'Later');
  String get topRankDone => _pick('Đã đạt rank cao nhất!', 'Top rank reached!');
  String get rateLimited =>
      _pick('Đã vượt giới hạn, thử lại sau', 'Rate limited, try again later');
  String get completedTasks2 => _pick('Hoàn thành', 'Completed');

  // ═══ Notifications — Push Messages ═══
  String get taskNewTitle => _pick('Task mới!', 'New task!');
  String taskAssignedBody(String sender, String content) => _pick(
    '$sender đã giao task cho bạn: $content',
    '$sender assigned you a task: $content',
  );
  String get friendDefault => _pick('Bạn bè', 'Friend');
  String get taskCompletedTitle =>
      _pick('Task hoàn thành! ✅', 'Task completed! ✅');
  String taskCompletedBody(String name, String content) => _pick(
    '$name đã hoàn thành task: $content',
    '$name completed task: $content',
  );
  String get buzzGentleTitle => _pick('Nhắc nhẹ 🔔', 'Gentle reminder 🔔');
  String get buzzLivelyTitle => _pick('Buzz! ⚡', 'Buzz! ⚡');
  String get buzzUrgentTitle => _pick('KHẨN CẤP 🚨', 'URGENT 🚨');
  String buzzBody(String sender, String content) => _pick(
    '$sender đang nhắc bạn: $content',
    '$sender is reminding you: $content',
  );
  String get reactionNewTitle => _pick('Reaction mới!', 'New reaction!');
  String reactionBody(String name, String reaction, String content) => _pick(
    '$name đã react "$reaction" cho proof của bạn: $content',
    '$name reacted "$reaction" to your proof: $content',
  );
  String get taskDeletedTitle => _pick('Task đã bị xóa', 'Task deleted');
  String taskDeletedBody(String sender, String content) => _pick(
    '$sender đã xóa task: "$content"',
    '$sender deleted task: "$content"',
  );
  String get taskOverdueTitle => _pick('Task quá hạn ⏰', 'Task overdue ⏰');
  String taskOverdueBody(String name, String content) => _pick(
    '$name đã không hoàn thành: "$content"',
    '$name did not complete: "$content"',
  );
  String get rejectReasonBusy => _pick('đang bận', 'busy');
  String get rejectReasonDone => _pick('đã làm rồi', 'already done');
  String get rejectReasonWontDo => _pick('không muốn làm', 'won\'t do');
  String get rejectReasonDefault => _pick('từ chối', 'rejected');
  String get taskRejectedTitle =>
      _pick('Task bị từ chối 😢', 'Task rejected 😢');
  String taskRejectedBody(String name, String content, String reason) => _pick(
    '$name đã từ chối "$content" — $reason',
    '$name rejected "$content" — $reason',
  );
  String ratingBody(
    String reviewer,
    int rating,
    String? review,
    String content,
  ) {
    final reviewPart = review != null ? ': "$review"' : '';
    return _pick(
      '$reviewer đã đánh giá $rating sao$reviewPart cho task: $content',
      '$reviewer rated $rating stars$reviewPart for task: $content',
    );
  }

  // ═══ Streaks Screen — Additional ═══
  String get streaksRecordTitle => _pick('Chuỗi kỷ lục', 'Streak Record');
  String bestStreakDays(int n) =>
      _pick('Kỷ lục tốt nhất: $n ngày', 'Best streak: $n days');
  String nextMilestoneLabel(String emoji, String name) =>
      _pick('Tiếp theo: $emoji $name', 'Next: $emoji $name');
  String needStreakDays(int n) =>
      _pick('Cần chuỗi $n ngày', 'Need $n day streak');
  String needCompletedTasks(int n) =>
      _pick('Hoàn thành $n task', 'Complete $n tasks');
  String needFiveStarRatings(int n) =>
      _pick('Nhận $n đánh giá 5⭐', 'Get $n 5⭐ ratings');
  String get viewAllLabel => _pick('Xem tất cả', 'View all');
  String streakDaysToUnlock(int n) => _pick('Chuỗi $n ngày', '$n day streak');

  // ═══ Unlock Gift Screen — Additional ═══
  String get unlockedSkinPrefix =>
      _pick('Bạn đã mở khóa giao diện ', 'You unlocked the ');
  String get unlockedSkinSuffix =>
      _pick(' cực chất cho Widget!', ' awesome style for Widget!');

  // ═══ Widget — State Engine & Bridge ═══
  String get allTasksDone => _pick('Hết task rồi!', 'All tasks done!');
  String get youAreAwesome => _pick('Bạn giỏi ghê! 🎉', 'You are awesome! 🎉');
  String urgentWaiting(String name) =>
      _pick('$name đang chờ! 🔔', '$name is waiting! 🔔');
  String get nearDeadline => _pick('Sắp hết hạn! ⏰', 'Near deadline! ⏰');

  // ═══ Widget Center — Additional ═══
  String pendingRemindersCount(int n) =>
      _pick('$n Nhắc nhở mới', '$n New reminders');
  String get selectFriendFirst =>
      _pick('Chọn bạn bè trước khi gửi nhé! 👆', 'Select a friend first! 👆');

  // ═══ Task Cards — Additional ═══
  String get errorLoadingTasks =>
      _pick('Lỗi tải danh sách task', 'Error loading tasks');
  String rejectPenaltyCount(int n) => _pick(
    'Từ chối $n/5 (5 lần = -1 streak)',
    'Rejected $n/5 (5 = -1 streak)',
  );

  // ═══ Profile Screen — Additional ═══
  String get unlimitedAnniversaryGate =>
      _pick('ngày kỷ niệm không giới hạn', 'unlimited anniversaries');
  String get addWidgetToHome =>
      _pick('Thêm Widget vào màn hình chính', 'Add Widget to Home Screen');
  String get widgetAddedToHome =>
      _pick('Đã thêm widget! 🎉', 'Widget added! 🎉');

  // ═══ Settings — Additional ═══
  String get versionLabel => _pick('Phiên bản: 1.0.0', 'Version: 1.0.0');
  String get aboutSendTask =>
      _pick('Gửi task, nhận ảnh xác nhận!', 'Send tasks, get photo proof!');

  // ═══ Internal helper ═══
  String _pick(String vi, String en) => _lang == AppLanguage.vi ? vi : en;

  String get rankMythical => _pick('Thần Thoại', 'Mythical');
  String get rankLegendary => _pick('Huyền Thoại', 'Legendary');
  String get rankGrandMaster => _pick('Đại Cao Thủ', 'Grand Master');
  String get rankMaster => _pick('Cao Thủ', 'Master');
  String get rankDiamond => _pick('Kim Cương', 'Diamond');
  String get rankPlatinum => _pick('Bạch Kim', 'Platinum');
  String get rankGold => _pick('Vàng', 'Gold');
  String get rankSilver => _pick('Bạc', 'Silver');
  String get rankBronze => _pick('Đồng', 'Bronze');
  String get rankRecruit => _pick('Tân binh', 'Recruit');
  String get premiumFeatureTitle =>
      _pick('Tính năng Premium ✨', 'Premium Feature ✨');
  String get premiumExclusiveTheme =>
      _pick('Theme & Widget độc quyền', 'Exclusive Theme & Widget');
  String get premiumUnlimitedAnniversary =>
      _pick('Ngày kỷ niệm không giới hạn', 'Unlimited Anniversaries');
  String get premiumDetailedStats =>
      _pick('Thống kê chi tiết', 'Detailed Statistics');
  String get premiumAutoRepeat =>
      _pick('Task lặp lại tự động', 'Auto-repeat Tasks');
  String get premiumStreakBooster =>
      _pick('Streak Booster bảo vệ', 'Streak Booster Protection');
  String get premiumRatingReview =>
      _pick('Đánh giá & nhận xét', 'Rating & Reviews');
  String get premiumVideoProof =>
      _pick('Gửi video bằng chứng', 'Send Video Proof');
  String get premiumUpgradeBtn =>
      _pick('Nâng cấp Premium 👆', 'Upgrade to Premium 👆');
  String get notifFromDidya =>
      _pick('Thông báo từ Didya', 'Notifications from Didya');
  String get buzzGentleChannel => _pick('Buzz Nhẹ nhàng', 'Gentle Buzz');
  String get buzzGentleChannelDesc =>
      _pick('Nhắc nhở nhẹ nhàng', 'Gentle reminders');
  String get buzzLivelyChannel => _pick('Buzz Sôi nổi', 'Lively Buzz');
  String get buzzLivelyChannelDesc =>
      _pick('Nhắc nhở sôi nổi', 'Lively reminders');
  String get buzzUrgentChannel => _pick('Buzz Khẩn cấp', 'Urgent Buzz');
  String get buzzUrgentChannelDesc =>
      _pick('Nhắc nhở khẩn cấp', 'Urgent reminders');
  String get deadlineReminder => _pick('Nhắc deadline', 'Deadline Reminder');
  String get deadlineChannelDesc => _pick(
    'Thông báo trước deadline 15 phút',
    'Notify 15 min before deadline',
  );
  String get holidayChannel => _pick('Ngày lễ', 'Holidays');
  String get holidayChannelDesc =>
      _pick('Nhắc nhở ngày lễ trước 1 ngày', 'Holiday reminders 1 day before');
  String get anniversaryChannel => _pick('Ngày kỷ niệm', 'Anniversaries');
  String get anniversaryChannelDesc => _pick(
    'Nhắc nhở ngày kỷ niệm trước 1 ngày',
    'Anniversary reminders 1 day before',
  );
  String get phoneAlreadyRegistered => _pick(
    'Số điện thoại này đã được đăng ký! Hãy đăng nhập.',
    'This phone number is already registered! Please log in.',
  );
  String get otpIncorrect => _pick('Mã OTP không đúng!', 'Incorrect OTP code!');
  String get otpExpired => _pick(
    'Mã OTP đã hết hạn, vui lòng gửi lại',
    'OTP expired, please resend',
  );
  String get phoneAlreadyUsed => _pick(
    'Số điện thoại này đã được đăng ký!',
    'This phone is already registered!',
  );
  String get passwordTooWeak => _pick(
    'Mật khẩu quá yếu (tối thiểu 6 ký tự)',
    'Password too weak (minimum 6 characters)',
  );
  String get invalidPhone =>
      _pick('Số điện thoại không hợp lệ', 'Invalid phone number');
  String get tooManyRequests => _pick(
    'Quá nhiều yêu cầu, thử lại sau',
    'Too many requests, try again later',
  );
  String get passwordMinLength => _pick(
    'Mật khẩu tối thiểu 6 ký tự',
    'Password must be at least 6 characters',
  );
  String get passwordMismatch =>
      _pick('Mật khẩu không khớp', 'Passwords do not match');
  String get completeRegistration =>
      _pick('Hoàn tất đăng ký', 'Complete Registration');
  String get otpSentSms => _pick(
    'Mã OTP 6 số đã được gửi qua SMS đến số điện thoại của bạn.',
    'A 6-digit OTP has been sent via SMS to your phone.',
  );
  String get otpValidFor5min => _pick(
    'Mã có hiệu lực trong 5 phút. Nếu hết hạn, nhấn Gửi lại.',
    'Code valid for 5 minutes. If expired, tap Resend.',
  );
  String get otpNotReceived => _pick(
    'Không nhận được mã? Kiểm tra tin nhắn rác hoặc thử lại sau 30 giây.',
    'Didn\'t receive code? Check spam or retry after 30 seconds.',
  );
  String get verifyPhoneTitle =>
      _pick('XÁC THỰC SỐ ĐIỆN THOẠI', 'VERIFY PHONE NUMBER');
  String get willReceiveCode =>
      _pick('Mình sẽ nhận mã code liền nè', 'You\'ll receive a code shortly');
  String get notReceivedPrefix =>
      _pick('Chưa nhận được? ', 'Didn\'t receive? ');
  String get badgeStarter => _pick('Khởi Động', 'Starter');
  String get badgeStarterDesc =>
      _pick('Duy trì chuỗi 3 ngày liên tiếp', 'Maintain a 3-day streak');
  String get badgePersistent => _pick('Kiên Trì', 'Persistent');
  String get badgePersistentDesc =>
      _pick('Duy trì chuỗi 14 ngày liên tiếp', 'Maintain a 14-day streak');
  String get badgeWarrior => _pick('Chiến Binh', 'Warrior');
  String get badgeWarriorDesc =>
      _pick('Duy trì chuỗi 21 ngày liên tiếp', 'Maintain a 21-day streak');
  String get badgeLegend => _pick('Huyền Thoại', 'Legend');
  String get badgeLegendDesc =>
      _pick('Duy trì chuỗi 30 ngày liên tiếp', 'Maintain a 30-day streak');
  String get badgeSuperHero => _pick('Siêu Nhân', 'Superhero');
  String get badgeSuperHeroDesc =>
      _pick('Duy trì chuỗi 50 ngày liên tiếp', 'Maintain a 50-day streak');
  String get badgeInvincible => _pick('Bất Diệt', 'Invincible');
  String get badgeInvincibleDesc => _pick(
    'Duy trì chuỗi 100 ngày liên tiếp — Huyền thoại!',
    'Maintain a 100-day streak — Legendary!',
  );
  String get badgeGoodFriend => _pick('Bạn Tốt', 'Good Friend');
  String get badgeGoodFriendDesc =>
      _pick('Gửi 10 task cho bạn bè', 'Send 10 tasks to friends');
  String get badgeDiligent => _pick('Chăm Chỉ', 'Diligent');
  String get badgeDiligentDesc =>
      _pick('Hoàn thành 25 task', 'Complete 25 tasks');
  String get badgeSuperStar => _pick('Siêu Sao', 'Superstar');
  String get badgeSuperStarDesc =>
      _pick('Hoàn thành 50 task', 'Complete 50 tasks');
  String get badgeFiveStarDesc =>
      _pick('Nhận 5 đánh giá 5 sao', 'Receive 5 five-star ratings');
  String get cameraNotFound =>
      _pick('Không tìm thấy camera', 'Camera not found');
  String get proofSentDone =>
      _pick('Done! Bằng chứng đã gửi!', 'Done! Proof has been sent!');
  String get videoProofFeature =>
      _pick('quay video bằng chứng', 'video proof recording');
  String get someone => _pick('Ai đó', 'Someone');
  String get connectTitle => _pick('Kết nối', 'Connect');
  String get connectSubtitle => _pick('Người thương', 'Your loved ones');
  String get shareCodeInstructions => _pick(
    'Chia sẻ mã mời hoặc nhập mã bạn bè để kết nối!',
    'Share your invite code or enter a friend code to connect!',
  );
  String get friendAddedSuccess =>
      _pick('Kết bạn thành công! 🎉', 'Friend added successfully! 🎉');
  String get codeInvalidOrExpired =>
      _pick('Mã không hợp lệ hoặc đã hết hạn', 'Invalid or expired code');
  String get codeMustBe6Chars =>
      _pick('Mã mời phải có 6 ký tự', 'Invite code must be 6 characters');
  String get codeMustBe8Chars =>
      _pick('Mã mời phải có 8 ký tự', 'Invite code must be 8 characters');
  String get shareCodeAbove => _pick(
    'Chia sẻ mã mời ở trên để kết nối!',
    'Share your invite code above to connect!',
  );
  String get allClearGreat =>
      _pick('All clear! Bạn giỏi ghê.', 'All clear! Great job!');
  String get overdueAlreadySent => _pick('Quá hạn (đã gửi)', 'Overdue (sent)');
  String get waitingForFriend => _pick('Chờ bạn', 'Waiting for you');
  String get deleteTaskTitle => _pick('Xóa task?', 'Delete task?');
  String get goodMorning => _pick('Chào buổi sáng!', 'Good morning!');
  String get goodAfternoon => _pick('Buổi chiều vui vẻ!', 'Good afternoon!');
  String get goodEvening =>
      _pick('Tối rồi, nghỉ ngơi nhé!', 'Good evening, take a rest!');
  String get helloPrefix => _pick('Hế lô, ', 'Hello, ');
  String get bestFriends => _pick('Hội bạn thân', 'Best Friends');
  String get addFriendShort => _pick('Thêm bạn', 'Add friend');
  String get overdueExclaim => _pick('Quá hạn!', 'Overdue!');
  String get awesomeJob => _pick('Giỏi quá!', 'Awesome!');
  String get urgentLabel => _pick('KHẨN CẤP', 'URGENT');
  String get urgentRemindMode => _pick('CHẾ ĐỘ KHẨN CẤP', 'URGENT MODE');
  String get takeProofNowExcl =>
      _pick('Chụp bằng chứng ngay!', 'Take proof now!');
  String get friendsWaiting =>
      _pick('BỌN MÌNH ĐANG ĐỢI...', 'FRIENDS ARE WAITING...');
  String get newLabel => _pick('Mới', 'New');
  String get todoLabel => _pick('CÔNG VIỆC CẦN LÀM', 'TASKS TO DO');
  String get whenFriendSendsReminder => _pick(
    'Khi bạn bè gửi nhắc nhở,\nchúng sẽ xuất hiện ở đây!',
    'When friends send reminders,\nthey\'ll appear here!',
  );
  String get onboardingSubtitle => _pick(
    'Gửi lời nhắc, nhận bằng chứng ảnh,\ngiữ streak cùng người thân yêu.',
    'Send reminders, receive photo proof,\nkeep streaks with loved ones.',
  );
  String get permissionDesc => _pick(
    'Cho phép Didya gửi thông báo và kết nối danh bạ để không bao giờ lỡ kèo với hội bạn thân!',
    'Allow Didya to send notifications and access contacts so you never miss out with friends!',
  );
  String get contactPermDesc => _pick(
    'Tìm đồng bọn nhanh hơn để hú nhau tham gia kèo.',
    'Find friends faster to invite them.',
  );
  String get widgetAddedSuccess => _pick(
    'Widget đã được thêm vào màn hình chính! 🎉',
    'Widget added to home screen! 🎉',
  );
  String get widgetNotSupported => _pick(
    'Thiết bị không hỗ trợ thêm widget tự động. Hãy thêm thủ công nhé!',
    'Device doesn\'t support auto-adding widgets. Please add manually!',
  );
  String get cantFindWidget =>
      _pick('Không thấy Widget?', 'Can\'t find Widget?');
  String get restartDevice => _pick(
    'Khởi động lại điện thoại và thử lại',
    'Restart your phone and try again',
  );
  String get checkAppUpdate => _pick(
    'Kiểm tra App Didya đã được cập nhật mới nhất',
    'Check that Didya app is up to date',
  );
  String get searchDidyaWidget => _pick(
    'Tìm kiếm "Didya" trong danh sách widget',
    'Search "Didya" in widget list',
  );
  String get holdUntilJiggle =>
      _pick('Cho đến khi các icon rung lắc', 'Until icons start to jiggle');
  String get inWidgetLibrary =>
      _pick('Trong thư viện widget', 'In the widget library');
  String get dragToHome => _pick('Kéo ra màn hình home', 'Drag to home screen');
  String get changeWidgetClothes =>
      _pick('Thay Áo Widget ✨', 'Change Widget Style ✨');
  String get descCute =>
      _pick('Pastel, bo tròn, bông bông', 'Pastel, rounded, fluffy');
  String get descMinimal =>
      _pick('Trắng đen, sạch sẽ, tinh tế', 'Black & white, clean, elegant');
  String get descRetro =>
      _pick('Pixel art, 8-bit, hoài cổ', 'Pixel art, 8-bit, retro');
  String get descY2k =>
      _pick('Tím hồng, neon glow, trendy', 'Pink purple, neon glow, trendy');
  String get descNature =>
      _pick('Xanh lá, hơi thở tự nhiên', 'Green, breath of nature');
  String get descTet =>
      _pick('Đỏ vàng, hoa mai, may mắn', 'Red gold, cherry blossom, lucky');
  String get descValentine =>
      _pick('Hồng rose, lãng mạn, yêu thương', 'Rose pink, romantic, loving');
  String get descSummer =>
      _pick('Cam teal, rực rỡ, năng động', 'Orange teal, vibrant, energetic');
  String get premiumActivated =>
      _pick('Premium đã kích hoạt!', 'Premium activated!');
  String get loseAccessWarning => _pick(
    'Bạn sẽ mất quyền truy cập các tính năng Premium.',
    'You will lose access to Premium features.',
  );
  String get premiumAlreadyActive =>
      _pick('Đã kích hoạt Premium', 'Premium Activated');
  String get enjoyingPremium => _pick(
    'Bạn đang tận hưởng tất cả tính năng Premium',
    'Enjoying all Premium features',
  );
  String get yearSavings => _pick('/năm · Tiết kiệm 32%', '/year · Save 32%');
  String get anniversaryUnlimited => _pick('Kỷ niệm ∞', 'Anniversary ∞');
  String get detailedDashboard =>
      _pick('Dashboard chi tiết, biểu đồ', 'Detailed dashboard & charts');
  String get repeatTask => _pick('Task lặp lại', 'Repeat Tasks');
  String get autoRepeatTasks =>
      _pick('Gửi task tự động hàng ngày/tuần', 'Auto-send tasks daily/weekly');
  String get streakProtection =>
      _pick('Bảo vệ streak 1 lần/tuần', 'Protect streak 1x/week');
  String get adminPremium =>
      _pick('Admin Premium — Vĩnh viễn', 'Admin Premium — Forever');
  String get tasksSentToYou => _pick('tasks gửi cho bạn', 'tasks sent to you');
  String get nameCantBeEmpty =>
      _pick('Tên không được để trống', 'Name cannot be empty');
  String get nameMin2Chars => _pick(
    'Tên phải có ít nhất 2 ký tự',
    'Name must be at least 2 characters',
  );
  String get notAvailable => _pick('Chưa có', 'Not available');
  String get fileNotExist => _pick('File không tồn tại', 'File does not exist');
  String get proofSuccessMsg => _pick(
    'Gửi thành công rồi!\nĐợi xem reaction của bạn nhé 💌',
    'Sent successfully!\nWait for your friend\'s reaction 💌',
  );
  String get willShowOnWidget =>
      _pick('Sẽ hiện trên widget của ', 'Will appear on the widget of ');
  String get reactionLove => _pick('Yêu', 'Love');
  String get completedExcl => _pick('đã làm xong!', 'has completed!');
  String get shortComment => _pick('Nhận xét ngắn...', 'Short comment...');
  String get rightNow => _pick('Ngay bây giờ ⚡', 'Right now ⚡');
  String get noLimit => _pick('Không giới hạn', 'No limit');
  String get in30min => _pick('Trong 30 phút 🔥', 'In 30 minutes 🔥');
  String get in1hour => _pick('Trong 1 giờ', 'In 1 hour');
  String get reminderHint => _pick('Nhắc nhở gì đó...', 'Send a reminder...');
  String get typeReminder => _pick('Nhập lời nhắc...', 'Type a reminder...');
  String get searchFriend => _pick('Tìm bạn thân...', 'Search friends...');
  String get deadlineFuture => _pick(
    'Thời gian hạn phải ở tương lai! Hãy chọn giờ sau thời điểm hiện tại.',
    'Deadline must be in the future! Choose a time after now.',
  );
  String get vietnameseLabel => _pick('🇻🇳 Tiếng Việt', '🇻🇳 Tiếng Việt');
  String get noBlockedUsers => _pick('Không có ai bị chặn', 'No blocked users');
  String get noBlockedUsersDesc =>
      _pick('Bạn chưa chặn người dùng nào', 'You haven\'t blocked any users');
  String get newBadge => _pick('Huy hiệu mới!', 'New Badge!');
  String get awesomeEmoji => _pick('Tuyệt vời! 🎉', 'Awesome! 🎉');
  String get minuteAgo => _pick('phút trước', 'min ago');
  String get hourAgo => _pick('giờ trước', 'hour ago');
  String get dayAgo => _pick('ngày trước', 'day ago');
  String get minuteUnit => _pick('phút', 'min');
  String get hourUnit => _pick('giờ', 'hour');
  String get dayUnit => _pick('ngày', 'day');
  String get todayAt => _pick('Hôm nay', 'Today');
  String get tomorrowAt => _pick('Ngày mai', 'Tomorrow');
  String get buyBoba => _pick('Mua trà sữa cho pé iu', 'Buy boba for bae');
  String get now => _pick('ngay bây giờ', 'right now');
  String get fromSender => _pick('từ', 'from');
  String get unfriendConfirmTitle => _pick('Hủy kết bạn với', 'Unfriend');
  String get unfriendDesc => _pick(
    'Bạn sẽ không thể gửi hoặc nhận nhắc nhở từ',
    'You will not be able to send or receive reminders from',
  );
  String get savedSkin => _pick('Đã lưu giao diện', 'Skin saved');
  String get saveSkinLabel => _pick('Lưu giao diện', 'Save skin');
  String get newYearsDay => _pick('Tết Dương Lịch 🎉', 'New Year\'s Day 🎉');
  String get reunificationDay =>
      _pick('Ngày Giải phóng miền Nam 🇻🇳', 'Reunification Day 🇻🇳');
  String get laborDay => _pick('Ngày Quốc tế Lao động 💪', 'Labor Day 💪');
  String get nationalDay => _pick('Quốc Khánh 🇻🇳', 'National Day 🇻🇳');
  String get christmas => _pick('Giáng Sinh 🎄', 'Christmas 🎄');
  String get vietnameseWomensDay =>
      _pick('Ngày Phụ nữ Việt Nam 🌸', 'Vietnamese Women\'s Day 🌸');
  String get teachersDay =>
      _pick('Ngày Nhà giáo Việt Nam 📚', 'Teachers Day 📚');
  String get valentinesDay => _pick('Ngày Valentine 💕', 'Valentine\'s Day 💕');
  String get womensDay =>
      _pick('Ngày Quốc tế Phụ nữ 🌷', 'Int\'l Women\'s Day 🌷');
  String get lunarNewYear => _pick('Tết Nguyên Đán 🧧', 'Lunar New Year 🧧');
  String get midAutumn => _pick('Tết Trung Thu 🎑', 'Mid-Autumn Festival 🎑');
  String get youUnlockedSkin =>
      _pick('Bạn đã mở khóa giao diện ', 'You unlocked skin ');
  String get superCoolWidget =>
      _pick(' cực chất cho Widget!', ' for your Widget!');

  String get reminder => _pick('Nhắc nhở', 'Reminder');
  String get done => _pick('Xong', 'Done');

  // ── VIP Rank Names ──
  String get rankTanBinh => _pick('Tân binh', 'Rookie');
  String get rankDong => _pick('Đồng', 'Bronze');
  String get rankBac => _pick('Bạc', 'Silver');
  String get rankVang => _pick('Vàng', 'Gold');
  String get rankBachKim => _pick('Bạch Kim', 'Platinum');
  String get rankKimCuong => _pick('Kim Cương', 'Diamond');
  String get rankCaoThu => _pick('Cao Thủ', 'Master');
  String get rankDaiCaoThu => _pick('Đại Cao Thủ', 'Grandmaster');
  String get rankHuyenThoai => _pick('Huyền Thoại', 'Legend');
  String get rankThanThoai => _pick('Thần Thoại', 'Mythic');

  // ── Badge Names ──
  String get badgeKhoiDong => _pick('Khởi Động', 'Kickstart');
  String get badgeKienTri => _pick('Kiên Trì', 'Persistent');
  String get badgeChienBinh => _pick('Chiến Binh', 'Warrior');
  String get badgeHuyenThoai => _pick('Huyền Thoại', 'Legend');
  String get badgeSieuNhan => _pick('Siêu Nhân', 'Superhero');
  String get badgeBatDiet => _pick('Bất Diệt', 'Immortal');
  String get badgeBanTot => _pick('Bạn Tốt', 'Good Friend');
  String get badgeChamChi => _pick('Chăm Chỉ', 'Diligent');
  String get badgeSieuSao => _pick('Siêu Sao', 'Superstar');
  String get badgeMvp => _pick('MVP', 'MVP');

  // ── Badge Descriptions ──
  String get descKhoiDong =>
      _pick('Duy trì chuỗi 3 ngày liên tiếp', 'Maintain a 3-day streak');
  String get descKienTri =>
      _pick('Duy trì chuỗi 14 ngày liên tiếp', 'Maintain a 14-day streak');
  String get descChienBinh =>
      _pick('Duy trì chuỗi 21 ngày liên tiếp', 'Maintain a 21-day streak');
  String get descHuyenThoai =>
      _pick('Duy trì chuỗi 30 ngày liên tiếp', 'Maintain a 30-day streak');
  String get descSieuNhan =>
      _pick('Duy trì chuỗi 50 ngày liên tiếp', 'Maintain a 50-day streak');
  String get descBatDiet => _pick(
    'Duy trì chuỗi 100 ngày liên tiếp — Huyền thoại!',
    'Maintain a 100-day streak — Legendary!',
  );
  String get descBanTot =>
      _pick('Gửi 10 task cho bạn bè', 'Send 10 tasks to friends');
  String get descChamChi => _pick('Hoàn thành 25 task', 'Complete 25 tasks');
  String get descSieuSao => _pick('Hoàn thành 50 task', 'Complete 50 tasks');
  String get descMvp =>
      _pick('Nhận 5 đánh giá 5 sao', 'Receive 5 five-star ratings');

  String fromSenderName(String name) => _pick('từ $name', 'from $name');
  String senderIsWaiting(String name) =>
      _pick('$name đang đợi bạn!', '$name is waiting for you!');
  String fromSenderShort(String name) => _pick('Từ $name', 'From $name');
  String senderWaitingResponse(String name) => _pick(
    '$name đang chờ bạn phản hồi...',
    '$name is waiting for your response...',
  );
  String buzzedFriend(String name) => _pick('Đã buzz $name!', 'Buzzed $name!');
  String remindFriend(String name) => _pick('Nhắc nhở $name', 'Remind $name');
  String viewAllTasks(int count) =>
      _pick('Xem tất cả $count nhiệm vụ', 'View all $count tasks');
  String _shortenName(String n) => n.length > 8 ? '${n.substring(0, 8)}...' : n;
  String waitingForSender(String name) => _pick(
    'Đang chờ ${_shortenName(name)}...',
    'Waiting for ${_shortenName(name)}...',
  );
  String deleteTaskConfirm(String content, String name) => _pick(
    'Bạn có chắc muốn xóa task "$content" đã gửi cho $name?',
    'Are you sure you want to delete task "$content" sent to $name?',
  );
  String taskDeleted(String content) =>
      _pick('Đã xóa task "$content"', 'Deleted task "$content"');
  String deleteFailed(String e) =>
      _pick('Xóa thất bại: $e', 'Delete failed: $e');
  String remainingMinutes(int m) => _pick('Còn $m phút', '$m min left');
  String remainingHours(int h) => _pick('Còn ${h}h', '${h}h left');
  String remainingDays(int d) => _pick('Còn $d ngày', '$d days left');
  String minutesAgo(int m) => _pick('$m phút trước', '${m}m ago');
  String hoursAgo(int h) => _pick('${h}h trước', '${h}h ago');
  String daysAgo(int d) => _pick('${d}d trước', '${d}d ago');
  String minutesAgoFull(int m) => _pick('$m phút trước', '$m min ago');
  String hoursAgoFull(int h) => _pick('$h giờ trước', '$h hours ago');
  String daysAgoFull(int d) => _pick('$d ngày trước', '$d days ago');
  String sentToName(String name) => _pick('Gửi cho $name', 'Sent to $name');
  String fromName(String name) => _pick('Từ $name', 'From $name');
  String youAndName(String name) => _pick('Bạn & $name', 'You & $name');
  String nDaysUnit(int n) => _pick('$n ngày', '$n days');
  String nHoursUnit(int h) => _pick('$h giờ', '$h hours');
  String nMinutesUnit(int m) => _pick('$m phút', '$m min');
  String todayAtTime(String hm) => _pick('$hm Hôm nay', '$hm Today');
  String tomorrowAtTime(String hm) => _pick('$hm Ngày mai', '$hm Tomorrow');
  String canceledFriendNotif(String name) =>
      _pick('$name đã hủy kết bạn với bạn', '$name unfriended you');
  String unfriendConfirm(String name) => _pick(
    'Bạn có chắc muốn xóa $name khỏi danh sách bạn bè?',
    'Are you sure you want to remove $name from friends?',
  );
  String unfriendDone(String name) => _pick('Đã xóa $name', 'Removed $name');
  String cantRemoveFriend(String e) =>
      _pick('Không thể xóa bạn bè: $e', 'Cannot remove friend: $e');
  String ratingsCount(int n) => _pick('$n đánh giá', '$n ratings');
  String progressTo(String text) =>
      _pick('Tiến tới $text', 'Progress to $text');
  String firstTaskPrompt() => _pick(
    'Gửi hoặc nhận task đầu tiên để\nbắt đầu nhật ký nào!',
    'Send or receive your first task to start\nyour journal!',
  );
  String firstCompletionPrompt() => _pick(
    'Hoàn thành task đầu tiên để\ntạo kỷ niệm nào!',
    'Complete your first task to\ncreate memories!',
  );
  String tomorrowIsHoliday(String name) =>
      _pick('📅 Ngày mai là $name', '📅 Tomorrow is $name');
  String sendLoveReminder() => _pick(
    'Gửi lời nhắc nhở yêu thương cho người thân nhé! 💌',
    'Send a loving reminder to your dear ones! 💌',
  );
  String tomorrowIsAnniversary(String label) =>
      _pick('💕 Ngày mai là $label!', '💕 Tomorrow is $label!');
  String dontForgetReminder() => _pick(
    'Đừng quên gửi lời nhắc nhở yêu thương nhé! 💌',
    "Don't forget to send a loving reminder! 💌",
  );
  String deadlineRemaining(String label) =>
      _pick('⏰ Còn $label!', '⏰ $label left!');
  String senderReminds(String sender, String title) =>
      _pick('$sender nhắc bạn: $title', '$sender reminds you: $title');
  String deadlineChannelDescVar(String label) => _pick(
    'Thông báo trước deadline ($label)',
    'Notify before deadline ($label)',
  );
  String notifCannotSendOtp(String e) =>
      _pick('Không thể gửi OTP: $e', 'Cannot send OTP: $e');
  String noVerificationId() =>
      _pick('Không có verification ID', 'No verification ID');
  String authError(String e) => _pick('Lỗi xác thực: $e', 'Auth error: $e');
  String errorGeneric(String e) => _pick('Lỗi: $e', 'Error: $e');
  String registerError(String e) =>
      _pick('Lỗi đăng ký: $e', 'Registration error: $e');
  String loginErrorDetail(String e) => _pick('Lỗi: $e', 'Error: $e');
  String cameraError(String e) => _pick('Lỗi camera: $e', 'Camera error: $e');
  String cantTakePhoto(String e) =>
      _pick('Không thể chụp ảnh: $e', 'Cannot take photo: $e');
  String videoRecordError(String e) =>
      _pick('Lỗi quay video: $e', 'Video record error: $e');
  String videoStopError(String e) =>
      _pick('Lỗi dừng quay: $e', 'Stop record error: $e');
  String uploadFailedMsg(String e) =>
      _pick('Upload thất bại: $e', 'Upload failed: $e');
  String createCodeError(String e) =>
      _pick('Lỗi tạo mã mời: $e', 'Error creating invite code: $e');
  String genericError(String e) => _pick('Lỗi: $e', 'Error: $e');
  String sendError(String e) =>
      _pick('Có lỗi xảy ra: $e', 'An error occurred: $e');
  String uploadAvatarFailed(String e) =>
      _pick('Upload avatar thất bại: $e', 'Avatar upload failed: $e');
  String profileUpdateFailed(String e) => _pick('Lỗi: $e', 'Error: $e');
  String recipientWillReceiveNow(String name) => _pick(
    '$name sẽ nhận được thông báo này ngay lập tức.',
    '$name will receive this notification immediately.',
  );
  String recipientWillReceiveAt(String name, String time) => _pick(
    '$name sẽ nhận thông báo lúc $time.',
    '$name will receive the notification at $time.',
  );
  String sendToName(String name) => _pick('GỬI CHO $name', 'SEND TO $name');
  String senderReacted(String name, String reaction, String task) => _pick(
    '$name đã react "$reaction" cho proof của bạn: $task',
    '$name reacted "$reaction" to your proof: $task',
  );
  String senderDeclined(String name, String task, String reason) => _pick(
    '$name đã từ chối "$task" — $reason',
    '$name declined "$task" — $reason',
  );
  String senderRated(
    String name,
    int rating,
    String? review,
    String task,
  ) => _pick(
    '$name đã đánh giá $rating sao${review != null ? ': "$review"' : ''} cho task: $task',
    '$name rated $rating stars${review != null ? ': "$review"' : ''} for task: $task',
  );
  String taskFromSender(String content, String name) =>
      _pick('"$content" từ $name', '"$content" from $name');
  String declineCount(int n) => _pick(
    'Từ chối $n/5 (5 lần = -1 streak)',
    'Declined $n/5 (5 times = -1 streak)',
  );
  String senderUrgentWait(String name) =>
      _pick('$name đang chờ! 🔔', '$name is waiting! 🔔');
  String pendingCount(int n) => _pick('$n Nhắc nhở mới', '$n New reminders');
  String sentReactionLabel(String emoji) =>
      _pick('Bạn đã thả $emoji', 'You reacted $emoji');
  String sentReactionMsg(String label) =>
      _pick('Đã gửi reaction $label!', 'Sent reaction $label!');
  String sendReactionFailed() =>
      _pick('Gửi reaction thất bại', 'Failed to send reaction');
  String recipientCompleted(String name) =>
      _pick('$name đã làm xong!', '$name has completed!');
  String snoozeOk(String label) => _pick(
    'Ok, $label nữa mình nhắc lại nha! ⏰',
    'Ok, will remind you in $label! ⏰',
  );
  String willSendAt(String h, String m, String day) =>
      _pick('Sẽ gửi lúc: $h:$m $day', 'Will send at: $h:$m $day');
  String deadlinePreview(String text) =>
      _pick('Hạn chốt: $text', 'Deadline: $text');
  String bestStreakLabel(int days) =>
      _pick('Kỷ lục tốt nhất: $days ngày', 'Best record: $days days');
  String streakDaysRemaining(int n) => _pick('Còn $n ngày nữa', '$n more days');
  String needCompleteTasks(int n) =>
      _pick('Hoàn thành $n task', 'Complete $n tasks');
  String needSendTasks(int n) => _pick('Gửi $n task', 'Send $n tasks');
  String streakUnlockDays(int n) => _pick('Chuỗi $n ngày', '$n-day streak');
  String savedSkinMsg(String name) =>
      _pick('Đã lưu giao diện "$name"', 'Saved skin "$name"');
  String unfriendConfirmQ(String name) =>
      _pick('Hủy kết bạn với $name?', 'Unfriend $name?');
  String unfriendWarning(String name) => _pick(
    'Bạn sẽ không thể gửi hoặc nhận nhắc nhở từ $name nữa.',
    'You will not be able to send or receive reminders from $name anymore.',
  );
  String unfriendDoneMsg(String name) =>
      _pick('Đã hủy kết bạn với $name', 'Unfriended $name');
  String premiumUpgradePrompt(String feature) => _pick(
    'Nâng cấp Premium để mở khóa $feature\nvà nhiều tính năng hấp dẫn khác!',
    'Upgrade to Premium to unlock $feature\nand many more exciting features!',
  );
  String topFriendStat(int count) =>
      _pick('$count tasks gửi cho bạn', '$count tasks sent to you');
  String buzzUrgentMsg(String name, String msg) => _pick(
    '🚨 $name vừa Buzz bạn: "$msg"',
    '🚨 $name just Buzzed you: "$msg"',
  );
  String snoozeChip5min() => _pick('5 phút', '5 min');
  String snoozeChip15min() => _pick('15 phút', '15 min');
  String snoozeChip1hour() => _pick('1 giờ', '1 hour');
  String premiumForFeature(String feature) =>
      _pick('tính năng này', 'this feature');
  String resendTimer(int s) => _pick('Gửi lại (${s}s)', 'Resend (${s}s)');

  // ── Notification feed ──
  String get notifSentYouTask => _pick('giao task cho bạn', 'sent you a task');
  String get notifBuzzedYou => _pick('đã Buzz bạn', 'buzzed you');
  String get notifCompletedTask =>
      _pick('đã hoàn thành task', 'completed your task');
  String notifReacted(String emoji) =>
      _pick('đã react $emoji', 'reacted $emoji');
  String notifRated(int stars) => _pick('đánh giá $stars⭐', 'rated $stars⭐');
  String get notifReviewed => _pick('đã nhận xét', 'left a review');
  String get notifRejectedTask =>
      _pick('đã từ chối task', 'rejected your task');
  String get notifTaskExpired => _pick('task đã quá hạn', 'task expired');
  String get notifTaskOverdue => _pick('sắp hết hạn', 'deadline approaching');
  String get sentByYou => _pick('Bạn gửi', 'Sent by you');
  String get inboxLabel => _pick('Nhận', 'Received');
  String get outboxLabel => _pick('Gửi', 'Sent');
  String get allLabel => _pick('Tất cả', 'All');

  // ── Release-fix: defaults & demo data ──
  String get reminderDefault => _pick('Nhắc nhở', 'Reminder');
  String get inviteLabel => _pick('Mời', 'Invite');
  String get willAppearSoon => _pick(' ngay', ' now');
  String get nearDeadlineBadge => _pick('Sắp hết hạn', 'Near deadline');
  String get importantBadge => _pick('Quan trọng', 'Important');
  String get demoTask1 =>
      _pick('Nộp báo cáo tài chí...', 'Submit financial report...');
  String get demoTask1Sub =>
      _pick('Văn phòng • 15 phút trước', 'Office • 15 min ago');
  String get demoTask2 => _pick('Gọi điện cho mẹ', 'Call mom');
  String get demoTask2Sub => _pick('Gia đình • Hàng ngày', 'Family • Daily');
  String get demoTask3 => _pick('Trả tiền điện', 'Pay electricity bill');
  String get demoTask3Sub => _pick('Nhà riêng • EVN', 'Home • EVN');
  String get doneLabel => _pick('Xong', 'Done');

  // ═══ Legal — Settings ═══
  String get privacyPolicy =>
      _pick('Chính sách quyền riêng tư', 'Privacy Policy');
  String get privacyPolicySub =>
      _pick('Cách chúng tôi bảo vệ dữ liệu', 'How we protect your data');
  String get termsOfService => _pick('Điều khoản sử dụng', 'Terms of Service');
  String get termsOfServiceSub =>
      _pick('Quy định khi sử dụng ứng dụng', 'Rules for using the app');
  String get openSourceLicenses =>
      _pick('Giấy phép mã nguồn mở', 'Open Source Licenses');
  String get openSourceLicensesSub =>
      _pick('Thư viện bên thứ ba', 'Third-party libraries');
}
