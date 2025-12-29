import 'dart:async';
import 'dart:io';

import 'package:flutter_gemma/flutter_gemma.dart';
import 'package:path_provider/path_provider.dart';

import '../../domain/entities/ai_entities.dart';

/// Service for managing the Gemma AI model.
class GemmaService {
  GemmaService();

  InferenceModel? _model;
  AIModelState _state = const AIModelState();
  final _stateController = StreamController<AIModelState>.broadcast();

  /// Stream of model state changes.
  Stream<AIModelState> get stateStream => _stateController.stream;

  /// Current model state.
  AIModelState get state => _state;

  /// Whether the model is ready for inference.
  bool get isReady => _state.canInfer;

  /// Update the state and notify listeners.
  void _updateState(AIModelState newState) {
    _state = newState;
    _stateController.add(newState);
  }

  /// Initialize the service and check model status.
  Future<void> initialize() async {
    try {
      _updateState(_state.copyWith(status: AIModelStatus.loading));

      // Initialize FlutterGemma
      FlutterGemma.initialize(
        maxDownloadRetries: 3,
      );

      // Check if model is already installed
      final isInstalled = await _checkModelInstalled();

      if (isInstalled) {
        _updateState(_state.copyWith(
          status: AIModelStatus.downloaded,
        ));
        // Auto-load if model exists
        await loadModel();
      } else {
        _updateState(_state.copyWith(
          status: AIModelStatus.notDownloaded,
        ));
      }
    } catch (e) {
      _updateState(_state.copyWith(
        status: AIModelStatus.error,
        errorMessage: 'Failed to initialize: $e',
      ));
    }
  }

  /// Check if model is already installed.
  Future<bool> _checkModelInstalled() async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final modelDir = Directory('${appDir.path}/models');
      if (!await modelDir.exists()) {
        return false;
      }

      // Check for any .task or .bin files
      final files = await modelDir.list().toList();
      return files.any((f) =>
        f.path.endsWith('.task') || f.path.endsWith('.bin'));
    } catch (e) {
      return false;
    }
  }

  /// Download the model.
  Future<void> downloadModel({
    AIModelConfig config = AIModels.defaultModel,
    void Function(double progress)? onProgress,
  }) async {
    try {
      _updateState(_state.copyWith(
        status: AIModelStatus.downloading,
        downloadProgress: 0.0,
      ));

      // Install model from network
      await FlutterGemma.installModel(modelType: ModelType.gemmaIt)
          .fromNetwork(config.downloadUrl)
          .withProgress((progress) {
            final normalizedProgress = progress / 100.0;
            _updateState(_state.copyWith(
              downloadProgress: normalizedProgress,
            ));
            onProgress?.call(normalizedProgress);
          })
          .install();

      _updateState(_state.copyWith(
        status: AIModelStatus.downloaded,
        downloadProgress: 1.0,
      ));

      // Auto-load after download
      await loadModel();
    } catch (e) {
      _updateState(_state.copyWith(
        status: AIModelStatus.error,
        errorMessage: 'Download failed: $e',
      ));
      rethrow;
    }
  }

  /// Load an already-downloaded model.
  Future<void> loadModel() async {
    if (_state.status == AIModelStatus.ready) return;

    try {
      _updateState(_state.copyWith(status: AIModelStatus.loading));

      // Get the active model
      _model = await FlutterGemma.getActiveModel(
        maxTokens: AIModels.defaultModel.maxTokens,
        preferredBackend: PreferredBackend.gpu,
      );

      _updateState(_state.copyWith(
        status: AIModelStatus.ready,
        isInitialized: true,
      ));
    } catch (e) {
      _updateState(_state.copyWith(
        status: AIModelStatus.error,
        errorMessage: 'Failed to load model: $e',
      ));
    }
  }

  /// Generate a response from the model.
  Future<String> generate(String prompt) async {
    if (!isReady || _model == null) {
      throw StateError('Model is not ready. Current status: ${_state.status}');
    }

    try {
      // Create a new chat for each generation
      final chat = await _model!.createChat();

      // Add the prompt as a user message
      await chat.addQueryChunk(Message.text(
        text: prompt,
        isUser: true,
      ));

      // Generate response by collecting all tokens
      final buffer = StringBuffer();
      await for (final response in chat.generateChatResponseAsync()) {
        if (response is TextResponse) {
          buffer.write(response.token);
        }
      }

      return buffer.toString();
    } catch (e) {
      throw Exception('Generation failed: $e');
    }
  }

  /// Generate a streaming response from the model.
  Stream<String> generateStream(String prompt) async* {
    if (!isReady || _model == null) {
      throw StateError('Model is not ready. Current status: ${_state.status}');
    }

    try {
      // Create a new chat for streaming
      final chat = await _model!.createChat();

      // Add the prompt as a user message
      await chat.addQueryChunk(Message.text(
        text: prompt,
        isUser: true,
      ));

      // Stream response tokens
      await for (final response in chat.generateChatResponseAsync()) {
        if (response is TextResponse) {
          yield response.token;
        }
      }
    } catch (e) {
      throw Exception('Streaming generation failed: $e');
    }
  }

  /// Delete the downloaded model.
  Future<void> deleteModel() async {
    try {
      // Release existing model reference
      _model = null;

      // Delete model files
      final appDir = await getApplicationDocumentsDirectory();
      final modelDir = Directory('${appDir.path}/models');

      if (await modelDir.exists()) {
        await modelDir.delete(recursive: true);
      }

      _updateState(const AIModelState(
        status: AIModelStatus.notDownloaded,
      ));
    } catch (e) {
      _updateState(_state.copyWith(
        status: AIModelStatus.error,
        errorMessage: 'Failed to delete model: $e',
      ));
    }
  }

  /// Get the size of the downloaded model.
  Future<int?> getModelSize() async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final modelDir = Directory('${appDir.path}/models');

      if (!await modelDir.exists()) {
        return null;
      }

      int totalSize = 0;
      await for (final file in modelDir.list(recursive: true)) {
        if (file is File) {
          totalSize += await file.length();
        }
      }
      return totalSize;
    } catch (e) {
      return null;
    }
  }

  /// Dispose resources.
  void dispose() {
    _model = null;
    _stateController.close();
  }
}
