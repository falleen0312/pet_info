import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

/// Section 4.2 – Colour palette (WCAG checked in the design system).
class AppColors {
  static const primary = Color(0xFF006D77); // Deep Pet Teal
  static const secondary = Color(0xFFE29578); // Soft Amber (use Dark Slate text on it)
  static const background = Color(0xFFF4F6F8); // Light Gray
  static const surface = Color(0xFFFFFFFF); // Pure White
  static const text = Color(0xFF1D3557); // Dark Slate
  static const error = Color(0xFFE63946); // Coral Red (always pair with icon + text)

  // Helpers derived from the palette
  static const textMuted = Color(0xFF556881); // Dark Slate @ ~75% (5.8:1 on white)
  static const border = Color(0xFF6B7A8F); // high-contrast input border (>3:1)
  static const divider = Color(0xFFE1E6EC);
  static const primaryTint = Color(0xFFD9EEF0);
}

/// Section 4.1 – Typography hierarchy (Inter primary).
class AppText {
  static final TextStyle title = GoogleFonts.inter(
      fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.text);
  static final TextStyle appBar = GoogleFonts.inter(
      fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.text);
  static final TextStyle section = GoogleFonts.inter(
      fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.text);
  static final TextStyle cardTitle = GoogleFonts.inter(
      fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.text);
  static final TextStyle body = GoogleFonts.inter(
      fontSize: 16, fontWeight: FontWeight.w400, color: AppColors.text);
  static final TextStyle label = GoogleFonts.inter(
      fontSize: 14, fontWeight: FontWeight.w400, color: AppColors.text);
  static final TextStyle caption = GoogleFonts.inter(
      fontSize: 12, fontWeight: FontWeight.w400, color: AppColors.textMuted);
}

class AppTheme {
  static const double radius = 12;

  static OutlineInputBorder _border(Color c, double w) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(radius),
        borderSide: BorderSide(color: c, width: w),
      );

  static ThemeData get light {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        onPrimary: Colors.white,
        secondary: AppColors.secondary,
        onSecondary: AppColors.text,
        error: AppColors.error,
        onError: Colors.white,
        surface: AppColors.surface,
        onSurface: AppColors.text,
      ),
      scaffoldBackgroundColor: AppColors.background,
    );

    return base.copyWith(
      textTheme: GoogleFonts.interTextTheme(base.textTheme)
          .apply(bodyColor: AppColors.text, displayColor: AppColors.text),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.text,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: AppText.appBar,
      ),
      // Bottom navigation: fixed, 5 destinations.
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: AppColors.primaryTint,
        height: 72,
        iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(
              color: s.contains(WidgetState.selected)
                  ? AppColors.primary
                  : AppColors.textMuted,
              size: 26,
            )),
        labelTextStyle: WidgetStateProperty.resolveWith((s) => GoogleFonts.inter(
              fontSize: 12,
              fontWeight: s.contains(WidgetState.selected)
                  ? FontWeight.w600
                  : FontWeight.w400,
              color: s.contains(WidgetState.selected)
                  ? AppColors.primary
                  : AppColors.textMuted,
            )),
      ),
      // Inputs: outlined, high-contrast border, helper text below.
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: GoogleFonts.inter(fontSize: 16, color: AppColors.textMuted),
        border: _border(AppColors.border, 1.2),
        enabledBorder: _border(AppColors.border, 1.2),
        focusedBorder: _border(AppColors.primary, 2),
        errorBorder: _border(AppColors.error, 2),
        focusedErrorBorder: _border(AppColors.error, 2),
      ),
      // Buttons: min height 48dp, rounded corners.
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size(64, 48),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(radius)),
          textStyle:
              GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          minimumSize: const Size(64, 48),
          side: const BorderSide(color: AppColors.primary, width: 1.5),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(radius)),
          textStyle:
              GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(64, 48),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(radius)),
          textStyle:
              GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          minimumSize: const Size(48, 48),
          textStyle:
              GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.text,
        contentTextStyle: GoogleFonts.inter(fontSize: 14, color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
