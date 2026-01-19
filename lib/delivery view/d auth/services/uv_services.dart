import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../../../models/user_model.dart';

class UVService {
  final FirebaseFirestore _fs = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  /// Get user details
  Future<UserModel?> getUser(String uid) async {
    final doc = await _fs.collection("users").doc(uid).get();
    if (!doc.exists) return null;
    return UserModel.fromJson(doc.data()!);
  }

  /// Upload user profile image
  Future<String?> uploadProfileImage(String uid, File file) async {
    final ref = _storage.ref().child("user_profiles/$uid/profile.jpg");
    final snap = await ref.putFile(file);
    return snap.ref.getDownloadURL();
  }

  /// Save or update user profile
  Future<void> saveUser(UserModel user) async {
    await _fs
        .collection("users")
        .doc(user.uid)
        .set(user.toJson(), SetOptions(merge: true));
  }

  /// Update phone verification
  Future<void> updatePhoneVerification(String uid, bool verified) async {
    await _fs.collection("users").doc(uid).update({
      'phoneVerified': verified,
    });
  }

  /// Update email verification
  Future<void> updateEmailVerification(String uid, bool verified) async {
    await _fs.collection("users").doc(uid).update({
      'emailVerified': verified,
    });
  }

  /// Update initial location
  Future<void> updateInitialLocation(
      String uid, InitialLocation location) async {
    await _fs.collection("users").doc(uid).update({
      'initialLocation': location.toJson(),
    });
  }
}