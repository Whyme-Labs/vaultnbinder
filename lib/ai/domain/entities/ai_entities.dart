import 'package:freezed_annotation/freezed_annotation.dart';

part 'ai_entities.freezed.dart';
part 'ai_entities.g.dart';

/// State of the AI model.
enum AIModelStatus {
  notDownloaded,
  downloading,
  installing, // Installing from bundled asset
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
      case AIModelStatus.installing:
        return 'Installing...';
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
  bool get isInProgress =>
      this == AIModelStatus.downloading ||
      this == AIModelStatus.installing ||
      this == AIModelStatus.loading;
}

/// AI model state.
@freezed
sealed class AIModelState with _$AIModelState {
  const factory AIModelState({
    @Default(AIModelStatus.notDownloaded) AIModelStatus status,
    @Default(0.0) double downloadProgress,
    @Default(0) int downloadedBytes,
    @Default(0) int totalBytes,
    @Default(0.0) double downloadSpeed, // bytes per second
    String? errorMessage,
    String? modelPath,
    @Default(false) bool isInitialized,
  }) = _AIModelState;

  const AIModelState._();

  /// Whether the model can be used for inference.
  bool get canInfer => status == AIModelStatus.ready;

  /// Human-readable download speed.
  String get downloadSpeedString {
    if (downloadSpeed <= 0) return '';
    if (downloadSpeed >= 1024 * 1024) {
      return '${(downloadSpeed / (1024 * 1024)).toStringAsFixed(1)} MB/s';
    } else if (downloadSpeed >= 1024) {
      return '${(downloadSpeed / 1024).toStringAsFixed(0)} KB/s';
    }
    return '${downloadSpeed.toStringAsFixed(0)} B/s';
  }

  /// Human-readable downloaded size.
  String get downloadedSizeString {
    if (downloadedBytes <= 0) return '';
    final mb = downloadedBytes / (1024 * 1024);
    return '${mb.toStringAsFixed(1)} MB';
  }

  /// Human-readable total size.
  String get totalSizeString {
    if (totalBytes <= 0) return '';
    final mb = totalBytes / (1024 * 1024);
    return '${mb.toStringAsFixed(0)} MB';
  }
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

  /// FunctionGemma 270M - Optimized for function calling (DEFAULT).
  /// Served from Cloudflare R2 for fast global delivery.
  /// ~271MB, perfect for filing suggestions, tagging, categorization.
  static const functionGemma = AIModelConfig(
    id: 'functiongemma-270m',
    name: 'FunctionGemma 270M',
    description: 'Optimized for function calling - filing, tagging, categorization',
    downloadUrl: 'https://pub-f1d59c3cda5f452fbd7700beb0f9dcc1.r2.dev/functiongemma-270M-it.task',
    sizeBytes: 271 * 1024 * 1024, // ~271 MB
    maxTokens: 2048,
    temperature: 0.3, // Lower temp for more deterministic function outputs
  );

  /// Gemma 3 1B model - For general conversation and complex tasks.
  /// Google's official MediaPipe release.
  static const gemma3_1B = AIModelConfig(
    id: 'gemma-3-1b',
    name: 'Gemma 3 1B',
    description: 'General purpose AI for complex tasks and conversation',
    downloadUrl: 'https://storage.googleapis.com/mediapipe-assets/gemma3-1b-it-int4.task',
    sizeBytes: 540 * 1024 * 1024, // ~540 MB
    maxTokens: 4096,
    temperature: 0.7,
  );

  /// All available models.
  static const List<AIModelConfig> all = [
    functionGemma,
    gemma3_1B,
  ];

  /// Default model - FunctionGemma for all structured operations.
  static const AIModelConfig defaultModel = functionGemma;
}

/// Enum for AI model types used by flutter_gemma.
enum AIModelType {
  /// FunctionGemma - optimized for function calling.
  functionGemma,

  /// Standard instruction-tuned Gemma.
  gemmaIt,
}

/// Extension for AIModelConfig to get the model type.
extension AIModelConfigExtension on AIModelConfig {
  /// Get the flutter_gemma ModelType for this config.
  AIModelType get modelType {
    if (id.contains('function')) {
      return AIModelType.functionGemma;
    }
    return AIModelType.gemmaIt;
  }
}
