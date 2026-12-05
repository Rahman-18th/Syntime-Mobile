import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Centralized color tokens for SynTime's Emerald Liquid Glass design system.
///
/// Brand identity remains strictly green (`#10B981` -> `#065F46`), while
/// secondary hues (amber, blue, purple, red, neutral) are reserved strictly
/// for small semantic status/category indicators.
class AppColors {
  AppColors._();

  // Brand Greens
  static const Color primaryBright = Color(0xFF10B981);
  static const Color primary = Color(0xFF059669);
  static const Color primaryDark = Color(0xFF065F46);
  static const Color primaryDeep = Color(0xFF044E38);
  static const Color primaryLight = Color(0xFFE6F7F0);
  static const Color primaryMint = Color(0xFFD1FAE5);

  // Canvas & Mesh Backdrop
  static const Color background = Color(0xFFF3FAF7);
  static const Color meshTop = Color(0xFFE5F7EF);
  static const Color meshMid = Color(0xFFF4FBF8);
  static const Color meshBottom = Color(0xFFE3F4F0);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceAlt = Color(0xFFEDF6F2);

  // Text Hierarchy
  static const Color textDark = Color(0xFF0F1F1A);
  static const Color textSoft = Color(0xFF52645D);
  static const Color textMuted = Color(0xFF83958E);

  // Semantic Accents (small icons, chips, and badges only)
  static const Color success = Color(0xFF059669);
  static const Color warning = Color(0xFFD97706);
  static const Color danger = Color(0xFFDC2626);
  static const Color info = Color(0xFF2563EB);
  static const Color purple = Color(0xFF7C3AED);
  static const Color neutral = Color(0xFF64748B);

  static const Color successSoft = Color(0xFFD1FAE5);
  static const Color warningSoft = Color(0xFFFEF3C7);
  static const Color dangerSoft = Color(0xFFFEE2E2);
  static const Color infoSoft = Color(0xFFDBEAFE);
  static const Color purpleSoft = Color(0xFFEDE9FE);
  static const Color neutralSoft = Color(0xFFF1F5F9);

  // Borders & Dividers
  static const Color border = Color(0xFFDCEAE3);
  static const Color glassBorder = Color(0xE0FFFFFF);

  // Attendance & Workflow Status Tokens
  static const Color statusPresent = Color(0xFF065F46);
  static const Color statusLate = warning;
  static const Color statusLeave = info;
  static const Color statusAbsent = danger;
  static const Color statusOffDay = neutral;
  static const Color statusPending = warning;
  static const Color statusApproved = Color(0xFF059669);
  static const Color statusRejected = danger;
  static const Color statusOvertime = purple;

  static const Color statusPresentSoft = Color(0xFFE6F7F0);
  static const Color statusLateSoft = warningSoft;
  static const Color statusLeaveSoft = infoSoft;
  static const Color statusAbsentSoft = dangerSoft;
  static const Color statusOffDaySoft = neutralSoft;
  static const Color statusPendingSoft = warningSoft;
  static const Color statusApprovedSoft = Color(0xFFD1FAE5);
  static const Color statusRejectedSoft = dangerSoft;
  static const Color statusOvertimeSoft = purpleSoft;

  // Brand Gradients
  static const LinearGradient brandGradient = LinearGradient(
    colors: [primaryBright, primaryDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient heroGradient = LinearGradient(
    colors: [Color(0xFF10B981), Color(0xFF059669), Color(0xFF065F46)],
    stops: [0.0, 0.45, 1.0],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static Color statusColor(String status) {
    switch (status.trim().toLowerCase()) {
      case 'present':
      case 'approved':
      case 'published':
      case 'scheduled':
        return statusPresent;
      case 'late':
      case 'pending':
      case 'important':
      case 'draft':
        return statusLate;
      case 'leave':
      case 'permission':
        return statusLeave;
      case 'overtime':
      case 'payroll':
        return statusOvertime;
      case 'absent':
      case 'rejected':
      case 'urgent':
        return statusAbsent;
      case 'off':
      case 'off day':
      case 'holiday':
        return statusOffDay;
      default:
        return textSoft;
    }
  }

  static Color statusSoftColor(String status) {
    switch (status.trim().toLowerCase()) {
      case 'present':
      case 'approved':
      case 'published':
      case 'scheduled':
        return statusPresentSoft;
      case 'late':
      case 'pending':
      case 'important':
      case 'draft':
        return statusLateSoft;
      case 'leave':
      case 'permission':
        return statusLeaveSoft;
      case 'overtime':
      case 'payroll':
        return statusOvertimeSoft;
      case 'absent':
      case 'rejected':
      case 'urgent':
        return statusAbsentSoft;
      case 'off':
      case 'off day':
      case 'holiday':
        return statusOffDaySoft;
      default:
        return neutralSoft;
    }
  }
}

/// Spacing constants to keep vertical rhythm and bottom-nav clearance consistent.
class AppSpacing {
  AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double navClearance = 136;
}

/// Border radii across glass frames, solid cards, and action pills.
class AppRadius {
  AppRadius._();

  static const double sm = 12;
  static const double md = 16;
  static const double card = 22;
  static const double hero = 28;
  static const double pill = 999;
}

/// Concrete optical parameters for Liquid Glass / Frosted Glass surfaces.
class AppGlass {
  AppGlass._();

  static const double lightBlur = 22;
  static const double heroBlur = 16;
  static const double navBlur = 24;

  static const double lightTopAlpha = 0.82;
  static const double lightBottomAlpha = 0.66;
  static const double lightBorderAlpha = 0.88;

  static const double heroTopAlpha = 0.22;
  static const double heroBottomAlpha = 0.12;
  static const double heroBorderAlpha = 0.30;
}

/// Ambient green-tinted elevation shadows (never heavy flat black).
class AppShadows {
  AppShadows._();

  static List<BoxShadow> get card => [
        BoxShadow(
          color: const Color(0xFF064E3B).withValues(alpha: 0.05),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
      ];

  static List<BoxShadow> get glass => [
        BoxShadow(
          color: const Color(0xFF064E3B).withValues(alpha: 0.08),
          blurRadius: 28,
          offset: const Offset(0, 10),
        ),
      ];

  static List<BoxShadow> get floatingNav => [
        BoxShadow(
          color: const Color(0xFF064E3B).withValues(alpha: 0.12),
          blurRadius: 30,
          offset: const Offset(0, 12),
        ),
      ];

  static List<BoxShadow> get emeraldGlow => [
        BoxShadow(
          color: AppColors.primaryBright.withValues(alpha: 0.30),
          blurRadius: 24,
          offset: const Offset(0, 10),
        ),
      ];
}

/// Typography helpers powered by Plus Jakarta Sans with tabular figures support.
class AppTypography {
  AppTypography._();

  static TextStyle display({Color color = AppColors.textDark}) {
    return GoogleFonts.plusJakartaSans(
      fontSize: 38,
      height: 1.05,
      fontWeight: FontWeight.w800,
      letterSpacing: -1.1,
      color: color,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  static TextStyle headline({Color color = AppColors.textDark}) {
    return GoogleFonts.plusJakartaSans(
      fontSize: 25,
      height: 1.18,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.5,
      color: color,
    );
  }

  static TextStyle titleLarge({Color color = AppColors.textDark}) {
    return GoogleFonts.plusJakartaSans(
      fontSize: 20,
      height: 1.24,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.3,
      color: color,
    );
  }

  static TextStyle titleMedium({Color color = AppColors.textDark}) {
    return GoogleFonts.plusJakartaSans(
      fontSize: 16,
      height: 1.3,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.2,
      color: color,
    );
  }

  static TextStyle body({Color color = AppColors.textDark}) {
    return GoogleFonts.plusJakartaSans(
      fontSize: 14,
      height: 1.45,
      fontWeight: FontWeight.w500,
      color: color,
    );
  }

  static TextStyle bodyBold({Color color = AppColors.textDark}) {
    return GoogleFonts.plusJakartaSans(
      fontSize: 14,
      height: 1.4,
      fontWeight: FontWeight.w700,
      color: color,
    );
  }

  static TextStyle caption({Color color = AppColors.textSoft}) {
    return GoogleFonts.plusJakartaSans(
      fontSize: 12,
      height: 1.35,
      fontWeight: FontWeight.w600,
      color: color,
    );
  }

  static TextStyle tabular({
    double size = 16,
    FontWeight weight = FontWeight.w800,
    Color color = AppColors.textDark,
  }) {
    return GoogleFonts.plusJakartaSans(
      fontSize: size,
      fontWeight: weight,
      color: color,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }
}

/// Global Material 3 theme locked to light mode for consistent glass translucency.
class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme {
    final baseScheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.light,
      primary: AppColors.primary,
      secondary: AppColors.primaryBright,
      surface: AppColors.surface,
      error: AppColors.danger,
    );

    final textTheme = TextTheme(
      displayLarge: AppTypography.display(),
      displayMedium: AppTypography.display().copyWith(fontSize: 32),
      displaySmall: AppTypography.headline(),
      headlineLarge: AppTypography.headline(),
      headlineMedium: AppTypography.headline(),
      headlineSmall: AppTypography.titleLarge(),
      titleLarge: AppTypography.titleLarge(),
      titleMedium: AppTypography.titleMedium(),
      titleSmall: AppTypography.bodyBold(),
      bodyLarge: AppTypography.body(),
      bodyMedium: AppTypography.body(),
      bodySmall: AppTypography.caption(),
      labelLarge: AppTypography.bodyBold(),
      labelMedium: AppTypography.caption(),
      labelSmall: AppTypography.caption(),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: baseScheme,
      dividerColor: AppColors.border,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.textDark,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: AppTypography.titleLarge().copyWith(fontSize: 18),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
          side: const BorderSide(color: AppColors.border),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 52),
          textStyle: AppTypography.bodyBold(color: Colors.white).copyWith(
            fontSize: 15,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primaryDark,
          side: const BorderSide(color: AppColors.border, width: 1.2),
          minimumSize: const Size(double.infinity, 48),
          textStyle: AppTypography.bodyBold(color: AppColors.primaryDark),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.textDark,
        contentTextStyle: AppTypography.caption(color: Colors.white).copyWith(
          fontSize: 13,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }
}
