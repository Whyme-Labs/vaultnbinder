import 'package:freezed_annotation/freezed_annotation.dart';

part 'ai_entities.freezed.dart';
part 'ai_entities.g.dart';

/// State of the AI model.
enum AIModelStatus {
  notDownloaded,
  downloading,
  downloaded,
  loading,
  ready,
  error,
}

/// Extension for AI model status display.
extension AIModelStatusExtension on AIModelStatus {
  String get displayName {
    switch (this) {
      case AIModelStatus.notDownloaded:
        return 'Not Downloaded';
      case AIModelStatus.downloading:
        return 'Downloading...';
      case AIModelStatus.downloaded:
        return 'Downloaded';
      case AIModelStatus.loading:
        return 'Loading...';
      case AIModelStatus.ready:
        return 'Ready';
      case AIModelStatus.error:
        return 'Error';
    }
  }

  bool get isReady => this == AIModelStatus.ready;
  bool get isAvailable =>
      this == AIModelStatus.downloaded || this == AIModelStatus.ready;
}

/// AI model state.
@freezed
sealed class AIModelState with _$AIModelState {
  const factory AIModelState({
    @Default(AIModelStatus.notDownloaded) AIModelStatus status,
    @Default(0.0) double downloadProgress,
    String? errorMessage,
    String? modelPath,
    @Default(false) bool isInitialized,
  }) = _AIModelState;

  const AIModelState._();

  /// Whether the model can be used for inference.
  bool get canInfer => status == AIModelStatus.ready;
}

/// Result of AI filing analysis.
@freezed
sealed class FilingAnalysisResult with _$FilingAnalysisResult {
  const factory FilingAnalysisResult({
    required String recordType,
    required double confidence,
    required Map<String, dynamic> suggestedFields,
    String? evidence,
    @Default([]) List<String> detectedEntities,
  }) = _FilingAnalysisResult;

  factory FilingAnalysisResult.fromJson(Map<String, dynamic> json) =>
      _$FilingAnalysisResultFromJson(json);
}

/// Available model configurations.
@freezed
sealed class AIModelConfig with _$AIModelConfig {
  const factory AIModelConfig({
    required String id,
    required String name,
    required String description,
    required String downloadUrl,
    required int sizeBytes,
    @Default(2048) int maxTokens,
    @Default(0.7) double temperature,
  }) = _AIModelConfig;

  factory AIModelConfig.fromJson(Map<String, dynamic> json) =>
      _$AIModelConfigFromJson(json);

  const AIModelConfig._();

  /// Human-readable size string.
  String get sizeString {
    final mb = sizeBytes / (1024 * 1024);
    if (mb >= 1024) {
      return '${(mb / 1024).toStringAsFixed(1)} GB';
    }
    return '${mb.toStringAsFixed(0)} MB';
  }
}

/// Predefined model configurations.
class AIModels {
  AIModels._();

  /// Gemma 2B model (smaller, faster).
  static const gemma2B = AIModelConfig(
    id: 'gemma-2b',
    name: 'Gemma 2B',
    description: 'Smaller model, faster inference, lower accuracy',
    downloadUrl:
        'https://huggingface.co/bartowski/gemma-2-2b-it-GGUF/resolve/main/gemma-2-2b-it-Q4_K_M.gguf',
    sizeBytes: 1500 * 1024 * 1024, // ~1.5 GB
    maxTokens: 2048,
    temperature: 0.7,
  );

  /// Gemma 3 Nano model (optimized for mobile).
  static const gemma3Nano = AIModelConfig(
    id: 'gemma-3-nano',
    name: 'Gemma 3 Nano',
    description: 'Optimized for mobile, best balance of speed and accuracy',
    downloadUrl:
        'https://storage.googleapis.com/mediapipe-assets/gemma3-1b-it-int4.task',
    sizeBytes: 800 * 1024 * 1024, // ~800 MB
    maxTokens: 4096,
    temperature: 0.7,
  );

  /// All available models.
  static const List<AIModelConfig> all = [gemma3Nano, gemma2B];

  /// Default model.
  static const AIModelConfig defaultModel = gemma3Nano;
}
