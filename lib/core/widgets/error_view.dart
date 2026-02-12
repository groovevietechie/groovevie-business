import 'package:flutter/material.dart';
import 'package:ionicons/ionicons.dart';
import 'package:groovevie_business/core/utils/error_handler.dart';

class ErrorView extends StatelessWidget {
  final dynamic error;
  final StackTrace? stackTrace;
  final VoidCallback? onRetry;
  final String? customMessage;
  final bool showRetryButton;
  final bool showIcon;

  const ErrorView({
    super.key,
    required this.error,
    this.stackTrace,
    this.onRetry,
    this.customMessage,
    this.showRetryButton = true,
    this.showIcon = true,
  });

  @override
  Widget build(BuildContext context) {
    // Log error for debugging
    ErrorHandler.logError(error, stackTrace);

    final message = customMessage ?? ErrorHandler.getUserFriendlyMessage(error);
    final iconName = ErrorHandler.getErrorIcon(error);
    final suggestedAction = ErrorHandler.getSuggestedAction(error);
    final isRetryable = ErrorHandler.isRetryable(error);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (showIcon) ...[
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: _getErrorColor(error).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _getIconData(iconName),
                  size: 48,
                  color: _getErrorColor(error),
                ),
              ),
              const SizedBox(height: 24),
            ],
            Text(
              message,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
            if (suggestedAction != null) ...[
              const SizedBox(height: 12),
              Text(
                suggestedAction,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                  fontStyle: FontStyle.italic,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            if (showRetryButton && (isRetryable || onRetry != null)) ...[
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Ionicons.refresh),
                label: const Text('Try Again'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _getErrorColor(dynamic error) {
    final errorString = error.toString().toLowerCase();

    if (_isNetworkError(errorString)) return Colors.orange;
    if (_isAuthError(errorString)) return Colors.red;
    if (_isPermissionError(errorString)) return Colors.amber;
    if (_isServerError(errorString)) return Colors.red;
    if (_isStorageError(errorString)) return Colors.blue;

    return Colors.grey;
  }

  // Helper methods copied from ErrorHandler for internal use
  bool _isNetworkError(String error) {
    return error.contains('network') ||
           error.contains('connection') ||
           error.contains('socket') ||
           error.contains('dns') ||
           error.contains('unreachable') ||
           error.contains('failed host lookup') ||
           error.contains('no address associated') ||
           error.contains('connection refused') ||
           error.contains('connection reset') ||
           error.contains('connection aborted');
  }

  bool _isAuthError(String error) {
    return error.contains('unauthorized') ||
           error.contains('unauthenticated') ||
           error.contains('invalid token') ||
           error.contains('jwt') ||
           error.contains('session expired') ||
           error.contains('not authenticated') ||
           error.contains('auth') && error.contains('failed');
  }

  bool _isPermissionError(String error) {
    return error.contains('permission') ||
           error.contains('forbidden') ||
           error.contains('access denied') ||
           error.contains('not allowed') ||
           error.contains('insufficient permissions');
  }

  bool _isServerError(String error) {
    return error.contains('500') ||
           error.contains('502') ||
           error.contains('503') ||
           error.contains('504') ||
           error.contains('server error') ||
           error.contains('internal server') ||
           error.contains('bad gateway') ||
           error.contains('service unavailable') ||
           error.contains('gateway timeout');
  }

  bool _isStorageError(String error) {
    return error.contains('storage') ||
           error.contains('file') ||
           error.contains('upload') ||
           error.contains('download') ||
           error.contains('bucket') ||
           error.contains('object') ||
           error.contains('path');
  }

  IconData _getIconData(String iconName) {
    switch (iconName) {
      case 'wifi_off':
        return Ionicons.wifi;
      case 'lock':
        return Ionicons.lock_closed;
      case 'block':
        return Ionicons.remove_circle;
      case 'error':
        return Ionicons.alert_circle;
      case 'folder_off':
        return Ionicons.folder;
      case 'error_outline':
      default:
        return Ionicons.alert_circle_outline;
    }
  }
}

class ErrorCard extends StatelessWidget {
  final dynamic error;
  final StackTrace? stackTrace;
  final VoidCallback? onRetry;
  final String? customMessage;
  final EdgeInsetsGeometry? padding;

  const ErrorCard({
    super.key,
    required this.error,
    this.stackTrace,
    this.onRetry,
    this.customMessage,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: padding ?? const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: ErrorView(
          error: error,
          stackTrace: stackTrace,
          onRetry: onRetry,
          customMessage: customMessage,
          showIcon: false,
        ),
      ),
    );
  }
}

class InlineError extends StatelessWidget {
  final String message;
  final EdgeInsetsGeometry? padding;

  const InlineError({
    super.key,
    required this.message,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding ?? const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          Icon(
            Ionicons.alert_circle,
            size: 16,
            color: Theme.of(context).colorScheme.error,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: Theme.of(context).colorScheme.error,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}