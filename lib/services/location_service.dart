// services/location_service.dart

import 'package:geocoding/geocoding.dart' as geocoding;
import 'package:geolocator/geolocator.dart';
import 'package:geoflutterfire_plus/geoflutterfire_plus.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
// services/location_service.dart

import 'package:geocoding/geocoding.dart' as geocoding;
import 'package:geolocator/geolocator.dart';
import 'package:geoflutterfire_plus/geoflutterfire_plus.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class LocationService {

  /// Get current position with permission handling
  Future<Position> getCurrentPosition({bool force = false}) async {
    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }

  /// Reverse geocode using geocoding package
  Future<Map<String, dynamic>?> reverseGeocode(double lat, double lng) async {
    try {
      final placemarks = await geocoding.placemarkFromCoordinates(lat, lng);
      if (placemarks.isEmpty) return null;
      final p = placemarks.first;

      return {
        'street': p.street,
        'subLocality': p.subLocality,
        'locality': p.locality,
        'administrativeArea': p.administrativeArea,
        'postalCode': p.postalCode,
        'country': p.country
      };
    } catch (_) {
      return null;
    }
  }

  /// Create a GeoFirePoint (geoflutterfire_plus)
  GeoFirePoint createGeoPoint(double lat, double lng) {
    return GeoFirePoint(GeoPoint(lat, lng));
  }

  /// Convert to Firestore GeoPoint
  GeoPoint toFirestoreGeoPoint(double lat, double lng) => GeoPoint(lat, lng);
}