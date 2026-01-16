import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../widgets/error_boundary.dart';
import 'error_handler.dart';

/// Extension methods for AsyncValue to simplify error handling.
extension AsyncValueUI<T> on AsyncValue<T> {
  /// Build a widget based on the async state with default loading and error widgets.
  Widget buildWidget({
    required Widget Function(T data) data,
    Widget Function()? loading,
    Widget Function(Object error, StackTrace? stackTrace)? error,
    String? loadingMessage,
    VoidCallback? onRetry,
  }) {
    return when(
      data: data,
      loading: () => loading?.call() ?? LoadingWidget(message: loadingMessage),
      error: (e, st) =>
          error?.call(e, st) ??
          ErrorFallbackWidget(
            error: e,
            stackTrace: st,
            onRetry: onRetry,
          ),
    );
  }

  /// Build a sliver widget based on the async state.
  Widget buildSliver({
    required Widget Function(T data) data,
    Widget Function()? loading,
    Widget Function(Object error, StackTrace? stackTrace)? error,
    String? loadingMessage,
    VoidCallback? onRetry,
  }) {
    return when(
      data: data,
      loading: () => SliverFillRemaining(
        child: loading?.call() ?? LoadingWidget(message: loadingMessage),
      ),
      error: (e, st) => SliverFillRemaining(
        child: error?.call(e, st) ??
            ErrorFallbackWidget(
              error: e,
              stackTrace: st,
              onRetry: onRetry,
            ),
      ),
    );
  }

  /// Show a snackbar if there's an error.
  void showErrorIfNeeded(BuildContext context) {
    if (hasError) {
      ErrorHandler().showErrorSnackbar(context, error, stackTrace);
    }
  }

  /// Get a user-friendly error message.
  String? get errorMessage {
    if (!hasError) return null;
    return ErrorHandler().handleError(error, stackTrace);
  }
}

/// Extension for WidgetRef to handle async operations with error handling.
extension WidgetRefExtension on WidgetRef {
  /// Execute an async operation with automatic error handling.
  Future<T?> tryAsync<T>(
    Future<T> Function() operation,
    BuildContext context, {
    String? successMessage,
    bool showLoading = false,
  }) async {
    try {
      final result = await operation();
      if (successMessage != null && context.mounted) {
        ErrorHandler().showSuccessSnackbar(context, successMessage);
      }
      return result;
    } catch (e, st) {
      if (context.mounted) {
        ErrorHandler().showErrorSnackbar(context, e, st);
      }
      return null;
    }
  }

  /// Execute an async operation that returns void with automatic error handling.
  Future<bool> tryAsyncVoid(
    Future<void> Function() operation,
    BuildContext context, {
    String? successMessage,
  }) async {
    try {
      await operation();
      if (successMessage != null && context.mounted) {
        ErrorHandler().showSuccessSnackbar(context, successMessage);
      }
      return true;
    } catch (e, st) {
      if (context.mounted) {
        ErrorHandler().showErrorSnackbar(context, e, st);
      }
      return false;
    }
  }
}

/// Widget that handles async value with loading overlay.
class AsyncValueWidget<T> extends StatelessWidget {
  final AsyncValue<T> value;
  final Widget Function(T data) builder;
  final String? loadingMessage;
  final VoidCallback? onRetry;

  const AsyncValueWidget({
    super.key,
    required this.value,
    required this.builder,
    this.loadingMessage,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return value.buildWidget(
      data: builder,
      loadingMessage: loadingMessage,
      onRetry: onRetry,
    );
  }
}

/// Widget that shows a loading overlay while an operation is in progress.
class LoadingOverlay extends StatelessWidget {
  final bool isLoading;
  final Widget child;
  final String? message;

  const LoadingOverlay({
    super.key,
    required this.isLoading,
    required this.child,
    this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        if (isLoading)
          Container(
            color: Colors.black.withValues(alpha: 0.3),
            child: Center(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircularProgressIndicator(),
                      if (message != null) ...[
                        const SizedBox(height: 16),
                        Text(message!),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
