import 'package:cloud_firestore/cloud_firestore.dart';


class DeliveryPartnerModel {
  final String partnerId;

  /// BASIC INFO
  final String name;
  final String? phone;
  final String? whatsapp;
  final String? email;
  final int? age;
  final String? profileUrl;
  final String? about;

  /// STATUS
  final DeliveryPartnerStatus status;

  /// VERIFICATION (SEPARATE MODELS)
  final DocumentVerificationModel documentVerification;
  final FaceVerificationModel faceVerification;
  final VehicleVerificationModel vehicleVerification;

  /// SERVICE
  final List<String> servicePincodes;

  /// ANALYTICS
  final int totalDeliveredOrders;

  /// REFERENCES
  final List<DocumentReference> deliveredOrderRefs;

  /// TIMESTAMPS
  final Timestamp? createdAt;
  final Timestamp? updatedAt;

  DeliveryPartnerModel({
    required this.partnerId,
    required this.name,
    this.phone,
    this.whatsapp,
    this.email,
    this.age,
    this.profileUrl,
    this.about,

    this.status = DeliveryPartnerStatus.onboarding,

    required this.documentVerification,
    required this.faceVerification,
    required this.vehicleVerification,

    this.servicePincodes = const [],
    this.totalDeliveredOrders = 0,
    this.deliveredOrderRefs = const [],
    this.createdAt,
    this.updatedAt,
  });

  /// ✅ FINAL GATE CHECK
  bool get isFullyVerified =>
      documentVerification.isVerified &&
      faceVerification.isVerified &&
      status == DeliveryPartnerStatus.active;

  // ---------------- FROM JSON ----------------

  factory DeliveryPartnerModel.fromJson(Map<String, dynamic> json) {
    return DeliveryPartnerModel(
      partnerId: json['partnerId'],
      name: json['name'],
      phone: json['phone'],
      whatsapp: json['whatsapp'],
      email: json['email'],
      age: json['age'],
      profileUrl: json['profileUrl'],
      about: json['about'],
      status: DeliveryPartnerStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => DeliveryPartnerStatus.onboarding,
      ),
      documentVerification: DocumentVerificationModel.fromJson(
        json['documentVerification'] ?? {},
      ),
      faceVerification: FaceVerificationModel.fromJson(
        json['faceVerification'] ?? {},
      ),
      vehicleVerification: VehicleVerificationModel.fromJson(
        json['vehicleVerification'] ?? {},
      ),
      servicePincodes: (json['servicePincodes'] as List?)?.cast<String>() ?? [],
      totalDeliveredOrders: json['totalDeliveredOrders'] ?? 0,
      deliveredOrderRefs: (json['deliveredOrderRefs'] as List<dynamic>? ?? [])
          .whereType<DocumentReference>()
          .toList(),
      createdAt: json['createdAt'],
      updatedAt: json['updatedAt'],
    );
  }

  // ---------------- TO JSON ----------------

  Map<String, dynamic> toJson() {
    return {
      "partnerId": partnerId,
      "name": name,
      "phone": phone,
      "whatsapp": whatsapp,
      "email": email,
      "age": age,
      "profileUrl": profileUrl,
      "about": about,
      "status": status.name,
      "documentVerification": documentVerification.toJson(),
      "faceVerification": faceVerification.toJson(),
      "vehicleVerification": vehicleVerification.toJson(),
      "servicePincodes": servicePincodes,
      "totalDeliveredOrders": totalDeliveredOrders,
      "deliveredOrderRefs": deliveredOrderRefs,
      "createdAt": createdAt ?? FieldValue.serverTimestamp(),
      "updatedAt": updatedAt ?? FieldValue.serverTimestamp(),
    }..removeWhere((k, v) => v == null);
  }  DeliveryPartnerMini toMini() {
    return DeliveryPartnerMini(
      partnerId: partnerId,
      name: name,
      phone: phone,
      photoUrl: profileUrl,
    );
  }
}



class FaceVerificationModel {
  final bool captured;
  final bool isVerified;
  final String? faceVideoUrl;
  final String? rejectionReason;

  FaceVerificationModel({
    this.captured = false,
    this.isVerified = false,
    this.faceVideoUrl,
    this.rejectionReason,
  });

  factory FaceVerificationModel.fromJson(Map<String, dynamic> json) {
    return FaceVerificationModel(
      captured: json['captured'] ?? false,
      isVerified: json['isVerified'] ?? false,
      faceVideoUrl: json['faceVideoUrl'],
      rejectionReason: json['rejectionReason'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "captured": captured,
      "isVerified": isVerified,
      "faceVideoUrl": faceVideoUrl,
      "rejectionReason": rejectionReason,
    }..removeWhere((k, v) => v == null);
  }
}

class VehicleVerificationModel {
  final bool added;
  final String? vehicleType; // bike, cycle, car
  final String? vehicleNumber;
  final String? licenseImageUrl;

  VehicleVerificationModel({
    this.added = false,
    this.vehicleType,
    this.vehicleNumber,
    this.licenseImageUrl,
  });

  factory VehicleVerificationModel.fromJson(Map<String, dynamic> json) {
    return VehicleVerificationModel(
      added: json['added'] ?? false,
      vehicleType: json['vehicleType'],
      vehicleNumber: json['vehicleNumber'],
      licenseImageUrl: json['licenseImageUrl'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "added": added,
      "vehicleType": vehicleType,
      "vehicleNumber": vehicleNumber,
      "licenseImageUrl": licenseImageUrl,
    }..removeWhere((k, v) => v == null);
  }
}

class DeliveryPartnerMini {
  final String partnerId;
  final String name;
  final String? phone;
  final String? photoUrl;

  DeliveryPartnerMini({
    required this.partnerId,
    required this.name,
    this.phone,
    this.photoUrl, String? email,
  });

  factory DeliveryPartnerMini.fromJson(Map<String, dynamic> json) {
    return DeliveryPartnerMini(
      partnerId: json['partnerId'],
      name: json['name'],
      phone: json['phone'],
      photoUrl: json['photoUrl'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "partnerId": partnerId,
      "name": name,
      "phone": phone,
      "photoUrl": photoUrl,
    }..removeWhere((k, v) => v == null);
  }
}
class DeliveryPartnerProfile {
  final String partnerId;
  final String name;
  final String? phone;
  final String? email;
  final String? profileUrl;

  DeliveryPartnerProfile({
    required this.partnerId,
    required this.name,
    this.phone,
    this.email,
    this.profileUrl,
  });

  /// 🔥 Explicit conversion
  DeliveryPartnerMini toMini() {
    return DeliveryPartnerMini(
      partnerId: partnerId,
      name: name,
      phone: phone,
      email: email,
      photoUrl: profileUrl,
    );
  }
}


enum DeliveryPartnerStatus {
  onboarding,
  pendingVerification,
  active,
  rejected,
}


/// ---------------- DOCUMENT VERIFICATION ----------------

class DocumentVerificationModel {
  final bool uploaded;
  final bool isVerified;

  // Mandatory
  final List<String> aadhaarImages;
  final List<String> drivingLicenseImages;
  final String? dlNotAvailableReason;

  // Optional
  final List<String> panImages;
  final List<String> policeVerificationImages;
  final List<String> rcImages;
  final List<String> insuranceImages;

  final String? rejectionReason;

  DocumentVerificationModel({
    this.uploaded = false,
    this.isVerified = false,
    this.aadhaarImages = const [],
    this.drivingLicenseImages = const [],
    this.dlNotAvailableReason,
    this.panImages = const [],
    this.policeVerificationImages = const [],
    this.rcImages = const [],
    this.insuranceImages = const [],
    this.rejectionReason,
  });

  factory DocumentVerificationModel.fromJson(Map<String, dynamic> json) {
    return DocumentVerificationModel(
      uploaded: json['uploaded'] ?? false,
      isVerified: json['isVerified'] ?? false,
      aadhaarImages:
      (json['aadhaarImages'] as List?)?.cast<String>() ?? [],
      drivingLicenseImages:
      (json['drivingLicenseImages'] as List?)?.cast<String>() ?? [],
      dlNotAvailableReason: json['dlNotAvailableReason'],
      panImages: (json['panImages'] as List?)?.cast<String>() ?? [],
      policeVerificationImages:
      (json['policeVerificationImages'] as List?)?.cast<String>() ?? [],
      rcImages: (json['rcImages'] as List?)?.cast<String>() ?? [],
      insuranceImages:
      (json['insuranceImages'] as List?)?.cast<String>() ?? [],
      rejectionReason: json['rejectionReason'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "uploaded": uploaded,
      "isVerified": isVerified,
      "aadhaarImages": aadhaarImages,
      "drivingLicenseImages": drivingLicenseImages,
      "dlNotAvailableReason": dlNotAvailableReason,
      "panImages": panImages,
      "policeVerificationImages": policeVerificationImages,
      "rcImages": rcImages,
      "insuranceImages": insuranceImages,
      "rejectionReason": rejectionReason,
    }..removeWhere((k, v) => v == null);
  }
}