import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// VaultNBinder Design Tokens
/// Heritage Archive Design System
///
/// A warm, archival aesthetic that feels like a treasured personal collection.

// =============================================================================
// COLOR PALETTE
// =============================================================================

/// Primary palette - Archive Warm
abstract class ArchiveColors {
  // Core colors
  static const vaultBlack = Color(0xFF1A1814);
  static const archiveCream = Color(0xFFFAF7F2);
  static const parchment = Color(0xFFF5F0E8);
  static const agedPaper = Color(0xFFEDE6D9);
  static const warmBorder = Color(0xFFE5DED1);

  // Accent colors - Brass & Ink
  static const brass = Color(0xFFC9A227);
  static const tarnishedBrass = Color(0xFF9E7B1B);
  static const brassMuted = Color(0xFFD4B84B);
  static const inkBlue = Color(0xFF2C3E50);
  static const archiveRed = Color(0xFF8B3A3A);

  // Dark mode
  static const deepArchive = Color(0xFF0F0D0A);
  static const nightParchment = Color(0xFF1A1814);
  static const wornLeather = Color(0xFF2A2520);
  static const darkBorder = Color(0xFF3A352F);
  static const agedBrass = Color(0xFFD4B84B);
  static const creamText = Color(0xFFF5F0E8);
  static const fadedText = Color(0xFF9A938A);
}

/// Record type colors - each has a primary and background variant
abstract class RecordTypeColors {
  // Asset - Moss Green
  static const asset = Color(0xFF4A7C59);
  static const assetBg = Color(0xFFE8F0EA);
  static const assetBgDark = Color(0xFF1E2D22);

  // Liability - Muted Burgundy
  static const liability = Color(0xFF8B4D57);
  static const liabilityBg = Color(0xFFF2E8EA);
  static const liabilityBgDark = Color(0xFF2D1E22);

  // Coverage - Slate Blue
  static const coverage = Color(0xFF4A6B8A);
  static const coverageBg = Color(0xFFE8EDF2);
  static const coverageBgDark = Color(0xFF1E252D);

  // Contact - Warm Taupe
  static const contact = Color(0xFF7A6B5A);
  static const contactBg = Color(0xFFF0EDE8);
  static const contactBgDark = Color(0xFF25221E);

  // Medical - Dusty Lavender
  static const medical = Color(0xFF6B5A7A);
  static const medicalBg = Color(0xFFEDE8F0);
  static const medicalBgDark = Color(0xFF221E25);

  // Credential - Amber
  static const credential = Color(0xFF8A6B4A);
  static const credentialBg = Color(0xFFF2EDE8);
  static const credentialBgDark = Color(0xFF2D251E);

  // Document - Sage
  static const document = Color(0xFF5A6B6B);
  static const documentBg = Color(0xFFE8EDED);
  static const documentBgDark = Color(0xFF1E2222);
}

/// Life Log category colors - distinctive warm tones
abstract class LifeLogColors {
  // Diary - Deep teal
  static const diary = Color(0xFF3D7A8A);
  // Event - Warm orange
  static const event = Color(0xFFB8723A);
  // Milestone - Royal purple
  static const milestone = Color(0xFF7A5A8A);
  // Memory - Rose pink
  static const memory = Color(0xFF9E6B7A);
}

/// Life Log mood colors - emotional palette
abstract class MoodColors {
  // Positive moods - warm tones
  static const happy = Color(0xFFD4A84B);      // Golden
  static const excited = Color(0xFFC97B5A);    // Coral
  static const grateful = Color(0xFFB8A07A);   // Warm tan
  static const calm = Color(0xFF7A9E7A);       // Sage green

  // Neutral
  static const neutral = Color(0xFF8A8A8A);    // Gray

  // Challenging moods - cooler tones
  static const tired = Color(0xFF8A7A6B);      // Muted brown
  static const anxious = Color(0xFF8A8A9E);    // Lavender gray
  static const sad = Color(0xFF6B7A8A);        // Steel blue
  static const angry = Color(0xFF8B4D57);      // Muted burgundy

  /// Get color for a Mood enum value (from card_entity.dart)
  static Color fromMood(dynamic mood) {
    // Use name matching to avoid import dependency
    switch (mood.name) {
      case 'happy':
        return happy;
      case 'excited':
        return excited;
      case 'grateful':
        return grateful;
      case 'calm':
        return calm;
      case 'neutral':
        return neutral;
      case 'tired':
        return tired;
      case 'anxious':
        return anxious;
      case 'sad':
        return sad;
      case 'angry':
        return angry;
      default:
        return neutral;
    }
  }
}

// =============================================================================
// SPACING
// =============================================================================

/// Spacing scale based on 8pt grid with intentional variations
abstract class Spacing {
  static const double hairline = 4;
  static const double compact = 8;
  static const double tight = 12;
  static const double base = 16;
  static const double comfortable = 24;
  static const double spacious = 32;
  static const double dramatic = 48;
  static const double statement = 64;

  // Screen edge padding
  static const double screenPadding = 20;

  // Common padding configurations
  static const cardPadding = EdgeInsets.all(base);
  static const cardPaddingCompact = EdgeInsets.all(tight);
  static const listItemPadding = EdgeInsets.symmetric(
    horizontal: base,
    vertical: tight,
  );
  static const screenEdgePadding = EdgeInsets.symmetric(horizontal: screenPadding);
  static const sectionPadding = EdgeInsets.only(top: comfortable, bottom: base);
}

// =============================================================================
// BORDER RADIUS
// =============================================================================

/// Border radius scale - softer than typical Material
abstract class Radii {
  static const double small = 4;
  static const double medium = 6;
  static const double base = 8;
  static const double large = 12;
  static const double xl = 16;
  static const double xxl = 20;

  // Common shapes
  static final cardRadius = BorderRadius.circular(base);
  static final buttonRadius = BorderRadius.circular(medium);
  static final inputRadius = BorderRadius.circular(base);
  static final chipRadius = BorderRadius.circular(small);
  static final fabRadius = BorderRadius.circular(xl);
  static final sheetRadius = BorderRadius.vertical(top: Radius.circular(xxl));
}

// =============================================================================
// SHADOWS
// =============================================================================

/// Shadow styles - warm-tinted for the archival feel
abstract class Shadows {
  // Light mode shadows
  static final subtle = [
    BoxShadow(
      color: ArchiveColors.vaultBlack.withAlpha(15),
      blurRadius: 8,
      offset: const Offset(0, 2),
    ),
  ];

  static final elevated = [
    BoxShadow(
      color: ArchiveColors.vaultBlack.withAlpha(25),
      blurRadius: 16,
      offset: const Offset(0, 4),
    ),
  ];

  static final dramatic = [
    BoxShadow(
      color: ArchiveColors.vaultBlack.withAlpha(35),
      blurRadius: 24,
      offset: const Offset(0, 8),
    ),
  ];

  // Brass glow for focus states
  static final brassGlow = [
    BoxShadow(
      color: ArchiveColors.brass.withAlpha(38),
      blurRadius: 0,
      spreadRadius: 3,
    ),
  ];

  // Dark mode shadows
  static final subtleDark = [
    BoxShadow(
      color: Colors.black.withAlpha(50),
      blurRadius: 8,
      offset: const Offset(0, 2),
    ),
  ];

  static final elevatedDark = [
    BoxShadow(
      color: Colors.black.withAlpha(75),
      blurRadius: 16,
      offset: const Offset(0, 4),
    ),
  ];
}

// =============================================================================
// TYPOGRAPHY
// =============================================================================

/// Typography configuration using Google Fonts
/// - Headlines: Source Serif 4 (elegant, editorial)
/// - Body: DM Sans (geometric but warm)
/// - Mono: JetBrains Mono (credentials, codes)
abstract class AppTypography {
  // Font family names (used for theme configuration)
  static const serifFamily = 'Source Serif 4';
  static const sansFamily = 'DM Sans';
  static const monoFamily = 'JetBrains Mono';

  /// Get the serif text style (Source Serif 4)
  static TextStyle serif({
    double fontSize = 16,
    FontWeight fontWeight = FontWeight.w400,
    double? height,
    double? letterSpacing,
    Color? color,
  }) {
    return GoogleFonts.sourceSerif4(
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: height,
      letterSpacing: letterSpacing,
      color: color,
    );
  }

  /// Get the sans text style (DM Sans)
  static TextStyle sans({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w400,
    double? height,
    double? letterSpacing,
    Color? color,
  }) {
    return GoogleFonts.dmSans(
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: height,
      letterSpacing: letterSpacing,
      color: color,
    );
  }

  /// Get the mono text style (JetBrains Mono)
  static TextStyle mono({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w400,
    double? height,
    double? letterSpacing,
    Color? color,
  }) {
    return GoogleFonts.jetBrainsMono(
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: height,
      letterSpacing: letterSpacing,
      color: color,
    );
  }

  // Pre-built text styles for common use cases
  static TextStyle display({Color? color}) => serif(
        fontSize: 32,
        fontWeight: FontWeight.w600,
        height: 1.2,
        letterSpacing: -0.5,
        color: color ?? ArchiveColors.vaultBlack,
      );

  static TextStyle headline({Color? color}) => serif(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        height: 1.3,
        letterSpacing: -0.3,
        color: color ?? ArchiveColors.vaultBlack,
      );

  static TextStyle titleLarge({Color? color}) => serif(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        height: 1.3,
        letterSpacing: -0.2,
        color: color ?? ArchiveColors.vaultBlack,
      );

  static TextStyle titleMedium({Color? color}) => sans(
        fontSize: 18,
        fontWeight: FontWeight.w500,
        height: 1.4,
        color: color ?? ArchiveColors.vaultBlack,
      );

  static TextStyle bodyLarge({Color? color}) => sans(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.5,
        letterSpacing: 0.15,
        color: color ?? ArchiveColors.vaultBlack,
      );

  static TextStyle bodyMedium({Color? color}) => sans(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.5,
        letterSpacing: 0.15,
        color: color ?? ArchiveColors.vaultBlack,
      );

  static TextStyle labelLarge({Color? color}) => sans(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 1.4,
        letterSpacing: 0.2,
        color: color ?? ArchiveColors.vaultBlack,
      );

  static TextStyle label({Color? color}) => sans(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        height: 1.4,
        letterSpacing: 0.3,
        color: color ?? ArchiveColors.vaultBlack,
      );

  static TextStyle caption({Color? color}) => sans(
        fontSize: 11,
        fontWeight: FontWeight.w400,
        height: 1.3,
        letterSpacing: 0.4,
        color: color ?? ArchiveColors.vaultBlack.withAlpha(153),
      );

  static TextStyle code({Color? color}) => mono(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: color ?? ArchiveColors.vaultBlack,
      );
}

// =============================================================================
// ANIMATION
// =============================================================================

/// Animation durations
/// Named AppDurations to avoid conflict with Flutter's Durations class.
abstract class AppDurations {
  static const instant = Duration(milliseconds: 100);
  static const quick = Duration(milliseconds: 200);
  static const normal = Duration(milliseconds: 300);
  static const slow = Duration(milliseconds: 400);
  static const dramatic = Duration(milliseconds: 600);
}

/// Animation curves
abstract class AppCurves {
  static const easeOut = Curves.easeOutExpo;
  static const easeInOut = Curves.easeInOutCubic;
  static const bounce = Curves.easeOutBack;
}
