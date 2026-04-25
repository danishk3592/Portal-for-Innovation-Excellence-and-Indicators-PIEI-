import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:innovation/app.dart';

class AppTheme {
  // ── Light palette ────────────────────────────────────────────────────────
  static const primary = Color(0xFF1E3A8A);
  static const secondary = Color(0xFF4F46E5);
  static const accent = Color(0xFF10B981);
  static const warning = Color(0xFFF59E0B);
  static const danger = Color(0xFFEF4444);
  static const bg = Color(0xFFF3F4F6);
  static const card = Color(0xFFFFFFFF);
  static const muted = Color(0xFF6B7280);
  static const divider = Color(0xFFE5E7EB);

  // ── Ashborn dark palette  ────────────────────────────────────────────────
  // Deep black-grey backgrounds, violet accent spine
  static const darkBg = Color(0xFF0D0D12); // near-black with blue tint
  static const darkCard = Color(0xFF15151E); // dark charcoal
  static const darkSurface = Color(0xFF1C1C2A); // elevated surface
  static const darkDivider = Color(0xFF2A2A3D); // subtle separator
  static const darkMuted = Color(0xFF6B6B8A); // muted violet-grey
  static const darkPrimary = Color(0xFF7C3AED); // vivid violet — main CTA
  static const darkSecondary = Color(0xFF9F7AEA); // lighter violet
  static const darkAccent = Color(0xFF34D399); // green kept (status)
  static const darkWarning = Color(0xFFF59E0B);
  static const darkDanger = Color(0xFFEF4444);
  static const darkText = Color(0xFFE8E8F0); // near-white text
  static const darkTextSub = Color(0xFFA0A0BC); // secondary text

  // ── Light theme ─────────────────────────────────────────────────────────
  static ThemeData lightTheme() {
    return ThemeData(
      scaffoldBackgroundColor: bg,
      primaryColor: primary,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primary,
        primary: primary,
        secondary: secondary,
        brightness: Brightness.light,
      ),
      textTheme: GoogleFonts.interTextTheme(),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
      ),
      cardTheme: const CardThemeData(
        color: card,
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? accent : Colors.white,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? accent.withOpacity(0.5)
              : Colors.grey.shade300,
        ),
      ),
    );
  }

  // ── Ashborn dark theme ──────────────────────────────────────────────────
  static ThemeData darkTheme() {
    final base = GoogleFonts.interTextTheme(ThemeData.dark().textTheme);

    return ThemeData(
      scaffoldBackgroundColor: darkBg,
      primaryColor: darkPrimary,
      brightness: Brightness.dark,
      colorScheme: const ColorScheme.dark(
        primary: darkPrimary,
        secondary: darkSecondary,
        surface: darkCard,
        onSurface: darkText,
        error: darkDanger,
      ),
      textTheme: base.apply(bodyColor: darkText, displayColor: darkText),
      appBarTheme: const AppBarTheme(
        backgroundColor: darkCard,
        foregroundColor: darkText,
        elevation: 0,
      ),
      cardTheme: const CardThemeData(
        color: darkCard,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: darkPrimary,
          foregroundColor: Colors.white,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: darkSecondary,
          side: const BorderSide(color: darkDivider),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: darkSecondary),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: darkSurface,
        hintStyle: const TextStyle(color: darkMuted),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: darkDivider),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: darkDivider),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: darkPrimary, width: 1.5),
        ),
      ),
      dividerColor: darkDivider,
      iconTheme: const IconThemeData(color: darkMuted),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? darkAccent : darkMuted,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? darkAccent.withOpacity(0.4)
              : darkDivider,
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? darkPrimary : darkSurface,
        ),
        checkColor: WidgetStateProperty.all(Colors.white),
        side: const BorderSide(color: darkDivider),
      ),
      sliderTheme: const SliderThemeData(
        activeTrackColor: darkPrimary,
        inactiveTrackColor: darkDivider,
        thumbColor: darkPrimary,
        overlayColor: Color(0x297C3AED),
      ),
      dropdownMenuTheme: const DropdownMenuThemeData(
        menuStyle: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(darkSurface),
        ),
      ),
      popupMenuTheme: const PopupMenuThemeData(
        color: darkCard,
        textStyle: TextStyle(color: darkText),
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: darkCard,
        titleTextStyle: TextStyle(
          color: darkText,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
        contentTextStyle: TextStyle(color: darkTextSub, fontSize: 14),
      ),
      tabBarTheme: const TabBarThemeData(
        labelColor: darkPrimary,
        unselectedLabelColor: darkMuted,
        indicatorColor: darkPrimary,
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: darkSurface,
        contentTextStyle: TextStyle(color: darkText),
      ),
    );
  }

  // ── Convenience getters for dark-aware colors ────────────────────────────
  // Use these in screens instead of hardcoded AppTheme.card etc.
  static Color cardColor(bool dark) => dark ? darkCard : card;
  static Color bgColor(bool dark) => dark ? darkBg : bg;
  static Color surfaceColor(bool dark) => dark ? darkSurface : bg;
  static Color dividerColor(bool dark) => dark ? darkDivider : divider;
  static Color mutedColor(bool dark) => dark ? darkMuted : muted;
  static Color textColor(bool dark) =>
      dark ? darkText : const Color(0xFF111827);
  static Color primaryColor(bool dark) => dark ? darkPrimary : primary;
  static Color secondaryColor(bool dark) => dark ? darkSecondary : secondary;
}

class TC {
  final Color card, bg, text, muted, div, primary, surface;
  const TC({
    required this.card,
    required this.bg,
    required this.text,
    required this.muted,
    required this.div,
    required this.primary,
    required this.surface,
  });

  static TC of(BuildContext context) {
    final dark = ThemeNotifier.isDark(context);
    return TC(
      card: dark ? AppTheme.darkCard : AppTheme.card,
      bg: dark ? AppTheme.darkBg : AppTheme.bg,
      text: dark ? AppTheme.darkText : const Color(0xFF111827),
      muted: dark ? AppTheme.darkMuted : AppTheme.muted,
      div: dark ? AppTheme.darkDivider : AppTheme.divider,
      primary: dark ? AppTheme.darkPrimary : AppTheme.primary,
      surface: dark ? AppTheme.darkSurface : AppTheme.bg,
    );
  }
}
