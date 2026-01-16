// Golden tests for capturing screenshots
//
// Run with: flutter test --update-goldens test/golden/screenshot_test.dart
// This will generate/update the golden images in test/goldens/
//
// After generating, copy the images to screenshots/ folder for DevPost submission.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golden_toolkit/golden_toolkit.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:vaultnbinder/core/theme/design_tokens.dart';
import 'package:vaultnbinder/features/cards/domain/entities/card_entity.dart';
import 'package:vaultnbinder/features/binder/domain/entities/record_entity.dart';

import '../helpers/mock_data.dart';

// =============================================================================
// TEST THEME - Uses system fonts instead of Google Fonts for golden tests
// =============================================================================

/// Test theme that mimics Heritage Archive but uses system fonts
class TestTheme {
  static final light = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    fontFamily: 'Roboto', // System font
    colorScheme: const ColorScheme.light(
      primary: ArchiveColors.brass,
      onPrimary: ArchiveColors.vaultBlack,
      secondary: ArchiveColors.inkBlue,
      surface: ArchiveColors.archiveCream,
      onSurface: ArchiveColors.vaultBlack,
      error: ArchiveColors.archiveRed,
    ),
    scaffoldBackgroundColor: ArchiveColors.archiveCream,
    appBarTheme: const AppBarTheme(
      backgroundColor: ArchiveColors.archiveCream,
      foregroundColor: ArchiveColors.vaultBlack,
      elevation: 0,
    ),
    cardTheme: CardThemeData(
      color: ArchiveColors.parchment,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: ArchiveColors.warmBorder),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: ArchiveColors.parchment,
      side: const BorderSide(color: ArchiveColors.warmBorder),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: ArchiveColors.vaultBlack,
      foregroundColor: ArchiveColors.brass,
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: ArchiveColors.archiveCream,
      selectedItemColor: ArchiveColors.brass,
      unselectedItemColor: Colors.grey,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: ArchiveColors.parchment,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: ArchiveColors.brass,
        foregroundColor: ArchiveColors.vaultBlack,
      ),
    ),
  );

  static final dark = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    fontFamily: 'Roboto',
    colorScheme: const ColorScheme.dark(
      primary: ArchiveColors.agedBrass,
      onPrimary: ArchiveColors.deepArchive,
      secondary: Color(0xFF8BA5C2),
      surface: ArchiveColors.deepArchive,
      onSurface: ArchiveColors.creamText,
    ),
    scaffoldBackgroundColor: ArchiveColors.deepArchive,
    appBarTheme: const AppBarTheme(
      backgroundColor: ArchiveColors.deepArchive,
      foregroundColor: ArchiveColors.creamText,
      elevation: 0,
    ),
    cardTheme: CardThemeData(
      color: ArchiveColors.nightParchment,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: ArchiveColors.darkBorder),
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: ArchiveColors.creamText,
      foregroundColor: ArchiveColors.deepArchive,
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: ArchiveColors.deepArchive,
      selectedItemColor: ArchiveColors.agedBrass,
      unselectedItemColor: ArchiveColors.fadedText,
    ),
  );
}

void main() {
  group('VaultNBinder Screenshots', () {
    // ==========================================================================
    // 1. VAULT UNLOCK SCREEN
    // ==========================================================================
    testGoldens('01_vault_unlock - Vault unlock screen', (tester) async {
      await tester.pumpWidgetBuilder(
        _VaultUnlockMock(),
        surfaceSize: const Size(390, 844),
      );

      await screenMatchesGolden(tester, '01_vault_unlock');
    });

    // ==========================================================================
    // 2. CANVAS SCREEN
    // ==========================================================================
    testGoldens('02_canvas_overview - Canvas with cards', (tester) async {
      await tester.pumpWidgetBuilder(
        _CanvasMock(),
        surfaceSize: const Size(390, 844),
      );

      await screenMatchesGolden(tester, '02_canvas_overview');
    });

    // ==========================================================================
    // 3. QUICK CAPTURE SHEET
    // ==========================================================================
    testGoldens('03_quick_capture - Quick capture bottom sheet', (tester) async {
      await tester.pumpWidgetBuilder(
        _QuickCaptureMock(),
        surfaceSize: const Size(390, 844),
      );

      await screenMatchesGolden(tester, '03_quick_capture');
    });

    // ==========================================================================
    // 4. BINDER SCREEN
    // ==========================================================================
    testGoldens('04_binder_categories - Binder with categories', (tester) async {
      await tester.pumpWidgetBuilder(
        _BinderMock(),
        surfaceSize: const Size(390, 844),
      );

      await screenMatchesGolden(tester, '04_binder_categories');
    });

    // ==========================================================================
    // 5. RECORD DETAIL
    // ==========================================================================
    testGoldens('05_record_detail - Record detail view', (tester) async {
      await tester.pumpWidgetBuilder(
        _RecordDetailMock(),
        surfaceSize: const Size(390, 844),
      );

      await screenMatchesGolden(tester, '05_record_detail');
    });

    // ==========================================================================
    // 6. LIFE LOG
    // ==========================================================================
    testGoldens('06_life_log - Life Log timeline', (tester) async {
      await tester.pumpWidgetBuilder(
        _LifeLogMock(),
        surfaceSize: const Size(390, 844),
      );

      await screenMatchesGolden(tester, '06_life_log');
    });

    // ==========================================================================
    // 7. AI ASSISTANT
    // ==========================================================================
    testGoldens('07_ai_assistant - AI Assistant chat', (tester) async {
      await tester.pumpWidgetBuilder(
        _AIAssistantMock(),
        surfaceSize: const Size(390, 844),
      );

      await screenMatchesGolden(tester, '07_ai_assistant');
    });

    // ==========================================================================
    // 8. SETTINGS
    // ==========================================================================
    testGoldens('08_settings - Settings screen', (tester) async {
      await tester.pumpWidgetBuilder(
        _SettingsMock(),
        surfaceSize: const Size(390, 844),
      );

      await screenMatchesGolden(tester, '08_settings');
    });

    // ==========================================================================
    // DARK MODE VARIANTS
    // ==========================================================================
    testGoldens('02_canvas_overview_dark - Canvas dark mode', (tester) async {
      await tester.pumpWidgetBuilder(
        _CanvasMock(darkMode: true),
        surfaceSize: const Size(390, 844),
      );

      await screenMatchesGolden(tester, '02_canvas_overview_dark');
    });

    testGoldens('04_binder_categories_dark - Binder dark mode', (tester) async {
      await tester.pumpWidgetBuilder(
        _BinderMock(darkMode: true),
        surfaceSize: const Size(390, 844),
      );

      await screenMatchesGolden(tester, '04_binder_categories_dark');
    });
  });
}

// =============================================================================
// MOCK SCREEN WIDGETS
// =============================================================================

/// Mock Vault Unlock Screen
class _VaultUnlockMock extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: TestTheme.light,
      home: Scaffold(
        backgroundColor: ArchiveColors.archiveCream,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(Spacing.comfortable),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(),
                // Logo/Icon
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: ArchiveColors.vaultBlack,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(
                    Icons.lock_outline,
                    size: 40,
                    color: ArchiveColors.brass,
                  ),
                ),
                const SizedBox(height: Spacing.comfortable),
                Text(
                  'VaultNBinder',
                  style: TextStyle(
                    
                    fontSize: 28,
                    fontWeight: FontWeight.w600,
                    color: ArchiveColors.vaultBlack,
                  ),
                ),
                const SizedBox(height: Spacing.compact),
                Text(
                  'Your Encrypted Life Butler',
                  style: TextStyle(
                    
                    fontSize: 14,
                    color: ArchiveColors.vaultBlack.withOpacity(0.6),
                  ),
                ),
                const SizedBox(height: Spacing.dramatic),
                // Passcode input
                Text(
                  'Enter Passcode',
                  style: TextStyle(
                    
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: ArchiveColors.vaultBlack,
                  ),
                ),
                const SizedBox(height: Spacing.base),
                // Passcode dots
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(6, (index) {
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: index < 3
                            ? ArchiveColors.brass
                            : ArchiveColors.warmBorder,
                      ),
                    );
                  }),
                ),
                const Spacer(),
                // Biometrics button
                TextButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.fingerprint, size: 24),
                  label: const Text('Use Biometrics'),
                ),
                const SizedBox(height: Spacing.base),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Mock Canvas Screen
class _CanvasMock extends StatelessWidget {
  final bool darkMode;
  const _CanvasMock({this.darkMode = false});

  @override
  Widget build(BuildContext context) {
    final theme = darkMode ? TestTheme.dark : TestTheme.light;
    final bgColor =
        darkMode ? ArchiveColors.deepArchive : ArchiveColors.archiveCream;
    final textColor =
        darkMode ? ArchiveColors.creamText : ArchiveColors.vaultBlack;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: theme,
      home: Scaffold(
        backgroundColor: bgColor,
        appBar: AppBar(
          title: Text('Canvas', style: TextStyle(color: textColor)),
          actions: [
            IconButton(
              icon: Icon(Icons.smart_toy_outlined, color: textColor),
              onPressed: () {},
            ),
          ],
        ),
        body: Stack(
          children: [
            // Grid pattern background
            CustomPaint(
              size: const Size(390, 700),
              painter: _GridPainter(darkMode: darkMode),
            ),
            // Cards
            ...mockCardsWithPositions.map((cwp) => Positioned(
                  left: cwp.position.x,
                  top: cwp.position.y,
                  child: _CanvasCardWidget(
                    card: cwp.card,
                    width: cwp.position.width,
                    darkMode: darkMode,
                  ),
                )),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () {},
          child: const Icon(Icons.add),
        ),
        bottomNavigationBar: _MockBottomNav(selectedIndex: 0, darkMode: darkMode),
      ),
    );
  }
}

/// Canvas card widget
class _CanvasCardWidget extends StatelessWidget {
  final CardModel card;
  final double width;
  final bool darkMode;

  const _CanvasCardWidget({
    required this.card,
    required this.width,
    this.darkMode = false,
  });

  @override
  Widget build(BuildContext context) {
    final cardColor =
        darkMode ? ArchiveColors.nightParchment : ArchiveColors.parchment;
    final textColor =
        darkMode ? ArchiveColors.creamText : ArchiveColors.vaultBlack;
    final borderColor =
        darkMode ? ArchiveColors.darkBorder : ArchiveColors.warmBorder;

    IconData icon;
    switch (card.cardType) {
      case CardType.text:
        icon = Icons.article_outlined;
        break;
      case CardType.checklist:
        icon = Icons.checklist;
        break;
      case CardType.photo:
        icon = Icons.photo_outlined;
        break;
      case CardType.voiceMemo:
        icon = Icons.mic_outlined;
        break;
      case CardType.sketch:
        icon = Icons.draw_outlined;
        break;
    }

    return Container(
      width: width,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: textColor.withOpacity(0.5)),
              const SizedBox(width: 4),
              Text(
                card.cardType.displayName,
                style: TextStyle(
                  
                  fontSize: 10,
                  color: textColor.withOpacity(0.5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            card.preview,
            style: TextStyle(
              
              fontSize: 13,
              color: textColor,
              height: 1.4,
            ),
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

/// Grid painter for canvas background
class _GridPainter extends CustomPainter {
  final bool darkMode;
  _GridPainter({this.darkMode = false});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = (darkMode ? ArchiveColors.darkBorder : ArchiveColors.warmBorder)
          .withOpacity(0.3)
      ..strokeWidth = 1;

    const gridSize = 40.0;
    for (double x = 0; x < size.width; x += gridSize) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += gridSize) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Mock Quick Capture Sheet
class _QuickCaptureMock extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: TestTheme.light,
      home: Scaffold(
        backgroundColor: ArchiveColors.archiveCream.withOpacity(0.5),
        body: Stack(
          children: [
            // Dimmed background simulating the canvas
            Container(
              color: ArchiveColors.vaultBlack.withOpacity(0.3),
            ),
            // Bottom sheet
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                decoration: const BoxDecoration(
                  color: ArchiveColors.archiveCream,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
                padding: const EdgeInsets.all(Spacing.comfortable),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: ArchiveColors.warmBorder,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: Spacing.comfortable),
                    Text(
                      'Quick Capture',
                      style: TextStyle(
                        
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: Spacing.comfortable),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _CaptureOption(Icons.article_outlined, 'Text'),
                        _CaptureOption(Icons.checklist, 'Checklist'),
                        _CaptureOption(Icons.mic_outlined, 'Voice'),
                        _CaptureOption(Icons.photo_camera_outlined, 'Photo'),
                      ],
                    ),
                    const SizedBox(height: Spacing.base),
                    TextField(
                      decoration: InputDecoration(
                        hintText: 'Start typing or tap an option...',
                        filled: true,
                        fillColor: ArchiveColors.parchment,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      maxLines: 3,
                    ),
                    const SizedBox(height: Spacing.base),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () {},
                        child: const Text('Capture'),
                      ),
                    ),
                    const SizedBox(height: Spacing.base),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CaptureOption extends StatelessWidget {
  final IconData icon;
  final String label;
  const _CaptureOption(this.icon, this.label);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: ArchiveColors.parchment,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: ArchiveColors.warmBorder),
          ),
          child: Icon(icon, color: ArchiveColors.brass),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            
            fontSize: 12,
            color: ArchiveColors.vaultBlack.withOpacity(0.7),
          ),
        ),
      ],
    );
  }
}

/// Mock Binder Screen
class _BinderMock extends StatelessWidget {
  final bool darkMode;
  const _BinderMock({this.darkMode = false});

  @override
  Widget build(BuildContext context) {
    final theme = darkMode ? TestTheme.dark : TestTheme.light;
    final bgColor =
        darkMode ? ArchiveColors.deepArchive : ArchiveColors.archiveCream;
    final textColor =
        darkMode ? ArchiveColors.creamText : ArchiveColors.vaultBlack;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: theme,
      home: Scaffold(
        backgroundColor: bgColor,
        appBar: AppBar(
          title: Text('Binder', style: TextStyle(color: textColor)),
          actions: [
            IconButton(
              icon: Icon(Icons.search, color: textColor),
              onPressed: () {},
            ),
          ],
        ),
        body: Column(
          children: [
            // Category chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: Spacing.base,
                vertical: Spacing.compact,
              ),
              child: Row(
                children: [
                  _CategoryChip('All', 11, true, darkMode),
                  _CategoryChip('Assets', 2, false, darkMode, RecordTypeColors.asset),
                  _CategoryChip('Coverage', 2, false, darkMode, RecordTypeColors.coverage),
                  _CategoryChip('Contacts', 2, false, darkMode, RecordTypeColors.contact),
                  _CategoryChip('Medical', 1, false, darkMode, RecordTypeColors.medical),
                  _CategoryChip('Credentials', 2, false, darkMode, RecordTypeColors.credential),
                ],
              ),
            ),
            // Record list
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(Spacing.base),
                itemCount: mockRecords.length,
                itemBuilder: (context, index) {
                  final record = mockRecords[index];
                  return _RecordTile(record: record, darkMode: darkMode);
                },
              ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () {},
          child: const Icon(Icons.add),
        ),
        bottomNavigationBar: _MockBottomNav(selectedIndex: 1, darkMode: darkMode),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final int count;
  final bool selected;
  final bool darkMode;
  final Color? color;

  const _CategoryChip(this.label, this.count, this.selected, this.darkMode,
      [this.color]);

  @override
  Widget build(BuildContext context) {
    final chipColor = selected
        ? (darkMode ? ArchiveColors.agedBrass : ArchiveColors.brass)
        : (color ?? (darkMode ? ArchiveColors.fadedText : ArchiveColors.vaultBlack));

    return Container(
      margin: const EdgeInsets.only(right: 8),
      child: Chip(
        label: Text(
          '$label ($count)',
          style: TextStyle(
            
            fontSize: 12,
            color: selected
                ? (darkMode ? ArchiveColors.deepArchive : ArchiveColors.vaultBlack)
                : chipColor,
          ),
        ),
        backgroundColor: selected
            ? chipColor.withOpacity(0.2)
            : (darkMode ? ArchiveColors.nightParchment : ArchiveColors.parchment),
        side: BorderSide(
          color: selected ? chipColor : (darkMode ? ArchiveColors.darkBorder : ArchiveColors.warmBorder),
        ),
      ),
    );
  }
}

class _RecordTile extends StatelessWidget {
  final RecordModel record;
  final bool darkMode;

  const _RecordTile({required this.record, this.darkMode = false});

  @override
  Widget build(BuildContext context) {
    final cardColor =
        darkMode ? ArchiveColors.nightParchment : ArchiveColors.parchment;
    final textColor =
        darkMode ? ArchiveColors.creamText : ArchiveColors.vaultBlack;
    final subtitleColor =
        darkMode ? ArchiveColors.fadedText : ArchiveColors.vaultBlack.withOpacity(0.6);

    Color typeColor;
    IconData typeIcon;
    switch (record.recordType) {
      case RecordType.asset:
        typeColor = RecordTypeColors.asset;
        typeIcon = Icons.account_balance;
        break;
      case RecordType.liability:
        typeColor = RecordTypeColors.liability;
        typeIcon = Icons.credit_card;
        break;
      case RecordType.coverage:
        typeColor = RecordTypeColors.coverage;
        typeIcon = Icons.shield_outlined;
        break;
      case RecordType.contact:
        typeColor = RecordTypeColors.contact;
        typeIcon = Icons.person_outline;
        break;
      case RecordType.medical:
        typeColor = RecordTypeColors.medical;
        typeIcon = Icons.medical_services_outlined;
        break;
      case RecordType.credential:
        typeColor = RecordTypeColors.credential;
        typeIcon = Icons.key_outlined;
        break;
      case RecordType.document:
        typeColor = RecordTypeColors.document;
        typeIcon = Icons.description_outlined;
        break;
      case RecordType.custom:
        typeColor = ArchiveColors.brass;
        typeIcon = Icons.folder_outlined;
        break;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: Spacing.compact),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: darkMode ? ArchiveColors.darkBorder : ArchiveColors.warmBorder,
        ),
      ),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: typeColor.withOpacity(0.15),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(typeIcon, color: typeColor, size: 20),
        ),
        title: Text(
          record.label,
          style: TextStyle(
            
            fontWeight: FontWeight.w500,
            color: textColor,
          ),
        ),
        subtitle: Text(
          record.recordType.displayName,
          style: TextStyle(
            
            fontSize: 12,
            color: subtitleColor,
          ),
        ),
        trailing: Icon(
          Icons.chevron_right,
          color: subtitleColor,
        ),
      ),
    );
  }
}

/// Mock Record Detail Screen
class _RecordDetailMock extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final record = mockRecords[2]; // Health Insurance

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: TestTheme.light,
      home: Scaffold(
        backgroundColor: ArchiveColors.archiveCream,
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {},
          ),
          title: const Text('Coverage'),
          actions: [
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () {},
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(Spacing.base),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(Spacing.base),
                decoration: BoxDecoration(
                  color: RecordTypeColors.coverage.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: RecordTypeColors.coverage.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.shield_outlined,
                        color: RecordTypeColors.coverage,
                      ),
                    ),
                    const SizedBox(width: Spacing.base),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            record.label,
                            style: const TextStyle(
                              
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            'Health Insurance',
                            style: TextStyle(
                              
                              fontSize: 14,
                              color: ArchiveColors.vaultBlack.withOpacity(0.6),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Spacing.comfortable),
              // Fields
              _DetailField('Provider', 'Blue Cross Blue Shield'),
              _DetailField('Policy Number', 'BCBS-2024-78521'),
              _DetailField('Premium', '\$450.00 / month'),
              _DetailField('Deductible', '\$1,500.00'),
              _DetailField('Effective Date', 'Jan 1, 2025'),
              _DetailField('Expiration Date', 'Dec 31, 2025'),
              const SizedBox(height: Spacing.base),
              // Notes
              Text(
                'Notes',
                style: TextStyle(
                  
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: ArchiveColors.vaultBlack.withOpacity(0.5),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Family plan - covers dental and vision',
                style: const TextStyle(
                  
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailField extends StatelessWidget {
  final String label;
  final String value;
  const _DetailField(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.base),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: ArchiveColors.vaultBlack.withOpacity(0.5),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}

/// Mock Life Log Screen
class _LifeLogMock extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: TestTheme.light,
      home: Scaffold(
        backgroundColor: ArchiveColors.archiveCream,
        appBar: AppBar(
          title: const Text('Life Log'),
          actions: [
            IconButton(
              icon: const Icon(Icons.calendar_today),
              onPressed: () {},
            ),
          ],
        ),
        body: Column(
          children: [
            // Month header
            Container(
              padding: const EdgeInsets.all(Spacing.base),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left),
                    onPressed: () {},
                  ),
                  Text(
                    'January 2026',
                    style: TextStyle(
                      
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right),
                    onPressed: () {},
                  ),
                ],
              ),
            ),
            // Mini calendar
            _MiniCalendar(),
            const Divider(),
            // Entries list
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(Spacing.base),
                itemCount: mockLoggedCards.length,
                itemBuilder: (context, index) {
                  final card = mockLoggedCards[index];
                  return _LifeLogEntryTile(card: card);
                },
              ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () {},
          child: const Icon(Icons.add),
        ),
        bottomNavigationBar: _MockBottomNav(selectedIndex: 2, darkMode: false),
      ),
    );
  }
}

class _MiniCalendar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final daysWithEntries = {5, 10, 12, 14, 16};

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Spacing.base),
      child: Column(
        children: [
          // Day headers
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: ['S', 'M', 'T', 'W', 'T', 'F', 'S']
                .map((d) => SizedBox(
                      width: 40,
                      child: Text(
                        d,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: ArchiveColors.vaultBlack.withOpacity(0.5),
                        ),
                      ),
                    ))
                .toList(),
          ),
          const SizedBox(height: 8),
          // First week of January 2026 starts on Wednesday
          // Generate first two weeks
          ...List.generate(3, (weekIndex) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: List.generate(7, (dayIndex) {
                  final dayNumber = weekIndex * 7 + dayIndex - 2; // Adjust for Wed start
                  if (dayNumber < 1 || dayNumber > 31) {
                    return const SizedBox(width: 40, height: 36);
                  }
                  final hasEntry = daysWithEntries.contains(dayNumber);
                  final isToday = dayNumber == 16;

                  return Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: isToday
                          ? ArchiveColors.brass
                          : hasEntry
                              ? ArchiveColors.brass.withOpacity(0.1)
                              : null,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '$dayNumber',
                            style: TextStyle(
                              
                              fontSize: 14,
                              fontWeight: isToday ? FontWeight.w600 : FontWeight.w400,
                              color: isToday
                                  ? ArchiveColors.vaultBlack
                                  : ArchiveColors.vaultBlack,
                            ),
                          ),
                          if (hasEntry && !isToday)
                            Container(
                              width: 4,
                              height: 4,
                              decoration: const BoxDecoration(
                                color: ArchiveColors.brass,
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _LifeLogEntryTile extends StatelessWidget {
  final CardModel card;
  const _LifeLogEntryTile({required this.card});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: Spacing.compact),
      padding: const EdgeInsets.all(Spacing.base),
      decoration: BoxDecoration(
        color: ArchiveColors.parchment,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ArchiveColors.warmBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (card.mood != null) ...[
                Text(
                  card.mood!.emoji,
                  style: const TextStyle(fontSize: 20),
                ),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: Text(
                  card.displayTitle,
                  style: const TextStyle(
                    
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              if (card.logCategory != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: ArchiveColors.brass.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    card.logCategory!.displayName,
                    style: TextStyle(
                      
                      fontSize: 10,
                      color: ArchiveColors.brass,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            card.content,
            style: TextStyle(
              
              fontSize: 14,
              color: ArchiveColors.vaultBlack.withOpacity(0.8),
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          if (card.hasLocation || card.hasTags) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                if (card.hasLocation) ...[
                  Icon(
                    Icons.location_on_outlined,
                    size: 14,
                    color: ArchiveColors.vaultBlack.withOpacity(0.5),
                  ),
                  const SizedBox(width: 2),
                  Text(
                    card.location!,
                    style: TextStyle(
                      
                      fontSize: 12,
                      color: ArchiveColors.vaultBlack.withOpacity(0.5),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                ...card.tags.take(2).map((tag) => Container(
                      margin: const EdgeInsets.only(right: 4),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: ArchiveColors.warmBorder,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        '#$tag',
                        style: TextStyle(
                          
                          fontSize: 10,
                          color: ArchiveColors.vaultBlack.withOpacity(0.6),
                        ),
                      ),
                    )),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Mock AI Assistant Screen
class _AIAssistantMock extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: TestTheme.light,
      home: Scaffold(
        backgroundColor: ArchiveColors.archiveCream,
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {},
          ),
          title: const Text('AI Assistant'),
          actions: [
            Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'On-device',
                    style: TextStyle(
                      
                      fontSize: 10,
                      color: Colors.green.shade700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(Spacing.base),
                children: [
                  // User message
                  _ChatBubble(
                    message: mockAIChatMessages[0].content,
                    isUser: true,
                  ),
                  const SizedBox(height: Spacing.base),
                  // AI response
                  _ChatBubble(
                    message: mockAIChatMessages[1].content,
                    isUser: false,
                  ),
                ],
              ),
            ),
            // Input field
            Container(
              padding: const EdgeInsets.all(Spacing.base),
              decoration: BoxDecoration(
                color: ArchiveColors.archiveCream,
                border: Border(
                  top: BorderSide(color: ArchiveColors.warmBorder),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: 'Ask me anything about your vault...',
                        filled: true,
                        fillColor: ArchiveColors.parchment,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: ArchiveColors.brass,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: const Icon(
                        Icons.send,
                        color: ArchiveColors.vaultBlack,
                      ),
                      onPressed: () {},
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  final String message;
  final bool isUser;
  const _ChatBubble({required this.message, required this.isUser});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 300),
        padding: const EdgeInsets.all(Spacing.base),
        decoration: BoxDecoration(
          color: isUser ? ArchiveColors.brass.withOpacity(0.1) : ArchiveColors.parchment,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isUser ? 16 : 4),
            bottomRight: Radius.circular(isUser ? 4 : 16),
          ),
          border: Border.all(
            color: isUser
                ? ArchiveColors.brass.withOpacity(0.3)
                : ArchiveColors.warmBorder,
          ),
        ),
        child: Text(
          message,
          style: const TextStyle(
            
            fontSize: 14,
            height: 1.4,
          ),
        ),
      ),
    );
  }
}

/// Mock Settings Screen
class _SettingsMock extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: TestTheme.light,
      home: Scaffold(
        backgroundColor: ArchiveColors.archiveCream,
        appBar: AppBar(
          title: const Text('Settings'),
        ),
        body: ListView(
          children: [
            _SettingsSection(
              title: 'Security',
              children: [
                _SettingsTile(
                  icon: Icons.lock_clock_outlined,
                  title: 'Auto-lock',
                  subtitle: 'After 5 minutes',
                  trailing: const Icon(Icons.chevron_right),
                ),
                _SettingsTile(
                  icon: Icons.fingerprint,
                  title: 'Biometric Unlock',
                  subtitle: 'Use Face ID or Touch ID',
                  trailing: Switch(
                    value: true,
                    onChanged: (_) {},
                    activeColor: ArchiveColors.brass,
                  ),
                ),
                _SettingsTile(
                  icon: Icons.visibility_off_outlined,
                  title: 'Hide in App Switcher',
                  subtitle: 'Blur content when switching apps',
                  trailing: Switch(
                    value: true,
                    onChanged: (_) {},
                    activeColor: ArchiveColors.brass,
                  ),
                ),
              ],
            ),
            _SettingsSection(
              title: 'Appearance',
              children: [
                _SettingsTile(
                  icon: Icons.palette_outlined,
                  title: 'Theme',
                  subtitle: 'System default',
                  trailing: const Icon(Icons.chevron_right),
                ),
              ],
            ),
            _SettingsSection(
              title: 'Sync',
              children: [
                _SettingsTile(
                  icon: Icons.cloud_outlined,
                  title: 'Cloud Sync',
                  subtitle: 'Last synced: Just now',
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Connected',
                      style: TextStyle(
                        
                        fontSize: 12,
                        color: Colors.green.shade700,
                      ),
                    ),
                  ),
                ),
                _SettingsTile(
                  icon: Icons.devices_outlined,
                  title: 'Linked Devices',
                  subtitle: '2 devices',
                  trailing: const Icon(Icons.chevron_right),
                ),
              ],
            ),
            _SettingsSection(
              title: 'AI Assistant',
              children: [
                _SettingsTile(
                  icon: Icons.smart_toy_outlined,
                  title: 'On-device AI',
                  subtitle: 'Gemma 3 Nano loaded',
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: ArchiveColors.brass.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Ready',
                      style: TextStyle(
                        
                        fontSize: 12,
                        color: ArchiveColors.brass,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            _SettingsSection(
              title: 'Data',
              children: [
                _SettingsTile(
                  icon: Icons.download_outlined,
                  title: 'Export Data',
                  subtitle: 'Create encrypted backup',
                  trailing: const Icon(Icons.chevron_right),
                ),
                _SettingsTile(
                  icon: Icons.delete_outline,
                  title: 'Delete Vault',
                  subtitle: 'Permanently delete all data',
                  trailing: const Icon(Icons.chevron_right),
                  isDestructive: true,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _SettingsSection({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            Spacing.base,
            Spacing.comfortable,
            Spacing.base,
            Spacing.compact,
          ),
          child: Text(
            title,
            style: TextStyle(
              
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: ArchiveColors.vaultBlack.withOpacity(0.5),
              letterSpacing: 0.5,
            ),
          ),
        ),
        ...children,
      ],
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget trailing;
  final bool isDestructive;

  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.trailing,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = isDestructive ? ArchiveColors.archiveRed : ArchiveColors.vaultBlack;

    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: Spacing.base,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: ArchiveColors.parchment,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Icon(icon, color: color.withOpacity(0.7)),
        title: Text(
          title,
          style: TextStyle(
            
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: color,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            
            fontSize: 12,
            color: color.withOpacity(0.6),
          ),
        ),
        trailing: trailing,
      ),
    );
  }
}

/// Mock Bottom Navigation Bar
class _MockBottomNav extends StatelessWidget {
  final int selectedIndex;
  final bool darkMode;

  const _MockBottomNav({
    required this.selectedIndex,
    this.darkMode = false,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor =
        darkMode ? ArchiveColors.deepArchive : ArchiveColors.archiveCream;
    final selectedColor =
        darkMode ? ArchiveColors.agedBrass : ArchiveColors.brass;
    final unselectedColor =
        darkMode ? ArchiveColors.fadedText : ArchiveColors.vaultBlack.withOpacity(0.5);

    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        border: Border(
          top: BorderSide(
            color: darkMode ? ArchiveColors.darkBorder : ArchiveColors.warmBorder,
          ),
        ),
      ),
      child: BottomNavigationBar(
        currentIndex: selectedIndex,
        backgroundColor: bgColor,
        selectedItemColor: selectedColor,
        unselectedItemColor: unselectedColor,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined),
            activeIcon: Icon(Icons.dashboard),
            label: 'Canvas',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.folder_outlined),
            activeIcon: Icon(Icons.folder),
            label: 'Binder',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today_outlined),
            activeIcon: Icon(Icons.calendar_today),
            label: 'Life Log',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings_outlined),
            activeIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
