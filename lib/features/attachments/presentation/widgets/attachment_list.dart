import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/attachment_entity.dart';
import '../providers/attachment_providers.dart';

/// Widget displaying a list of attachments.
class AttachmentList extends ConsumerWidget {
  final String? cardId;
  final String? recordId;
  final bool showAddButton;
  final VoidCallback? onAddPressed;

  const AttachmentList({
    super.key,
    this.cardId,
    this.recordId,
    this.showAddButton = true,
    this.onAddPressed,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    AsyncValue<List<AttachmentModel>> attachmentsAsync;
    if (cardId != null) {
      attachmentsAsync = ref.watch(attachmentsForCardProvider(cardId!));
    } else if (recordId != null) {
      attachmentsAsync = ref.watch(attachmentsForRecordProvider(recordId!));
    } else {
      return const SizedBox.shrink();
    }

    return attachmentsAsync.when(
      data: (attachments) {
        if (attachments.isEmpty && !showAddButton) {
          return const SizedBox.shrink();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Attachments (${attachments.length})',
                  style: theme.textTheme.titleSmall,
                ),
                if (showAddButton)
                  TextButton.icon(
                    onPressed: onAddPressed,
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Add'),
                  ),
              ],
            ),
            if (attachments.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  'No attachments yet',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: attachments.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final attachment = attachments[index];
                  return AttachmentTile(
                    attachment: attachment,
                    onTap: () => _openAttachment(context, ref, attachment),
                    onDelete: () =>
                        _deleteAttachment(context, ref, attachment),
                  );
                },
              ),
          ],
        );
      },
      loading: () => const Center(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: CircularProgressIndicator(),
        ),
      ),
      error: (error, _) => Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text('Error loading attachments: $error'),
        ),
      ),
    );
  }

  Future<void> _openAttachment(
    BuildContext context,
    WidgetRef ref,
    AttachmentModel attachment,
  ) async {
    // Show loading dialog while decrypting
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: Card(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Decrypting file...'),
              ],
            ),
          ),
        ),
      ),
    );

    try {
      final content = await ref.read(
        attachmentContentProvider(attachment.id).future,
      );

      if (context.mounted) {
        Navigator.pop(context); // Close loading dialog

        // Show preview based on type
        if (attachment.attachmentType == AttachmentType.image) {
          _showImagePreview(context, attachment, content);
        } else {
          // Show file info for non-image files
          _showFileInfo(context, attachment);
        }
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context); // Close loading dialog
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to open file: $e')),
        );
      }
    }
  }

  void _showImagePreview(
    BuildContext context,
    AttachmentModel attachment,
    Uint8List content,
  ) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppBar(
              title: Text(attachment.filename),
              leading: IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            Flexible(
              child: InteractiveViewer(
                child: Image.memory(content),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showFileInfo(BuildContext context, AttachmentModel attachment) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(attachment.filename),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _infoRow('Type', attachment.attachmentType.displayName),
            _infoRow('Size', attachment.formattedFileSize),
            _infoRow('MIME', attachment.mimeType),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 60,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Future<void> _deleteAttachment(
    BuildContext context,
    WidgetRef ref,
    AttachmentModel attachment,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Attachment?'),
        content: Text('Delete "${attachment.filename}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref
          .read(attachmentNotifierProvider.notifier)
          .deleteAttachment(attachment.id);
    }
  }
}

/// Tile widget for a single attachment.
class AttachmentTile extends StatelessWidget {
  final AttachmentModel attachment;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  const AttachmentTile({
    super.key,
    required this.attachment,
    this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(8),
        ),
        child: attachment.thumbnail != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.memory(
                  attachment.thumbnail!,
                  fit: BoxFit.cover,
                ),
              )
            : Icon(
                _getIcon(attachment.attachmentType),
                color: colorScheme.onSurfaceVariant,
              ),
      ),
      title: Text(
        attachment.filename,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        '${attachment.attachmentType.displayName} - ${attachment.formattedFileSize}',
        style: TextStyle(color: colorScheme.onSurfaceVariant),
      ),
      trailing: IconButton(
        icon: const Icon(Icons.delete_outline),
        onPressed: onDelete,
      ),
      onTap: onTap,
    );
  }

  IconData _getIcon(AttachmentType type) {
    switch (type) {
      case AttachmentType.image:
        return Icons.image;
      case AttachmentType.video:
        return Icons.videocam;
      case AttachmentType.audio:
        return Icons.audiotrack;
      case AttachmentType.pdf:
        return Icons.picture_as_pdf;
      case AttachmentType.document:
        return Icons.description;
      case AttachmentType.other:
        return Icons.insert_drive_file;
    }
  }
}
