
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class ShopAddressModel {
  final String line1;
  final String? line2;
  final String? building;
  final String? landmark;

  final String area; // locality
  final String city; // town / city
  final String? district;
  final String state;
  final String country;
  final String pincode;

  final LatLng? location;
  final GeoPoint? geoPoint;
  final String? geoHash;
  final bool isVerified;

  ShopAddressModel({
    required this.line1,
    this.line2,
    this.building,
    this.landmark,
    required this.area,
    required this.city,
    this.district,
    required this.state,
    required this.country,
    required this.pincode,
    this.location,
    this.geoPoint,
    this.geoHash,
    this.isVerified = false,
  });

  // --- helpers used by FirestoreService when writing nested collections
  /// e.g. India/Telangana/Rangareddy/Hyderabad
  String get firestoreCityPath {
    final c = _sanit(country);
    final s = _sanit(state);
    final d = _sanit(district ?? 'unknown');
    final ci = _sanit(city);
    return '$c/$s/$d/$ci';
  }

  /// full path where shops live: India/Telangana/.../Hyderabad/shops
  String get firestoreShopCollectionPath => '${firestoreCityPath}/shops';

  String _sanit(String s) => s.replaceAll(' ', '');

  String get fullAddress {
    final parts = <String>[
      line1,
      if (building != null && building!.isNotEmpty) building!,
      if (landmark != null && landmark!.isNotEmpty) landmark!,
      area,
      city,
      if (district != null && district!.isNotEmpty) district!,
      state,
      country,
      pincode,
    ];
    return parts.where((p) => p.trim().isNotEmpty).join(', ');
  }

  bool get hasRegionHierarchy => city.isNotEmpty && state.isNotEmpty && country.isNotEmpty;

  factory ShopAddressModel.fromJson(Map<String, dynamic> json) {
    return ShopAddressModel(
      line1: json['line1'] ?? '',
      line2: json['line2'],
      building: json['building'],
      landmark: json['landmark'],
      area: json['area'] ?? '',
      city: json['city'] ?? '',
      district: json['district'],
      state: json['state'] ?? '',
      country: json['country'] ?? '',
      pincode: json['pincode'] ?? '',
      geoPoint: json['geoPoint'] is GeoPoint ? json['geoPoint'] as GeoPoint : null,
      geoHash: json['geoHash'],
      location: (json['lat'] != null && json['lng'] != null)
          ? LatLng((json['lat'] as num).toDouble(), (json['lng'] as num).toDouble())
          : null,
      isVerified: json['isVerified'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'line1': line1,
      'line2': line2,
      'building': building,
      'landmark': landmark,
      'area': area,
      'city': city,
      'district': district,
      'state': state,
      'country': country,
      'pincode': pincode,
      'lat': location?.latitude,
      'lng': location?.longitude,
      'geoPoint': geoPoint,
      'geoHash': geoHash,
      'isVerified': isVerified,
    }..removeWhere((k, v) => v == null);
  }
}