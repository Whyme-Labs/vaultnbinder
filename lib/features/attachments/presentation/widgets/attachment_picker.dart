import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';

import '../../domain/entities/attachment_entity.dart';
import '../providers/attachment_providers.dart';

/// Widget for picking and adding attachments.
class AttachmentPicker extends ConsumerStatefulWidget {
  final String? cardId;
  final String? recordId;
  final VoidCallback? onAttachmentAdded;

  const AttachmentPicker({
    super.key,
    this.cardId,
    this.recordId,
    this.onAttachmentAdded,
  });

  @override
  ConsumerState<AttachmentPicker> createState() => _AttachmentPickerState();
}

class _AttachmentPickerState extends ConsumerState<AttachmentPicker> {
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_isLoading) const LinearProgressIndicator(),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildOption(
                theme: theme,
                icon: Icons.camera_alt,
                label: 'Camera',
                onTap: _takePhoto,
              ),
              _buildOption(
                theme: theme,
                icon: Icons.photo_library,
                label: 'Gallery',
                onTap: _pickFromGallery,
              ),
              _buildOption(
                theme: theme,
                icon: Icons.attach_file,
                label: 'File',
                onTap: _pickFile,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildOption({
    required ThemeData theme,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: _isLoading ? null : onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: theme.colorScheme.onPrimaryContainer,
                size: 28,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: theme.textTheme.labelMedium,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _takePhoto() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 2048,
      maxHeight: 2048,
      imageQuality: 85,
    );

    if (image != null) {
      await _addAttachment(
        filename: image.name,
        path: image.path,
        mimeType: _getMimeType(image.name),
      );
    }
  }

  Future<void> _pickFromGallery() async {
    final picker = ImagePicker();
    final images = await picker.pickMultiImage(
      maxWidth: 2048,
      maxHeight: 2048,
      imageQuality: 85,
    );

    for (final image in images) {
      await _addAttachment(
        filename: image.name,
        path: image.path,
        mimeType: _getMimeType(image.name),
      );
    }
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.any,
    );

    if (result != null) {
      for (final file in result.files) {
        if (file.path != null) {
          await _addAttachment(
            filename: file.name,
            path: file.path!,
            mimeType: _getMimeType(file.name),
          );
        }
      }
    }
  }

  Future<void> _addAttachment({
    required String filename,
    required String path,
    required String mimeType,
  }) async {
    setState(() => _isLoading = true);

    try {
      final file = File(path);
      final fileData = await file.readAsBytes();

      // Generate thumbnail for images
      Uint8List? thumbnail;
      if (mimeType.startsWith('image/')) {
        thumbnail = await _generateThumbnail(file);
      }

      final notifier = ref.read(attachmentNotifierProvider.notifier);
      await notifier.createAttachment(
        CreateAttachmentInput(
          filename: filename,
          mimeType: mimeType,
          fileData: fileData,
          thumbnail: thumbnail,
          cardId: widget.cardId,
          recordId: widget.recordId,
        ),
      );

      widget.onAttachmentAdded?.call();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to add attachment: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<Uint8List?> _generateThumbnail(File imageFile) async {
    // For now, we'll skip thumbnail generation
    // In a real app, you'd use image processing library
    // to create a smaller version
    return null;
  }

  String _getMimeType(String filename) {
    final ext = filename.split('.').last.toLowerCase();
    switch (ext) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'gif':
        return 'image/gif';
      case 'webp':
        return 'image/webp';
      case 'heic':
      case 'heif':
        return 'image/heic';
      case 'mp4':
        return 'video/mp4';
      case 'mov':
        return 'video/quicktime';
      case 'mp3':
        return 'audio/mpeg';
      case 'm4a':
        return 'audio/mp4';
      case 'wav':
        return 'audio/wav';
      case 'pdf':
        return 'application/pdf';
      case 'doc':
        return 'application/msword';
      case 'docx':
        return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
      case 'xls':
        return 'application/vnd.ms-excel';
      case 'xlsx':
        return 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';
      case 'txt':
        return 'text/plain';
      case 'json':
        return 'application/json';
      default:
        return 'application/octet-stream';
    }
  }
}

/// Bottom sheet for adding attachments.
Future<void> showAttachmentPickerSheet(
  BuildContext context, {
  String? cardId,
  String? recordId,
  VoidCallback? onAttachmentAdded,
}) async {
  await showModalBottomSheet(
    context: context,
    builder: (context) => AttachmentPicker(
      cardId: cardId,
      recordId: recordId,
      onAttachmentAdded: () {
        onAttachmentAdded?.call();
        Navigator.pop(context);
      },
    ),
  );
}
