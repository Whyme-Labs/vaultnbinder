import 'package:freezed_annotation/freezed_annotation.dart';

part 'assistant_entities.freezed.dart';
part 'assistant_entities.g.dart';

/// Role of a message in the conversation.
enum MessageRole {
  user,
  assistant,
  system,
}

/// Type of data reference in context.
enum DataReferenceType {
  card,
  record,
  lifeLogEntry,
}

/// Reference to user data used in AI context.
@freezed
sealed class DataReference with _$DataReference {
  const factory DataReference({
    required String id,
    required DataReferenceType type,
    required String title,
    String? excerpt,
  }) = _DataReference;

  factory DataReference.fromJson(Map<String, dynamic> json) =>
      _$DataReferenceFromJson(json);
}

/// A single message in the conversation.
@freezed
sealed class AssistantMessage with _$AssistantMessage {
  const factory AssistantMessage({
    required String id,
    required String content,
    required MessageRole role,
    required DateTime timestamp,
    @Default([]) List<DataReference> references,
  }) = _AssistantMessage;

  factory AssistantMessage.fromJson(Map<String, dynamic> json) =>
      _$AssistantMessageFromJson(json);
}

/// A conversation session with the AI assistant.
@freezed
sealed class Conversation with _$Conversation {
  const factory Conversation({
    required String id,
    @Default([]) List<AssistantMessage> messages,
    required DateTime createdAt,
    DateTime? lastMessageAt,
    String? title,
  }) = _Conversation;

  const Conversation._();

  factory Conversation.fromJson(Map<String, dynamic> json) =>
      _$ConversationFromJson(json);

  /// Get the last few messages for context (up to maxMessages).
  List<AssistantMessage> getRecentContext({int maxMessages = 10}) {
    if (messages.length <= maxMessages) return messages;
    return messages.sublist(messages.length - maxMessages);
  }

  /// Format messages for prompt injection.
  String formatForPrompt({int maxMessages = 10}) {
    final recent = getRecentContext(maxMessages: maxMessages);
    return recent.map((m) {
      final roleLabel = m.role == MessageRole.user ? 'User' : 'Assistant';
      return '$roleLabel: ${m.content}';
    }).join('\n\n');
  }
}

/// AI capability types available.
enum AICapability {
  chat,
  summarize,
  tag,
  search,
  transcribe,
}

/// Extension for AICapability display.
extension AICapabilityExtension on AICapability {
  String get displayName {
    switch (this) {
      case AICapability.chat:
        return 'Chat';
      case AICapability.summarize:
        return 'Summarize';
      case AICapability.tag:
        return 'Smart Tags';
      case AICapability.search:
        return 'Semantic Search';
      case AICapability.transcribe:
        return 'Voice Transcription';
    }
  }

  String get description {
    switch (this) {
      case AICapability.chat:
        return 'Ask questions about your data';
      case AICapability.summarize:
        return 'Generate summaries and digests';
      case AICapability.tag:
        return 'Suggest tags for your content';
      case AICapability.search:
        return 'Search using natural language';
      case AICapability.transcribe:
        return 'Convert voice to text';
    }
  }
}
