// lib/screens/map_screen.dart
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../models/fossil_area.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  late GoogleMapController mapController;

  final LatLng _initialPosition = const LatLng(
    52.1326,
    5.2913,
  ); // center of Netherlands

  final Set<Polygon> _polygons = {};
  final Set<Marker> _markers = {};

  @override
  void initState() {
    super.initState();
    _loadFossilAreas();
  }

  void _loadFossilAreas() {
    // Example hardcoded areas
    List<FossilArea> areas = [
      FossilArea(city: "Eindhoven", type: "land", lat: 51.4416, lng: 5.4697),
      FossilArea(city: "Rotterdam", type: "sea", lat: 51.9225, lng: 4.47917),
    ];

    for (var area in areas) {
      // Add a marker for each area
      _markers.add(
        Marker(
          markerId: MarkerId(area.city),
          position: LatLng(area.lat, area.lng),
          infoWindow: InfoWindow(title: "${area.city} - ${area.type} fossils"),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            area.type == "sea"
                ? BitmapDescriptor.hueBlue
                : BitmapDescriptor.hueGreen,
          ),
        ),
      );

      // Add a simple circular polygon around the city as placeholder
      _polygons.add(
        Polygon(
          polygonId: PolygonId(area.city),
          points: [
            LatLng(area.lat + 0.01, area.lng + 0.01),
            LatLng(area.lat + 0.01, area.lng - 0.01),
            LatLng(area.lat - 0.01, area.lng - 0.01),
            LatLng(area.lat - 0.01, area.lng + 0.01),
          ],
          fillColor: Colors.grey.withOpacity(0.3),
          strokeColor: Colors.grey,
          strokeWidth: 1,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Fossil Map")),
      body: GoogleMap(
        onMapCreated: (controller) => mapController = controller,
        initialCameraPosition: CameraPosition(
          target: _initialPosition,
          zoom: 7,
        ),
        polygons: _polygons,
        markers: _markers,
      ),
    );
  }
}

