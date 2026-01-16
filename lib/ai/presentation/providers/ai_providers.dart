import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';

import '../../../features/binder/presentation/providers/record_providers.dart';
import '../../../features/cards/presentation/providers/card_providers.dart';
import '../../data/services/ai_assistant_service.dart';
import '../../data/services/filing_analyzer.dart';
import '../../data/services/gemma_service.dart';
import '../../data/services/summarization_service.dart';
import '../../data/services/tagging_service.dart';
import '../../domain/entities/ai_entities.dart';
import '../../domain/entities/assistant_entities.dart';

part 'ai_providers.g.dart';

/// Provider for the GemmaService singleton.
@Riverpod(keepAlive: true)
GemmaService gemmaService(Ref ref) {
  final service = GemmaService();
  ref.onDispose(() => service.dispose());
  return service;
}

/// Provider for the FilingAnalyzer.
@riverpod
FilingAnalyzer filingAnalyzer(Ref ref) {
  final gemmaService = ref.watch(gemmaServiceProvider);
  return FilingAnalyzer(gemmaService: gemmaService);
}

/// Provider for the current AI model state.
@riverpod
Stream<AIModelState> aiModelState(Ref ref) {
  final service = ref.watch(gemmaServiceProvider);
  return service.stateStream;
}

/// Provider for whether AI is ready.
/// Watches the AIModelNotifier state so it updates when model status changes.
@riverpod
bool isAIReady(Ref ref) {
  final modelState = ref.watch(aIModelNotifierProvider);
  return modelState.status == AIModelStatus.ready;
}

/// Notifier for managing AI model operations.
@riverpod
class AIModelNotifier extends _$AIModelNotifier {
  StreamSubscription<AIModelState>? _subscription;

  @override
  AIModelState build() {
    final service = ref.watch(gemmaServiceProvider);

    // Cancel previous subscription
    _subscription?.cancel();

    // Listen to state changes from the service
    _subscription = service.stateStream.listen((newState) {
      state = newState;
    });

    // Clean up on dispose
    ref.onDispose(() {
      _subscription?.cancel();
    });

    return service.state;
  }

  /// Initialize the AI service.
  Future<void> initialize() async {
    final service = ref.read(gemmaServiceProvider);
    await service.initialize();
    state = service.state;
  }

  /// Install model from bundled asset or network.
  Future<void> installModel() async {
    final service = ref.read(gemmaServiceProvider);

    // Immediately update state to show downloading
    state = state.copyWith(status: AIModelStatus.downloading);

    // State updates happen via the stream listener in build()
    await service.installFromAsset();
  }

  /// Download the model.
  @Deprecated('Use installModel instead. This is a fallback for development.')
  Future<void> downloadModel({
    AIModelConfig config = AIModels.defaultModel,
  }) async {
    final service = ref.read(gemmaServiceProvider);
    // ignore: deprecated_member_use_from_same_package
    await service.downloadModel(
      config: config,
      onProgress: (progress) {
        state = state.copyWith(downloadProgress: progress);
      },
    );
    state = service.state;
  }

  /// Load an already-downloaded model.
  Future<void> loadModel() async {
    final service = ref.read(gemmaServiceProvider);
    // State updates happen via the stream listener in build()
    await service.loadModel();
  }

  /// Delete the model.
  Future<void> deleteModel() async {
    final service = ref.read(gemmaServiceProvider);
    // State updates happen via the stream listener in build()
    await service.deleteModel();
  }
}

/// Provider for available AI models.
@riverpod
List<AIModelConfig> availableModels(Ref ref) {
  return AIModels.all;
}

/// Provider for the default AI model.
@riverpod
AIModelConfig defaultModel(Ref ref) {
  return AIModels.defaultModel;
}

// ============================================================
// AI ASSISTANT PROVIDERS
// ============================================================

/// Provider for the AI Assistant Service.
@Riverpod(keepAlive: true)
AIAssistantService aiAssistantService(Ref ref) {
  final gemmaService = ref.watch(gemmaServiceProvider);
  final cardRepo = ref.watch(cardRepositoryProvider);
  final recordRepo = ref.watch(recordRepositoryProvider);

  return AIAssistantService(
    gemmaService: gemmaService,
    cardRepository: cardRepo,
    recordRepository: recordRepo,
  );
}

/// Provider for the Tagging Service.
@riverpod
TaggingService taggingService(Ref ref) {
  final gemmaService = ref.watch(gemmaServiceProvider);
  return TaggingService(gemmaService: gemmaService);
}

/// Provider for the Summarization Service.
@riverpod
SummarizationService summarizationService(Ref ref) {
  final gemmaService = ref.watch(gemmaServiceProvider);
  return SummarizationService(gemmaService: gemmaService);
}

// ============================================================
// CHAT STATE MANAGEMENT
// ============================================================

/// Notifier for managing AI chat conversations.
@riverpod
class AIChatNotifier extends _$AIChatNotifier {
  @override
  Conversation build() {
    return Conversation(
      id: const Uuid().v4(),
      messages: [],
      createdAt: DateTime.now(),
    );
  }

  /// Send a message and get a response (non-streaming).
  Future<void> sendMessage(String content) async {
    if (content.trim().isEmpty) return;

    // Add user message
    final userMessage = AssistantMessage(
      id: const Uuid().v4(),
      content: content,
      role: MessageRole.user,
      timestamp: DateTime.now(),
    );

    state = state.copyWith(
      messages: [...state.messages, userMessage],
      lastMessageAt: DateTime.now(),
    );

    // Generate response
    final assistant = ref.read(aiAssistantServiceProvider);
    try {
      final response = await assistant.chat(content, conversation: state);

      // Add assistant response
      final assistantMessage = AssistantMessage(
        id: const Uuid().v4(),
        content: response,
        role: MessageRole.assistant,
        timestamp: DateTime.now(),
      );

      state = state.copyWith(
        messages: [...state.messages, assistantMessage],
        lastMessageAt: DateTime.now(),
      );
    } catch (e) {
      // Add error message
      final errorMessage = AssistantMessage(
        id: const Uuid().v4(),
        content: 'Sorry, I encountered an error: $e',
        role: MessageRole.assistant,
        timestamp: DateTime.now(),
      );

      state = state.copyWith(
        messages: [...state.messages, errorMessage],
        lastMessageAt: DateTime.now(),
      );
    }
  }

  /// Send a message and stream the response.
  Stream<String> sendMessageStream(String content) async* {
    if (content.trim().isEmpty) return;

    // Add user message
    final userMessage = AssistantMessage(
      id: const Uuid().v4(),
      content: content,
      role: MessageRole.user,
      timestamp: DateTime.now(),
    );

    state = state.copyWith(
      messages: [...state.messages, userMessage],
      lastMessageAt: DateTime.now(),
    );

    // Generate streaming response
    final assistant = ref.read(aiAssistantServiceProvider);
    final buffer = StringBuffer();

    try {
      await for (final token in assistant.chatStream(content, conversation: state)) {
        buffer.write(token);
        yield token;
      }

      // Add complete assistant response
      final assistantMessage = AssistantMessage(
        id: const Uuid().v4(),
        content: buffer.toString(),
        role: MessageRole.assistant,
        timestamp: DateTime.now(),
      );

      state = state.copyWith(
        messages: [...state.messages, assistantMessage],
        lastMessageAt: DateTime.now(),
      );
    } catch (e) {
      // Add error message
      final errorMessage = AssistantMessage(
        id: const Uuid().v4(),
        content: 'Sorry, I encountered an error: $e',
        role: MessageRole.assistant,
        timestamp: DateTime.now(),
      );

      state = state.copyWith(
        messages: [...state.messages, errorMessage],
        lastMessageAt: DateTime.now(),
      );
    }
  }

  /// Clear the conversation.
  void clearConversation() {
    state = Conversation(
      id: const Uuid().v4(),
      messages: [],
      createdAt: DateTime.now(),
    );
  }

  /// Set conversation title.
  void setTitle(String title) {
    state = state.copyWith(title: title);
  }
}
