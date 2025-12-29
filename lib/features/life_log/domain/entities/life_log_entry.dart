import 'package:freezed_annotation/freezed_annotation.dart';

part 'life_log_entry.freezed.dart';
part 'life_log_entry.g.dart';

/// Types of life log entries.
enum LifeLogEntryType {
  diary,
  event,
  milestone,
  memory;

  /// Get display name for the type.
  String get displayName {
    switch (this) {
      case LifeLogEntryType.diary:
        return 'Diary';
      case LifeLogEntryType.event:
        return 'Event';
      case LifeLogEntryType.milestone:
        return 'Milestone';
      case LifeLogEntryType.memory:
        return 'Memory';
    }
  }

  /// Get icon name for the type.
  String get iconName {
    switch (this) {
      case LifeLogEntryType.diary:
        return 'book';
      case LifeLogEntryType.event:
        return 'event';
      case LifeLogEntryType.milestone:
        return 'flag';
      case LifeLogEntryType.memory:
        return 'photo_camera';
    }
  }
}

/// Available moods for entries.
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

/// Model representing a decrypted life log entry.
@freezed
sealed class LifeLogEntryModel with _$LifeLogEntryModel {
  const factory LifeLogEntryModel({
    required String id,
    required DateTime entryDate,
    required LifeLogEntryType entryType,
    required String title,
    required String content,
    String? location,
    Mood? mood,
    @Default([]) List<String> tags,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _LifeLogEntryModel;

  const LifeLogEntryModel._();

  /// Get preview text (first 100 chars of content).
  String get preview {
    if (content.length <= 100) return content;
    return '${content.substring(0, 100)}...';
  }

  /// Check if entry has any tags.
  bool get hasTags => tags.isNotEmpty;

  /// Check if entry has location.
  bool get hasLocation => location != null && location!.isNotEmpty;

  factory LifeLogEntryModel.fromJson(Map<String, dynamic> json) =>
      _$LifeLogEntryModelFromJson(json);
}

/// Input for creating a new life log entry.
@freezed
sealed class CreateLifeLogEntryInput with _$CreateLifeLogEntryInput {
  const factory CreateLifeLogEntryInput({
    required DateTime entryDate,
    required LifeLogEntryType entryType,
    required String title,
    required String content,
    String? location,
    Mood? mood,
    @Default([]) List<String> tags,
  }) = _CreateLifeLogEntryInput;
}

/// Input for updating a life log entry.
@freezed
sealed class UpdateLifeLogEntryInput with _$UpdateLifeLogEntryInput {
  const factory UpdateLifeLogEntryInput({
    DateTime? entryDate,
    LifeLogEntryType? entryType,
    String? title,
    String? content,
    String? location,
    Mood? mood,
    List<String>? tags,
  }) = _UpdateLifeLogEntryInput;
}

/// Filter for querying life log entries.
@freezed
sealed class LifeLogFilter with _$LifeLogFilter {
  const factory LifeLogFilter({
    DateTime? startDate,
    DateTime? endDate,
    LifeLogEntryType? entryType,
    Mood? mood,
    List<String>? tags,
  }) = _LifeLogFilter;
}
