import 'package:geocoding/geocoding.dart' hide Location;
import 'package:location/location.dart';

class Region {
  final String country;
  final String state;
  final String city;

  Region(this.country, this.state, this.city);

  String get firestorePath {
    return "${country.replaceAll(' ', '')}/"
        "${state.replaceAll(' ', '')}/"
        "${city.replaceAll(' ', '')}";
  }
}
class UserLocationService {
  static Future<Region> getCurrentRegion() async {

    const double forcedLat = 17.4551969;
    const double forcedLng = 78.3883182;

    // Reverse geocode using forced location
    List<Placemark> placemark = await placemarkFromCoordinates(
      forcedLat,
      forcedLng,
    );

    final p = placemark.first;

    return Region(
      p.country?.replaceAll(" ", "") ?? "India",
      p.administrativeArea?.replaceAll(" ", "") ?? "Telangana",
      p.locality?.replaceAll(" ", "") ?? "Hyderabad",
    );
  }
}
// class UserLocationService {
//   static Future<Region> getCurrentRegion() async {
//     Location location = Location();
//     LocationData locData = await location.getLocation();
//
//     List<Placemark> placemark = await placemarkFromCoordinates(
//         locData.latitude!, locData.longitude!);
//
//     final p = placemark.first;
//
//     return Region(
//       p.country ?? "India",
//       p.administrativeArea ?? "Unknown",
//       p.subAdministrativeArea ?? "Unknown",
//       p.locality ?? "City",
//     );
//   }
// }