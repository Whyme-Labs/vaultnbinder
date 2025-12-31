import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Screen to verify the user has written down their seed phrase.
///
/// Asks the user to enter specific words from their phrase.
class SeedVerifyScreen extends ConsumerStatefulWidget {
  final String mnemonic;
  final VoidCallback onVerified;
  final VoidCallback onBack;

  const SeedVerifyScreen({
    super.key,
    required this.mnemonic,
    required this.onVerified,
    required this.onBack,
  });

  @override
  ConsumerState<SeedVerifyScreen> createState() => _SeedVerifyScreenState();
}

class _SeedVerifyScreenState extends ConsumerState<SeedVerifyScreen> {
  late List<String> _words;
  late List<int> _verifyIndices;
  final Map<int, TextEditingController> _controllers = {};
  final Map<int, FocusNode> _focusNodes = {};
  String? _error;
  bool _isVerifying = false;

  @override
  void initState() {
    super.initState();
    _words = widget.mnemonic.split(' ');
    _generateVerificationIndices();

    // Initialize controllers and focus nodes
    for (final index in _verifyIndices) {
      _controllers[index] = TextEditingController();
      _focusNodes[index] = FocusNode();
    }
  }

  void _generateVerificationIndices() {
    // Pick 4 random indices to verify
    final random = Random();
    final allIndices = List<int>.generate(24, (i) => i);
    allIndices.shuffle(random);
    _verifyIndices = allIndices.take(4).toList()..sort();
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    for (final node in _focusNodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Verify Recovery Phrase'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: widget.onBack,
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Instructions
              Text(
                'Verify Your Recovery Phrase',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Enter the following words from your recovery phrase to confirm you\'ve saved it correctly.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),

              // Verification inputs
              Expanded(
                child: ListView.separated(
                  itemCount: _verifyIndices.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 16),
                  itemBuilder: (context, i) {
                    final wordIndex = _verifyIndices[i];
                    return _buildWordInput(
                      theme,
                      wordIndex,
                      i == 0,
                      i == _verifyIndices.length - 1,
                    );
                  },
                ),
              ),

              // Error message
              if (_error != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.errorContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.error_outline,
                        color: theme.colorScheme.error,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _error!,
                          style: TextStyle(
                            color: theme.colorScheme.onErrorContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 24),

              // Verify button
              FilledButton(
                onPressed: _isVerifying ? null : _verify,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: _isVerifying
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Verify'),
                ),
              ),
              const SizedBox(height: 12),

              // Show phrase button
              TextButton(
                onPressed: widget.onBack,
                child: const Text('Show Phrase Again'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWordInput(
    ThemeData theme,
    int wordIndex,
    bool isFirst,
    bool isLast,
  ) {
    final controller = _controllers[wordIndex]!;
    final focusNode = _focusNodes[wordIndex]!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Word #${wordIndex + 1}',
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          focusNode: focusNode,
          autofocus: isFirst,
          autocorrect: false,
          enableSuggestions: false,
          textInputAction: isLast ? TextInputAction.done : TextInputAction.next,
          decoration: InputDecoration(
            hintText: 'Enter word ${wordIndex + 1}',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            filled: true,
          ),
          style: const TextStyle(
            fontFamily: 'monospace',
            fontSize: 16,
          ),
          onSubmitted: (_) {
            if (!isLast) {
              final nextIndex = _verifyIndices[_verifyIndices.indexOf(wordIndex) + 1];
              _focusNodes[nextIndex]?.requestFocus();
            } else {
              _verify();
            }
          },
          onChanged: (_) {
            if (_error != null) {
              setState(() {
                _error = null;
              });
            }
          },
        ),
      ],
    );
  }

  void _verify() {
    setState(() {
      _isVerifying = true;
      _error = null;
    });

    // Check each word
    bool allCorrect = true;
    List<int> incorrectIndices = [];

    for (final index in _verifyIndices) {
      final entered = _controllers[index]!.text.trim().toLowerCase();
      final expected = _words[index].toLowerCase();

      if (entered != expected) {
        allCorrect = false;
        incorrectIndices.add(index + 1);
      }
    }

    setState(() {
      _isVerifying = false;
    });

    if (allCorrect) {
      widget.onVerified();
    } else {
      setState(() {
        _error = incorrectIndices.length == 1
            ? 'Word #${incorrectIndices.first} is incorrect. Please check your recovery phrase.'
            : 'Words #${incorrectIndices.join(", #")} are incorrect. Please check your recovery phrase.';
      });
    }
  }
}
