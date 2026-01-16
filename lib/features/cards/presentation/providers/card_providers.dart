import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../database/providers/database_providers.dart';
import '../../../../encryption/providers/crypto_providers.dart';
import '../../../sync/domain/entities/sync_entities.dart';
import '../../../sync/presentation/providers/sync_providers.dart';
import '../../../vault/presentation/providers/vault_providers.dart';
import '../../data/repositories/card_repository_impl.dart';
import '../../domain/entities/card_entity.dart';
import '../../domain/repositories/card_repository.dart';

/// Provider for the CardRepository.
final cardRepositoryProvider = Provider<CardRepository>((ref) {
  final cardsDao = ref.watch(cardsDaoProvider);
  final cryptoService = ref.watch(cryptoServiceProvider);
  final vaultRootKey = ref.watch(vaultRootKeyProvider);

  if (vaultRootKey == null) {
    throw VaultLockedException();
  }

  return CardRepositoryImpl(
    cardsDao: cardsDao,
    cryptoService: cryptoService,
    vaultRootKey: vaultRootKey,
  );
});

/// Provider for watching all cards.
final allCardsProvider = StreamProvider<List<CardModel>>((ref) {
  final repository = ref.watch(cardRepositoryProvider);
  return repository.watchAllCards();
});

/// Provider for watching unfiled cards.
final unfiledCardsProvider = StreamProvider<List<CardModel>>((ref) {
  final repository = ref.watch(cardRepositoryProvider);
  return repository.watchUnfiledCards();
});

/// Provider for watching cards with canvas positions.
final cardsWithPositionsProvider = StreamProvider<List<CardWithPositionModel>>((ref) {
  final repository = ref.watch(cardRepositoryProvider);
  return repository.watchCardsWithPositions();
});

/// Provider for getting a single card by ID.
final cardByIdProvider =
    FutureProvider.family<CardModel?, String>((ref, id) async {
  final repository = ref.watch(cardRepositoryProvider);
  return repository.getCardById(id);
});

/// Provider for unfiled cards count.
final unfiledCardsCountProvider = Provider<int>((ref) {
  final unfiledCards = ref.watch(unfiledCardsProvider);
  return unfiledCards.when(
    data: (cards) => cards.length,
    loading: () => 0,
    error: (_, __) => 0,
  );
});

// ============================================================
// LIFE LOG PROVIDERS
// ============================================================

/// Provider for watching all logged cards (cards with loggedAt set).
final loggedCardsProvider = StreamProvider<List<CardModel>>((ref) {
  final repository = ref.watch(cardRepositoryProvider);
  return repository.watchLoggedCards();
});

/// Provider for watching logged cards for a specific month.
final loggedCardsForMonthProvider =
    StreamProvider.family<List<CardModel>, ({int year, int month})>((ref, params) {
  final repository = ref.watch(cardRepositoryProvider);
  return repository.watchLoggedCardsForMonth(params.year, params.month);
});

/// Provider for getting logged cards for a specific date.
final loggedCardsForDateProvider =
    FutureProvider.family<List<CardModel>, DateTime>((ref, date) async {
  final repository = ref.watch(cardRepositoryProvider);
  return repository.getLoggedCardsForDate(date);
});

/// Provider for getting months that have logged cards.
final monthsWithLoggedCardsProvider = FutureProvider<List<DateTime>>((ref) async {
  final repository = ref.watch(cardRepositoryProvider);
  return repository.getMonthsWithLoggedCards();
});

/// Provider for getting days in a month that have logged cards.
final daysWithLoggedCardsInMonthProvider =
    FutureProvider.family<Set<int>, ({int year, int month})>((ref, params) async {
  final repository = ref.watch(cardRepositoryProvider);
  return repository.getDaysWithLoggedCardsInMonth(params.year, params.month);
});

/// Provider for logged cards count.
final loggedCardsCountProvider = Provider<int>((ref) {
  final loggedCards = ref.watch(loggedCardsProvider);
  return loggedCards.when(
    data: (cards) => cards.length,
    loading: () => 0,
    error: (_, __) => 0,
  );
});

/// Notifier for card operations.
///
/// Handles card CRUD operations and queues changes for sync.
class CardNotifier extends StateNotifier<AsyncValue<void>> {
  final CardRepository _repository;
  final Ref _ref;

  CardNotifier(this._repository, this._ref) : super(const AsyncValue.data(null));

  /// Create a new card.
  Future<CardModel?> createCard(CreateCardInput input) async {
    state = const AsyncValue.loading();
    try {
      final card = await _repository.createCard(input);
      state = const AsyncValue.data(null);

      // Queue for sync
      _queueCardChange(card, ChangeOperation.create);

      return card;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return null;
    }
  }

  /// Update a card.
  Future<CardModel?> updateCard(String id, UpdateCardInput input) async {
    state = const AsyncValue.loading();
    try {
      final card = await _repository.updateCard(id, input);
      state = const AsyncValue.data(null);

      // Queue for sync
      if (card != null) {
        _queueCardChange(card, ChangeOperation.update);
      }

      return card;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return null;
    }
  }

  /// Delete a card.
  Future<bool> deleteCard(String id) async {
    state = const AsyncValue.loading();
    try {
      final result = await _repository.deleteCard(id);
      state = const AsyncValue.data(null);

      // Queue for sync
      if (result) {
        _queueCardDelete(id);
      }

      return result;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  /// Update filing status.
  Future<bool> updateFilingStatus(String id, FilingStatus status) async {
    try {
      final result = await _repository.updateFilingStatus(id, status);

      // Queue for sync (get the updated card)
      if (result) {
        final card = await _repository.getCardById(id);
        if (card != null) {
          _queueCardChange(card, ChangeOperation.update);
        }
      }

      return result;
    } catch (e) {
      return false;
    }
  }

  /// Update card position.
  Future<void> updateCardPosition(String cardId, CanvasPositionModel position) async {
    try {
      await _repository.updateCardPosition(cardId, position);
      // Note: Position updates are not synced to server (local-only canvas positions)
    } catch (e) {
      // Silently fail for position updates
    }
  }

  /// Queue a card change for sync.
  void _queueCardChange(CardModel card, ChangeOperation operation) {
    try {
      final syncNotifier = _ref.read(syncManagerNotifierProvider.notifier);
      syncNotifier.queueCardChange(
        cardId: card.id,
        operation: operation,
        cardData: {
          'id': card.id,
          'content': card.content,
          'cardType': card.cardType.name,
          'filingStatus': card.filingStatus.name,
          'createdAt': card.createdAt.toIso8601String(),
          'updatedAt': card.updatedAt.toIso8601String(),
          // Life log fields
          if (card.loggedAt != null)
            'loggedAt': card.loggedAt!.toIso8601String(),
          if (card.logTitle != null) 'logTitle': card.logTitle,
          if (card.location != null) 'location': card.location,
          if (card.mood != null) 'mood': card.mood!.name,
          if (card.tags.isNotEmpty) 'tags': card.tags,
          if (card.logCategory != null) 'logCategory': card.logCategory!.name,
        },
      );
    } catch (e) {
      // Sync not ready, silently ignore
    }
  }

  /// Queue a card delete for sync.
  void _queueCardDelete(String cardId) {
    try {
      final syncNotifier = _ref.read(syncManagerNotifierProvider.notifier);
      syncNotifier.queueCardChange(
        cardId: cardId,
        operation: ChangeOperation.delete,
        cardData: {'id': cardId, 'isDeleted': true},
      );
    } catch (e) {
      // Sync not ready, silently ignore
    }
  }
}

/// Provider for card operations notifier.
final cardNotifierProvider =
    StateNotifierProvider<CardNotifier, AsyncValue<void>>((ref) {
  final repository = ref.watch(cardRepositoryProvider);
  return CardNotifier(repository, ref);
});

/// Provider for currently selected card ID on canvas.
final selectedCardIdProvider = StateProvider<String?>((ref) => null);

/// Provider for canvas view state.
final canvasViewStateProvider =
    StateNotifierProvider<CanvasViewStateNotifier, CanvasViewState>((ref) {
  return CanvasViewStateNotifier();
});

/// Canvas view state.
class CanvasViewState {
  final double scale;
  final double offsetX;
  final double offsetY;
  final bool isPanning;

  /// Default Y offset to account for the header (100px header + some padding)
  static const double defaultOffsetY = 120.0;

  const CanvasViewState({
    this.scale = 1.0,
    this.offsetX = 0.0,
    this.offsetY = defaultOffsetY,
    this.isPanning = false,
  });

  CanvasViewState copyWith({
    double? scale,
    double? offsetX,
    double? offsetY,
    bool? isPanning,
  }) {
    return CanvasViewState(
      scale: scale ?? this.scale,
      offsetX: offsetX ?? this.offsetX,
      offsetY: offsetY ?? this.offsetY,
      isPanning: isPanning ?? this.isPanning,
    );
  }
}

/// Notifier for canvas view state.
class CanvasViewStateNotifier extends StateNotifier<CanvasViewState> {
  CanvasViewStateNotifier() : super(const CanvasViewState());

  void setScale(double scale) {
    state = state.copyWith(scale: scale.clamp(0.5, 3.0));
  }

  void setOffset(double x, double y) {
    state = state.copyWith(offsetX: x, offsetY: y);
  }

  void pan(double dx, double dy) {
    state = state.copyWith(
      offsetX: state.offsetX + dx,
      offsetY: state.offsetY + dy,
    );
  }

  void setIsPanning(bool isPanning) {
    state = state.copyWith(isPanning: isPanning);
  }

  void reset() {
    state = const CanvasViewState(
      scale: 1.0,
      offsetX: 0.0,
      offsetY: CanvasViewState.defaultOffsetY,
      isPanning: false,
    );
  }

  void zoomIn() {
    setScale(state.scale + 0.1);
  }

  void zoomOut() {
    setScale(state.scale - 0.1);
  }
}
