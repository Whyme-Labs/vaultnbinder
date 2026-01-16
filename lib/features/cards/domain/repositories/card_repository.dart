import '../entities/card_entity.dart';

/// Repository interface for card operations.
abstract class CardRepository {
  /// Get all cards.
  Future<List<CardModel>> getAllCards();

  /// Get a card by ID.
  Future<CardModel?> getCardById(String id);

  /// Get unfiled cards for the Filing Tray.
  Future<List<CardModel>> getUnfiledCards();

  /// Watch all cards.
  Stream<List<CardModel>> watchAllCards();

  /// Watch unfiled cards.
  Stream<List<CardModel>> watchUnfiledCards();

  /// Create a new card.
  Future<CardModel> createCard(CreateCardInput input);

  /// Update a card.
  Future<CardModel?> updateCard(String id, UpdateCardInput input);

  /// Delete a card (soft delete).
  Future<bool> deleteCard(String id);

  /// Update card filing status.
  Future<bool> updateFilingStatus(String id, FilingStatus status);

  // Canvas operations

  /// Get all cards with their canvas positions.
  Future<List<CardWithPositionModel>> getCardsWithPositions();

  /// Watch cards with positions.
  Stream<List<CardWithPositionModel>> watchCardsWithPositions();

  /// Update card position on canvas.
  Future<void> updateCardPosition(String cardId, CanvasPositionModel position);

  // Life Log operations

  /// Watch all logged cards (where loggedAt is not null).
  Stream<List<CardModel>> watchLoggedCards();

  /// Get all logged cards.
  Future<List<CardModel>> getLoggedCards();

  /// Watch logged cards for a specific month.
  Stream<List<CardModel>> watchLoggedCardsForMonth(int year, int month);

  /// Get logged cards for a specific date.
  Future<List<CardModel>> getLoggedCardsForDate(DateTime date);

  /// Get distinct months that have logged cards.
  Future<List<DateTime>> getMonthsWithLoggedCards();

  /// Get days in a month that have logged cards.
  Future<Set<int>> getDaysWithLoggedCardsInMonth(int year, int month);
}
