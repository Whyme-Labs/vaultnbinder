import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

/// Endpoint for AI model configuration and download URLs.
class ModelEndpoint extends Endpoint {
  /// Get the download URL for the AI model.
  ///
  /// Returns the URL where clients can download the Gemma model.
  /// The URL is configured server-side, allowing easy updates without
  /// requiring app updates.
  Future<ModelDownloadInfo> getModelDownloadInfo(Session session) async {
    // FunctionGemma 270M - optimized for function calling (filing, tagging, etc.)
    // Served from Cloudflare R2 for fast global delivery
    const modelUrl = String.fromEnvironment(
      'AI_MODEL_URL',
      defaultValue:
          'https://pub-f1d59c3cda5f452fbd7700beb0f9dcc1.r2.dev/functiongemma-270M-it.task',
    );

    const modelVersion = '1.0.0';
    const modelSizeBytes = 271 * 1024 * 1024; // ~271 MB (FunctionGemma 270M)

    return ModelDownloadInfo(
      url: modelUrl,
      version: modelVersion,
      sizeBytes: modelSizeBytes,
      checksum: null, // TODO: Add SHA256 checksum for integrity verification
    );
  }
}
