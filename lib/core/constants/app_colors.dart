import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF0B7A54);
  static const Color primaryDark = Color(0xFF074E36);
  static const Color primaryBright = Color(0xFF10B981);
  static const Color primaryLight = Color(0xFFE7F5EF);

  static const Color background = Color(0xFFF6F8F7);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceAlt = Color(0xFFF0F4F2);

  static const Color textDark = Color(0xFF101815);
  static const Color textSoft = Color(0xFF5E6B65);
  static const Color textMuted = Color(0xFF94A19B);

  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color danger = Color(0xFFEF4444);
  static const Color info = Color(0xFF2563EB);
  static const Color neutral = Color(0xFF64748B);

  static const Color successSoft = Color(0xFFD1FAE5);
  static const Color warningSoft = Color(0xFFFEF3C7);
  static const Color dangerSoft = Color(0xFFFEE2E2);
  static const Color infoSoft = Color(0xFFDBEAFE);
  static const Color neutralSoft = Color(0xFFF1F5F9);

  static const Color border = Color(0xFFE5EBE8);

  static const Color statusPresent = Color(0xFF0B7A54);
  static const Color statusLate = warning;
  static const Color statusLeave = info;
  static const Color statusAbsent = danger;
  static const Color statusOffDay = neutral;
  static const Color statusPending = warning;
  static const Color statusApproved = Color(0xFF0B7A54);
  static const Color statusRejected = danger;

  static const Color statusPresentSoft = Color(0xFFE7F5EF);
  static const Color statusLateSoft = warningSoft;
  static const Color statusLeaveSoft = infoSoft;
  static const Color statusAbsentSoft = dangerSoft;
  static const Color statusOffDaySoft = neutralSoft;
  static const Color statusPendingSoft = warningSoft;
  static const Color statusApprovedSoft = Color(0xFFE7F5EF);
  static const Color statusRejectedSoft = dangerSoft;

  static Color statusColor(String status) {
    switch (status.trim().toLowerCase()) {
      case 'present':
        return statusPresent;
      case 'late':
        return statusLate;
      case 'leave':
      case 'permission':
        return statusLeave;
      case 'absent':
        return statusAbsent;
      case 'off':
      case 'off day':
        return statusOffDay;
      case 'pending':
        return statusPending;
      case 'approved':
        return statusApproved;
      case 'rejected':
        return statusRejected;
      default:
        return textSoft;
    }
  }

  static Color statusSoftColor(String status) {
    switch (status.trim().toLowerCase()) {
      case 'present':
        return statusPresentSoft;
      case 'late':
        return statusLateSoft;
      case 'leave':
      case 'permission':
        return statusLeaveSoft;
      case 'absent':
        return statusAbsentSoft;
      case 'off':
      case 'off day':
        return statusOffDaySoft;
      case 'pending':
        return statusPendingSoft;
      case 'approved':
        return statusApprovedSoft;
      case 'rejected':
        return statusRejectedSoft;
      default:
        return neutralSoft;
    }
  }
}

class AppRadius {
  static const double sm = 12;
  static const double md = 16;
  static const double card = 20;
  static const double hero = 24;
  static const double pill = 999;
}

class AppShadows {
  static List<BoxShadow> get card => [
        BoxShadow(
          color: const Color(0xFF0A2E20).withValues(alpha: 0.04),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
      ];

  static List<BoxShadow> get floatingNav => [
        BoxShadow(
          color: const Color(0xFF0A2E20).withValues(alpha: 0.09),
          blurRadius: 28,
          offset: const Offset(0, 10),
        ),
      ];

  static List<BoxShadow> get emeraldGlow => [
        BoxShadow(
          color: AppColors.primary.withValues(alpha: 0.28),
          blurRadius: 24,
          offset: const Offset(0, 10),
        ),
      ];
}
