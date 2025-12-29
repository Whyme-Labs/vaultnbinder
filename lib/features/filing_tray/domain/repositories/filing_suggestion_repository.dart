import '../entities/filing_suggestion_entity.dart';

/// Repository interface for filing suggestion operations.
abstract class FilingSuggestionRepository {
  /// Get all pending suggestions.
  Future<List<FilingSuggestionModel>> getPendingSuggestions();

  /// Get a suggestion by ID.
  Future<FilingSuggestionModel?> getSuggestionById(String id);

  /// Get suggestions for a card.
  Future<List<FilingSuggestionModel>> getSuggestionsForCard(String cardId);

  /// Get pending suggestion for a card (if any).
  Future<FilingSuggestionModel?> getPendingSuggestionForCard(String cardId);

  /// Watch pending suggestions.
  Stream<List<FilingSuggestionModel>> watchPendingSuggestions();

  /// Watch pending suggestions count.
  Stream<int> watchPendingSuggestionsCount();

  /// Create a new suggestion.
  Future<FilingSuggestionModel> createSuggestion(CreateFilingSuggestionInput input);

  /// Accept a suggestion (link card to record).
  Future<bool> acceptSuggestion(String id, String targetRecordId);

  /// Reject a suggestion.
  Future<bool> rejectSuggestion(String id);

  /// Accept suggestion with modifications.
  Future<bool> acceptWithModifications(AcceptSuggestionInput input);

  /// Delete old actioned suggestions.
  Future<int> cleanupOldSuggestions(Duration maxAge);
}

/// Exception thrown when vault is locked.
class VaultLockedException implements Exception {
  @override
  String toString() => 'VaultLockedException: Vault is locked';
}
