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
}
