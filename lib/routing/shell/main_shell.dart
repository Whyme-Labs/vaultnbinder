import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../ai/presentation/providers/ai_providers.dart';
import '../../core/theme/design_tokens.dart';
import '../../features/cards/presentation/widgets/quick_capture_sheet.dart';
import '../../features/life_log/presentation/providers/life_log_providers.dart';
import '../../features/vault/presentation/providers/vault_providers.dart';
import '../routes.dart';

/// Main app shell with modern floating bottom navigation.
/// Heritage Archive design - warm, premium, contemporary.
///
/// Features:
/// - Floating pill-shaped bottom nav
/// - Animated indicator that slides between items
/// - No traditional app bar - screens use large collapsible titles
/// - Context-aware FAB integrated into nav
class MainShell extends ConsumerStatefulWidget {
  final Widget child;

  const MainShell({super.key, required this.child});

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    final isOnLifeLog = location.startsWith(Routes.lifeLog);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currentIndex = _getIndex(location);

    // Set system UI overlay style
    final systemStyle = isDark
        ? SystemUiOverlayStyle.light.copyWith(
            systemNavigationBarColor: Colors.transparent,
          )
        : SystemUiOverlayStyle.dark.copyWith(
            systemNavigationBarColor: Colors.transparent,
          );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: systemStyle,
      child: Scaffold(
        extendBody: true,
        body: widget.child,
        bottomNavigationBar: _FloatingBottomNav(
          currentIndex: currentIndex,
          isLifeLog: isOnLifeLog,
          isDark: isDark,
          onTap: (index) => _navigateTo(context, index),
          onFabPressed: () => _onFabPressed(context, ref, isOnLifeLog),
        ),
      ),
    );
  }

  int _getIndex(String location) {
    if (location.startsWith(Routes.canvas)) return 0;
    if (location.startsWith(Routes.binder)) return 1;
    if (location.startsWith(Routes.lifeLog)) return 2;
    if (location.startsWith(Routes.filingTray)) return 3;
    return 0;
  }

  void _navigateTo(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go(Routes.canvas);
        break;
      case 1:
        context.go(Routes.binder);
        break;
      case 2:
        context.go(Routes.lifeLog);
        break;
      case 3:
        context.go(Routes.filingTray);
        break;
    }
  }

  void _onFabPressed(BuildContext context, WidgetRef ref, bool isOnLifeLog) {
    if (isOnLifeLog) {
      final selectedDate = ref.read(selectedDateProvider);
      context.push(
        Routes.newCard,
        extra: {
          'lifeLog': true,
          'date': selectedDate,
        },
      );
    } else {
      showQuickCaptureSheet(context);
    }
  }
}

/// Modern floating bottom navigation bar.
class _FloatingBottomNav extends StatelessWidget {
  final int currentIndex;
  final bool isLifeLog;
  final bool isDark;
  final ValueChanged<int> onTap;
  final VoidCallback onFabPressed;

  const _FloatingBottomNav({
    required this.currentIndex,
    required this.isLifeLog,
    required this.isDark,
    required this.onTap,
    required this.onFabPressed,
  });

  @override
  Widget build(BuildContext context) {
    final backgroundColor = isDark
        ? ArchiveColors.nightParchment.withAlpha(245)
        : ArchiveColors.archiveCream.withAlpha(250);
    final borderColor = isDark
        ? ArchiveColors.darkBorder.withAlpha(180)
        : ArchiveColors.warmBorder;

    return SafeArea(
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: Row(
          children: [
            // Main nav bar
            Expanded(
              child: Container(
                height: 64,
                decoration: BoxDecoration(
                  color: backgroundColor,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: borderColor, width: 1),
                  boxShadow: [
                    BoxShadow(
                      color: isDark
                          ? Colors.black.withAlpha(80)
                          : ArchiveColors.vaultBlack.withAlpha(20),
                      blurRadius: 20,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _NavItem(
                        icon: PhosphorIconsRegular.squaresFour,
                        activeIcon: PhosphorIconsFill.squaresFour,
                        label: 'Canvas',
                        isActive: currentIndex == 0,
                        isDark: isDark,
                        onTap: () => onTap(0),
                      ),
                      _NavItem(
                        icon: PhosphorIconsRegular.folder,
                        activeIcon: PhosphorIconsFill.folder,
                        label: 'Binder',
                        isActive: currentIndex == 1,
                        isDark: isDark,
                        onTap: () => onTap(1),
                      ),
                      _NavItem(
                        icon: PhosphorIconsRegular.calendarDots,
                        activeIcon: PhosphorIconsFill.calendarDots,
                        label: 'Life Log',
                        isActive: currentIndex == 2,
                        isDark: isDark,
                        onTap: () => onTap(2),
                      ),
                      _NavItem(
                        icon: PhosphorIconsRegular.tray,
                        activeIcon: PhosphorIconsFill.tray,
                        label: 'Filing',
                        isActive: currentIndex == 3,
                        isDark: isDark,
                        onTap: () => onTap(3),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            // FAB
            _ModernFAB(
              isLifeLog: isLifeLog,
              isDark: isDark,
              onPressed: onFabPressed,
            ),
          ],
        ),
      ),
    );
  }
}

/// Individual navigation item with pill indicator.
class _NavItem extends StatelessWidget {
  final PhosphorIconData icon;
  final PhosphorIconData activeIcon;
  final String label;
  final bool isActive;
  final bool isDark;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.isActive,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = isDark ? ArchiveColors.agedBrass : ArchiveColors.brass;
    final inactiveColor = isDark
        ? ArchiveColors.fadedText
        : ArchiveColors.vaultBlack.withAlpha(140);
    final pillColor = activeColor.withAlpha(25);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: AppDurations.quick,
        curve: AppCurves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? pillColor : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedSwitcher(
              duration: AppDurations.quick,
              child: PhosphorIcon(
                isActive ? activeIcon : icon,
                key: ValueKey(isActive),
                size: 22,
                color: isActive ? activeColor : inactiveColor,
              ),
            ),
            const SizedBox(height: 4),
            AnimatedDefaultTextStyle(
              duration: AppDurations.quick,
              style: AppTypography.sans(
                fontSize: 10,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                color: isActive ? activeColor : inactiveColor,
                letterSpacing: 0.2,
              ),
              child: Text(label),
            ),
          ],
        ),
      ),
    );
  }
}

/// Modern floating action button.
class _ModernFAB extends StatelessWidget {
  final bool isLifeLog;
  final bool isDark;
  final VoidCallback onPressed;

  const _ModernFAB({
    required this.isLifeLog,
    required this.isDark,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final backgroundColor = isDark ? ArchiveColors.agedBrass : ArchiveColors.brass;
    final iconColor = ArchiveColors.vaultBlack;

    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: backgroundColor.withAlpha(80),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Center(
          child: PhosphorIcon(
            PhosphorIconsBold.plus,
            size: 24,
            color: iconColor,
          ),
        ),
      ),
    );
  }
}

/// Large collapsible header for main screens.
/// Use this instead of traditional AppBar.
class ArchiveHeader extends ConsumerWidget {
  final String title;
  final String? subtitle;
  final List<Widget>? actions;
  final Widget? leading;
  final bool showLockButton;
  final bool showSettingsButton;
  final bool showAIButton;

  const ArchiveHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actions,
    this.leading,
    this.showLockButton = true,
    this.showSettingsButton = true,
    this.showAIButton = true,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? ArchiveColors.creamText : ArchiveColors.vaultBlack;
    final mutedColor = isDark ? ArchiveColors.fadedText : ArchiveColors.vaultBlack.withAlpha(153);
    final brassColor = isDark ? ArchiveColors.agedBrass : ArchiveColors.brass;
    final iconColor = isDark ? ArchiveColors.creamText.withAlpha(178) : ArchiveColors.vaultBlack.withAlpha(178);
    final aiReady = ref.watch(isAIReadyProvider);

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          Spacing.screenPadding,
          Spacing.base,
          Spacing.screenPadding,
          Spacing.base,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (leading != null) ...[
              leading!,
              const SizedBox(width: Spacing.base),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: AppTypography.display(color: textColor),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: AppTypography.bodyMedium(color: mutedColor),
                    ),
                  ],
                ],
              ),
            ),
            if (actions != null) ...actions!,
            if (showAIButton)
              _HeaderIconButton(
                icon: aiReady ? PhosphorIconsFill.robot : PhosphorIconsRegular.robot,
                color: aiReady ? brassColor : iconColor.withAlpha(100),
                onPressed: () => context.push(Routes.aiAssistant),
                tooltip: 'AI Assistant',
              ),
            if (showLockButton)
              _HeaderIconButton(
                icon: PhosphorIconsRegular.lockKey,
                color: iconColor,
                onPressed: () => _showLockDialog(context, ref),
                tooltip: 'Lock Vault',
              ),
            if (showSettingsButton)
              _HeaderIconButton(
                icon: PhosphorIconsRegular.gear,
                color: iconColor,
                onPressed: () => context.push(Routes.settings),
                tooltip: 'Settings',
              ),
          ],
        ),
      ),
    );
  }

  void _showLockDialog(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final brassColor = isDark ? ArchiveColors.agedBrass : ArchiveColors.brass;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            PhosphorIcon(
              PhosphorIconsRegular.lockKey,
              size: 24,
              color: brassColor,
            ),
            const SizedBox(width: 12),
            const Text('Lock Vault?'),
          ],
        ),
        content: const Text('You will need to enter your passcode to unlock.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              ref.read(vaultStateProvider.notifier).lock();
            },
            child: const Text('Lock'),
          ),
        ],
      ),
    );
  }
}

/// Compact icon button for header actions.
class _HeaderIconButton extends StatelessWidget {
  final PhosphorIconData icon;
  final Color color;
  final VoidCallback onPressed;
  final String? tooltip;

  const _HeaderIconButton({
    required this.icon,
    required this.color,
    required this.onPressed,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    final button = GestureDetector(
      onTap: onPressed,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: PhosphorIcon(icon, size: 22, color: color),
      ),
    );

    if (tooltip != null) {
      return Tooltip(message: tooltip!, child: button);
    }
    return button;
  }
}

/// Sliver header for scrollable screens with large title that collapses.
class ArchiveSliverHeader extends ConsumerWidget {
  final String title;
  final String? subtitle;
  final List<Widget>? actions;
  final bool showLockButton;
  final bool showSettingsButton;
  final bool showAIButton;
  final double expandedHeight;

  const ArchiveSliverHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actions,
    this.showLockButton = true,
    this.showSettingsButton = true,
    this.showAIButton = true,
    this.expandedHeight = 100,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = isDark ? ArchiveColors.deepArchive : ArchiveColors.archiveCream;
    final textColor = isDark ? ArchiveColors.creamText : ArchiveColors.vaultBlack;
    final brassColor = isDark ? ArchiveColors.agedBrass : ArchiveColors.brass;
    final iconColor = isDark ? ArchiveColors.creamText.withAlpha(178) : ArchiveColors.vaultBlack.withAlpha(178);
    final aiReady = ref.watch(isAIReadyProvider);

    return SliverAppBar(
      expandedHeight: expandedHeight,
      floating: false,
      pinned: true,
      backgroundColor: backgroundColor,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.only(left: Spacing.screenPadding, bottom: 16),
        title: Text(
          title,
          style: AppTypography.titleLarge(color: textColor),
        ),
        expandedTitleScale: 1.4,
      ),
      actions: [
        if (actions != null) ...actions!,
        if (showAIButton)
          IconButton(
            icon: PhosphorIcon(
              aiReady ? PhosphorIconsFill.robot : PhosphorIconsRegular.robot,
              size: 22,
              color: aiReady ? brassColor : iconColor.withAlpha(100),
            ),
            onPressed: () => context.push(Routes.aiAssistant),
            tooltip: 'AI Assistant',
          ),
        if (showLockButton)
          IconButton(
            icon: PhosphorIcon(PhosphorIconsRegular.lockKey, size: 22, color: iconColor),
            onPressed: () => _showLockDialog(context, ref, brassColor),
            tooltip: 'Lock Vault',
          ),
        if (showSettingsButton)
          IconButton(
            icon: PhosphorIcon(PhosphorIconsRegular.gear, size: 22, color: iconColor),
            onPressed: () => context.push(Routes.settings),
            tooltip: 'Settings',
          ),
        const SizedBox(width: 8),
      ],
    );
  }

  void _showLockDialog(BuildContext context, WidgetRef ref, Color brassColor) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            PhosphorIcon(PhosphorIconsRegular.lockKey, size: 24, color: brassColor),
            const SizedBox(width: 12),
            const Text('Lock Vault?'),
          ],
        ),
        content: const Text('You will need to enter your passcode to unlock.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              ref.read(vaultStateProvider.notifier).lock();
            },
            child: const Text('Lock'),
          ),
        ],
      ),
    );
  }
}

// Keep MainAppBar for backwards compatibility, but mark as deprecated
@Deprecated('Use ArchiveHeader or ArchiveSliverHeader instead')
class MainAppBar extends ConsumerWidget implements PreferredSizeWidget {
  final String title;

  const MainAppBar({super.key, required this.title});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final aiReady = ref.watch(isAIReadyProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? ArchiveColors.creamText : ArchiveColors.vaultBlack;
    final iconColor = isDark ? ArchiveColors.creamText.withAlpha(178) : ArchiveColors.vaultBlack.withAlpha(178);
    final brassColor = isDark ? ArchiveColors.agedBrass : ArchiveColors.brass;

    return AppBar(
      title: Text(title, style: AppTypography.titleLarge(color: textColor)),
      actions: [
        IconButton(
          icon: PhosphorIcon(
            aiReady ? PhosphorIconsFill.robot : PhosphorIconsRegular.robot,
            size: 22,
            color: aiReady ? brassColor : iconColor.withAlpha(100),
          ),
          tooltip: 'AI Assistant',
          onPressed: () => context.push(Routes.aiAssistant),
        ),
        IconButton(
          icon: PhosphorIcon(PhosphorIconsRegular.lockKey, size: 22, color: iconColor),
          tooltip: 'Lock Vault',
          onPressed: () => _lockVault(context, ref),
        ),
        IconButton(
          icon: PhosphorIcon(PhosphorIconsRegular.gear, size: 22, color: iconColor),
          tooltip: 'Settings',
          onPressed: () => context.push(Routes.settings),
        ),
      ],
    );
  }

  void _lockVault(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            PhosphorIcon(
              PhosphorIconsRegular.lockKey,
              size: 24,
              color: isDark ? ArchiveColors.agedBrass : ArchiveColors.brass,
            ),
            const SizedBox(width: 12),
            const Text('Lock Vault?'),
          ],
        ),
        content: const Text('You will need to enter your passcode to unlock.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              ref.read(vaultStateProvider.notifier).lock();
            },
            child: const Text('Lock'),
          ),
        ],
      ),
    );
  }
}
