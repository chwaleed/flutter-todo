import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Centralized theme configuration for the new UI redesign.
/// Contains all design colors, typography, and styling constants
/// matching the Design.html mockup.
class AppTheme {
  // Prevent instantiation
  AppTheme._();

  // ============================================
  // COLORS
  // ============================================

  /// Main background color - light gray (#FAFAFA)
  static const Color backgroundColor = Color(0xFFFAFAFA);

  /// Accent color for interactive elements - orange (#FF7F57)
  static const Color accentColor = Color(0xFFFF7F57);

  /// Card background color - white
  static const Color cardBackground = Colors.white;

  /// Card border color
  static const Color cardBorder = Color(0xFFF1F5F9);

  /// Primary text color - dark slate
  static const Color textPrimary = Color(0xFF1E293B);

  /// Secondary text color - slate gray
  static const Color textSecondary = Color(0xFF64748B);

  /// Muted text color - light slate
  static const Color textMuted = Color(0xFF94A3B8);

  // ============================================
  // STATS CARD COLORS
  // ============================================

  /// Ongoing tasks - blue (#3B82F6)
  static const Color ongoingBlue = Color(0xFF3B82F6);

  /// In process tasks - yellow (#FBBF24)
  static const Color inProcessYellow = Color(0xFFFBBF24);

  /// Completed tasks - teal (#4FD2C2)
  static const Color completedTeal = Color(0xFF4FD2C2);

  /// Canceled/overdue tasks - red (#FF6B6B)
  static const Color canceledRed = Color(0xFFFF6B6B);

  // ============================================
  // PROGRESS INDICATOR COLORS
  // ============================================

  /// Progress 0-50% - yellow (#FDC453)
  static const Color progressLow = Color(0xFFFDC453);

  /// Progress 51-99% - blue (#5E92F3)
  static const Color progressMedium = Color(0xFF5E92F3);

  /// Progress 100% - teal (#4FD2C2)
  static const Color progressHigh = Color(0xFF4FD2C2);

  /// Progress track/background color
  static const Color progressTrack = Color(0xFFF1F5F9);

  // ============================================
  // NAVIGATION COLORS
  // ============================================

  /// Bottom nav background
  static const Color navBackground = Colors.white;

  /// FAB shadow color
  static const Color fabShadow = Color(0x66F97316);

  // ============================================
  // TYPOGRAPHY
  // ============================================

  /// Font family - Plus Jakarta Sans
  static const String fontFamily = 'Plus Jakarta Sans';

  // ============================================
  // BORDER RADIUS
  // ============================================

  /// Task card border radius (20px)
  static const double cardRadius = 20.0;

  /// Stats card border radius (24px)
  static const double statsCardRadius = 24.0;

  /// Button border radius (12px)
  static const double buttonRadius = 12.0;

  /// FAB border radius (full circle)
  static const double fabRadius = 28.0;

  /// Category tag border radius
  static const double tagRadius = 6.0;

  // ============================================
  // SHADOWS
  // ============================================

  /// Card shadow
  static List<BoxShadow> get cardShadow => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.05),
          blurRadius: 15,
          offset: const Offset(0, 2),
        ),
      ];

  /// Stats card shadow (colored)
  static BoxShadow statsCardShadow(Color color) => BoxShadow(
        color: color.withValues(alpha: 0.2),
        blurRadius: 16,
        offset: const Offset(0, 4),
      );

  /// FAB shadow
  static List<BoxShadow> get fabShadowList => [
        BoxShadow(
          color: accentColor.withValues(alpha: 0.4),
          blurRadius: 25,
          offset: const Offset(0, 10),
        ),
      ];

  /// Elevated card shadow (on hover)
  static List<BoxShadow> get elevatedCardShadow => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.1),
          blurRadius: 20,
          offset: const Offset(0, 4),
        ),
      ];

  // ============================================
  // SPACING
  // ============================================

  /// Standard horizontal padding
  static const double horizontalPadding = 24.0;

  /// Header top padding
  static const double headerTopPadding = 48.0;

  /// Header bottom padding
  static const double headerBottomPadding = 24.0;

  /// Card internal padding
  static const double cardPadding = 16.0;

  /// Stats card internal padding
  static const double statsCardPadding = 16.0;

  /// Gap between task cards
  static const double cardGap = 12.0;

  /// Gap between stats cards
  static const double statsCardGap = 16.0;

  // ============================================
  // SIZES
  // ============================================

  /// Avatar size
  static const double avatarSize = 48.0;

  /// Circular progress indicator size
  static const double progressSize = 48.0;

  /// Circular progress stroke width
  static const double progressStrokeWidth = 4.0;

  /// Completion circle button size
  static const double completionCircleSize = 48.0;

  /// Stats card icon container size
  static const double statsIconSize = 32.0;

  /// Bottom nav height
  static const double bottomNavHeight = 80.0;

  /// FAB size
  static const double fabSize = 56.0;

  // ============================================
  // ANIMATION DURATIONS
  // ============================================

  /// Standard animation duration
  static const Duration animationDuration = Duration(milliseconds: 300);

  /// Fast animation duration
  static const Duration fastAnimationDuration = Duration(milliseconds: 150);

  /// Progress animation duration
  static const Duration progressAnimationDuration = Duration(milliseconds: 350);

  // ============================================
  // THEME DATA
  // ============================================

  /// Get the Plus Jakarta Sans text theme
  static TextTheme get _plusJakartaSansTextTheme => GoogleFonts.plusJakartaSansTextTheme(
        const TextTheme(
          headlineLarge: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: textPrimary,
            letterSpacing: -0.5,
          ),
          headlineMedium: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: textPrimary,
            letterSpacing: -0.3,
          ),
          titleLarge: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: textPrimary,
          ),
          titleMedium: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: textPrimary,
          ),
          bodyLarge: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: textSecondary,
          ),
          bodyMedium: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: textMuted,
          ),
          bodySmall: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: textMuted,
          ),
          labelLarge: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
          labelMedium: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: textMuted,
          ),
          labelSmall: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: textMuted,
          ),
        ),
      );

  /// Light theme configuration
  static ThemeData get lightTheme {
    final textTheme = _plusJakartaSansTextTheme;
    
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: backgroundColor,
      colorScheme: const ColorScheme.light(
        primary: accentColor,
        secondary: ongoingBlue,
        tertiary: completedTeal,
        surface: cardBackground,
        error: canceledRed,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: textPrimary,
        onError: Colors.white,
      ),
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: backgroundColor,
        foregroundColor: textPrimary,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.plusJakartaSans(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: textPrimary,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
        ),
        color: cardBackground,
        margin: EdgeInsets.zero,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: accentColor,
        foregroundColor: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(fabRadius),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(buttonRadius),
          borderSide: const BorderSide(color: cardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(buttonRadius),
          borderSide: const BorderSide(color: cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(buttonRadius),
          borderSide: const BorderSide(color: accentColor, width: 2),
        ),
        filled: true,
        fillColor: cardBackground,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        hintStyle: GoogleFonts.plusJakartaSans(
          color: textMuted,
          fontSize: 14,
        ),
      ),
      iconTheme: const IconThemeData(
        color: textSecondary,
        size: 24,
      ),
      dividerTheme: const DividerThemeData(
        color: cardBorder,
        thickness: 1,
      ),
    );
  }
}
