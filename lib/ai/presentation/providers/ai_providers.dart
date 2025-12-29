import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/services/filing_analyzer.dart';
import '../../data/services/gemma_service.dart';
import '../../domain/entities/ai_entities.dart';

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
@riverpod
bool isAIReady(Ref ref) {
  final service = ref.watch(gemmaServiceProvider);
  return service.isReady;
}

/// Notifier for managing AI model operations.
@riverpod
class AIModelNotifier extends _$AIModelNotifier {
  @override
  AIModelState build() {
    final service = ref.watch(gemmaServiceProvider);
    return service.state;
  }

  /// Initialize the AI service.
  Future<void> initialize() async {
    final service = ref.read(gemmaServiceProvider);
    await service.initialize();
    state = service.state;
  }

  /// Download the model.
  Future<void> downloadModel({
    AIModelConfig config = AIModels.defaultModel,
  }) async {
    final service = ref.read(gemmaServiceProvider);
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
    await service.loadModel();
    state = service.state;
  }

  /// Delete the model.
  Future<void> deleteModel() async {
    final service = ref.read(gemmaServiceProvider);
    await service.deleteModel();
    state = service.state;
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
