import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../models/delivery_person_model.dart';


class DeliveryPartnerService {
  final FirebaseFirestore _fs = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  /// Upload profile image
  Future<String?> uploadProfileImage(String uid, File file) async {
    final ref = _storage.ref("delivery_partners/$uid/profile.jpg");
    await ref.putFile(file);
    return await ref.getDownloadURL();
  }

  /// Create / Update delivery partner profile
  Future<void> saveBasicProfile(DeliveryPartnerModel partner) async {
    await _fs
        .collection("delivery_partner_profiles")
        .doc(partner.partnerId)
        .set(partner.toJson(), SetOptions(merge: true));
  }

  /// Fetch partner profile
  Future<DeliveryPartnerModel?> getPartner(String uid) async {
    final doc =
    await _fs.collection("delivery_partner_profiles").doc(uid).get();
    if (!doc.exists) return null;
    return DeliveryPartnerModel.fromJson(doc.data()!);
  }

  Future<String> uploadDoc({
    required String uid,
    required String folder,
    required File file,
  }) async {
    final ref = _storage
        .ref("delivery_partners/$uid/documents/$folder/${DateTime.now().millisecondsSinceEpoch}.jpg");
    await ref.putFile(file);
    return await ref.getDownloadURL();
  }

  Future<void> saveDocuments({
    required String uid,
    required Map<String, dynamic> data,
  }) async {
    await _fs
        .collection("delivery_partner_profiles")
        .doc(uid)
        .update({
      "documentVerification": data,
      "status": "pendingVerification",
      "updatedAt": FieldValue.serverTimestamp(),
    });
  }
}