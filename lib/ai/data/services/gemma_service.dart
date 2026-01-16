import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_gemma/flutter_gemma.dart';
import 'package:path_provider/path_provider.dart';
import 'package:vaultnbinder_client/vaultnbinder_server_client.dart' as server;

import '../../domain/entities/ai_entities.dart';

/// Constants for Gemma models.
/// Updated for 2025/2026 - FunctionGemma as default for structured operations.
class _ModelConstants {
  /// FunctionGemma model file name.
  static const String modelFileName = 'functiongemma-270M-it.task';

  /// Default server URL for fetching model download info.
  static const String defaultServerUrl =
      'https://vaultnbinder.api.serverpod.space/';

  /// FunctionGemma 270M - Served from Cloudflare R2.
  /// Optimized for function calling (filing, tagging, categorization).
  static const String functionGemmaUrl =
      'https://pub-f1d59c3cda5f452fbd7700beb0f9dcc1.r2.dev/functiongemma-270M-it.task';

  /// Default model URL - FunctionGemma from Cloudflare R2.
  static const String defaultModelUrl = functionGemmaUrl;
}

/// Service for managing the Gemma AI model.
class GemmaService {
  /// Creates a GemmaService.
  ///
  /// [serverUrl] - Optional Serverpod server URL for fetching model config.
  ///               Defaults to the production Serverpod URL.
  /// [huggingFaceToken] - Optional HuggingFace token for gated models.
  GemmaService({String? serverUrl, String? huggingFaceToken})
      : _serverUrl = serverUrl ?? _ModelConstants.defaultServerUrl,
        _huggingFaceToken = huggingFaceToken;

  final String _serverUrl;
  final String? _huggingFaceToken;
  server.Client? _serverClient;

  InferenceModel? _model;
  AIModelState _state = const AIModelState();
  final _stateController = StreamController<AIModelState>.broadcast();

  // Download speed tracking
  DateTime? _lastProgressTime;
  double _lastProgress = 0.0;
  final int _totalModelBytes = AIModels.defaultModel.sizeBytes;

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

      // Check if model is already installed via flutter_gemma
      final isInstalled = await _checkModelInstalled();

      if (isInstalled) {
        // Model was loaded in _checkModelInstalled
        _updateState(_state.copyWith(
          status: AIModelStatus.ready,
          isInitialized: true,
        ));
      } else {
        // Model not installed - show as not downloaded
        // User needs to click Install to trigger _installFromAsset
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

  /// Check if model is already installed via flutter_gemma.
  /// Returns true if model is loaded and ready.
  Future<bool> _checkModelInstalled() async {
    try {
      // Try to get the active model - if it works, model is already loaded
      final model = await FlutterGemma.getActiveModel(
        maxTokens: AIModels.defaultModel.maxTokens,
        preferredBackend: PreferredBackend.gpu,
      );
      // If we get here without exception, model is ready
      _model = model;
      return true;
    } catch (e) {
      debugPrint('GemmaService: Model not active in memory: $e');

      // Check if model file exists on disk (downloaded but not loaded)
      final modelPath = await _findExistingModelPath();
      if (modelPath != null) {
        debugPrint('GemmaService: Model file found on disk at $modelPath, registering with flutter_gemma...');
        // Model exists on disk but not registered - install from local path
        try {
          await _installFromLocalPath(modelPath);
          return _model != null;
        } catch (installError) {
          debugPrint('GemmaService: Auto-install failed: $installError');
          // Model file might be corrupted, need to re-download
          return false;
        }
      }

      return false;
    }
  }

  /// Find existing model file path on disk.
  Future<String?> _findExistingModelPath() async {
    try {
      final appDir = await getApplicationDocumentsDirectory();

      // Check common locations where flutter_gemma stores models
      final possiblePaths = [
        '${appDir.path}/${_ModelConstants.modelFileName}',
        '${appDir.path}/functiongemma-270M-it.task',
        '${appDir.path}/gemma_model.bin',
        '${appDir.path}/models/gemma_model.bin',
      ];

      for (final path in possiblePaths) {
        final file = File(path);
        if (await file.exists()) {
          final size = await file.length();
          debugPrint('GemmaService: Found model at $path (${(size / (1024 * 1024)).toStringAsFixed(1)} MB)');
          // Verify it's not a partial download (should be > 200MB for FunctionGemma)
          if (size > 200 * 1024 * 1024) {
            return path;
          } else {
            debugPrint('GemmaService: Model file too small, might be corrupted');
          }
        }
      }

      return null;
    } catch (e) {
      debugPrint('GemmaService: Error finding model file: $e');
      return null;
    }
  }

  /// Get the flutter_gemma ModelType for the current model config.
  ///
  /// Note: Using gemmaIt for all models since the FunctionGemma model
  /// from Sasha Denisov doesn't seem to respond to function calling format.
  /// We use simple JSON prompts instead.
  ModelType _getModelType() {
    // Use standard instruction-tuned format for all models
    // The "function" model works better with simple JSON prompts
    return ModelType.gemmaIt;
  }

  /// Install model (public method).
  ///
  /// Priority order:
  /// 1. Local file (for desktop development)
  /// 2. HuggingFace (if token provided)
  /// 3. Google's public model URL
  Future<void> installFromAsset() async {
    // First try local file installation (for desktop/development)
    final localPath = await _findLocalModelFile();
    if (localPath != null) {
      await _installFromLocalPath(localPath);
      return;
    }

    // Fall back to network download
    if (_huggingFaceToken != null) {
      await _installFromHuggingFace();
    } else {
      await _installFromNetwork();
    }
  }

  /// Find the local model file for development/desktop.
  Future<String?> _findLocalModelFile() async {
    // Check common locations for the model file
    final possiblePaths = <String>[];

    if (Platform.isMacOS || Platform.isLinux || Platform.isWindows) {
      // Development: project assets folder (FunctionGemma)
      possiblePaths.addAll([
        '/Users/sohweimeng/Documents/projects/vaultnbinder/assets/models/functiongemma-270M-it.task',
        '${Directory.current.path}/assets/models/functiongemma-270M-it.task',
        '/Users/sohweimeng/Documents/projects/vaultnbinder/assets/models/${_ModelConstants.modelFileName}',
        '${Directory.current.path}/assets/models/${_ModelConstants.modelFileName}',
      ]);

      if (Platform.isMacOS) {
        // macOS bundle (release)
        possiblePaths.add(
          '${Platform.resolvedExecutable.replaceAll('/MacOS/vaultnbinder', '')}/Resources/flutter_assets/assets/models/${_ModelConstants.modelFileName}',
        );
      }
    }

    for (final path in possiblePaths) {
      debugPrint('GemmaService: Checking for model at: $path');
      final file = File(path);
      if (await file.exists()) {
        debugPrint('GemmaService: Found local model at: $path');
        return path;
      }
    }

    debugPrint('GemmaService: No local model file found');
    return null;
  }

  /// Install model from a local file path.
  Future<void> _installFromLocalPath(String filePath) async {
    try {
      _updateState(_state.copyWith(
        status: AIModelStatus.downloading,
        downloadProgress: 0.0,
      ));

      debugPrint('GemmaService: Installing from local path: $filePath');
      debugPrint('GemmaService: Using model type: ${_getModelType()}');

      // Use FlutterGemma's local file installation with correct model type
      final installer = FlutterGemma.installModel(modelType: _getModelType())
          .fromAsset(filePath)
          .withProgress((progress) {
            final normalizedProgress = progress / 100.0;
            debugPrint('GemmaService: Install progress: ${progress.toStringAsFixed(1)}%');
            _updateState(_state.copyWith(
              downloadProgress: normalizedProgress,
            ));
          });

      await installer.install();

      _updateState(_state.copyWith(
        status: AIModelStatus.downloaded,
        downloadProgress: 1.0,
      ));

      // Auto-load after install
      await loadModel();
    } catch (e) {
      debugPrint('GemmaService: Local install failed: $e');
      _updateState(_state.copyWith(
        status: AIModelStatus.error,
        errorMessage: 'Failed to install model: $e',
      ));
    }
  }

  /// Install model with HuggingFace token (for gated models).
  /// Falls back to Google MediaPipe URL which is public.
  Future<void> _installFromHuggingFace() async {
    // Token provided but we now use Google's public URL by default
    // Just use the standard network install
    await _installFromNetwork();
  }

  /// Fetch the model download URL from the server.
  ///
  /// Returns the URL from the server, or falls back to a default URL if
  /// the server is unavailable.
  Future<String> _fetchModelUrl() async {
    try {
      debugPrint('GemmaService: Fetching model URL from server...');
      _serverClient ??= server.Client(_serverUrl);

      final modelInfo = await _serverClient!.model.getModelDownloadInfo();
      debugPrint('GemmaService: Got model URL from server: ${modelInfo.url}');
      debugPrint('GemmaService: Model version: ${modelInfo.version}');
      debugPrint('GemmaService: Model size: ${modelInfo.sizeBytes} bytes');

      return modelInfo.url;
    } catch (e) {
      debugPrint('GemmaService: Failed to fetch model URL from server: $e');
      debugPrint('GemmaService: Using Google MediaPipe URL (public, no auth)');
      return _ModelConstants.defaultModelUrl;
    }
  }

  /// Install model via network download.
  /// Uses Google MediaPipe URL which is publicly available (no auth required).
  Future<void> _installFromNetwork() async {
    try {
      // Reset speed tracking
      _lastProgressTime = DateTime.now();
      _lastProgress = 0.0;

      _updateState(_state.copyWith(
        status: AIModelStatus.downloading,
        downloadProgress: 0.0,
        downloadedBytes: 0,
        totalBytes: _totalModelBytes,
        downloadSpeed: 0.0,
      ));

      debugPrint('GemmaService: Installing from network...');
      debugPrint('GemmaService: Using model type: ${_getModelType()}');

      // Try to get URL from server first, fall back to default FunctionGemma URL
      final modelUrl = await _fetchModelUrl();
      debugPrint('GemmaService: Downloading from: $modelUrl');

      // Use gemmaIt for all models - FunctionGemma format doesn't work well
      // with the model from Sasha Denisov, simple JSON prompts work better
      final modelType = _getModelType();
      debugPrint('GemmaService: Using model type: $modelType');

      await FlutterGemma.installModel(modelType: modelType)
          .fromNetwork(modelUrl)
          .withProgress((progress) {
            final normalizedProgress = progress / 100.0;
            final now = DateTime.now();

            // Calculate download speed
            double speed = 0.0;
            if (_lastProgressTime != null) {
              final elapsed = now.difference(_lastProgressTime!).inMilliseconds;
              if (elapsed > 0) {
                final progressDelta = normalizedProgress - _lastProgress;
                final bytesDelta = (progressDelta * _totalModelBytes).toInt();
                speed = (bytesDelta / elapsed) * 1000; // bytes per second
              }
            }

            final downloadedBytes = (normalizedProgress * _totalModelBytes).toInt();

            debugPrint('GemmaService: Download progress: ${progress.toStringAsFixed(1)}% | ${(speed / (1024 * 1024)).toStringAsFixed(2)} MB/s');

            _updateState(_state.copyWith(
              downloadProgress: normalizedProgress,
              downloadedBytes: downloadedBytes,
              totalBytes: _totalModelBytes,
              downloadSpeed: speed,
            ));

            _lastProgressTime = now;
            _lastProgress = normalizedProgress;
          })
          .install();

      _updateState(_state.copyWith(
        status: AIModelStatus.downloaded,
        downloadProgress: 1.0,
        downloadedBytes: _totalModelBytes,
        downloadSpeed: 0.0,
      ));

      // Auto-load after download
      await loadModel();
    } catch (e) {
      final errorStr = e.toString().toLowerCase();
      String errorMessage;

      if (errorStr.contains('404') || errorStr.contains('not found')) {
        errorMessage = 'Model download failed (404). '
            'The model file was not found at the download URL. '
            'Please check your internet connection and try again.';
      } else if (errorStr.contains('401') || errorStr.contains('403') || errorStr.contains('unauthorized')) {
        errorMessage = 'Authentication error. '
            'HuggingFace may require login for this model. '
            'Try hosting the model on your own server.';
      } else if (errorStr.contains('network') || errorStr.contains('connection')) {
        errorMessage = 'Network error. Please check your internet connection.';
      } else {
        errorMessage = 'Failed to download model: $e';
      }

      _updateState(_state.copyWith(
        status: AIModelStatus.error,
        errorMessage: errorMessage,
      ));
    }
  }

  /// Download the model from network (fallback if asset not bundled).
  @Deprecated('Use bundled asset model instead. This is a fallback for development.')
  Future<void> downloadModel({
    AIModelConfig config = AIModels.defaultModel,
    void Function(double progress)? onProgress,
  }) async {
    try {
      _updateState(_state.copyWith(
        status: AIModelStatus.downloading,
        downloadProgress: 0.0,
      ));

      // Install model from network (all models use standard instruction-tuned format)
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
    _serverClient?.close();
    _serverClient = null;
    _stateController.close();
  }
}
