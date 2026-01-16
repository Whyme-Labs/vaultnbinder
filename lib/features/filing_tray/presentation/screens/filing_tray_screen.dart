import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../../ai/presentation/providers/ai_providers.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/archive_components.dart';
import '../../../../routing/routes.dart';
import '../../../../routing/shell/main_shell.dart';
import '../../../binder/domain/entities/record_entity.dart';
import '../../../cards/domain/entities/card_entity.dart';
import '../../../cards/presentation/providers/card_providers.dart';
import '../../domain/entities/filing_suggestion_entity.dart';
import '../providers/filing_tray_providers.dart';
import '../widgets/suggestion_card.dart';
import '../widgets/manual_filing_sheet.dart';

/// Filing Tray screen showing AI suggestions and manual filing.
/// Heritage Archive design - organizing your documents with intelligence.
class FilingTrayScreen extends ConsumerWidget {
  const FilingTrayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final suggestionsAsync = ref.watch(pendingSuggestionsProvider);
    final unfiledCardsAsync = ref.watch(unfiledCardsProvider);

    final brassColor = isDark ? ArchiveColors.agedBrass : ArchiveColors.brass;
    final mutedColor = isDark ? ArchiveColors.fadedText : ArchiveColors.vaultBlack.withAlpha(153);
    final backgroundColor = isDark ? ArchiveColors.deepArchive : ArchiveColors.archiveCream;

    return Scaffold(
      backgroundColor: backgroundColor,
      body: DefaultTabController(
        length: 2,
        child: Stack(
          children: [
            // Main content
            Positioned.fill(
              child: Column(
                children: [
                  // Space for header (SafeArea + header content + breathing room)
                  const SizedBox(height: 120),
                  // Inline tab bar - no app bar styling
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Spacing.screenPadding),
                    child: TabBar(
                      labelColor: brassColor,
                      unselectedLabelColor: mutedColor,
                      indicatorColor: brassColor,
                      indicatorWeight: 2.5,
                      dividerColor: Colors.transparent,
                      labelStyle: AppTypography.sans(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                      unselectedLabelStyle: AppTypography.sans(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                      tabs: [
                        Tab(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              PhosphorIcon(PhosphorIconsRegular.sparkle, size: 18),
                              const SizedBox(width: 8),
                              const Text('AI Suggestions'),
                              suggestionsAsync.when(
                                data: (suggestions) => suggestions.isNotEmpty
                                    ? _buildBadge(suggestions.length, brassColor)
                                    : const SizedBox.shrink(),
                                loading: () => const SizedBox.shrink(),
                                error: (_, __) => const SizedBox.shrink(),
                              ),
                            ],
                          ),
                        ),
                        Tab(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              PhosphorIcon(PhosphorIconsRegular.note, size: 18),
                              const SizedBox(width: 8),
                              const Text('Unfiled'),
                              unfiledCardsAsync.when(
                                data: (cards) => cards.isNotEmpty
                                    ? _buildBadge(cards.length, brassColor)
                                    : const SizedBox.shrink(),
                                loading: () => const SizedBox.shrink(),
                                error: (_, __) => const SizedBox.shrink(),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: TabBarView(
                      children: [
                        _buildSuggestionsTab(context, ref, suggestionsAsync, isDark),
                        _buildUnfiledCardsTab(context, ref, unfiledCardsAsync, isDark),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Archive Header overlay
            const Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: ArchiveHeader(title: 'Filing Tray'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBadge(int count, Color color) {
    return Container(
      margin: const EdgeInsets.only(left: 8),
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        count.toString(),
        style: AppTypography.sans(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: ArchiveColors.vaultBlack,
        ),
      ),
    );
  }

  Widget _buildSuggestionsTab(
    BuildContext context,
    WidgetRef ref,
    AsyncValue<List<FilingSuggestionModel>> suggestionsAsync,
    bool isDark,
  ) {
    final isAIReady = ref.watch(isAIReadyProvider);
    final analysisState = ref.watch(aiAnalysisNotifierProvider);
    final unfiledCardsAsync = ref.watch(unfiledCardsProvider);

    return suggestionsAsync.when(
      data: (suggestions) {
        return CustomScrollView(
          slivers: [
            // AI Status Banner
            SliverToBoxAdapter(
              child: _buildAIStatusBanner(
                context,
                ref,
                isAIReady,
                analysisState,
                unfiledCardsAsync,
                isDark,
              ),
            ),

            if (suggestions.isEmpty)
              SliverFillRemaining(
                child: ArchiveEmptyState(
                  icon: PhosphorIconsRegular.sparkle,
                  title: 'No Suggestions',
                  subtitle: isAIReady
                      ? 'Tap "Analyze" to generate AI suggestions'
                      : 'Download the AI model to get smart suggestions',
                  buttonLabel: !isAIReady ? 'Set up AI' : null,
                  onButtonPressed: !isAIReady
                      ? () => context.push(Routes.aiSettings)
                      : null,
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.all(Spacing.screenPadding),
                sliver: SliverList.separated(
                  itemCount: suggestions.length,
                  separatorBuilder: (_, __) => const SizedBox(height: Spacing.base),
                  itemBuilder: (context, index) {
                    final suggestion = suggestions[index];
                    return SuggestionCard(
                      suggestion: suggestion,
                      onAccept: () => _acceptSuggestion(context, ref, suggestion),
                      onReject: () => _rejectSuggestion(ref, suggestion),
                      onViewCard: () => context.push('/card/${suggestion.cardId}'),
                    );
                  },
                ),
              ),
          ],
        );
      },
      loading: () => const ArchiveLoadingState(message: 'Loading suggestions...'),
      error: (error, _) => _buildErrorState(error, isDark),
    );
  }

  Widget _buildAIStatusBanner(
    BuildContext context,
    WidgetRef ref,
    bool isAIReady,
    AIAnalysisState analysisState,
    AsyncValue<List<dynamic>> unfiledCardsAsync,
    bool isDark,
  ) {
    final brassColor = isDark ? ArchiveColors.agedBrass : ArchiveColors.brass;
    final backgroundColor = isDark ? ArchiveColors.nightParchment : ArchiveColors.archiveCream;
    final borderColor = isDark ? ArchiveColors.darkBorder : ArchiveColors.warmBorder;
    final textColor = isDark ? ArchiveColors.creamText : ArchiveColors.vaultBlack;
    final mutedColor = isDark ? ArchiveColors.fadedText : ArchiveColors.vaultBlack.withAlpha(153);

    // If analyzing, show progress
    if (analysisState.isAnalyzing) {
      return Container(
        margin: const EdgeInsets.all(Spacing.screenPadding),
        padding: const EdgeInsets.all(Spacing.base),
        decoration: BoxDecoration(
          color: brassColor.withAlpha(20),
          borderRadius: Radii.cardRadius,
          border: Border.all(color: brassColor.withAlpha(50), width: 1),
        ),
        child: Column(
          children: [
            Row(
              children: [
                SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    valueColor: AlwaysStoppedAnimation(brassColor),
                  ),
                ),
                const SizedBox(width: Spacing.base),
                Expanded(
                  child: Text(
                    'Analyzing cards...',
                    style: AppTypography.titleMedium(color: textColor),
                  ),
                ),
                Text(
                  '${analysisState.processedCards}/${analysisState.totalCards}',
                  style: AppTypography.mono(
                    fontSize: 12,
                    color: brassColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: Spacing.base),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: analysisState.progress,
                backgroundColor: brassColor.withAlpha(30),
                valueColor: AlwaysStoppedAnimation(brassColor),
                minHeight: 6,
              ),
            ),
          ],
        ),
      );
    }

    // If AI is ready, show analyze button
    if (isAIReady) {
      return unfiledCardsAsync.when(
        data: (cards) {
          if (cards.isEmpty) return const SizedBox.shrink();

          return Container(
            margin: const EdgeInsets.all(Spacing.screenPadding),
            padding: const EdgeInsets.all(Spacing.base),
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: Radii.cardRadius,
              border: Border.all(color: borderColor, width: 1),
              boxShadow: isDark ? Shadows.subtleDark : Shadows.subtle,
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: brassColor.withAlpha(20),
                    borderRadius: Radii.buttonRadius,
                  ),
                  child: Center(
                    child: PhosphorIcon(
                      PhosphorIconsFill.sparkle,
                      size: 22,
                      color: brassColor,
                    ),
                  ),
                ),
                const SizedBox(width: Spacing.base),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'AI Ready',
                        style: AppTypography.titleMedium(color: textColor),
                      ),
                      Text(
                        '${cards.length} unfiled cards to analyze',
                        style: AppTypography.caption(color: mutedColor),
                      ),
                    ],
                  ),
                ),
                FilledButton(
                  onPressed: () => _analyzeCards(ref, cards.cast<CardModel>()),
                  style: FilledButton.styleFrom(
                    backgroundColor: brassColor,
                    foregroundColor: ArchiveColors.vaultBlack,
                  ),
                  child: Text(
                    'Analyze',
                    style: AppTypography.sans(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => const SizedBox.shrink(),
        error: (_, __) => const SizedBox.shrink(),
      );
    }

    // If AI is not ready, show setup prompt
    return Container(
      margin: const EdgeInsets.all(Spacing.screenPadding),
      padding: const EdgeInsets.all(Spacing.base),
      decoration: BoxDecoration(
        color: isDark ? ArchiveColors.wornLeather : ArchiveColors.parchment,
        borderRadius: Radii.cardRadius,
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: mutedColor.withAlpha(20),
              borderRadius: Radii.buttonRadius,
            ),
            child: Center(
              child: PhosphorIcon(
                PhosphorIconsRegular.sparkle,
                size: 22,
                color: mutedColor,
              ),
            ),
          ),
          const SizedBox(width: Spacing.base),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AI Not Set Up',
                  style: AppTypography.titleMedium(color: textColor),
                ),
                Text(
                  'Download the model for smart suggestions',
                  style: AppTypography.caption(color: mutedColor),
                ),
              ],
            ),
          ),
          OutlinedButton(
            onPressed: () => context.push(Routes.aiSettings),
            style: OutlinedButton.styleFrom(
              foregroundColor: brassColor,
              side: BorderSide(color: brassColor),
            ),
            child: Text(
              'Set Up',
              style: AppTypography.sans(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _analyzeCards(WidgetRef ref, List<CardModel> cards) {
    ref.read(aiAnalysisNotifierProvider.notifier).analyzeUnfiledCards(cards);
  }

  Widget _buildUnfiledCardsTab(
    BuildContext context,
    WidgetRef ref,
    AsyncValue<List<CardModel>> cardsAsync,
    bool isDark,
  ) {
    final textColor = isDark ? ArchiveColors.creamText : ArchiveColors.vaultBlack;
    final mutedColor = isDark ? ArchiveColors.fadedText : ArchiveColors.vaultBlack.withAlpha(153);
    final backgroundColor = isDark ? ArchiveColors.nightParchment : ArchiveColors.archiveCream;
    final borderColor = isDark ? ArchiveColors.darkBorder : ArchiveColors.warmBorder;
    final brassColor = isDark ? ArchiveColors.agedBrass : ArchiveColors.brass;

    return cardsAsync.when(
      data: (cards) {
        if (cards.isEmpty) {
          return ArchiveEmptyState(
            icon: PhosphorIconsRegular.checkCircle,
            title: 'All Caught Up!',
            subtitle: 'All your cards have been filed',
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(Spacing.screenPadding),
          itemCount: cards.length,
          separatorBuilder: (_, __) => const SizedBox(height: Spacing.compact),
          itemBuilder: (context, index) {
            final card = cards[index];
            return Container(
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: Radii.cardRadius,
                border: Border.all(color: borderColor, width: 1),
                boxShadow: isDark ? Shadows.subtleDark : Shadows.subtle,
              ),
              child: Material(
                color: Colors.transparent,
                borderRadius: Radii.cardRadius,
                child: InkWell(
                  onTap: () => context.push('/card/${card.id}'),
                  borderRadius: Radii.cardRadius,
                  child: Padding(
                    padding: const EdgeInsets.all(Spacing.base),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: isDark
                                ? ArchiveColors.wornLeather
                                : ArchiveColors.parchment,
                            borderRadius: Radii.buttonRadius,
                          ),
                          child: Center(
                            child: PhosphorIcon(
                              PhosphorIconsRegular.note,
                              size: 22,
                              color: mutedColor,
                            ),
                          ),
                        ),
                        const SizedBox(width: Spacing.base),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                card.title,
                                style: AppTypography.titleMedium(color: textColor),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                card.preview,
                                style: AppTypography.caption(color: mutedColor),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: Spacing.compact),
                        IconButton(
                          onPressed: () => _showManualFilingSheet(context, ref, card),
                          icon: PhosphorIcon(
                            PhosphorIconsRegular.arrowRight,
                            size: 20,
                            color: brassColor,
                          ),
                          tooltip: 'File card',
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
      loading: () => const ArchiveLoadingState(message: 'Loading cards...'),
      error: (error, _) => _buildErrorState(error, isDark),
    );
  }

  Widget _buildErrorState(Object error, bool isDark) {
    final errorColor = ArchiveColors.archiveRed;
    final textColor = isDark ? ArchiveColors.fadedText : ArchiveColors.vaultBlack.withAlpha(153);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.spacious),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: errorColor.withAlpha(20),
                shape: BoxShape.circle,
                border: Border.all(color: errorColor.withAlpha(40)),
              ),
              child: Center(
                child: PhosphorIcon(
                  PhosphorIconsRegular.warning,
                  size: 32,
                  color: errorColor,
                ),
              ),
            ),
            const SizedBox(height: Spacing.comfortable),
            Text(
              'Something went wrong',
              style: AppTypography.headline(color: errorColor),
            ),
            const SizedBox(height: Spacing.compact),
            Text(
              '$error',
              style: AppTypography.bodyMedium(color: textColor),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _acceptSuggestion(
    BuildContext context,
    WidgetRef ref,
    FilingSuggestionModel suggestion,
  ) async {
    final result = await showDialog<String>(
      context: context,
      builder: (context) => _AcceptSuggestionDialog(suggestion: suggestion),
    );

    if (result != null) {
      await ref
          .read(filingSuggestionNotifierProvider.notifier)
          .acceptSuggestion(suggestion.id, result);
    }
  }

  Future<void> _rejectSuggestion(
    WidgetRef ref,
    FilingSuggestionModel suggestion,
  ) async {
    await ref
        .read(filingSuggestionNotifierProvider.notifier)
        .rejectSuggestion(suggestion.id);
  }

  void _showManualFilingSheet(
    BuildContext context,
    WidgetRef ref,
    CardModel card,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ManualFilingSheet(cardId: card.id),
    );
  }
}

/// Dialog for accepting a suggestion with Archive styling.
class _AcceptSuggestionDialog extends ConsumerWidget {
  final FilingSuggestionModel suggestion;

  const _AcceptSuggestionDialog({required this.suggestion});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? ArchiveColors.creamText : ArchiveColors.vaultBlack;
    final mutedColor = isDark ? ArchiveColors.fadedText : ArchiveColors.vaultBlack.withAlpha(153);
    final brassColor = isDark ? ArchiveColors.agedBrass : ArchiveColors.brass;
    final backgroundColor = isDark ? ArchiveColors.wornLeather : ArchiveColors.parchment;

    return AlertDialog(
      title: Row(
        children: [
          PhosphorIcon(
            PhosphorIconsRegular.checkCircle,
            size: 24,
            color: brassColor,
          ),
          const SizedBox(width: Spacing.base),
          Text(
            'Accept Suggestion',
            style: AppTypography.headline(color: textColor),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Create a new ${suggestion.suggestedRecordType.singularName} record from this card?',
            style: AppTypography.bodyMedium(color: textColor),
          ),
          const SizedBox(height: Spacing.base),
          Container(
            padding: const EdgeInsets.all(Spacing.base),
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: Radii.cardRadius,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Suggested fields:',
                  style: AppTypography.label(color: mutedColor),
                ),
                const SizedBox(height: Spacing.compact),
                ...suggestion.suggestedFields.fields.entries.map((e) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    children: [
                      Text(
                        '${e.key}: ',
                        style: AppTypography.caption(color: mutedColor),
                      ),
                      Expanded(
                        child: Text(
                          '${e.value}',
                          style: AppTypography.bodyMedium(color: textColor),
                        ),
                      ),
                    ],
                  ),
                )),
              ],
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            'Cancel',
            style: AppTypography.sans(color: mutedColor),
          ),
        ),
        FilledButton(
          onPressed: () {
            Navigator.pop(context, 'new-record-id');
          },
          style: FilledButton.styleFrom(
            backgroundColor: brassColor,
            foregroundColor: ArchiveColors.vaultBlack,
          ),
          child: Text(
            'Create Record',
            style: AppTypography.sans(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
