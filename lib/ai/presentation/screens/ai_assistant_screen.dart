import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/ai_entities.dart';
import '../../domain/entities/assistant_entities.dart';
import '../providers/ai_providers.dart';

/// Main AI Assistant chat screen.
class AIAssistantScreen extends ConsumerStatefulWidget {
  const AIAssistantScreen({super.key});

  @override
  ConsumerState<AIAssistantScreen> createState() => _AIAssistantScreenState();
}

class _AIAssistantScreenState extends ConsumerState<AIAssistantScreen> {
  final _textController = TextEditingController();
  final _scrollController = ScrollController();
  bool _isGenerating = false;
  String _currentResponse = '';

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final conversation = ref.watch(aIChatNotifierProvider);
    final aiState = ref.watch(aIModelNotifierProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Assistant'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: conversation.messages.isEmpty
                ? null
                : () => ref.read(aIChatNotifierProvider.notifier).clearConversation(),
            tooltip: 'Clear chat',
          ),
        ],
      ),
      body: Column(
        children: [
          // AI Status banner if not ready
          if (!aiState.canInfer) _buildStatusBanner(theme, aiState),

          // Chat messages
          Expanded(
            child: conversation.messages.isEmpty && !_isGenerating
                ? _buildEmptyState(theme)
                : _buildMessageList(theme, conversation),
          ),

          // Input area
          _buildInputArea(theme, aiState.canInfer),
        ],
      ),
    );
  }

  Widget _buildStatusBanner(ThemeData theme, AIModelState state) {
    final colorScheme = theme.colorScheme;

    String message;
    late Widget trailing;

    switch (state.status) {
      case AIModelStatus.notDownloaded:
        message = 'AI model not installed';
        trailing = TextButton(
          onPressed: () => ref.read(aIModelNotifierProvider.notifier).initialize(),
          child: const Text('Install'),
        );
        break;
      case AIModelStatus.downloading:
      case AIModelStatus.installing:
        message = 'Installing AI model... ${(state.downloadProgress * 100).toInt()}%';
        trailing = SizedBox(
          width: 100,
          child: LinearProgressIndicator(value: state.downloadProgress),
        );
        break;
      case AIModelStatus.loading:
        message = 'Loading AI model...';
        trailing = const SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(strokeWidth: 2),
        );
        break;
      case AIModelStatus.error:
        message = state.errorMessage ?? 'AI error';
        trailing = TextButton(
          onPressed: () => ref.read(aIModelNotifierProvider.notifier).initialize(),
          child: const Text('Retry'),
        );
        break;
      default:
        return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: colorScheme.surfaceContainerHighest,
      child: Row(
        children: [
          Icon(
            state.status == AIModelStatus.error
                ? Icons.error_outline
                : Icons.smart_toy_outlined,
            size: 20,
            color: state.status == AIModelStatus.error
                ? colorScheme.error
                : colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          trailing,
        ],
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.smart_toy_outlined,
              size: 64,
              color: colorScheme.primary.withAlpha(128),
            ),
            const SizedBox(height: 16),
            Text(
              'Your Private AI Assistant',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Ask me anything about your notes and records. '
              'I have access to your data and can help you find, '
              'summarize, or organize information.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                _SuggestionChip(
                  label: 'Summarize my notes',
                  onTap: () => _sendMessage('Summarize my recent notes'),
                ),
                _SuggestionChip(
                  label: 'What did I write about?',
                  onTap: () => _sendMessage('What topics have I written about recently?'),
                ),
                _SuggestionChip(
                  label: 'Find important items',
                  onTap: () => _sendMessage('What are the most important items in my vault?'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageList(ThemeData theme, Conversation conversation) {
    final messages = [
      ...conversation.messages,
      if (_isGenerating && _currentResponse.isNotEmpty)
        AssistantMessage(
          id: 'generating',
          content: _currentResponse,
          role: MessageRole.assistant,
          timestamp: DateTime.now(),
        ),
    ];

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(16),
      itemCount: messages.length,
      itemBuilder: (context, index) => _MessageBubble(
        message: messages[index],
        isGenerating: index == messages.length - 1 && _isGenerating,
      ),
    );
  }

  Widget _buildInputArea(ThemeData theme, bool enabled) {
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(25),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                controller: _textController,
                decoration: InputDecoration(
                  hintText: enabled ? 'Ask me anything...' : 'AI not ready...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
                enabled: enabled && !_isGenerating,
                maxLines: 4,
                minLines: 1,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _sendMessage(_textController.text),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              icon: _isGenerating
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.send),
              onPressed: enabled && !_isGenerating
                  ? () => _sendMessage(_textController.text)
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _sendMessage(String content) async {
    if (content.trim().isEmpty || _isGenerating) return;

    _textController.clear();
    setState(() {
      _isGenerating = true;
      _currentResponse = '';
    });

    try {
      await for (final token
          in ref.read(aIChatNotifierProvider.notifier).sendMessageStream(content)) {
        setState(() {
          _currentResponse += token;
        });
        _scrollToBottom();
      }
    } finally {
      setState(() {
        _isGenerating = false;
        _currentResponse = '';
      });
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }
}

class _MessageBubble extends StatelessWidget {
  final AssistantMessage message;
  final bool isGenerating;

  const _MessageBubble({
    required this.message,
    this.isGenerating = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isUser = message.role == MessageRole.user;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment:
            isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isUser) ...[
            CircleAvatar(
              radius: 16,
              backgroundColor: colorScheme.primaryContainer,
              child: Icon(
                Icons.smart_toy,
                size: 18,
                color: colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isUser
                    ? colorScheme.primaryContainer
                    : colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(isUser ? 16 : 4),
                  bottomRight: Radius.circular(isUser ? 4 : 16),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SelectableText(
                    message.content,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: isUser
                          ? colorScheme.onPrimaryContainer
                          : colorScheme.onSurface,
                    ),
                  ),
                  if (isGenerating)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: colorScheme.primary,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (isUser) ...[
            const SizedBox(width: 8),
            CircleAvatar(
              radius: 16,
              backgroundColor: colorScheme.primary,
              child: Icon(
                Icons.person,
                size: 18,
                color: colorScheme.onPrimary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SuggestionChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _SuggestionChip({
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ActionChip(
      label: Text(label),
      onPressed: onTap,
      backgroundColor: colorScheme.surfaceContainerHighest,
    );
  }
}
