import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';

class NearbyService {
  static const String _overpassUrl = 'https://overpass-api.de/api/interpreter';
  
  // Cache result to avoid repeated slow network calls
  static List<Map<String, String>>? _cachedPlaces;
  static DateTime? _cacheTime;
  static Position? _lastPosition;

  Future<List<Map<String, String>>> getNearbyPlaces(Position position, {bool forceRefresh = false}) async {
    // Return cached results if valid (within 5 minutes and same location within 500m)
    if (!forceRefresh && _cachedPlaces != null && _cacheTime != null) {
      final difference = DateTime.now().difference(_cacheTime!);
      if (difference.inMinutes < 5) {
        if (_lastPosition != null) {
          double distance = Geolocator.distanceBetween(
            position.latitude, position.longitude, 
            _lastPosition!.latitude, _lastPosition!.longitude
          );
          if (distance < 500) {
            return _cachedPlaces!;
          }
        }
      }
    }

    final double lat = position.latitude;
    final double lon = position.longitude;
    final double radius = 5000; // Expanded back to 5km to ensure we find something

    // Optimized Query: 
    // - Use nwr (node, way, relation) in one go
    // - Use [out:json][timeout:15] for faster abort
    // - Use out center to get single coord for ways instead of full geometry
    final String query = """
    [out:json][timeout:15];
    nwr["amenity"~"hospital|police"](around:$radius,$lat,$lon);
    out center;
    """;

    try {
      final response = await http.post(
        Uri.parse(_overpassUrl),
        body: {'data': query},
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List elements = data['elements'];
        
        List<Map<String, dynamic>> placesWithDist = [];
        for (var element in elements) {
          if (element['tags'] != null) {
            final tags = element['tags'];
            final String name = tags['name'] ?? 'Unnamed Place';
            final String type = (tags['amenity'] == 'police') ? 'Police Station' : 'Hospital';
            
            final String street = tags['addr:street'] ?? '';
            final String city = tags['addr:city'] ?? '';
            final String address = street.isNotEmpty ? '$street, $city' : 'Nearby your location';

            // Coordinates for nwr with 'out center'
            double? pLat = element['lat'] ?? element['center']?['lat'];
            double? pLon = element['lon'] ?? element['center']?['lon'];

            if (pLat != null && pLon != null) {
              double distanceMeters = Geolocator.distanceBetween(lat, lon, pLat, pLon);
              String distStr = distanceMeters > 1000 
                  ? '${(distanceMeters / 1000).toStringAsFixed(1)} km' 
                  : '${distanceMeters.toStringAsFixed(0)} m';

              placesWithDist.add({
                'name': name.contains('Unnamed') ? '$type' : name,
                'address': address,
                'lat': pLat.toString(),
                'lng': pLon.toString(),
                'type': type,
                'distanceMeters': distanceMeters,
                'distanceStr': distStr,
              });
            }
          }
        }
        
        // Sort by distance (nearest first)
        placesWithDist.sort((a, b) => a['distanceMeters'].compareTo(b['distanceMeters']));

        List<Map<String, String>> finalPlaces = placesWithDist.take(15).map((p) => {
          'name': p['name'].toString(),
          'address': p['address'].toString(),
          'lat': p['lat'].toString(),
          'lng': p['lng'].toString(),
          'type': p['type'].toString(),
          'distanceStr': p['distanceStr'].toString(),
        }).toList();

        _cachedPlaces = finalPlaces;
        _cacheTime = DateTime.now();
        _lastPosition = position;
        
        return _cachedPlaces!;
      } else {
        return _cachedPlaces ?? [];
      }
    } catch (e) {
      print('Error fetching nearby places: $e');
      return _cachedPlaces ?? [];
    }
  }
}
