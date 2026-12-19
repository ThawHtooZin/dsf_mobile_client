import 'dart:async';

import '../domain/failures/auth_failure.dart';

/// Returns display copy for authentication failures without exposing exceptions.
String authErrorMessage(Object error) {
  if (error is TimeoutException) {
    return 'The request timed out. Check your connection and retry.';
  }
  if (error is AuthFailure) {
    final status = error.statusCode;
    if (status != null && status >= 400 && status < 500) {
      return error.message;
    }
    if (status == null &&
        error.message ==
            'Unable to reach the authentication service. Check your connection and try again.') {
      return error.message;
    }
  }
  return 'Something went wrong. Please try again.';
}
