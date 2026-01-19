import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../user view/user_location_service.dart';

class AddressModel {
  final String addressId;
  final String label; // Home/Work/PG
  final String category; // home/work/pg/other
  final String line1;
  final String? line2;
  final String? building;
  final String? landmark;
  final String area;
  final String city;
  final String? district;
  final String state;
  final String country;
  final String pincode;

  final LatLng? location; // lat/lng for UI
  final GeoPoint? geoPoint; // for Firestore
  final String? geoHash; // for filtering
  final String? serviceAreaId;

  final String? recipientName;
  final String? recipientPhone;

  final String? deliveryInstructions;
  final String? entryInstructions;
  final String? gateAccessCode;
  final String? floor;

  final String? shortAddress;
  final bool isDefault;
  final bool isTemporary;
  final bool isVerified;
  final bool deliveryEnabled;
  final int? lastUsed; // epoch seconds

  AddressModel({
    required this.addressId,
    required this.label,
    required this.category,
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
    this.serviceAreaId,
    this.recipientName,
    this.recipientPhone,
    this.deliveryInstructions,
    this.entryInstructions,
    this.gateAccessCode,
    this.floor,
    this.shortAddress,
    this.isDefault = false,
    this.isTemporary = false,
    this.isVerified = false,
    this.deliveryEnabled = true,
    this.lastUsed,
  });

  AddressModel copyWith({
    String? label,
    String? category,
    String? line1,
    String? line2,
    String? building,
    String? landmark,
    String? area,
    String? city,
    String? district,
    String? state,
    String? country,
    String? pincode,
    LatLng? location,
    GeoPoint? geoPoint,
    String? geoHash,
    String? serviceAreaId,
    String? recipientName,
    String? recipientPhone,
    String? deliveryInstructions,
    String? entryInstructions,
    String? gateAccessCode,
    String? floor,
    String? shortAddress,
    bool? isDefault,
    bool? isTemporary,
    bool? isVerified,
    bool? deliveryEnabled,
    int? lastUsed,
  }) {
    return AddressModel(
      addressId: addressId,
      label: label ?? this.label,
      category: category ?? this.category,
      line1: line1 ?? this.line1,
      line2: line2 ?? this.line2,
      building: building ?? this.building,
      landmark: landmark ?? this.landmark,
      area: area ?? this.area,
      city: city ?? this.city,
      district: district ?? this.district,
      state: state ?? this.state,
      country: country ?? this.country,
      pincode: pincode ?? this.pincode,
      location: location ?? this.location,
      geoPoint: geoPoint ?? this.geoPoint,
      geoHash: geoHash ?? this.geoHash,
      serviceAreaId: serviceAreaId ?? this.serviceAreaId,
      recipientName: recipientName ?? this.recipientName,
      recipientPhone: recipientPhone ?? this.recipientPhone,
      deliveryInstructions: deliveryInstructions ?? this.deliveryInstructions,
      entryInstructions: entryInstructions ?? this.entryInstructions,
      gateAccessCode: gateAccessCode ?? this.gateAccessCode,
      floor: floor ?? this.floor,
      shortAddress: shortAddress ?? this.shortAddress,
      isDefault: isDefault ?? this.isDefault,
      isTemporary: isTemporary ?? this.isTemporary,
      isVerified: isVerified ?? this.isVerified,
      deliveryEnabled: deliveryEnabled ?? this.deliveryEnabled,
      lastUsed: lastUsed ?? this.lastUsed,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'addressId': addressId,
      'label': label,
      'category': category,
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
      'latitude': location?.latitude,
      'longitude': location?.longitude,
      'geoPoint': geoPoint,
      'geoHash': geoHash,
      'serviceAreaId': serviceAreaId,
      'recipientName': recipientName,
      'recipientPhone': recipientPhone,
      'deliveryInstructions': deliveryInstructions,
      'entryInstructions': entryInstructions,
      'gateAccessCode': gateAccessCode,
      'floor': floor,
      'shortAddress': shortAddress,
      'isDefault': isDefault,
      'isTemporary': isTemporary,
      'isVerified': isVerified,
      'deliveryEnabled': deliveryEnabled,
      'lastUsed': lastUsed,
    }..removeWhere((k, v) => v == null);
  }

  static AddressModel fromJson(Map<String, dynamic> json) {
    LatLng? latLng;
    if (json['latitude'] != null && json['longitude'] != null) {
      latLng = LatLng((json['latitude'] as num).toDouble(),
          (json['longitude'] as num).toDouble());
    }
    return AddressModel(
      addressId: json['addressId'] ?? '',
      label: json['label'] ?? '',
      category: json['category'] ?? 'other',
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
      location: latLng,
      geoPoint: json['geoPoint'] is GeoPoint ? json['geoPoint'] : null,
      geoHash: json['geoHash'],
      serviceAreaId: json['serviceAreaId'],
      recipientName: json['recipientName'],
      recipientPhone: json['recipientPhone'],
      deliveryInstructions: json['deliveryInstructions'],
      entryInstructions: json['entryInstructions'],
      gateAccessCode: json['gateAccessCode'],
      floor: json['floor'],
      shortAddress: json['shortAddress'],
      isDefault: json['isDefault'] ?? false,
      isTemporary: json['isTemporary'] ?? false,
      isVerified: json['isVerified'] ?? false,
      deliveryEnabled: json['deliveryEnabled'] ?? true,
      lastUsed: json['lastUsed'],
    );
  }

}
extension RegionMapper on AddressModel {
  Region toRegion() {
    return Region(
      country,
      state,
      city,
    );
  }
}