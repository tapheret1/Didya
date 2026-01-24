import 'package:flutter/material.dart';
import '../../../core/l10n/app_strings.dart';

/// Badge definition — static catalog of all achievements
class BadgeDef {
  final String id;
  final String Function() nameGetter;
  final String emoji;
  final String Function() descriptionGetter;
  final IconData icon;
  final Color color;

  String get name => nameGetter();
  String get description => descriptionGetter();

  /// Condition: streak days required (null = custom condition)
  final int? streakDaysRequired;

  /// Condition: total tasks completed required
  final int? tasksCompletedRequired;

  /// Condition: total tasks sent required
  final int? tasksSentRequired;

  /// Condition: total star ratings ≥5 received
  final int? fiveStarRatingsRequired;

  const BadgeDef({
    required this.id,
    required this.nameGetter,
    required this.emoji,
    required this.descriptionGetter,
    required this.icon,
    required this.color,
    this.streakDaysRequired,
    this.tasksCompletedRequired,
    this.tasksSentRequired,
    this.fiveStarRatingsRequired,
  });
}

/// Earned badge instance — stored in Firestore
class EarnedBadge {
  final String badgeId;
  final DateTime earnedAt;

  const EarnedBadge({required this.badgeId, required this.earnedAt});

  factory EarnedBadge.fromMap(Map<String, dynamic> data) {
    return EarnedBadge(
      badgeId: data['badgeId'] ?? '',
      earnedAt:
          data['earnedAt'] != null
              ? (data['earnedAt'] as dynamic).toDate()
              : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {'badgeId': badgeId, 'earnedAt': earnedAt};
}

/// Static catalog of all badges
class BadgeCatalog {
  static final List<BadgeDef> all = [
    // ── Streak-based ──
    BadgeDef(
      id: 'khoi_dong',
      nameGetter: () => SG.badgeKhoiDong,
      emoji: '🌅',
      descriptionGetter: () => SG.descKhoiDong,
      icon: Icons.wb_twilight_rounded,
      color: Color(0xFFFF9F43),
      streakDaysRequired: 3,
    ),
    BadgeDef(
      id: 'kien_tri',
      nameGetter: () => SG.badgeKienTri,
      emoji: '💪',
      descriptionGetter: () => SG.descKienTri,
      icon: Icons.fitness_center_rounded,
      color: Color(0xFF2ED573),
      streakDaysRequired: 14,
    ),
    BadgeDef(
      id: 'chien_binh',
      nameGetter: () => SG.badgeChienBinh,
      emoji: '⚔️',
      descriptionGetter: () => SG.descChienBinh,
      icon: Icons.shield_rounded,
      color: Color(0xFFFF4757),
      streakDaysRequired: 21,
    ),
    BadgeDef(
      id: 'huyen_thoai',
      nameGetter: () => SG.badgeHuyenThoai,
      emoji: '👑',
      descriptionGetter: () => SG.descHuyenThoai,
      icon: Icons.emoji_events_rounded,
      color: Color(0xFFFFD700),
      streakDaysRequired: 30,
    ),
    BadgeDef(
      id: 'sieu_nhan',
      nameGetter: () => SG.badgeSieuNhan,
      emoji: '💎',
      descriptionGetter: () => SG.descSieuNhan,
      icon: Icons.diamond_rounded,
      color: Color(0xFF00D2D3),
      streakDaysRequired: 50,
    ),
    BadgeDef(
      id: 'bat_diet',
      nameGetter: () => SG.badgeBatDiet,
      emoji: '🔥',
      descriptionGetter: () => SG.descBatDiet,
      icon: Icons.local_fire_department_rounded,
      color: Color(0xFFFF6348),
      streakDaysRequired: 100,
    ),

    // ── Activity-based ──
    BadgeDef(
      id: 'ban_tot',
      nameGetter: () => SG.badgeBanTot,
      emoji: '🤝',
      descriptionGetter: () => SG.descBanTot,
      icon: Icons.people_rounded,
      color: Color(0xFF1E90FF),
      tasksSentRequired: 10,
    ),
    BadgeDef(
      id: 'cham_chi',
      nameGetter: () => SG.badgeChamChi,
      emoji: '📚',
      descriptionGetter: () => SG.descChamChi,
      icon: Icons.task_alt_rounded,
      color: Color(0xFF6C5CE7),
      tasksCompletedRequired: 25,
    ),
    BadgeDef(
      id: 'sieu_sao',
      nameGetter: () => SG.badgeSieuSao,
      emoji: '⭐',
      descriptionGetter: () => SG.descSieuSao,
      icon: Icons.star_rounded,
      color: Color(0xFFFFA502),
      tasksCompletedRequired: 50,
    ),
    BadgeDef(
      id: 'mvp',
      nameGetter: () => SG.badgeMvp,
      emoji: '🏅',
      descriptionGetter: () => SG.descMvp,
      icon: Icons.military_tech_rounded,
      color: Color(0xFFE84393),
      fiveStarRatingsRequired: 5,
    ),
  ];

  /// Find badge definition by id
  static BadgeDef? findById(String id) {
    try {
      return all.firstWhere((b) => b.id == id);
    } catch (_) {
      return null;
    }
  }
}
