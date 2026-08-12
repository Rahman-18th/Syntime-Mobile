import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF5F8575);
  static const Color primaryDark = Color(0xFF2F5F51);
  static const Color primaryLight = Color(0xFFE7F0EC);

  static const Color background = Color(0xFFF4F7F5);
  static const Color surface = Color(0xFFFFFFFF);

  static const Color textDark = Color(0xFF111827);
  static const Color textSoft = Color(0xFF6B7280);
  static const Color textMuted = Color(0xFF9CA3AF);

  static const Color success = Color(0xFF16A34A);
  static const Color warning = Color(0xFFF59E0B);
  static const Color danger = Color(0xFFDC2626);
  static const Color info = Color(0xFF2563EB);
  static const Color neutral = Color(0xFF6B7280);

  static const Color successSoft = Color(0xFFDCFCE7);
  static const Color warningSoft = Color(0xFFFEF3C7);
  static const Color dangerSoft = Color(0xFFFEE2E2);
  static const Color infoSoft = Color(0xFFDBEAFE);
  static const Color neutralSoft = Color(0xFFF3F4F6);

  static const Color border = Color(0xFFE5E7EB);

  static const Color statusPresent = success;
  static const Color statusLate = warning;
  static const Color statusLeave = info;
  static const Color statusAbsent = danger;
  static const Color statusOffDay = neutral;
  static const Color statusPending = warning;
  static const Color statusApproved = success;
  static const Color statusRejected = danger;

  static const Color statusPresentSoft = successSoft;
  static const Color statusLateSoft = warningSoft;
  static const Color statusLeaveSoft = infoSoft;
  static const Color statusAbsentSoft = dangerSoft;
  static const Color statusOffDaySoft = neutralSoft;
  static const Color statusPendingSoft = warningSoft;
  static const Color statusApprovedSoft = successSoft;
  static const Color statusRejectedSoft = dangerSoft;

  static Color statusColor(String status) {
    switch (status.trim().toLowerCase()) {
      case 'present':
        return statusPresent;
      case 'late':
        return statusLate;
      case 'leave':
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