import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../ai/presentation/providers/ai_providers.dart';
import '../../../../routing/routes.dart';
import '../../../binder/domain/entities/record_entity.dart';
import '../../../binder/presentation/providers/record_providers.dart';
import '../../../cards/domain/entities/card_entity.dart';
import '../../../cards/presentation/providers/card_providers.dart';
import '../../domain/entities/filing_suggestion_entity.dart';
import '../providers/filing_tray_providers.dart';
import '../widgets/suggestion_card.dart';
import '../widgets/manual_filing_sheet.dart';

/// Filing Tray screen showing AI suggestions and manual filing.
class FilingTrayScreen extends ConsumerWidget {
  const FilingTrayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final suggestionsAsync = ref.watch(pendingSuggestionsProvider);
    final unfiledCardsAsync = ref.watch(unfiledCardsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Filing Tray'),
        actions: [
          // AI Settings button
          IconButton(
            icon: const Icon(Icons.auto_awesome),
            onPressed: () => context.push(Routes.aiSettings),
            tooltip: 'AI Settings',
          ),
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () => _showInfoDialog(context),
            tooltip: 'About Filing Tray',
          ),
        ],
      ),
      body: DefaultTabController(
        length: 2,
        child: Column(
          children: [
            TabBar(
              tabs: [
                Tab(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.auto_awesome, size: 18),
                      const SizedBox(width: 8),
                      const Text('AI Suggestions'),
                      suggestionsAsync.when(
                        data: (suggestions) => suggestions.isNotEmpty
                            ? _buildBadge(theme, suggestions.length)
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
                      const Icon(Icons.note_outlined, size: 18),
                      const SizedBox(width: 8),
                      const Text('Unfiled Cards'),
                      unfiledCardsAsync.when(
                        data: (cards) => cards.isNotEmpty
                            ? _buildBadge(theme, cards.length)
                            : const SizedBox.shrink(),
                        loading: () => const SizedBox.shrink(),
                        error: (_, __) => const SizedBox.shrink(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _buildSuggestionsTab(context, ref, suggestionsAsync),
                  _buildUnfiledCardsTab(context, ref, unfiledCardsAsync),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBadge(ThemeData theme, int count) {
    return Container(
      margin: const EdgeInsets.only(left: 8),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        count.toString(),
        style: TextStyle(
          color: theme.colorScheme.onPrimary,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildSuggestionsTab(
    BuildContext context,
    WidgetRef ref,
    AsyncValue<List<FilingSuggestionModel>> suggestionsAsync,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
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
              ),
            ),

            if (suggestions.isEmpty)
              SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.auto_awesome_outlined,
                        size: 64,
                        color: colorScheme.primary.withAlpha(128),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No Suggestions',
                        style: theme.textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        isAIReady
                            ? 'Tap "Analyze" to generate AI suggestions'
                            : 'Download the AI model to get smart suggestions',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      if (!isAIReady) ...[
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: () => context.push(Routes.aiSettings),
                          icon: const Icon(Icons.download),
                          label: const Text('Set up AI'),
                        ),
                      ],
                    ],
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList.separated(
                  itemCount: suggestions.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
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
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(
        child: Text('Error loading suggestions: $error'),
      ),
    );
  }

  Widget _buildAIStatusBanner(
    BuildContext context,
    WidgetRef ref,
    bool isAIReady,
    AIAnalysisState analysisState,
    AsyncValue<List<dynamic>> unfiledCardsAsync,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // If analyzing, show progress
    if (analysisState.isAnalyzing) {
      return Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Row(
              children: [
                SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Analyzing cards...',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
                Text(
                  '${analysisState.processedCards}/${analysisState.totalCards}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: analysisState.progress,
              backgroundColor: colorScheme.primary.withAlpha(50),
              color: colorScheme.primary,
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
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer.withAlpha(50),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: colorScheme.primaryContainer),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.auto_awesome,
                  color: colorScheme.primary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'AI Ready',
                        style: theme.textTheme.titleSmall,
                      ),
                      Text(
                        '${cards.length} unfiled cards to analyze',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                FilledButton(
                  onPressed: () => _analyzeCards(ref, cards.cast<CardModel>()),
                  child: const Text('Analyze'),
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
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            Icons.auto_awesome_outlined,
            color: colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AI Not Set Up',
                  style: theme.textTheme.titleSmall,
                ),
                Text(
                  'Download the model for smart suggestions',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          OutlinedButton(
            onPressed: () => context.push(Routes.aiSettings),
            child: const Text('Set Up'),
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
    AsyncValue<List<dynamic>> cardsAsync,
  ) {
    final theme = Theme.of(context);

    return cardsAsync.when(
      data: (cards) {
        if (cards.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.check_circle_outline,
                  size: 64,
                  color: Colors.green.withAlpha(180),
                ),
                const SizedBox(height: 16),
                Text(
                  'All Caught Up!',
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  'All your cards have been filed',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: cards.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final card = cards[index];
            return Card(
              child: ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.note_outlined,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                title: Text(
                  card.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  card.preview,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.arrow_forward),
                  onPressed: () => _showManualFilingSheet(context, ref, card),
                ),
                onTap: () => context.push('/card/${card.id}'),
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(
        child: Text('Error loading cards: $error'),
      ),
    );
  }

  Future<void> _acceptSuggestion(
    BuildContext context,
    WidgetRef ref,
    FilingSuggestionModel suggestion,
  ) async {
    // Show dialog to create/select record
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
    dynamic card,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => ManualFilingSheet(cardId: card.id),
    );
  }

  void _showInfoDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filing Tray'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'The Filing Tray helps you organize your cards into records.',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16),
            Text('AI Suggestions:'),
            Text(
              'When enabled, the local AI (Gemma) analyzes your cards and suggests how to file them.',
              style: TextStyle(fontSize: 14),
            ),
            SizedBox(height: 12),
            Text('Unfiled Cards:'),
            Text(
              'Cards that are not linked to any records appear here for manual filing.',
              style: TextStyle(fontSize: 14),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }
}

/// Provider for unfiled cards (cards not linked to any record).
final unfiledCardsProvider = FutureProvider((ref) async {
  final allCards = await ref.watch(allCardsProvider.future);
  final recordRepository = ref.watch(recordRepositoryProvider);

  final unfiledCards = <dynamic>[];
  for (final card in allCards) {
    final linkedRecords = await recordRepository.getRecordsLinkedToCard(card.id);
    if (linkedRecords.isEmpty) {
      unfiledCards.add(card);
    }
  }

  return unfiledCards;
});

/// Dialog for accepting a suggestion.
class _AcceptSuggestionDialog extends ConsumerWidget {
  final FilingSuggestionModel suggestion;

  const _AcceptSuggestionDialog({required this.suggestion});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return AlertDialog(
      title: const Text('Accept Suggestion'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Create a new ${suggestion.suggestedRecordType.singularName} record from this card?',
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Suggested fields:',
                  style: theme.textTheme.labelMedium,
                ),
                const SizedBox(height: 8),
                ...suggestion.suggestedFields.fields.entries.map((e) => Text(
                      '${e.key}: ${e.value}',
                      style: theme.textTheme.bodySmall,
                    )),
              ],
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            // For now, just return a placeholder ID
            // In real implementation, this would create the record first
            Navigator.pop(context, 'new-record-id');
          },
          child: const Text('Create Record'),
        ),
      ],
    );
  }
}
