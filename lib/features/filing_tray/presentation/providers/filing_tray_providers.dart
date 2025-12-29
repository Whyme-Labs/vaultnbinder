import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../ai/data/services/filing_analyzer.dart';
import '../../../../ai/presentation/providers/ai_providers.dart';
import '../../../../database/providers/database_providers.dart';
import '../../../../encryption/providers/crypto_providers.dart';
import '../../../cards/domain/entities/card_entity.dart';
import '../../../vault/presentation/providers/vault_providers.dart';
import '../../data/repositories/filing_suggestion_repository_impl.dart';
import '../../domain/entities/filing_suggestion_entity.dart';
import '../../domain/repositories/filing_suggestion_repository.dart' hide VaultLockedException;

/// Provider for the FilingSuggestionRepository.
final filingSuggestionRepositoryProvider = Provider<FilingSuggestionRepository>((ref) {
  final suggestionsDao = ref.watch(filingSuggestionsDaoProvider);
  final cryptoService = ref.watch(cryptoServiceProvider);
  final vaultRootKey = ref.watch(vaultRootKeyProvider);

  if (vaultRootKey == null) {
    throw VaultLockedException();
  }

  return FilingSuggestionRepositoryImpl(
    suggestionsDao: suggestionsDao,
    cryptoService: cryptoService,
    vaultRootKey: vaultRootKey,
  );
});

/// Provider for watching pending suggestions.
final pendingSuggestionsProvider = StreamProvider<List<FilingSuggestionModel>>((ref) {
  final repository = ref.watch(filingSuggestionRepositoryProvider);
  return repository.watchPendingSuggestions();
});

/// Provider for watching pending suggestions count.
final pendingSuggestionsCountProvider = StreamProvider<int>((ref) {
  final repository = ref.watch(filingSuggestionRepositoryProvider);
  return repository.watchPendingSuggestionsCount();
});

/// Provider for getting a suggestion by ID.
final suggestionByIdProvider =
    FutureProvider.family<FilingSuggestionModel?, String>((ref, id) async {
  final repository = ref.watch(filingSuggestionRepositoryProvider);
  return repository.getSuggestionById(id);
});

/// Provider for getting suggestions for a card.
final suggestionsForCardProvider =
    FutureProvider.family<List<FilingSuggestionModel>, String>((ref, cardId) async {
  final repository = ref.watch(filingSuggestionRepositoryProvider);
  return repository.getSuggestionsForCard(cardId);
});

/// Notifier for filing suggestion operations.
class FilingSuggestionNotifier extends StateNotifier<AsyncValue<void>> {
  final FilingSuggestionRepository _repository;

  FilingSuggestionNotifier(this._repository) : super(const AsyncValue.data(null));

  /// Create a new suggestion.
  Future<FilingSuggestionModel?> createSuggestion(
    CreateFilingSuggestionInput input,
  ) async {
    state = const AsyncValue.loading();
    try {
      final suggestion = await _repository.createSuggestion(input);
      state = const AsyncValue.data(null);
      return suggestion;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return null;
    }
  }

  /// Accept a suggestion.
  Future<bool> acceptSuggestion(String id, String targetRecordId) async {
    state = const AsyncValue.loading();
    try {
      final result = await _repository.acceptSuggestion(id, targetRecordId);
      state = const AsyncValue.data(null);
      return result;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  /// Reject a suggestion.
  Future<bool> rejectSuggestion(String id) async {
    state = const AsyncValue.loading();
    try {
      final result = await _repository.rejectSuggestion(id);
      state = const AsyncValue.data(null);
      return result;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  /// Accept with modifications.
  Future<bool> acceptWithModifications(AcceptSuggestionInput input) async {
    state = const AsyncValue.loading();
    try {
      final result = await _repository.acceptWithModifications(input);
      state = const AsyncValue.data(null);
      return result;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }
}

/// Provider for filing suggestion operations notifier.
final filingSuggestionNotifierProvider =
    StateNotifierProvider<FilingSuggestionNotifier, AsyncValue<void>>((ref) {
  final repository = ref.watch(filingSuggestionRepositoryProvider);
  return FilingSuggestionNotifier(repository);
});

/// State for AI analysis progress.
class AIAnalysisState {
  final bool isAnalyzing;
  final int totalCards;
  final int processedCards;
  final String? errorMessage;

  const AIAnalysisState({
    this.isAnalyzing = false,
    this.totalCards = 0,
    this.processedCards = 0,
    this.errorMessage,
  });

  double get progress => totalCards > 0 ? processedCards / totalCards : 0.0;

  AIAnalysisState copyWith({
    bool? isAnalyzing,
    int? totalCards,
    int? processedCards,
    String? errorMessage,
  }) {
    return AIAnalysisState(
      isAnalyzing: isAnalyzing ?? this.isAnalyzing,
      totalCards: totalCards ?? this.totalCards,
      processedCards: processedCards ?? this.processedCards,
      errorMessage: errorMessage,
    );
  }
}

/// Notifier for AI-powered card analysis.
class AIAnalysisNotifier extends StateNotifier<AIAnalysisState> {
  final FilingAnalyzer _analyzer;
  final FilingSuggestionRepository _repository;

  AIAnalysisNotifier({
    required FilingAnalyzer analyzer,
    required FilingSuggestionRepository repository,
  })  : _analyzer = analyzer,
        _repository = repository,
        super(const AIAnalysisState());

  /// Check if AI is ready for analysis.
  bool get isAIReady => _analyzer.isReady;

  /// Analyze a single card and create a suggestion.
  Future<FilingSuggestionModel?> analyzeCard(CardModel card) async {
    if (!isAIReady) {
      // Fallback to keyword-based suggestion
      return _createKeywordBasedSuggestion(card);
    }

    try {
      final result = await _analyzer.analyzeCard(card);
      if (result == null) return null;

      final suggestion = _analyzer.createSuggestion(
        cardId: card.id,
        analysis: result,
      );

      if (suggestion != null) {
        // Save to repository
        await _repository.createSuggestion(CreateFilingSuggestionInput(
          cardId: suggestion.cardId,
          suggestedRecordType: suggestion.suggestedRecordType,
          suggestedFields: suggestion.suggestedFields,
          confidence: suggestion.confidence,
          evidence: suggestion.evidence,
        ));
      }

      return suggestion;
    } catch (e) {
      return null;
    }
  }

  /// Analyze all unfiled cards.
  Future<void> analyzeUnfiledCards(List<CardModel> unfiledCards) async {
    if (unfiledCards.isEmpty) return;

    state = AIAnalysisState(
      isAnalyzing: true,
      totalCards: unfiledCards.length,
      processedCards: 0,
    );

    try {
      for (int i = 0; i < unfiledCards.length; i++) {
        final card = unfiledCards[i];

        // Check if suggestion already exists for this card
        final existingSuggestions =
            await _repository.getSuggestionsForCard(card.id);
        if (existingSuggestions.isEmpty) {
          await analyzeCard(card);
        }

        state = state.copyWith(processedCards: i + 1);
      }

      state = const AIAnalysisState(isAnalyzing: false);
    } catch (e) {
      state = AIAnalysisState(
        isAnalyzing: false,
        errorMessage: 'Analysis failed: $e',
      );
    }
  }

  /// Create a keyword-based suggestion when AI is not available.
  FilingSuggestionModel? _createKeywordBasedSuggestion(CardModel card) {
    final suggestedType = _analyzer.suggestCategoryByKeywords(card.content);

    return FilingSuggestionModel(
      id: 'suggestion_${DateTime.now().millisecondsSinceEpoch}',
      cardId: card.id,
      suggestedRecordType: suggestedType,
      suggestedFields: const SuggestedFields(fields: {}),
      confidence: 0.5, // Lower confidence for keyword-based
      evidence: 'Based on keyword matching',
      status: FilingSuggestionStatus.pending,
      createdAt: DateTime.now(),
    );
  }
}

/// Provider for AI analysis notifier.
final aiAnalysisNotifierProvider =
    StateNotifierProvider<AIAnalysisNotifier, AIAnalysisState>((ref) {
  final analyzer = ref.watch(filingAnalyzerProvider);
  final repository = ref.watch(filingSuggestionRepositoryProvider);

  return AIAnalysisNotifier(
    analyzer: analyzer,
    repository: repository,
  );
});

/// Provider for whether AI is available.
final isAIAvailableProvider = Provider<bool>((ref) {
  final isReady = ref.watch(isAIReadyProvider);
  return isReady;
});
