// lib/services/auth_service.dart
import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _fs = FirebaseFirestore.instance;

  // Phone new auth: verifies phone and returns when verified (user signed-in)
  Future<void> signInWithPhone({
    required String phone,
    required Function(String verificationId) onCodeSent,
    required Function(PhoneAuthCredential) onAutoVerified,
    required Function(FirebaseAuthException) onFailed,
    Duration timeout = const Duration(seconds: 60),
  }) async {
    await _auth.verifyPhoneNumber(
      phoneNumber: phone,
      timeout: timeout,
      verificationCompleted: (PhoneAuthCredential credential) async {
        // auto verification on Android
        try {
          await _auth.signInWithCredential(credential);
          onAutoVerified(credential);
        } catch (e) {
          // ignore or call onFailed?
        }
      },
      verificationFailed: (e) => onFailed(e),
      codeSent: (verificationId, resendToken) {
        onCodeSent(verificationId);
      },
      codeAutoRetrievalTimeout: (verificationId) {},
    );
  }

  Future<UserCredential> signInWithPhoneCredential(String verificationId, String smsCode) async {
    final credential = PhoneAuthProvider.credential(verificationId: verificationId, smsCode: smsCode);
    final userCred = await _auth.signInWithCredential(credential);
    return userCred;
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  // create minimal user doc if not exists (keeps original fields)
  Future<void> createUserIfNotExists({
    required String uid,
    String? email,
    String? phone,
    bool emailVerified = false,
    bool phoneVerified = false,
    String? name,
    String? photoUrl,
  }) async {
    final doc = _fs.collection('users').doc(uid);
    final snap = await doc.get();
    if (!snap.exists) {
      await doc.set({
        'uid': uid,
        'name': name,
        'email': email,
        'emailVerified': emailVerified,
        'phone': phone,
        'phoneVerified': phoneVerified,
        'initialLocation': null,
        'defaultAddressId': null,
        'addresses': [],
        'createdAt': FieldValue.serverTimestamp(),
      });
    } else {
      // merge update basic verification flags if present
      await doc.set({
        'email': email,
        'emailVerified': emailVerified,
        'phone': phone,
        'phoneVerified': phoneVerified,
      }, SetOptions(merge: true));
    }
  }
}