import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';

enum AuthError {
  wrongCode,
  codeExpired,
  credentials,
  alreadyRegistered,
  phoneUnknown,
  emailUnknown,
  tooManyRequests,
  network,
  deactivated,

  /// This way of signing in is off in the Firebase project, or no SMS may be sent.
  notAvailable,
  notConfigured,
  unknown,
}

class AuthFailure implements Exception {
  const AuthFailure(this.error);
  final AuthError error;

  @override
  String toString() => 'AuthFailure(${error.name})';
}

/// The part of Firebase Authentication that the app uses. Tests use a fake one.
abstract interface class AuthGateway {
  /// Sends an SMS code. When Android reads the SMS by itself, the user is signed in
  /// without typing it, and [onAutoVerified] is called.
  Future<void> sendCode(String phone, {void Function()? onAutoVerified});
  Future<void> verifyCode(String code);

  /// Creates the account and sends the verification link.
  Future<void> createEmailAccount(String email, String password);
  Future<void> sendVerificationLink();

  /// Asks the server again, because the link is opened outside the app.
  Future<bool> isEmailVerified();
  Future<void> signInWithEmail(String email, String password);
  Future<void> sendPasswordReset(String email);

  Future<String?> idToken();
  Future<void> signOut();
}

class FirebaseAuthGateway implements AuthGateway {
  FirebaseAuthGateway(this._auth);

  final FirebaseAuth _auth;
  String? _verificationId;
  int? _resendToken;

  @override
  Future<void> sendCode(String phone, {void Function()? onAutoVerified}) =>
      _guard(() async {
        // The callbacks arrive later than the end of verifyPhoneNumber itself.
        final sent = Completer<void>();
        await _auth.verifyPhoneNumber(
          phoneNumber: phone,
          forceResendingToken: _resendToken,
          verificationCompleted: (credential) async {
            try {
              await _auth.signInWithCredential(credential);
              if (!sent.isCompleted) sent.complete();
              onAutoVerified?.call();
            } on FirebaseAuthException {
              // The user can still type the code.
            }
          },
          verificationFailed: (e) {
            if (!sent.isCompleted) sent.completeError(e);
          },
          codeSent: (id, resendToken) {
            _verificationId = id;
            _resendToken = resendToken;
            if (!sent.isCompleted) sent.complete();
          },
          codeAutoRetrievalTimeout: (id) => _verificationId = id,
        );
        await sent.future;
      });

  @override
  Future<void> verifyCode(String code) => _guard(() async {
    final id = _verificationId;
    if (id == null) throw const AuthFailure(AuthError.codeExpired);
    await _auth.signInWithCredential(
      PhoneAuthProvider.credential(verificationId: id, smsCode: code),
    );
  });

  @override
  Future<void> createEmailAccount(String email, String password) =>
      _guard(() async {
        final result = await _auth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );
        await result.user!.sendEmailVerification();
      });

  @override
  Future<void> sendVerificationLink() =>
      _guard(() async => _auth.currentUser?.sendEmailVerification());

  @override
  Future<bool> isEmailVerified() => _guard(() async {
    await _auth.currentUser?.reload();
    final user = _auth.currentUser;
    if (user == null || !user.emailVerified) return false;
    await user.getIdToken(true); // the old token still says "not verified"
    return true;
  });

  @override
  Future<void> signInWithEmail(String email, String password) => _guard(
    () => _auth.signInWithEmailAndPassword(email: email, password: password),
  );

  @override
  Future<void> sendPasswordReset(String email) =>
      _guard(() => _auth.sendPasswordResetEmail(email: email));

  @override
  Future<String?> idToken() =>
      _guard(() async => _auth.currentUser?.getIdToken());

  @override
  Future<void> signOut() => _guard(_auth.signOut);

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(switch (e.code) {
        'invalid-verification-code' => AuthError.wrongCode,
        'session-expired' || 'code-expired' => AuthError.codeExpired,
        'invalid-credential' ||
        'wrong-password' ||
        'user-not-found' => AuthError.credentials,
        'email-already-in-use' => AuthError.alreadyRegistered,
        'too-many-requests' || 'quota-exceeded' => AuthError.tooManyRequests,
        'network-request-failed' => AuthError.network,
        'user-disabled' => AuthError.deactivated,
        // Off in the Firebase console, no fingerprint of the signing key, or no billing.
        'operation-not-allowed' ||
        'app-not-authorized' ||
        'billing-not-enabled' => AuthError.notAvailable,
        _ when e.message?.contains('BILLING_NOT_ENABLED') ?? false =>
          AuthError.notAvailable,
        _ => AuthError.unknown,
      });
    }
  }
}

/// Used when the app was built without a Firebase project. Guest mode still works.
class NoAuthGateway implements AuthGateway {
  const NoAuthGateway();

  static Future<Never> _fail() async =>
      throw const AuthFailure(AuthError.notConfigured);

  @override
  Future<void> sendCode(String phone, {void Function()? onAutoVerified}) =>
      _fail();
  @override
  Future<void> verifyCode(String code) => _fail();
  @override
  Future<void> createEmailAccount(String email, String password) => _fail();
  @override
  Future<void> sendVerificationLink() => _fail();
  @override
  Future<bool> isEmailVerified() => _fail();
  @override
  Future<void> signInWithEmail(String email, String password) => _fail();
  @override
  Future<void> sendPasswordReset(String email) => _fail();
  @override
  Future<String?> idToken() async => null;
  @override
  Future<void> signOut() async {}
}
