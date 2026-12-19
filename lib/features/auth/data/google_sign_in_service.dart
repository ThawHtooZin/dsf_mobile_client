import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../core/network/loading_deadline.dart';

class GoogleSignInService {
  const GoogleSignInService();

  static Future<void>? _initialization;
  static const _firebaseChannel = MethodChannel(
    'com.dsf.mobile/firebase-google',
  );

  static bool get isAvailable =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<String> requestIdToken() async {
    if (!isAvailable) {
      throw UnsupportedError('Google sign-in is unavailable on this platform.');
    }

    try {
      await (_initialization ??= _initialize());
    } catch (_) {
      _initialization = null;
      rethrow;
    }

    try {
      final account = await GoogleSignIn.instance.authenticate();
      final googleToken = account.authentication.idToken;
      if (googleToken == null) {
        throw StateError('Google did not return an ID token.');
      }

      final token = await _firebaseChannel
          .invokeMethod<String>('exchangeGoogleToken', {'idToken': googleToken})
          .timeout(loadingDeadline);
      if (token == null) {
        throw StateError('Firebase did not return an ID token.');
      }
      return token;
    } finally {
      try {
        await GoogleSignIn.instance.signOut();
      } catch (_) {
        // Cleanup must not replace the sign-in result.
      }
    }
  }

  Future<void> _initialize() async {
    await GoogleSignIn.instance.initialize();
  }
}
