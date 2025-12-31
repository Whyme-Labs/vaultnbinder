import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Screen to display the generated seed phrase to the user.
///
/// The user must write down the 24-word seed phrase before proceeding.
class SeedPhraseScreen extends ConsumerStatefulWidget {
  final VoidCallback onContinue;
  final String mnemonic;

  const SeedPhraseScreen({
    super.key,
    required this.onContinue,
    required this.mnemonic,
  });

  @override
  ConsumerState<SeedPhraseScreen> createState() => _SeedPhraseScreenState();
}

class _SeedPhraseScreenState extends ConsumerState<SeedPhraseScreen> {
  bool _hasWrittenDown = false;
  bool _showWords = false;

  List<String> get _words => widget.mnemonic.split(' ');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Recovery Phrase'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Warning banner
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.colorScheme.errorContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      color: theme.colorScheme.error,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Write down these 24 words in order. This is the ONLY way to recover your vault.',
                        style: TextStyle(
                          color: theme.colorScheme.onErrorContainer,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Show/Hide toggle
              Center(
                child: TextButton.icon(
                  onPressed: () {
                    setState(() {
                      _showWords = !_showWords;
                    });
                  },
                  icon: Icon(_showWords ? Icons.visibility_off : Icons.visibility),
                  label: Text(_showWords ? 'Hide Words' : 'Show Words'),
                ),
              ),
              const SizedBox(height: 16),

              // Word grid
              Expanded(
                child: _showWords
                    ? _buildWordGrid(theme)
                    : _buildHiddenPlaceholder(theme),
              ),

              // Copy button
              if (_showWords)
                TextButton.icon(
                  onPressed: _copyToClipboard,
                  icon: const Icon(Icons.copy),
                  label: const Text('Copy to Clipboard'),
                ),
              const SizedBox(height: 16),

              // Checkbox
              CheckboxListTile(
                value: _hasWrittenDown,
                onChanged: (value) {
                  setState(() {
                    _hasWrittenDown = value ?? false;
                  });
                },
                title: const Text('I have written down my recovery phrase'),
                subtitle: const Text('Store it somewhere safe and private'),
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
              ),
              const SizedBox(height: 16),

              // Continue button
              FilledButton(
                onPressed: _hasWrittenDown ? widget.onContinue : null,
                child: const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text('Continue'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWordGrid(ThemeData theme) {
    return SingleChildScrollView(
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: List.generate(_words.length, (index) {
          return Container(
            width: (MediaQuery.of(context).size.width - 64) / 3,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: theme.colorScheme.outline.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              children: [
                Text(
                  '${index + 1}.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _words[index],
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildHiddenPlaceholder(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.visibility_off,
            size: 64,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 16),
          Text(
            'Tap "Show Words" to reveal your recovery phrase',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Make sure no one else can see your screen',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  void _copyToClipboard() {
    Clipboard.setData(ClipboardData(text: widget.mnemonic));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Copied to clipboard. Clear it after pasting!'),
        duration: Duration(seconds: 3),
      ),
    );
  }
}
