import 'package:flutter/foundation.dart';

class ErrorHandler {
  /// Converts technical error messages to user-friendly messages
  static String getUserFriendlyMessage(dynamic error) {
    if (error == null) return 'An unknown error occurred';

    final errorString = error.toString().toLowerCase();

    // Network and connectivity errors
    if (_isNetworkError(errorString)) {
      return 'Connection failed. Please check your internet connection and try again.';
    }

    // Authentication errors
    if (_isAuthError(errorString)) {
      return 'Authentication failed. Please sign in again.';
    }

    // Permission errors
    if (_isPermissionError(errorString)) {
      return 'Access denied. You may not have permission to perform this action.';
    }

    // Server errors
    if (_isServerError(errorString)) {
      return 'Server error. Please try again later or contact support if the problem persists.';
    }

    // Database errors
    if (_isDatabaseError(errorString)) {
      return 'Data loading failed. Please refresh and try again.';
    }

    // File/Storage errors
    if (_isStorageError(errorString)) {
      return 'File operation failed. Please check your file and try again.';
    }

    // Timeout errors
    if (_isTimeoutError(errorString)) {
      return 'Request timed out. Please check your connection and try again.';
    }

    // Rate limiting
    if (_isRateLimitError(errorString)) {
      return 'Too many requests. Please wait a moment before trying again.';
    }

    // Validation errors
    if (_isValidationError(errorString)) {
      return _extractValidationMessage(errorString);
    }

    // Default fallback
    return 'Something went wrong. Please try again or contact support if the issue persists.';
  }

  /// Gets appropriate icon for error type
  static String getErrorIcon(dynamic error) {
    final errorString = error.toString().toLowerCase();

    if (_isNetworkError(errorString)) return 'wifi_off';
    if (_isAuthError(errorString)) return 'lock';
    if (_isPermissionError(errorString)) return 'block';
    if (_isServerError(errorString)) return 'error';
    if (_isStorageError(errorString)) return 'folder_off';

    return 'error_outline';
  }

  /// Checks if error is retryable
  static bool isRetryable(dynamic error) {
    final errorString = error.toString().toLowerCase();

    return _isNetworkError(errorString) ||
           _isTimeoutError(errorString) ||
           _isServerError(errorString) ||
           _isDatabaseError(errorString);
  }

  /// Gets suggested action for error
  static String? getSuggestedAction(dynamic error) {
    final errorString = error.toString().toLowerCase();

    if (_isNetworkError(errorString)) {
      return 'Check your internet connection';
    }

    if (_isAuthError(errorString)) {
      return 'Sign in again';
    }

    if (_isTimeoutError(errorString)) {
      return 'Try again with better connection';
    }

    return null;
  }

  // Private helper methods for error type detection

  static bool _isNetworkError(String error) {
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

  static bool _isAuthError(String error) {
    return error.contains('unauthorized') ||
           error.contains('unauthenticated') ||
           error.contains('invalid token') ||
           error.contains('jwt') ||
           error.contains('session expired') ||
           error.contains('not authenticated') ||
           error.contains('auth') && error.contains('failed');
  }

  static bool _isPermissionError(String error) {
    return error.contains('permission') ||
           error.contains('forbidden') ||
           error.contains('access denied') ||
           error.contains('not allowed') ||
           error.contains('insufficient permissions');
  }

  static bool _isServerError(String error) {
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

  static bool _isDatabaseError(String error) {
    return error.contains('database') ||
           error.contains('sql') ||
           error.contains('query') ||
           error.contains('relation') ||
           error.contains('table') ||
           error.contains('column') ||
           error.contains('constraint');
  }

  static bool _isStorageError(String error) {
    return error.contains('storage') ||
           error.contains('file') ||
           error.contains('upload') ||
           error.contains('download') ||
           error.contains('bucket') ||
           error.contains('object') ||
           error.contains('path');
  }

  static bool _isTimeoutError(String error) {
    return error.contains('timeout') ||
           error.contains('timed out') ||
           error.contains('deadline exceeded');
  }

  static bool _isRateLimitError(String error) {
    return error.contains('rate limit') ||
           error.contains('too many requests') ||
           error.contains('429');
  }

  static bool _isValidationError(String error) {
    return error.contains('validation') ||
           error.contains('invalid') ||
           error.contains('required') ||
           error.contains('format') ||
           error.contains('length');
  }

  static String _extractValidationMessage(String error) {
    // Try to extract meaningful validation messages
    if (error.contains('email')) {
      return 'Please enter a valid email address.';
    }
    if (error.contains('password')) {
      return 'Password does not meet requirements.';
    }
    if (error.contains('required')) {
      return 'Please fill in all required fields.';
    }
    if (error.contains('length') || error.contains('size')) {
      return 'Input length is not valid.';
    }

    return 'Please check your input and try again.';
  }

  /// Logs error for debugging (only in debug mode)
  static void logError(dynamic error, [StackTrace? stackTrace]) {
    if (kDebugMode) {
      print('Error: $error');
      if (stackTrace != null) {
        print('StackTrace: $stackTrace');
      }
    }
  }
}