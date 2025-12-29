import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../binder/domain/entities/record_entity.dart';

part 'filing_suggestion_entity.freezed.dart';
part 'filing_suggestion_entity.g.dart';

/// Status of a filing suggestion.
enum FilingSuggestionStatus {
  pending,
  accepted,
  rejected,
  modified;

  String get displayName {
    switch (this) {
      case FilingSuggestionStatus.pending:
        return 'Pending';
      case FilingSuggestionStatus.accepted:
        return 'Accepted';
      case FilingSuggestionStatus.rejected:
        return 'Rejected';
      case FilingSuggestionStatus.modified:
        return 'Modified';
    }
  }
}

/// Suggested field values for a record.
@freezed
sealed class SuggestedFields with _$SuggestedFields {
  const factory SuggestedFields({
    required Map<String, dynamic> fields,
  }) = _SuggestedFields;

  factory SuggestedFields.fromJson(Map<String, dynamic> json) =>
      _$SuggestedFieldsFromJson(json);
}

/// A filing suggestion for a card.
@freezed
sealed class FilingSuggestionModel with _$FilingSuggestionModel {
  const factory FilingSuggestionModel({
    required String id,
    required String cardId,
    required RecordType suggestedRecordType,
    required SuggestedFields suggestedFields,
    required double confidence,
    String? evidence,
    required FilingSuggestionStatus status,
    String? targetRecordId,
    required DateTime createdAt,
    DateTime? actionedAt,
  }) = _FilingSuggestionModel;

  const FilingSuggestionModel._();

  /// Get confidence as percentage string.
  String get confidencePercent => '${(confidence * 100).toStringAsFixed(0)}%';

  /// Check if suggestion is pending.
  bool get isPending => status == FilingSuggestionStatus.pending;

  /// Check if confidence is high (>= 80%).
  bool get isHighConfidence => confidence >= 0.8;

  /// Check if confidence is low (< 50%).
  bool get isLowConfidence => confidence < 0.5;

  factory FilingSuggestionModel.fromJson(Map<String, dynamic> json) =>
      _$FilingSuggestionModelFromJson(json);
}

/// Input for creating a filing suggestion (typically from AI).
@freezed
sealed class CreateFilingSuggestionInput with _$CreateFilingSuggestionInput {
  const factory CreateFilingSuggestionInput({
    required String cardId,
    required RecordType suggestedRecordType,
    required SuggestedFields suggestedFields,
    required double confidence,
    String? evidence,
  }) = _CreateFilingSuggestionInput;
}

/// Input for accepting a suggestion with optional modifications.
@freezed
sealed class AcceptSuggestionInput with _$AcceptSuggestionInput {
  const factory AcceptSuggestionInput({
    required String suggestionId,
    required String targetRecordId,
    SuggestedFields? modifiedFields,
  }) = _AcceptSuggestionInput;
}
