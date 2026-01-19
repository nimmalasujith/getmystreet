import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../models/user_model.dart';
import '../models/address_model.dart';
import '../user view/user_location_service.dart';
import 'location_service.dart';
import 'package:uuid/uuid.dart';

// services/user_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';
import 'location_service.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../models/user_model.dart';
import '../models/address_model.dart';

class UserService {
  static final UserService _instance = UserService._internal();
  factory UserService() => _instance;
  UserService._internal();

  final _auth = FirebaseAuth.instance;
  final _fs = FirebaseFirestore.instance;
  final _location = LocationService();
  final _uuid = Uuid();

  static const _collection = "users";

  DocumentReference get _docRef =>
      _fs.collection(_collection).doc(_auth.currentUser!.uid);

  /// Create user doc if not exists
  Future<void> createUserIfNotExists() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    final snap = await _docRef.get();
    if (!snap.exists) {
      await _docRef.set({
        'uid': uid,
        'name': _auth.currentUser?.displayName,
        'username': null,
        'phone': _auth.currentUser?.phoneNumber,
        'initialLocation': null,
        'defaultAddressId': null,
        'addresses': []
      });
    }
  }

  Future<UserModel?> getCurrentUser() async {
    final snap = await _docRef.get();
    if (!snap.exists) return null;

    final data =
    Map<String, dynamic>.from(snap.data() as Map<String, dynamic>);
    return UserModel.fromJson(data);
  }
// inside UserService
  Future<void> saveCurrentRegion(Region region) async {
    await _docRef.set({
      "currentRegion": {
        "country": region.country,
        "state": region.state,
        "city": region.city,
        "path": region.firestorePath,
        "updatedAt": DateTime.now().millisecondsSinceEpoch ~/ 1000,
      }
    }, SetOptions(merge: true));
  }
  Stream<UserModel?> userStream() {
    return _docRef.snapshots().map((snap) {
      if (!snap.exists) return null;
      final data =
      Map<String, dynamic>.from(snap.data() as Map<String, dynamic>);
      return UserModel.fromJson(data);
    });
  }

  /// Save initial onboarding location
  Future<void> saveInitialLocation(double lat, double lng) async {
    final gp = _location.createGeoPoint(lat, lng);

    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;

    await _docRef.set({
      "initialLocation": {
        "lat": lat,
        "lng": lng,
        "geohash": gp.data['geohash'],
        "geopoint": gp.data['geopoint'],
        "updatedAt": now
      }
    }, SetOptions(merge: true));
  }

  /// Add / update address
  Future<void> addOrUpdateAddress(AddressModel address) async {
    final snap = await _docRef.get();

    List<AddressModel> list = [];
    if (snap.exists) {
      final data =
      Map<String, dynamic>.from(snap.data() as Map<String, dynamic>);
      final user = UserModel.fromJson(data);
      list = List<AddressModel>.from(user.addresses);
    }

    final index = list.indexWhere((a) => a.addressId == address.addressId);

    if (index >= 0) {
      list[index] = address;
    } else {
      list.add(address);
    }

    // Ensure ONLY one default
    if (address.isDefault) {
      list = list
          .map((a) => a.copyWith(isDefault: a.addressId == address.addressId))
          .toList();

      await _docRef.set(
        {'defaultAddressId': address.addressId},
        SetOptions(merge: true),
      );
    }

    await _docRef.set({
      "addresses": list.map((e) => e.toJson()).toList()
    }, SetOptions(merge: true));
  }

  Future<void> deleteAddress(String addressId) async {
    final snap = await _docRef.get();
    if (!snap.exists) return;

    final data = Map<String, dynamic>.from(snap.data() as Map<String, dynamic>);
    final user = UserModel.fromJson(data);

    List<AddressModel> updated =
    user.addresses.where((a) => a.addressId != addressId).toList();

    String? newDefault = user.defaultAddressId;

    if (user.defaultAddressId == addressId) {
      if (updated.isNotEmpty) {
        updated[0] = updated[0].copyWith(isDefault: true);
        newDefault = updated[0].addressId;
      } else {
        newDefault = null;
      }
    }

    await _docRef.set({
      "addresses": updated.map((e) => e.toJson()).toList(),
      "defaultAddressId": newDefault
    }, SetOptions(merge: true));
  }

  Future<void> setDefaultAddress(String addressId) async {
    final snap = await _docRef.get();
    if (!snap.exists) return;

    final data =
    Map<String, dynamic>.from(snap.data() as Map<String, dynamic>);
    final user = UserModel.fromJson(data);

    final updated = user.addresses
        .map((a) => a.copyWith(isDefault: a.addressId == addressId))
        .toList();

    await _docRef.set({
      "addresses": updated.map((e) => e.toJson()).toList(),
      "defaultAddressId": addressId
    }, SetOptions(merge: true));
  }

  String generateAddressId() => _uuid.v4();

  /// Create address from lat/lng
  Future<AddressModel> createAddressFromLatLng({
    required double lat,
    required double lng,
    String label = "Unnamed",
    String? saveAs,
    bool makeDefault = false,
    bool isTemporary = false,
    String? recipientName,
    String? recipientPhone,
  }) async {
    final point = _location.createGeoPoint(lat, lng);
    final reverse = await _location.reverseGeocode(lat, lng);

    final street = reverse?["street"] ?? "";
    final locality = reverse?["locality"] ?? reverse?["subLocality"] ?? "";
    final admin = reverse?["administrativeArea"] ?? "";
    final postal = reverse?["postalCode"] ?? "";
    final country = reverse?["country"] ?? "";

    return AddressModel(
      addressId: generateAddressId(),
      label: saveAs ?? label,
      category: "other",
      line1: street,
      line2: null,
      building: null,
      landmark: null,
      area: locality,
      city: locality,
      district: null,
      state: admin,
      country: country,
      pincode: postal,
      location: LatLng(lat, lng),
      geoPoint: point.data['geopoint'],
      geoHash: point.data['geohash'],
      serviceAreaId: null,
      recipientName: recipientName,
      recipientPhone: recipientPhone,
      deliveryInstructions: null,
      entryInstructions: null,
      gateAccessCode: null,
      floor: null,
      shortAddress:
      [street, locality, admin].where((e) => e != null && e.isNotEmpty).join(", "),
      isDefault: makeDefault,
      isTemporary: isTemporary,
      isVerified: false,
      deliveryEnabled: true,
      lastUsed: DateTime.now().millisecondsSinceEpoch ~/ 1000,
    );
  }
}