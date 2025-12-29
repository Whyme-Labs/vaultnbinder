import 'package:drift/drift.dart';

/// AI-generated filing suggestions queue.
///
/// Stores suggestions from the local Gemma model for
/// how cards should be filed into records.
class FilingSuggestions extends Table {
  /// Unique identifier for the suggestion (UUID)
  TextColumn get id => text()();

  /// Source card ID
  TextColumn get cardId => text()();

  /// Suggested record type
  TextColumn get suggestedRecordType => text()();

  /// Encrypted suggested field values (JSON)
  BlobColumn get encryptedSuggestedFields => blob()();

  /// Confidence score (0.0 - 1.0)
  RealColumn get confidence => real()();

  /// Encrypted evidence/reasoning from AI
  BlobColumn get encryptedEvidence => blob().nullable()();

  /// Suggestion status: 'pending', 'accepted', 'rejected', 'modified'
  TextColumn get status => text().withDefault(const Constant('pending'))();

  /// Target record ID if accepted/modified
  TextColumn get targetRecordId => text().nullable()();

  /// Creation timestamp
  DateTimeColumn get createdAt => dateTime()();

  /// When the user acted on this suggestion
  DateTimeColumn get actionedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
