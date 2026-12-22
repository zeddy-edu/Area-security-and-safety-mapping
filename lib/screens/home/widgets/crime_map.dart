
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/theme/app_colors.dart';

class CrimeMap extends StatelessWidget {
  final MapController mapController;
  const CrimeMap({
    super.key,
    required this.mapController,
    }
  );

  static const LatLng mumbai = LatLng(19.0760, 72.8777);

  @override
  Widget build(BuildContext context) {
    // Detect the currently selected app theme.
    final isDark =
        Theme.of(context).brightness == Brightness.dark;

    // Select map style according to the app theme.
    const String cartoApiKey = 'cb1_5thv_1_eb085e2be11b315db5e387e8';

final mapUrl = isDark
    ? 'https://basemaps.cartocdn.com/rastertiles/dark_all/{z}/{x}/{y}.png?key=$cartoApiKey'
    : 'https://basemaps.cartocdn.com/rastertiles/light_all/{z}/{x}/{y}.png?key=$cartoApiKey';

    return FlutterMap(
      mapController: mapController,
      options: const MapOptions(
        initialCenter: mumbai,
        initialZoom: 12,
        minZoom: 9,
        maxZoom: 19,
        interactionOptions: InteractionOptions(
          flags: InteractiveFlag.all,
        ),
      ),
      children: [
        TileLayer(
  urlTemplate: mapUrl,
  userAgentPackageName: 'com.example.area_safety_app',
),

        CircleLayer(
          circles: [
            _riskZone(
              LatLng(19.0760, 72.8777),
              850,
              AppColors.safe,
            ),
            _riskZone(
              LatLng(19.0900, 72.8650),
              650,
              AppColors.moderate,
            ),
            _riskZone(
              LatLng(19.0650, 72.8900),
              550,
              AppColors.highRisk,
            ),
          ],
        ),

        MarkerLayer(
          markers: [
            _crimeMarker(
              LatLng(19.0800, 72.8700),
              Icons.person,
              'Theft',
            ),
            _crimeMarker(
              LatLng(19.0700, 72.8850),
              Icons.warning_amber,
              'Robbery',
            ),
            _crimeMarker(
              LatLng(19.0850, 72.8900),
              Icons.security,
              'Harassment',
            ),
          ],
        ),

        RichAttributionWidget(
  attributions: [
    TextSourceAttribution('© OpenStreetMap contributors'),
    TextSourceAttribution('© CARTO'),
  ],
),
      ],
    );
  }

  CircleMarker _riskZone(
    LatLng point,
    double radius,
    Color color,
  ) {
    return CircleMarker(
      point: point,
      radius: radius,
      useRadiusInMeter: true,
      color: color.withOpacity(0.25),
      borderColor: color,
      borderStrokeWidth: 2,
    );
  }

  Marker _crimeMarker(
    LatLng point,
    IconData icon,
    String crime,
  ) {
    return Marker(
      point: point,
      width: 45,
      height: 45,
      child: GestureDetector(
        onTap: () {
          debugPrint('Selected crime: $crime');
        },
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.highRisk,
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.white,
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 5,
              ),
            ],
          ),
          child: Icon(
            icon,
            color: Colors.white,
            size: 22,
          ),
        ),
      ),
    );
  }
}
