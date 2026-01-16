import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'design_tokens.dart';

/// VaultNBinder Theme Configuration
/// Heritage Archive Design System
///
/// A warm, archival aesthetic inspired by libraries, brass fixtures,
/// and premium stationery. Feels like a treasured personal collection.
abstract class AppTheme {
  /// Light theme - Archive Cream
  static final light = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,

    // Color scheme
    colorScheme: const ColorScheme.light(
      primary: ArchiveColors.brass,
      onPrimary: ArchiveColors.vaultBlack,
      primaryContainer: Color(0xFFF5E6C0),
      onPrimaryContainer: ArchiveColors.tarnishedBrass,
      secondary: ArchiveColors.inkBlue,
      onSecondary: Colors.white,
      secondaryContainer: Color(0xFFE8EDF2),
      onSecondaryContainer: ArchiveColors.inkBlue,
      surface: ArchiveColors.archiveCream,
      onSurface: ArchiveColors.vaultBlack,
      surfaceContainerHighest: ArchiveColors.parchment,
      surfaceContainerHigh: ArchiveColors.agedPaper,
      surfaceContainer: ArchiveColors.parchment,
      surfaceContainerLow: ArchiveColors.archiveCream,
      surfaceContainerLowest: Colors.white,
      error: ArchiveColors.archiveRed,
      onError: Colors.white,
      outline: ArchiveColors.warmBorder,
      outlineVariant: Color(0xFFE5DED1),
      shadow: ArchiveColors.vaultBlack,
    ),

    // Scaffold
    scaffoldBackgroundColor: ArchiveColors.archiveCream,

    // AppBar
    appBarTheme: const AppBarTheme(
      centerTitle: false,
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: ArchiveColors.archiveCream,
      foregroundColor: ArchiveColors.vaultBlack,
      surfaceTintColor: Colors.transparent,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
      titleTextStyle: TextStyle(
        fontFamily: AppTypography.serifFamily,
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: ArchiveColors.vaultBlack,
        letterSpacing: -0.2,
      ),
    ),

    // Cards - Archive Cards
    cardTheme: CardThemeData(
      elevation: 0,
      color: ArchiveColors.archiveCream,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: Radii.cardRadius,
        side: const BorderSide(
          color: ArchiveColors.warmBorder,
          width: 1,
        ),
      ),
      margin: EdgeInsets.zero,
    ),

    // Input decoration - Parchment Input
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: ArchiveColors.parchment,
      border: OutlineInputBorder(
        borderRadius: Radii.inputRadius,
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: Radii.inputRadius,
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: Radii.inputRadius,
        borderSide: const BorderSide(
          color: ArchiveColors.brass,
          width: 2,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: Radii.inputRadius,
        borderSide: const BorderSide(
          color: ArchiveColors.archiveRed,
          width: 2,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: Radii.inputRadius,
        borderSide: const BorderSide(
          color: ArchiveColors.archiveRed,
          width: 2,
        ),
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: Spacing.base,
        vertical: Spacing.base,
      ),
      hintStyle: TextStyle(
        fontFamily: AppTypography.sansFamily,
        color: ArchiveColors.vaultBlack.withAlpha(102),
      ),
      labelStyle: TextStyle(
        fontFamily: AppTypography.sansFamily,
        color: ArchiveColors.vaultBlack.withAlpha(178),
      ),
    ),

    // Filled button - Brass Action
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: ArchiveColors.brass,
        foregroundColor: ArchiveColors.vaultBlack,
        disabledBackgroundColor: ArchiveColors.warmBorder,
        disabledForegroundColor: ArchiveColors.vaultBlack.withAlpha(102),
        elevation: 0,
        shadowColor: ArchiveColors.brass.withAlpha(76),
        shape: RoundedRectangleBorder(
          borderRadius: Radii.buttonRadius,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: Spacing.comfortable,
          vertical: Spacing.tight + 2,
        ),
        textStyle: const TextStyle(
          fontFamily: AppTypography.sansFamily,
          fontSize: 14,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.1,
        ),
      ),
    ),

    // Outlined button - Archive Outline
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: ArchiveColors.brass,
        side: const BorderSide(
          color: ArchiveColors.brass,
          width: 1.5,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: Radii.buttonRadius,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: Spacing.comfortable,
          vertical: Spacing.tight + 2,
        ),
        textStyle: const TextStyle(
          fontFamily: AppTypography.sansFamily,
          fontSize: 14,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.1,
        ),
      ),
    ),

    // Text button - Quiet Action
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: ArchiveColors.inkBlue,
        shape: RoundedRectangleBorder(
          borderRadius: Radii.buttonRadius,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: Spacing.base,
          vertical: Spacing.compact,
        ),
        textStyle: const TextStyle(
          fontFamily: AppTypography.sansFamily,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
    ),

    // FAB - Archive Seal
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: ArchiveColors.vaultBlack,
      foregroundColor: ArchiveColors.brass,
      elevation: 4,
      focusElevation: 6,
      hoverElevation: 6,
      highlightElevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
    ),

    // Bottom navigation - Archive Tabs
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      type: BottomNavigationBarType.fixed,
      elevation: 0,
      backgroundColor: ArchiveColors.archiveCream,
      selectedItemColor: ArchiveColors.brass,
      unselectedItemColor: Color(0xFF7A756D),
      selectedLabelStyle: TextStyle(
        fontFamily: AppTypography.sansFamily,
        fontSize: 11,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.3,
      ),
      unselectedLabelStyle: TextStyle(
        fontFamily: AppTypography.sansFamily,
        fontSize: 11,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.3,
      ),
    ),

    // Navigation bar (Material 3)
    navigationBarTheme: NavigationBarThemeData(
      elevation: 0,
      backgroundColor: ArchiveColors.archiveCream,
      indicatorColor: ArchiveColors.brass.withAlpha(38),
      surfaceTintColor: Colors.transparent,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return const TextStyle(
            fontFamily: AppTypography.sansFamily,
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: ArchiveColors.brass,
          );
        }
        return TextStyle(
          fontFamily: AppTypography.sansFamily,
          fontSize: 11,
          fontWeight: FontWeight.w400,
          color: ArchiveColors.vaultBlack.withAlpha(153),
        );
      }),
    ),

    // Chip theme
    chipTheme: ChipThemeData(
      backgroundColor: ArchiveColors.parchment,
      selectedColor: ArchiveColors.brass.withAlpha(38),
      disabledColor: ArchiveColors.agedPaper,
      labelStyle: const TextStyle(
        fontFamily: AppTypography.sansFamily,
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
      side: const BorderSide(color: ArchiveColors.warmBorder),
      shape: RoundedRectangleBorder(
        borderRadius: Radii.chipRadius,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: Spacing.compact,
        vertical: Spacing.hairline,
      ),
    ),

    // Divider
    dividerTheme: const DividerThemeData(
      color: ArchiveColors.warmBorder,
      thickness: 1,
      space: 1,
    ),

    // List tile
    listTileTheme: const ListTileThemeData(
      contentPadding: EdgeInsets.symmetric(
        horizontal: Spacing.base,
        vertical: Spacing.compact,
      ),
      titleTextStyle: TextStyle(
        fontFamily: AppTypography.sansFamily,
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: ArchiveColors.vaultBlack,
      ),
      subtitleTextStyle: TextStyle(
        fontFamily: AppTypography.sansFamily,
        fontSize: 14,
        color: Color(0xFF7A756D),
      ),
    ),

    // Dialog
    dialogTheme: DialogThemeData(
      backgroundColor: ArchiveColors.archiveCream,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: Radii.cardRadius,
      ),
      titleTextStyle: const TextStyle(
        fontFamily: AppTypography.serifFamily,
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: ArchiveColors.vaultBlack,
      ),
      contentTextStyle: const TextStyle(
        fontFamily: AppTypography.sansFamily,
        fontSize: 14,
        color: ArchiveColors.vaultBlack,
      ),
    ),

    // Bottom sheet
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: ArchiveColors.archiveCream,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
      showDragHandle: true,
      dragHandleColor: ArchiveColors.warmBorder,
      dragHandleSize: Size(40, 4),
    ),

    // Tab bar
    tabBarTheme: TabBarThemeData(
      labelColor: ArchiveColors.brass,
      unselectedLabelColor: ArchiveColors.vaultBlack.withAlpha(153),
      indicatorColor: ArchiveColors.brass,
      indicatorSize: TabBarIndicatorSize.label,
      labelStyle: const TextStyle(
        fontFamily: AppTypography.sansFamily,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      unselectedLabelStyle: const TextStyle(
        fontFamily: AppTypography.sansFamily,
        fontSize: 14,
        fontWeight: FontWeight.w400,
      ),
    ),

    // Icon theme
    iconTheme: const IconThemeData(
      color: ArchiveColors.vaultBlack,
      size: 24,
    ),

    // Text theme
    textTheme: _buildTextTheme(Brightness.light),

    // Tooltip
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: ArchiveColors.vaultBlack,
        borderRadius: Radii.chipRadius,
      ),
      textStyle: const TextStyle(
        fontFamily: AppTypography.sansFamily,
        fontSize: 12,
        color: ArchiveColors.archiveCream,
      ),
    ),

    // Snackbar
    snackBarTheme: SnackBarThemeData(
      backgroundColor: ArchiveColors.vaultBlack,
      contentTextStyle: const TextStyle(
        fontFamily: AppTypography.sansFamily,
        fontSize: 14,
        color: ArchiveColors.archiveCream,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: Radii.cardRadius,
      ),
      behavior: SnackBarBehavior.floating,
    ),
  );

  /// Dark theme - Deep Archive
  static final dark = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,

    // Color scheme
    colorScheme: const ColorScheme.dark(
      primary: ArchiveColors.agedBrass,
      onPrimary: ArchiveColors.deepArchive,
      primaryContainer: Color(0xFF3D3520),
      onPrimaryContainer: ArchiveColors.agedBrass,
      secondary: Color(0xFF8BA5C2),
      onSecondary: ArchiveColors.deepArchive,
      secondaryContainer: Color(0xFF2C3E50),
      onSecondaryContainer: Color(0xFFE8EDF2),
      surface: ArchiveColors.deepArchive,
      onSurface: ArchiveColors.creamText,
      surfaceContainerHighest: ArchiveColors.wornLeather,
      surfaceContainerHigh: Color(0xFF252220),
      surfaceContainer: ArchiveColors.nightParchment,
      surfaceContainerLow: Color(0xFF141210),
      surfaceContainerLowest: Color(0xFF0A0908),
      error: Color(0xFFCF6679),
      onError: Colors.black,
      outline: ArchiveColors.darkBorder,
      outlineVariant: Color(0xFF3A352F),
      shadow: Colors.black,
    ),

    // Scaffold
    scaffoldBackgroundColor: ArchiveColors.deepArchive,

    // AppBar
    appBarTheme: const AppBarTheme(
      centerTitle: false,
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: ArchiveColors.deepArchive,
      foregroundColor: ArchiveColors.creamText,
      surfaceTintColor: Colors.transparent,
      systemOverlayStyle: SystemUiOverlayStyle.light,
      titleTextStyle: TextStyle(
        fontFamily: AppTypography.serifFamily,
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: ArchiveColors.creamText,
        letterSpacing: -0.2,
      ),
    ),

    // Cards
    cardTheme: CardThemeData(
      elevation: 0,
      color: ArchiveColors.nightParchment,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: Radii.cardRadius,
        side: const BorderSide(
          color: ArchiveColors.darkBorder,
          width: 1,
        ),
      ),
      margin: EdgeInsets.zero,
    ),

    // Input decoration
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: ArchiveColors.nightParchment,
      border: OutlineInputBorder(
        borderRadius: Radii.inputRadius,
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: Radii.inputRadius,
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: Radii.inputRadius,
        borderSide: const BorderSide(
          color: ArchiveColors.agedBrass,
          width: 2,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: Radii.inputRadius,
        borderSide: const BorderSide(
          color: Color(0xFFCF6679),
          width: 2,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: Radii.inputRadius,
        borderSide: const BorderSide(
          color: Color(0xFFCF6679),
          width: 2,
        ),
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: Spacing.base,
        vertical: Spacing.base,
      ),
      hintStyle: TextStyle(
        fontFamily: AppTypography.sansFamily,
        color: ArchiveColors.fadedText,
      ),
      labelStyle: TextStyle(
        fontFamily: AppTypography.sansFamily,
        color: ArchiveColors.creamText.withAlpha(178),
      ),
    ),

    // Filled button
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: ArchiveColors.agedBrass,
        foregroundColor: ArchiveColors.deepArchive,
        disabledBackgroundColor: ArchiveColors.darkBorder,
        disabledForegroundColor: ArchiveColors.fadedText,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: Radii.buttonRadius,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: Spacing.comfortable,
          vertical: Spacing.tight + 2,
        ),
        textStyle: const TextStyle(
          fontFamily: AppTypography.sansFamily,
          fontSize: 14,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.1,
        ),
      ),
    ),

    // Outlined button
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: ArchiveColors.agedBrass,
        side: const BorderSide(
          color: ArchiveColors.agedBrass,
          width: 1.5,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: Radii.buttonRadius,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: Spacing.comfortable,
          vertical: Spacing.tight + 2,
        ),
        textStyle: const TextStyle(
          fontFamily: AppTypography.sansFamily,
          fontSize: 14,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.1,
        ),
      ),
    ),

    // Text button
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: const Color(0xFF8BA5C2),
        shape: RoundedRectangleBorder(
          borderRadius: Radii.buttonRadius,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: Spacing.base,
          vertical: Spacing.compact,
        ),
        textStyle: const TextStyle(
          fontFamily: AppTypography.sansFamily,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
    ),

    // FAB
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: ArchiveColors.creamText,
      foregroundColor: ArchiveColors.deepArchive,
      elevation: 4,
      focusElevation: 6,
      hoverElevation: 6,
      highlightElevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
    ),

    // Bottom navigation
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      type: BottomNavigationBarType.fixed,
      elevation: 0,
      backgroundColor: ArchiveColors.deepArchive,
      selectedItemColor: ArchiveColors.agedBrass,
      unselectedItemColor: ArchiveColors.fadedText,
      selectedLabelStyle: TextStyle(
        fontFamily: AppTypography.sansFamily,
        fontSize: 11,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.3,
      ),
      unselectedLabelStyle: TextStyle(
        fontFamily: AppTypography.sansFamily,
        fontSize: 11,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.3,
      ),
    ),

    // Navigation bar
    navigationBarTheme: NavigationBarThemeData(
      elevation: 0,
      backgroundColor: ArchiveColors.deepArchive,
      indicatorColor: ArchiveColors.agedBrass.withAlpha(38),
      surfaceTintColor: Colors.transparent,
    ),

    // Chip theme
    chipTheme: ChipThemeData(
      backgroundColor: ArchiveColors.nightParchment,
      selectedColor: ArchiveColors.agedBrass.withAlpha(38),
      disabledColor: ArchiveColors.wornLeather,
      labelStyle: const TextStyle(
        fontFamily: AppTypography.sansFamily,
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: ArchiveColors.creamText,
      ),
      side: const BorderSide(color: ArchiveColors.darkBorder),
      shape: RoundedRectangleBorder(
        borderRadius: Radii.chipRadius,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: Spacing.compact,
        vertical: Spacing.hairline,
      ),
    ),

    // Divider
    dividerTheme: const DividerThemeData(
      color: ArchiveColors.darkBorder,
      thickness: 1,
      space: 1,
    ),

    // List tile
    listTileTheme: const ListTileThemeData(
      contentPadding: EdgeInsets.symmetric(
        horizontal: Spacing.base,
        vertical: Spacing.compact,
      ),
      titleTextStyle: TextStyle(
        fontFamily: AppTypography.sansFamily,
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: ArchiveColors.creamText,
      ),
      subtitleTextStyle: TextStyle(
        fontFamily: AppTypography.sansFamily,
        fontSize: 14,
        color: ArchiveColors.fadedText,
      ),
    ),

    // Dialog
    dialogTheme: DialogThemeData(
      backgroundColor: ArchiveColors.nightParchment,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: Radii.cardRadius,
      ),
      titleTextStyle: const TextStyle(
        fontFamily: AppTypography.serifFamily,
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: ArchiveColors.creamText,
      ),
      contentTextStyle: const TextStyle(
        fontFamily: AppTypography.sansFamily,
        fontSize: 14,
        color: ArchiveColors.creamText,
      ),
    ),

    // Bottom sheet
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: ArchiveColors.nightParchment,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
      showDragHandle: true,
      dragHandleColor: ArchiveColors.darkBorder,
      dragHandleSize: Size(40, 4),
    ),

    // Tab bar
    tabBarTheme: TabBarThemeData(
      labelColor: ArchiveColors.agedBrass,
      unselectedLabelColor: ArchiveColors.fadedText,
      indicatorColor: ArchiveColors.agedBrass,
      indicatorSize: TabBarIndicatorSize.label,
      labelStyle: const TextStyle(
        fontFamily: AppTypography.sansFamily,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      unselectedLabelStyle: const TextStyle(
        fontFamily: AppTypography.sansFamily,
        fontSize: 14,
        fontWeight: FontWeight.w400,
      ),
    ),

    // Icon theme
    iconTheme: const IconThemeData(
      color: ArchiveColors.creamText,
      size: 24,
    ),

    // Text theme
    textTheme: _buildTextTheme(Brightness.dark),

    // Tooltip
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: ArchiveColors.creamText,
        borderRadius: Radii.chipRadius,
      ),
      textStyle: const TextStyle(
        fontFamily: AppTypography.sansFamily,
        fontSize: 12,
        color: ArchiveColors.deepArchive,
      ),
    ),

    // Snackbar
    snackBarTheme: SnackBarThemeData(
      backgroundColor: ArchiveColors.creamText,
      contentTextStyle: const TextStyle(
        fontFamily: AppTypography.sansFamily,
        fontSize: 14,
        color: ArchiveColors.deepArchive,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: Radii.cardRadius,
      ),
      behavior: SnackBarBehavior.floating,
    ),
  );

  /// Build the text theme for the given brightness using Google Fonts
  static TextTheme _buildTextTheme(Brightness brightness) {
    final color = brightness == Brightness.light
        ? ArchiveColors.vaultBlack
        : ArchiveColors.creamText;
    final mutedColor = brightness == Brightness.light
        ? ArchiveColors.vaultBlack.withAlpha(153)
        : ArchiveColors.fadedText;

    return TextTheme(
      // Display styles - Source Serif 4 for editorial elegance
      displayLarge: GoogleFonts.sourceSerif4(
        fontSize: 57,
        fontWeight: FontWeight.w600,
        height: 1.12,
        letterSpacing: -0.25,
        color: color,
      ),
      displayMedium: GoogleFonts.sourceSerif4(
        fontSize: 45,
        fontWeight: FontWeight.w600,
        height: 1.16,
        letterSpacing: 0,
        color: color,
      ),
      displaySmall: GoogleFonts.sourceSerif4(
        fontSize: 36,
        fontWeight: FontWeight.w600,
        height: 1.22,
        letterSpacing: 0,
        color: color,
      ),
      // Headlines - Source Serif 4
      headlineLarge: GoogleFonts.sourceSerif4(
        fontSize: 32,
        fontWeight: FontWeight.w600,
        height: 1.25,
        letterSpacing: -0.5,
        color: color,
      ),
      headlineMedium: GoogleFonts.sourceSerif4(
        fontSize: 28,
        fontWeight: FontWeight.w600,
        height: 1.29,
        letterSpacing: -0.3,
        color: color,
      ),
      headlineSmall: GoogleFonts.sourceSerif4(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        height: 1.33,
        letterSpacing: -0.2,
        color: color,
      ),
      // Titles - Source Serif 4 for large, DM Sans for medium/small
      titleLarge: GoogleFonts.sourceSerif4(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        height: 1.27,
        letterSpacing: -0.1,
        color: color,
      ),
      titleMedium: GoogleFonts.dmSans(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        height: 1.5,
        letterSpacing: 0.15,
        color: color,
      ),
      titleSmall: GoogleFonts.dmSans(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        height: 1.43,
        letterSpacing: 0.1,
        color: color,
      ),
      // Body text - DM Sans for excellent readability
      bodyLarge: GoogleFonts.dmSans(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.5,
        letterSpacing: 0.15,
        color: color,
      ),
      bodyMedium: GoogleFonts.dmSans(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.43,
        letterSpacing: 0.25,
        color: color,
      ),
      bodySmall: GoogleFonts.dmSans(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 1.33,
        letterSpacing: 0.4,
        color: mutedColor,
      ),
      // Labels - DM Sans
      labelLarge: GoogleFonts.dmSans(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        height: 1.43,
        letterSpacing: 0.1,
        color: color,
      ),
      labelMedium: GoogleFonts.dmSans(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        height: 1.33,
        letterSpacing: 0.5,
        color: color,
      ),
      labelSmall: GoogleFonts.dmSans(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        height: 1.45,
        letterSpacing: 0.5,
        color: mutedColor,
      ),
    );
  }
}
