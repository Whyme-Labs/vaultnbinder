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

/// Categories for life log entries.
enum LifeLogCategory {
  diary,
  event,
  milestone,
  memory;

  /// Get display name for the category.
  String get displayName {
    switch (this) {
      case LifeLogCategory.diary:
        return 'Diary';
      case LifeLogCategory.event:
        return 'Event';
      case LifeLogCategory.milestone:
        return 'Milestone';
      case LifeLogCategory.memory:
        return 'Memory';
    }
  }

  /// Get icon name for the category.
  String get iconName {
    switch (this) {
      case LifeLogCategory.diary:
        return 'book';
      case LifeLogCategory.event:
        return 'event';
      case LifeLogCategory.milestone:
        return 'flag';
      case LifeLogCategory.memory:
        return 'photo_camera';
    }
  }
}

/// Available moods for life log entries.
enum Mood {
  happy,
  excited,
  grateful,
  calm,
  neutral,
  tired,
  anxious,
  sad,
  angry;

  /// Get display name for the mood.
  String get displayName {
    switch (this) {
      case Mood.happy:
        return 'Happy';
      case Mood.excited:
        return 'Excited';
      case Mood.grateful:
        return 'Grateful';
      case Mood.calm:
        return 'Calm';
      case Mood.neutral:
        return 'Neutral';
      case Mood.tired:
        return 'Tired';
      case Mood.anxious:
        return 'Anxious';
      case Mood.sad:
        return 'Sad';
      case Mood.angry:
        return 'Angry';
    }
  }

  /// Get emoji for the mood.
  String get emoji {
    switch (this) {
      case Mood.happy:
        return '😊';
      case Mood.excited:
        return '🎉';
      case Mood.grateful:
        return '🙏';
      case Mood.calm:
        return '😌';
      case Mood.neutral:
        return '😐';
      case Mood.tired:
        return '😴';
      case Mood.anxious:
        return '😰';
      case Mood.sad:
        return '😢';
      case Mood.angry:
        return '😠';
    }
  }
}

/// A decrypted card entity for use in the UI.
///
/// Cards can optionally be "logged" to appear in the Life Log view.
/// A card is considered logged if [loggedAt] is not null.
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

    // Life Log fields (optional - null means not logged)
    /// When this card was added to the life log. Null means not in life log.
    DateTime? loggedAt,

    /// Optional title for life log display.
    String? logTitle,

    /// Location associated with this entry.
    String? location,

    /// Mood associated with this entry.
    Mood? mood,

    /// Tags for categorization.
    @Default([]) List<String> tags,

    /// Category for life log entries.
    LifeLogCategory? logCategory,
  }) = _CardModel;

  const CardModel._();

  /// Whether this card is in the life log.
  bool get isLogged => loggedAt != null;

  /// Check if this card has content.
  bool get hasContent => content.trim().isNotEmpty;

  /// Get a preview of the content (first 100 chars).
  String get preview {
    if (content.length <= 100) return content;
    return '${content.substring(0, 100)}...';
  }

  /// Get the display title - uses logTitle if set, otherwise first line of content.
  String get displayTitle {
    if (logTitle != null && logTitle!.isNotEmpty) return logTitle!;
    final firstLine = content.split('\n').first;
    if (firstLine.length <= 50) return firstLine;
    return '${firstLine.substring(0, 50)}...';
  }

  /// Get the first line of content for titles (legacy - use displayTitle).
  String get title => displayTitle;

  /// Check if card has any tags.
  bool get hasTags => tags.isNotEmpty;

  /// Check if card has location.
  bool get hasLocation => location != null && location!.isNotEmpty;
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
    // Life log fields
    DateTime? loggedAt,
    String? logTitle,
    String? location,
    Mood? mood,
    @Default([]) List<String> tags,
    LifeLogCategory? logCategory,
  }) = _CreateCardInput;
}

/// Input for updating a card.
@freezed
sealed class UpdateCardInput with _$UpdateCardInput {
  const factory UpdateCardInput({
    String? content,
    CardType? cardType,
    FilingStatus? filingStatus,
    // Life log fields - use a wrapper to distinguish null from "not set"
    // For nullable fields, we use Object? to allow explicitly setting null
    DateTime? loggedAt,
    bool? clearLoggedAt,
    String? logTitle,
    bool? clearLogTitle,
    String? location,
    bool? clearLocation,
    Mood? mood,
    bool? clearMood,
    List<String>? tags,
    LifeLogCategory? logCategory,
    bool? clearLogCategory,
  }) = _UpdateCardInput;
}
