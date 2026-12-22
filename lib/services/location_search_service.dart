
import 'dart:convert';
import 'package:http/http.dart' as http;

class LocationSuggestion {
  final String name;
  final String address;
  final double latitude;
  final double longitude;

  LocationSuggestion({
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
  });
}

class LocationSearchService {
  static Future<List<LocationSuggestion>> search(String query) async {
    if (query.trim().length < 2) return [];

    final uri = Uri.https(
      'photon.komoot.io',
      '/api/',
      {
        'q': query,
        'lat': '19.0760',
        'lon': '72.8777',
        'zoom': '10',
        'limit': '10',
        'lang': 'en',
        'countrycode': 'IN',
        'bbox': '72.75,18.85,73.15,19.35',
      },
    );

    try {
      final response = await http.get(uri).timeout(
        const Duration(seconds: 8),
      );

      if (response.statusCode != 200) return [];

      final data = jsonDecode(response.body);
      final features = data['features'] as List;

      return features.map((feature) {
        final properties = feature['properties'];
        final coordinates = feature['geometry']['coordinates'];

        final name = properties['name'] ??
            properties['locality'] ??
            'Unknown location';

        final details = [
          properties['district'],
          properties['city'],
          properties['state'],
        ].where((item) => item != null && item != name).toSet();

        return LocationSuggestion(
          name: name.toString(),
          address: details.join(', '),
          longitude: (coordinates[0] as num).toDouble(),
          latitude: (coordinates[1] as num).toDouble(),
        );
      }).toList();
    } catch (e) {
      return [];
    }
  }
}
