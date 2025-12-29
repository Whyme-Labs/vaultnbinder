import 'package:freezed_annotation/freezed_annotation.dart';

part 'card_entity.freezed.dart';

/// Card types supported by the app.
enum CardType {
  text,
  voiceMemo,
  photo,
  checklist,
  sketch,
}

/// Extension to provide display names for card types.
extension CardTypeExtension on CardType {
  String get displayName {
    switch (this) {
      case CardType.text:
        return 'Text';
      case CardType.voiceMemo:
        return 'Voice Memo';
      case CardType.photo:
        return 'Photo';
      case CardType.checklist:
        return 'Checklist';
      case CardType.sketch:
        return 'Sketch';
    }
  }
}

/// Filing status of a card.
enum FilingStatus {
  unfiled,
  filed,
  dismissed,
}

/// A decrypted card entity for use in the UI.
@freezed
sealed class CardModel with _$CardModel {
  const factory CardModel({
    required String id,
    required String content,
    required CardType cardType,
    required FilingStatus filingStatus,
    required DateTime createdAt,
    required DateTime updatedAt,
    @Default(false) bool isDeleted,
  }) = _CardModel;

  const CardModel._();

  /// Check if this card has content.
  bool get hasContent => content.trim().isNotEmpty;

  /// Get a preview of the content (first 100 chars).
  String get preview {
    if (content.length <= 100) return content;
    return '${content.substring(0, 100)}...';
  }

  /// Get the first line of content for titles.
  String get title {
    final firstLine = content.split('\n').first;
    if (firstLine.length <= 50) return firstLine;
    return '${firstLine.substring(0, 50)}...';
  }
}

/// Card with its canvas position.
@freezed
sealed class CardWithPositionModel with _$CardWithPositionModel {
  const factory CardWithPositionModel({
    required CardModel card,
    required CanvasPositionModel position,
  }) = _CardWithPositionModel;
}

/// Position of a card on the canvas.
@freezed
sealed class CanvasPositionModel with _$CanvasPositionModel {
  const factory CanvasPositionModel({
    required double x,
    required double y,
    @Default(200.0) double width,
    double? height,
    @Default(0) int zIndex,
  }) = _CanvasPositionModel;

  const CanvasPositionModel._();

  /// Default position for new cards.
  static const CanvasPositionModel defaultPosition = CanvasPositionModel(
    x: 50,
    y: 50,
    width: 200,
  );
}

/// Input for creating a new card.
@freezed
sealed class CreateCardInput with _$CreateCardInput {
  const factory CreateCardInput({
    required String content,
    @Default(CardType.text) CardType cardType,
    CanvasPositionModel? position,
  }) = _CreateCardInput;
}

/// Input for updating a card.
@freezed
sealed class UpdateCardInput with _$UpdateCardInput {
  const factory UpdateCardInput({
    String? content,
    CardType? cardType,
    FilingStatus? filingStatus,
  }) = _UpdateCardInput;
}
