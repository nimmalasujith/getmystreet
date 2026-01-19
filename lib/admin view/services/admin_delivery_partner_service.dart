import 'package:cloud_firestore/cloud_firestore.dart';

class AdminDeliveryPartnerService {
  final _fs = FirebaseFirestore.instance;

  CollectionReference get _col =>
      _fs.collection('delivery_partner_profiles');

  /// APPROVE DOCUMENTS
  Future<void> approveDocuments(String partnerId) async {
    await _col.doc(partnerId).update({
      "documentVerification.isVerified": true,
      "status": "pendingVerification",
      "updatedAt": FieldValue.serverTimestamp(),
    });
  }

  /// REJECT DOCUMENTS
  Future<void> rejectDocuments(
      String partnerId,
      String reason,
      ) async {
    await _col.doc(partnerId).update({
      "documentVerification.isVerified": false,
      "documentVerification.rejectionReason": reason,
      "status": "rejected",
      "updatedAt": FieldValue.serverTimestamp(),
    });
  }

  /// APPROVE FACE
  Future<void> approveFace(String partnerId) async {
    await _col.doc(partnerId).update({
      "faceVerification.isVerified": true,
      "updatedAt": FieldValue.serverTimestamp(),
    });
  }

  /// REJECT FACE
  Future<void> rejectFace(
      String partnerId,
      String reason,
      ) async {
    await _col.doc(partnerId).update({
      "faceVerification.isVerified": false,
      "faceVerification.rejectionReason": reason,
      "status": "rejected",
      "updatedAt": FieldValue.serverTimestamp(),
    });
  }

  /// FINAL ACTIVATE
  Future<void> activatePartner(String partnerId) async {
    await _col.doc(partnerId).update({
      "status": "active",
      "updatedAt": FieldValue.serverTimestamp(),
    });
  }
}