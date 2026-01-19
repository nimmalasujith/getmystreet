import 'package:cloud_firestore/cloud_firestore.dart';
import 'address_model.dart';

class InitialLocation {
  final double lat;
  final double lng;
  final String? geoHash;
  final GeoPoint? geoPoint;
  final int? updatedAt; // epoch seconds

  InitialLocation({required this.lat, required this.lng, this.geoHash, this.geoPoint, this.updatedAt});

  Map<String, dynamic> toJson() => {
    'lat': lat,
    'lng': lng,
    'geoHash': geoHash,
    'geoPoint': geoPoint,
    'updatedAt': updatedAt,
  }..removeWhere((k, v) => v == null);

  static InitialLocation? fromJson(Map<String, dynamic>? json) {
    if (json == null) return null;
    return InitialLocation(
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
      geoHash: json['geoHash'],
      geoPoint: json['geoPoint'] is GeoPoint ? json['geoPoint'] : null,
      updatedAt: json['updatedAt'],
    );
  }
}

class UserModel {
  final String uid;
  final String? name;
  final String? username;
  final String? email;
  final bool emailVerified;
  final String? phone;
  final bool phoneVerified;
  final InitialLocation? initialLocation;
  final String? defaultAddressId;
  final List<AddressModel> addresses;

  UserModel({
    required this.uid,
    this.name,
    this.username,
    this.email,
    this.emailVerified = false,
    this.phone,
    this.phoneVerified = false,
    this.initialLocation,
    this.defaultAddressId,
    this.addresses = const [],
  });

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'name': name,
      'username': username,
      'email': email,
      'emailVerified': emailVerified,
      'phone': phone,
      'phoneVerified': phoneVerified,
      'initialLocation': initialLocation?.toJson(),
      'defaultAddressId': defaultAddressId,
      'addresses': addresses.map((e) => e.toJson()).toList(),
    }..removeWhere((k, v) => v == null);
  }

  static UserModel fromJson(Map<String, dynamic> json) {
    return UserModel(
      uid: json['uid'] as String,
      name: json['name'] as String?,
      username: json['username'] as String?,
      email: json['email'] as String?,
      emailVerified: (json['emailVerified'] ?? false) as bool,
      phone: json['phone'] as String?,
      phoneVerified: (json['phoneVerified'] ?? false) as bool,
      initialLocation: InitialLocation.fromJson(json['initialLocation'] as Map<String, dynamic>?),
      defaultAddressId: json['defaultAddressId'] as String?,
      addresses: (json['addresses'] as List? ?? [])
          .map((e) => AddressModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
    );
  }

  AddressModel? get defaultAddress {
    if (defaultAddressId != null && defaultAddressId!.isNotEmpty) {
      try {
        return addresses.firstWhere((a) => a.addressId == defaultAddressId);
      } catch (_) {}
    }
    try {
      return addresses.firstWhere((a) => a.isDefault);
    } catch (_) {}
    if (addresses.isNotEmpty) return addresses.first;
    return null;
  }
}