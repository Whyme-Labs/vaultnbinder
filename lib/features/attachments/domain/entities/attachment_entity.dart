import 'dart:convert';
import 'dart:typed_data';

import 'package:freezed_annotation/freezed_annotation.dart';

part 'attachment_entity.freezed.dart';
part 'attachment_entity.g.dart';

/// JSON converter for Uint8List to base64 string.
class Uint8ListConverter implements JsonConverter<Uint8List?, String?> {
  const Uint8ListConverter();

  @override
  Uint8List? fromJson(String? json) {
    if (json == null) return null;
    return base64Decode(json);
  }

  @override
  String? toJson(Uint8List? object) {
    if (object == null) return null;
    return base64Encode(object);
  }
}

/// Supported attachment types based on MIME type.
enum AttachmentType {
  image,
  video,
  audio,
  pdf,
  document,
  other;

  /// Get display name for the type.
  String get displayName {
    switch (this) {
      case AttachmentType.image:
        return 'Image';
      case AttachmentType.video:
        return 'Video';
      case AttachmentType.audio:
        return 'Audio';
      case AttachmentType.pdf:
        return 'PDF';
      case AttachmentType.document:
        return 'Document';
      case AttachmentType.other:
        return 'File';
    }
  }

  /// Determine type from MIME type string.
  static AttachmentType fromMimeType(String mimeType) {
    if (mimeType.startsWith('image/')) return AttachmentType.image;
    if (mimeType.startsWith('video/')) return AttachmentType.video;
    if (mimeType.startsWith('audio/')) return AttachmentType.audio;
    if (mimeType == 'application/pdf') return AttachmentType.pdf;
    if (mimeType.contains('document') ||
        mimeType.contains('text') ||
        mimeType.contains('spreadsheet') ||
        mimeType.contains('presentation')) {
      return AttachmentType.document;
    }
    return AttachmentType.other;
  }
}

/// Model representing a decrypted attachment.
@freezed
sealed class AttachmentModel with _$AttachmentModel {
  const factory AttachmentModel({
    required String id,
    required String filename,
    required String mimeType,
    required int fileSize,
    required String encryptedFilePath,
    @Uint8ListConverter() Uint8List? thumbnail,
    String? cardId,
    String? recordId,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _AttachmentModel;

  const AttachmentModel._();

  /// Get the attachment type based on MIME type.
  AttachmentType get attachmentType => AttachmentType.fromMimeType(mimeType);

  /// Get human-readable file size.
  String get formattedFileSize {
    if (fileSize < 1024) return '$fileSize B';
    if (fileSize < 1024 * 1024) {
      return '${(fileSize / 1024).toStringAsFixed(1)} KB';
    }
    if (fileSize < 1024 * 1024 * 1024) {
      return '${(fileSize / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(fileSize / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }

  /// Get file extension from filename.
  String get extension {
    final dotIndex = filename.lastIndexOf('.');
    if (dotIndex == -1 || dotIndex == filename.length - 1) return '';
    return filename.substring(dotIndex + 1).toLowerCase();
  }

  factory AttachmentModel.fromJson(Map<String, dynamic> json) =>
      _$AttachmentModelFromJson(json);
}

/// Input for creating a new attachment.
@freezed
sealed class CreateAttachmentInput with _$CreateAttachmentInput {
  const factory CreateAttachmentInput({
    required String filename,
    required String mimeType,
    required Uint8List fileData,
    Uint8List? thumbnail,
    String? cardId,
    String? recordId,
  }) = _CreateAttachmentInput;
}

/// Input for updating an attachment.
@freezed
sealed class UpdateAttachmentInput with _$UpdateAttachmentInput {
  const factory UpdateAttachmentInput({
    String? filename,
    String? cardId,
    String? recordId,
  }) = _UpdateAttachmentInput;
}
