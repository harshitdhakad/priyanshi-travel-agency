import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Priyanshi Travel Agency - Premium Travel-Tech Theme
/// Inspired by Airbnb, Uber, and premium travel platforms
class AppTheme {
  // ═══════════════════════════════════════════════════════
  // PREMIUM COLOR PALETTE - Travel Agency Identity
  // ═══════════════════════════════════════════════════════

  // Core Brand Colors
  static const Color primary = Color(0xFF00B8A9);          // Primary (Teal)
  static const Color primaryNavy = Color(0xFF0B1220);      // Midnight Navy
  static const Color secondaryDeepBlue = Color(0xFF142B45); // Deep Blue
  static const Color accentTeal = Color(0xFF00B8A9);        // Premium Teal
  static const Color highlightGold = Color(0xFFD6AD60);     // Warm Gold
  static const Color background = Color(0xFF080E19);        // Deep Space
  static const Color surface = Color(0xFF1A1F36);           // Dark Surface
  static const Color surfaceElevated = Color(0xFF222942);   // Elevated Surface
  static const Color surfaceVariant = Color(0xFF222942);    // Surface Variant (alias for surfaceElevated)
  static const Color textPrimary = Color(0xFFF5F7FA);       // Pure Light
  static const Color textSecondary = Color(0xFFB8C0CC);     // Muted Light
  static const Color textMuted = Color(0xFF7A8396);         // Subtle Light
  static const Color textHint = Color(0xFF5A6376);          // Placeholder
  static const Color divider = Color(0xFF2D354E);           // Subtle Divider

  // Semantic Colors
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  // Glassmorphism
  static const Color glassWhite = Color(0x1FFFFFFF);
  static const Color glassWhiteStrong = Color(0x2FFFFFFF);
  static const Color glassBorder = Color(0x33FFFFFF);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryNavy, secondaryDeepBlue],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient accentGradient = LinearGradient(
    colors: [accentTeal, Color(0xFF00D4C4)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient goldGradient = LinearGradient(
    colors: [highlightGold, Color(0xFFE8C56D)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient directorGradient = LinearGradient(
    colors: [primaryNavy, secondaryDeepBlue, Color(0xFF1E3A5F)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient driverGradient = LinearGradient(
    colors: [Color(0xFF1A2A4A), Color(0xFF2A3A5A), Color(0xFF3A4A6A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient warningGradient = LinearGradient(
    colors: [warning, Color(0xFFFFB800)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient infoGradient = LinearGradient(
    colors: [info, Color(0xFF60A5FA)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient surfaceGradient = LinearGradient(
    colors: [surface, surfaceElevated],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient heroGradient = LinearGradient(
    colors: [
      primaryNavy,
      Color(0xFF0D1B33),
      Color(0xFF142B45),
      Color(0xFF1E3A5F),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    stops: [0.0, 0.3, 0.6, 1.0],
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [surface, surfaceElevated],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const RadialGradient glowGradient = RadialGradient(
    colors: [
      Color(0x3300B8A9),
      Color(0x1100B8A9),
      Colors.transparent,
    ],
    stops: [0.0, 0.5, 1.0],
    radius: 0.8,
  );

  static const LinearGradient destructiveGradient = LinearGradient(
    colors: [error, Color(0xFFFF6B6B)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient successGradient = LinearGradient(
    colors: [success, Color(0xFF10B981)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const Color accentTeal30 = Color(0x5200B8A9);
  static const Color accentTeal10 = Color(0x1A00B8A9);
  static const LinearGradient primaryGlow = LinearGradient(
    colors: [
      accentTeal30,
      accentTeal10,
      Colors.transparent,
    ],
    stops: [0.0, 0.5, 1.0],
  );

  // Additional colors and gradients for compatibility
  static const Color accent = accentTeal;
  static const Color primaryDark = secondaryDeepBlue;
  static const LinearGradient errorGradient = LinearGradient(
    colors: [error, Color(0xFFFF6B6B)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ═══════════════════════════════════════════════════════
  // TYPOGRAPHY - Sora (Headings), Manrope (Body), Inter (Numbers)
  // ═══════════════════════════════════════════════════════

  static TextStyle _sora({
    required double size,
    FontWeight weight = FontWeight.w600,
    Color color = textPrimary,
    double? letterSpacing,
    double height = 1.2,
  }) {
    return GoogleFonts.sora(
      fontSize: size,
      fontWeight: weight,
      color: color,
      letterSpacing: letterSpacing ?? (size > 20 ? -0.5 : 0),
      height: height,
    );
  }

  static TextStyle _manrope({
    required double size,
    FontWeight weight = FontWeight.w400,
    Color color = textPrimary,
    double height = 1.5,
  }) {
    return GoogleFonts.manrope(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
    );
  }

  static TextStyle _inter({
    required double size,
    FontWeight weight = FontWeight.w500,
    Color color = textPrimary,
    double height = 1.4,
  }) {
    return GoogleFonts.inter(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
    );
  }

  // Display Styles
  static TextStyle get displayLarge => _sora(
    size: 56, weight: FontWeight.w700, letterSpacing: -1.5,
  );
  static TextStyle get displayMedium => _sora(
    size: 44, weight: FontWeight.w700, letterSpacing: -1,
  );
  static TextStyle get displaySmall => _sora(
    size: 36, weight: FontWeight.w600, letterSpacing: -0.5,
  );

  // Headline Styles
  static TextStyle get headlineLarge => _sora(
    size: 32, weight: FontWeight.w700, letterSpacing: -0.5,
  );
  static TextStyle get headlineMedium => _sora(
    size: 28, weight: FontWeight.w600,
  );
  static TextStyle get headlineSmall => _sora(
    size: 24, weight: FontWeight.w600,
  );

  // Title Styles
  static TextStyle get titleLarge => _sora(
    size: 22, weight: FontWeight.w600,
  );
  static TextStyle get titleMedium => _sora(
    size: 18, weight: FontWeight.w600,
  );
  static TextStyle get titleSmall => _sora(
    size: 16, weight: FontWeight.w600,
  );

  // Body Styles
  static TextStyle get bodyLarge => _manrope(
    size: 16, weight: FontWeight.w400,
  );
  static TextStyle get bodyMedium => _manrope(
    size: 14, weight: FontWeight.w400,
  );
  static TextStyle get bodySmall => _manrope(
    size: 12, weight: FontWeight.w400,
  );

  // Label Styles
  static TextStyle get labelLarge => _manrope(
    size: 14, weight: FontWeight.w600,
  );
  static TextStyle get labelMedium => _manrope(
    size: 12, weight: FontWeight.w600,
  );
  static TextStyle get labelSmall => _manrope(
    size: 11, weight: FontWeight.w600,
  );

  // Number/Monospace Styles (Inter)
  static TextStyle get numberLarge => _inter(
    size: 32, weight: FontWeight.w700, height: 1.1,
  );
  static TextStyle get numberMedium => _inter(
    size: 24, weight: FontWeight.w600, height: 1.2,
  );
  static TextStyle get numberSmall => _inter(
    size: 16, weight: FontWeight.w500, height: 1.3,
  );
  static TextStyle get numberTiny => _inter(
    size: 12, weight: FontWeight.w500, height: 1.4,
  );

  // ═══════════════════════════════════════════════════════
  // SHADOWS - Layered Depth System
  // ═══════════════════════════════════════════════════════

  static List<BoxShadow> cardShadows = [
    // Ambient shadow
    BoxShadow(
      color: primaryNavy.withValues(alpha: 0.4),
      blurRadius: 1,
      offset: const Offset(0, 1),
    ),
    // Depth shadow
    BoxShadow(
      color: primaryNavy.withValues(alpha: 0.3),
      blurRadius: 8,
      offset: const Offset(0, 4),
    ),
    // Diffusion shadow
    BoxShadow(
      color: primaryNavy.withValues(alpha: 0.2),
      blurRadius: 24,
      offset: const Offset(0, 12),
    ),
  ];

  static List<BoxShadow> elevatedShadows = [
    BoxShadow(
      color: accentTeal.withValues(alpha: 0.15),
      blurRadius: 8,
      offset: const Offset(0, 4),
    ),
    BoxShadow(
      color: accentTeal.withValues(alpha: 0.08),
      blurRadius: 24,
      offset: const Offset(0, 12),
    ),
  ];

  static List<BoxShadow> glowShadows = [
    BoxShadow(
      color: accentTeal.withValues(alpha: 0.25),
      blurRadius: 20,
      offset: const Offset(0, 0),
      spreadRadius: 2,
    ),
    BoxShadow(
      color: accentTeal.withValues(alpha: 0.15),
      blurRadius: 40,
      offset: const Offset(0, 0),
      spreadRadius: 6,
    ),
  ];

  static List<BoxShadow> goldGlowShadows = [
    BoxShadow(
      color: highlightGold.withValues(alpha: 0.25),
      blurRadius: 20,
      offset: const Offset(0, 0),
      spreadRadius: 2,
    ),
    BoxShadow(
      color: highlightGold.withValues(alpha: 0.15),
      blurRadius: 40,
      offset: const Offset(0, 0),
      spreadRadius: 6,
    ),
  ];

  // ═══════════════════════════════════════════════════════
  // THEME DATA
  // ═══════════════════════════════════════════════════════

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,

      // Color Scheme
      colorScheme: ColorScheme(
        brightness: Brightness.dark,
        primary: accentTeal,
        onPrimary: primaryNavy,
        primaryContainer: secondaryDeepBlue,
        onPrimaryContainer: textPrimary,
        secondary: highlightGold,
        onSecondary: primaryNavy,
        secondaryContainer: Color(0xFF1E2D3D),
        onSecondaryContainer: textPrimary,
        tertiary: info,
        onTertiary: textPrimary,
        tertiaryContainer: Color(0xFF1E3A5F),
        onTertiaryContainer: textPrimary,
        error: error,
        onError: textPrimary,
        errorContainer: Color(0xFF7F1D1D),
        onErrorContainer: textPrimary,
        surface: surface,
        onSurface: textPrimary,
        surfaceContainerHighest: surfaceElevated,
        onSurfaceVariant: textMuted,
        outline: divider,
        outlineVariant: divider.withValues(alpha: 0.5),
        shadow: primaryNavy,
        scrim: primaryNavy.withValues(alpha: 0.8),
        inverseSurface: textPrimary,
        onInverseSurface: primaryNavy,
        inversePrimary: accentTeal,
      ),

      // Scaffold
      scaffoldBackgroundColor: background,

      // ── AppBar ─────────────────────────────────────────────
      appBarTheme: AppBarTheme(
        backgroundColor: primaryNavy.withValues(alpha: 0.9),
        foregroundColor: textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: titleLarge.copyWith(
          fontWeight: FontWeight.w700,
          color: textPrimary,
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(24),
            bottomRight: Radius.circular(24),
          ),
        ),
        iconTheme: const IconThemeData(color: textPrimary, size: 26),
        actionsIconTheme: const IconThemeData(color: textPrimary, size: 26),
      ),

      // ── Card ───────────────────────────────────────────────
      cardTheme: CardThemeData(
        elevation: 0,
        color: surface,
        surfaceTintColor: Colors.transparent,
        shadowColor: primaryNavy,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: glassBorder, width: 1),
        ),
        clipBehavior: Clip.antiAlias,
        margin: const EdgeInsets.all(8),
      ),

      // ── Buttons ────────────────────────────────────────────
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accentTeal,
          foregroundColor: primaryNavy,
          elevation: 0,
          shadowColor: accentTeal.withValues(alpha: 0.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 18),
          textStyle: _sora(size: 16, weight: FontWeight.w700),
        ).copyWith(
          overlayColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.hovered)) {
              return accentTeal.withValues(alpha: 0.1);
            }
            if (states.contains(WidgetState.pressed)) {
              return accentTeal.withValues(alpha: 0.2);
            }
            return null;
          }),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: accentTeal,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          side: const BorderSide(color: accentTeal, width: 1.5),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 18),
          textStyle: _sora(size: 16, weight: FontWeight.w600),
        ).copyWith(
          overlayColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.hovered)) {
              return accentTeal.withValues(alpha: 0.08);
            }
            return null;
          }),
        ),
      ),

      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: accentTeal,
          foregroundColor: primaryNavy,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 18),
          textStyle: _sora(size: 16, weight: FontWeight.w700),
        ),
      ),

      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          backgroundColor: surfaceElevated.withValues(alpha: 0.5),
          foregroundColor: textPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ).copyWith(
          overlayColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.hovered)) {
              return accentTeal.withValues(alpha: 0.1);
            }
            return null;
          }),
        ),
      ),

      // ── Input ──────────────────────────────────────────────
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceElevated,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: divider, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: divider, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: accentTeal, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: error, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: error, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 18,
        ),
        labelStyle: _manrope(size: 14, weight: FontWeight.w500, color: textMuted),
        hintStyle: _manrope(size: 14, weight: FontWeight.w400, color: textHint),
        floatingLabelStyle: _manrope(
          size: 13, weight: FontWeight.w600, color: accentTeal,
        ),
        floatingLabelAlignment: FloatingLabelAlignment.start,
        floatingLabelBehavior: FloatingLabelBehavior.auto,
      ),

      // ── List Tile ─────────────────────────────────────────
      listTileTheme: ListTileThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        tileColor: surfaceElevated,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        iconColor: accentTeal,
        textColor: textPrimary,
        titleTextStyle: _sora(size: 16, weight: FontWeight.w600),
        subtitleTextStyle: _manrope(size: 13, weight: FontWeight.w400, color: textMuted),
        leadingAndTrailingTextStyle: _manrope(size: 13, weight: FontWeight.w500, color: textMuted),
      ),

      // ── Chip ───────────────────────────────────────────────
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        selectedColor: accentTeal.withValues(alpha: 0.2),
        backgroundColor: surfaceElevated,
        labelStyle: _manrope(size: 12, weight: FontWeight.w500),
        side: const BorderSide(color: divider, width: 1),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        checkmarkColor: accentTeal,
        brightness: Brightness.dark,
      ),

      // ── SnackBar ──────────────────────────────────────────
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: surfaceElevated,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 0,
        contentTextStyle: _manrope(size: 14, color: textPrimary),
        actionTextColor: accentTeal,
      ),

      // ── Switch ────────────────────────────────────────────
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return accentTeal;
          return textHint;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return accentTeal.withValues(alpha: 0.4);
          }
          return divider;
        }),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
        overlayColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.hovered)) {
            return accentTeal.withValues(alpha: 0.1);
          }
          return null;
        }),
      ),

      // ── Floating Action Button ────────────────────────────
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: accentTeal,
        foregroundColor: primaryNavy,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        extendedTextStyle: _sora(size: 16, weight: FontWeight.w600),
        extendedIconLabelSpacing: 12,
      ),

      // ── Bottom Navigation Bar ─────────────────────────────
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: surface.withValues(alpha: 0.95),
        selectedItemColor: accentTeal,
        unselectedItemColor: textMuted,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        selectedLabelStyle: _manrope(size: 11, weight: FontWeight.w600),
        unselectedLabelStyle: _manrope(size: 11, weight: FontWeight.w500),
        landscapeLayout: BottomNavigationBarLandscapeLayout.centered,
      ),

      // ── Navigation Bar (Material 3) ───────────────────────
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface.withValues(alpha: 0.95),
        indicatorColor: accentTeal.withValues(alpha: 0.15),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: accentTeal, size: 26);
          }
          return const IconThemeData(color: textMuted, size: 24);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return _manrope(size: 11, weight: FontWeight.w700, color: accentTeal);
          }
          return _manrope(size: 11, weight: FontWeight.w500, color: textMuted);
        }),
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        height: 72,
      ),

      // ── Tab Bar ───────────────────────────────────────────
      tabBarTheme: TabBarThemeData(
        labelColor: accentTeal,
        unselectedLabelColor: textMuted,
        indicatorColor: accentTeal,
        indicatorSize: TabBarIndicatorSize.label,
        dividerColor: Colors.transparent,
        labelStyle: _sora(size: 14, weight: FontWeight.w600),
        unselectedLabelStyle: _manrope(size: 14, weight: FontWeight.w500),
        overlayColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.hovered)) {
            return accentTeal.withValues(alpha: 0.08);
          }
          return null;
        }),
      ),

      // ── Divider ───────────────────────────────────────────
      dividerTheme: DividerThemeData(
        color: divider,
        thickness: 1,
        space: 1,
      ),

      // ── Drawer ────────────────────────────────────────────
      drawerTheme: DrawerThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            topRight: Radius.circular(28),
            bottomRight: Radius.circular(28),
          ),
        ),
        elevation: 16,
      ),

      // ── Bottom Sheet ──────────────────────────────────────
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(28),
            topRight: Radius.circular(28),
          ),
        ),
        dragHandleColor: divider,
        showDragHandle: true,
        elevation: 16,
        modalBackgroundColor: surface,
        modalElevation: 16,
      ),

      // ── Dialog ────────────────────────────────────────────
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 16,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        titleTextStyle: headlineMedium.copyWith(color: textPrimary),
        contentTextStyle: _manrope(size: 15, color: textSecondary),
      ),

      // ── Progress Indicator ────────────────────────────────
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: accentTeal,
        linearTrackColor: divider,
        circularTrackColor: divider,
        refreshBackgroundColor: surfaceElevated,
      ),

      // ── Slider ────────────────────────────────────────────
      sliderTheme: SliderThemeData(
        activeTrackColor: accentTeal,
        inactiveTrackColor: divider,
        thumbColor: accentTeal,
        overlayColor: accentTeal.withValues(alpha: 0.15),
        valueIndicatorColor: accentTeal,
        valueIndicatorTextStyle: _inter(size: 12, weight: FontWeight.w600, color: primaryNavy),
        trackHeight: 6,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 20),
      ),

      // ── Checkbox ──────────────────────────────────────────
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return accentTeal;
          return Colors.transparent;
        }),
        checkColor: WidgetStateProperty.all(primaryNavy),
        side: const BorderSide(color: divider, width: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        overlayColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.hovered)) {
            return accentTeal.withValues(alpha: 0.1);
          }
          return null;
        }),
      ),

      // ── Radio ─────────────────────────────────────────────
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return accentTeal;
          return textMuted;
        }),
        overlayColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.hovered)) {
            return accentTeal.withValues(alpha: 0.1);
          }
          return null;
        }),
      ),

      // ── Text Selection ────────────────────────────────────
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: accentTeal,
        selectionColor: accentTeal.withValues(alpha: 0.3),
        selectionHandleColor: accentTeal,
      ),

      // ── Scrollbar ─────────────────────────────────────────
      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStateProperty.all(divider),
        trackColor: WidgetStateProperty.all(Colors.transparent),
        thickness: WidgetStateProperty.all(6.0),
        radius: const Radius.circular(3),
        crossAxisMargin: 8,
        mainAxisMargin: 8,
        interactive: true,
      ),

      // ── Tooltip ───────────────────────────────────────────
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: surfaceElevated,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: glassBorder, width: 1),
          boxShadow: cardShadows,
        ),
        textStyle: _manrope(size: 13, color: textPrimary),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        preferBelow: false,
        verticalOffset: 8,
      ),

      // ── Extensions ────────────────────────────────────────
      extensions: [
        _CustomTheme(
          primaryNavy: primaryNavy,
          secondaryDeepBlue: secondaryDeepBlue,
          accentTeal: accentTeal,
          highlightGold: highlightGold,
          background: background,
          surface: surface,
          surfaceElevated: surfaceElevated,
          surfaceVariant: surface,
          primary: primaryNavy,
          textPrimary: textPrimary,
          textSecondary: textSecondary,
          textMuted: textMuted,
          textHint: textHint,
          divider: divider,
          success: success,
          warning: warning,
          error: error,
          glassWhite: glassWhite,
          glassWhiteStrong: glassWhiteStrong,
          glassBorder: glassBorder,
          primaryGradient: primaryGradient,
          accentGradient: accentGradient,
          goldGradient: goldGradient,
          surfaceGradient: surfaceGradient,
          heroGradient: heroGradient,
          cardGradient: cardGradient,
          glowGradient: glowGradient,
          directorGradient: directorGradient,
          driverGradient: driverGradient,
          warningGradient: warningGradient,
          infoGradient: infoGradient,
          destructiveGradient: destructiveGradient,
          cardShadows: cardShadows,
          elevatedShadows: elevatedShadows,
          glowShadows: glowShadows,
          goldGlowShadows: goldGlowShadows,
        ),
      ],
    );
  }

  // ── Utility Methods ──────────────────────────────────────

  /// Premium glassmorphism card
  static Widget glassCard({
    required Widget child,
    EdgeInsetsGeometry padding = const EdgeInsets.all(24),
    EdgeInsetsGeometry margin = EdgeInsets.zero,
    double borderRadius = 24,
    double blur = 20,
    Color? borderColor,
    List<BoxShadow>? shadows,
  }) {
    return Container(
      margin: margin,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              color: glassWhite,
              borderRadius: BorderRadius.circular(borderRadius),
              border: Border.all(
                color: borderColor ?? glassBorder,
                width: 1,
              ),
              boxShadow: shadows ?? cardShadows,
            ),
            child: child,
          ),
        ),
      ),
    );
  }

  /// Gradient header with glow
  static Widget gradientHeader({
    required Widget child,
    EdgeInsetsGeometry padding = const EdgeInsets.all(24),
    double? height,
    Gradient? gradient,
  }) {
    return Container(
      height: height,
      padding: padding,
      decoration: BoxDecoration(
        gradient: gradient ?? heroGradient,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
        boxShadow: [
          BoxShadow(
            color: primaryNavy.withValues(alpha: 0.5),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }

  /// Premium gradient card
  static Widget gradientCard({
    required Widget child,
    EdgeInsetsGeometry padding = const EdgeInsets.all(24),
    Gradient? gradient,
    double borderRadius = 24,
    List<BoxShadow>? shadows,
  }) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        gradient: gradient ?? cardGradient,
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: shadows ?? cardShadows,
      ),
      child: child,
    );
  }

  /// Glowing accent button
  static Widget glowingButton({
    required Widget child,
    required VoidCallback onPressed,
    EdgeInsetsGeometry padding = const EdgeInsets.symmetric(horizontal: 32, vertical: 18),
    double borderRadius = 16,
    List<BoxShadow>? shadows,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        gradient: accentGradient,
        boxShadow: shadows ?? glowShadows,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(borderRadius),
          child: Padding(
            padding: padding,
            child: DefaultTextStyle(
              style: _sora(size: 16, weight: FontWeight.w700, color: primaryNavy),
              child: child,
            ),
          ),
        ),
      ),
    );
  }

  /// Gold accent button
  static Widget goldButton({
    required Widget child,
    required VoidCallback onPressed,
    EdgeInsetsGeometry padding = const EdgeInsets.symmetric(horizontal: 32, vertical: 18),
    double borderRadius = 16,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        gradient: goldGradient,
        boxShadow: goldGlowShadows,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(borderRadius),
          child: Padding(
            padding: padding,
            child: DefaultTextStyle(
              style: _sora(size: 16, weight: FontWeight.w700, color: primaryNavy),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

/// Custom theme extension for easy access to travel colors
class _CustomTheme extends ThemeExtension<_CustomTheme> {
  final Color primaryNavy;
  final Color secondaryDeepBlue;
  final Color accentTeal;
  final Color highlightGold;
  final Color background;
  final Color surface;
  final Color surfaceElevated;
  final Color surfaceVariant;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color textHint;
  final Color divider;
  final Color success;
  final Color warning;
  final Color error;
  final Color glassWhite;
  final Color glassWhiteStrong;
  final Color glassBorder;
  final LinearGradient primaryGradient;
  final LinearGradient accentGradient;
  final LinearGradient goldGradient;
  final LinearGradient surfaceGradient;
  final LinearGradient heroGradient;
  final LinearGradient cardGradient;
  final RadialGradient glowGradient;
  final LinearGradient directorGradient;
  final LinearGradient driverGradient;
  final LinearGradient warningGradient;
  final LinearGradient infoGradient;
  final LinearGradient destructiveGradient;
  final List<BoxShadow> cardShadows;
  final List<BoxShadow> elevatedShadows;
  final List<BoxShadow> glowShadows;
  final List<BoxShadow> goldGlowShadows;
  final Color primary;

  const _CustomTheme({
    required this.primaryNavy,
    required this.secondaryDeepBlue,
    required this.accentTeal,
    required this.highlightGold,
    required this.background,
    required this.surface,
    required this.surfaceElevated,
    required this.surfaceVariant,
    required this.primary,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.textHint,
    required this.divider,
    required this.success,
    required this.warning,
    required this.error,
    required this.glassWhite,
    required this.glassWhiteStrong,
    required this.glassBorder,
    required this.primaryGradient,
    required this.accentGradient,
    required this.goldGradient,
    required this.surfaceGradient,
    required this.heroGradient,
    required this.cardGradient,
    required this.glowGradient,
    required this.directorGradient,
    required this.driverGradient,
    required this.warningGradient,
    required this.infoGradient,
    required this.destructiveGradient,
    required this.cardShadows,
    required this.elevatedShadows,
    required this.glowShadows,
    required this.goldGlowShadows,
  });

  @override
  _CustomTheme copyWith({
    Color? primaryNavy,
    Color? secondaryDeepBlue,
    Color? accentTeal,
    Color? highlightGold,
    Color? background,
    Color? surface,
    Color? surfaceElevated,
    Color? surfaceVariant,
    Color? primary,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? textHint,
    Color? divider,
    Color? success,
    Color? warning,
    Color? error,
    Color? glassWhite,
    Color? glassWhiteStrong,
    Color? glassBorder,
    LinearGradient? primaryGradient,
    LinearGradient? accentGradient,
    LinearGradient? goldGradient,
    LinearGradient? surfaceGradient,
    LinearGradient? heroGradient,
    LinearGradient? cardGradient,
    RadialGradient? glowGradient,
    LinearGradient? directorGradient,
    LinearGradient? driverGradient,
    LinearGradient? warningGradient,
    LinearGradient? infoGradient,
    LinearGradient? destructiveGradient,
    List<BoxShadow>? cardShadows,
    List<BoxShadow>? elevatedShadows,
    List<BoxShadow>? glowShadows,
    List<BoxShadow>? goldGlowShadows,
  }) {
    return _CustomTheme(
      primaryNavy: primaryNavy ?? this.primaryNavy,
      secondaryDeepBlue: secondaryDeepBlue ?? this.secondaryDeepBlue,
      accentTeal: accentTeal ?? this.accentTeal,
      highlightGold: highlightGold ?? this.highlightGold,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      surfaceVariant: surfaceVariant ?? this.surfaceVariant,
      primary: primary ?? this.primary,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      textHint: textHint ?? this.textHint,
      divider: divider ?? this.divider,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      error: error ?? this.error,
      glassWhite: glassWhite ?? this.glassWhite,
      glassWhiteStrong: glassWhiteStrong ?? this.glassWhiteStrong,
      glassBorder: glassBorder ?? this.glassBorder,
      primaryGradient: primaryGradient ?? this.primaryGradient,
      accentGradient: accentGradient ?? this.accentGradient,
      goldGradient: goldGradient ?? this.goldGradient,
      surfaceGradient: surfaceGradient ?? this.surfaceGradient,
      heroGradient: heroGradient ?? this.heroGradient,
      cardGradient: cardGradient ?? this.cardGradient,
      glowGradient: glowGradient ?? this.glowGradient,
      directorGradient: directorGradient ?? this.directorGradient,
      driverGradient: driverGradient ?? this.driverGradient,
      warningGradient: warningGradient ?? this.warningGradient,
      infoGradient: infoGradient ?? this.infoGradient,
      destructiveGradient: destructiveGradient ?? this.destructiveGradient,
      cardShadows: cardShadows ?? this.cardShadows,
      elevatedShadows: elevatedShadows ?? this.elevatedShadows,
      glowShadows: glowShadows ?? this.glowShadows,
      goldGlowShadows: goldGlowShadows ?? this.goldGlowShadows,
    );
  }

  @override
  _CustomTheme lerp(ThemeExtension<_CustomTheme>? other, double t) {
    if (other is! _CustomTheme) return this;
    return _CustomTheme(
      primaryNavy: Color.lerp(primaryNavy, other.primaryNavy, t)!,
      secondaryDeepBlue: Color.lerp(secondaryDeepBlue, other.secondaryDeepBlue, t)!,
      accentTeal: Color.lerp(accentTeal, other.accentTeal, t)!,
      highlightGold: Color.lerp(highlightGold, other.highlightGold, t)!,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      textHint: Color.lerp(textHint, other.textHint, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      error: Color.lerp(error, other.error, t)!,
      glassWhite: Color.lerp(glassWhite, other.glassWhite, t)!,
      glassWhiteStrong: Color.lerp(glassWhiteStrong, other.glassWhiteStrong, t)!,
      glassBorder: Color.lerp(glassBorder, other.glassBorder, t)!,
      primaryGradient: primaryGradient,
      accentGradient: accentGradient,
      goldGradient: goldGradient,
      surfaceGradient: surfaceGradient,
      heroGradient: heroGradient,
      cardGradient: cardGradient,
      glowGradient: glowGradient,
      directorGradient: directorGradient,
      driverGradient: driverGradient,
      warningGradient: warningGradient,
      infoGradient: infoGradient,
      destructiveGradient: destructiveGradient,
      cardShadows: cardShadows,
      elevatedShadows: elevatedShadows,
      glowShadows: glowShadows,
      goldGlowShadows: goldGlowShadows,
      primary: Color.lerp(primary, other.primary, t)!,
      surfaceVariant: Color.lerp(surfaceVariant, other.surfaceVariant, t)!,
    );
  }
}

/// Extension for easy theme access
extension TravelTheme on BuildContext {
  _CustomTheme get travelTheme => Theme.of(this).extension<_CustomTheme>()!;

  Color get primary => travelTheme.primary;
  Color get primaryNavy => travelTheme.primaryNavy;
  Color get secondaryDeepBlue => travelTheme.secondaryDeepBlue;
  Color get accentTeal => travelTheme.accentTeal;
  Color get highlightGold => travelTheme.highlightGold;
  Color get background => travelTheme.background;
  Color get surface => travelTheme.surface;
  Color get surfaceElevated => travelTheme.surfaceElevated;
  Color get surfaceVariant => travelTheme.surfaceVariant;
  Color get textPrimary => travelTheme.textPrimary;
  Color get textSecondary => travelTheme.textSecondary;
  Color get textMuted => travelTheme.textMuted;
  Color get textHint => travelTheme.textHint;
  Color get divider => travelTheme.divider;
  Color get success => travelTheme.success;
  Color get warning => travelTheme.warning;
  Color get error => travelTheme.error;
  LinearGradient get primaryGradient => travelTheme.primaryGradient;
  LinearGradient get accentGradient => travelTheme.accentGradient;
  LinearGradient get goldGradient => travelTheme.goldGradient;
  LinearGradient get directorGradient => travelTheme.directorGradient;
  LinearGradient get driverGradient => travelTheme.driverGradient;
  LinearGradient get warningGradient => travelTheme.warningGradient;
  LinearGradient get infoGradient => travelTheme.infoGradient;
  LinearGradient get destructiveGradient => travelTheme.destructiveGradient;
  LinearGradient get heroGradient => travelTheme.heroGradient;
  LinearGradient get cardGradient => travelTheme.cardGradient;
  RadialGradient get glowGradient => travelTheme.glowGradient;
  List<BoxShadow> get cardShadows => travelTheme.cardShadows;
  List<BoxShadow> get elevatedShadows => travelTheme.elevatedShadows;
  List<BoxShadow> get glowShadows => travelTheme.glowShadows;
  List<BoxShadow> get goldGlowShadows => travelTheme.goldGlowShadows;
}