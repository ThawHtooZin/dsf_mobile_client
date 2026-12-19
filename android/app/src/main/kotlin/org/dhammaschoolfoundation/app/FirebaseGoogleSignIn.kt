package org.dhammaschoolfoundation.app

import com.google.firebase.auth.FirebaseAuth
import com.google.firebase.auth.GoogleAuthProvider
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

object FirebaseGoogleSignIn {
    fun register(engine: FlutterEngine) {
        MethodChannel(engine.dartExecutor.binaryMessenger, "com.dsf.mobile/firebase-google")
            .setMethodCallHandler { call, result ->
                if (call.method != "exchangeGoogleToken") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }

                val googleToken = call.argument<String>("idToken")
                if (googleToken.isNullOrBlank()) {
                    result.error("invalid_token", null, null)
                    return@setMethodCallHandler
                }

                try {
                    val auth = FirebaseAuth.getInstance()
                    val credential = GoogleAuthProvider.getCredential(googleToken, null)
                    auth.signInWithCredential(credential).addOnCompleteListener { signIn ->
                        val user = if (signIn.isSuccessful) signIn.result?.user else null
                        if (user == null) {
                            auth.signOut()
                            result.error("firebase_sign_in_failed", null, null)
                        } else {
                            user.getIdToken(false).addOnCompleteListener { tokenResult ->
                                val token = if (tokenResult.isSuccessful) tokenResult.result?.token else null
                                auth.signOut()
                                if (token.isNullOrBlank()) {
                                    result.error("firebase_token_failed", null, null)
                                } else {
                                    result.success(token)
                                }
                            }
                        }
                    }
                } catch (_: Exception) {
                    result.error("firebase_sign_in_failed", null, null)
                }
            }
    }
}
