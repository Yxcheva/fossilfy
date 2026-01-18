import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({Key? key}) : super(key: key);

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();
  final LatLng currentLocation = LatLng(51.4416, 5.4697);

  final List<Trail> trails = [
    Trail(
      name: 'Delta Fossil Walk',
      location: 'Zeeland Basin',
      distance: 3.5,
      duration: 15,
      lat: 51.4516,
      lng: 5.4797,
      fossilsFound: [
        FossilPreview(
          name: 'Shark Tooth',
          imageUrl:
              'https://images.unsplash.com/photo-1590845947670-c009801ffa74?w=400',
        ),
        FossilPreview(
          name: 'Whale Bone',
          imageUrl:
              'https://images.unsplash.com/photo-1559827260-dc66d52bef19?w=400',
        ),
        FossilPreview(
          name: 'Bivalves',
          imageUrl:
              'https://images.unsplash.com/photo-1582719471137-c3967ffb1c42?w=400',
        ),
      ],
    ),
    Trail(
      name: 'Ancient Coast Trail',
      location: 'Limburg Region',
      distance: 5.2,
      duration: 25,
      lat: 51.4316,
      lng: 5.4597,
      fossilsFound: [
        FossilPreview(
          name: 'Ammonite',
          imageUrl:
              'https://images.unsplash.com/photo-1628618467439-e3b6d4c69d4c?w=400',
        ),
        FossilPreview(
          name: 'Sea Urchin',
          imageUrl:
              'https://images.unsplash.com/photo-1582719508461-905c673771fd?w=400',
        ),
      ],
    ),
  ];

  Trail? selectedTrail;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: currentLocation,
              initialZoom: 13.0,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.fossilfy_app',
              ),

              MarkerLayer(
                markers: [
                  // Current location pin
                  Marker(
                    point: currentLocation,
                    width: 50,
                    height: 50,
                    child: const Icon(
                      Icons.location_pin,
                      color: Colors.red,
                      size: 45,
                    ),
                  ),
                  // Trail markers
                  ...trails.map((trail) {
                    return Marker(
                      point: LatLng(trail.lat, trail.lng),
                      width: 50,
                      height: 50,
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedTrail = trail;
                          });
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: selectedTrail == trail
                                ? const Color(0xFF6CC26D)
                                : Colors.amber,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.3),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.star,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ],
              ),
            ],
          ),

          if (selectedTrail != null)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: AnimatedSlide(
                duration: const Duration(milliseconds: 400),
                curve: Curves.easeOutCubic,
                offset: selectedTrail != null
                    ? Offset.zero
                    : const Offset(0, 1),
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 300),
                  opacity: selectedTrail != null ? 1.0 : 0.0,
                  child: _buildTrailBottomSheet(selectedTrail!),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTrailBottomSheet(Trail trail) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 10,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Trail',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            trail.name,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Icon(
                                Icons.location_on,
                                size: 16,
                                color: Colors.grey[600],
                              ),
                              const SizedBox(width: 4),
                              Text(
                                trail.location,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedTrail = null;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.close, size: 20),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _buildInfoChip(
                      icon: Icons.straighten,
                      label: '${trail.distance} km Away',
                    ),
                    const SizedBox(width: 8),
                    _buildInfoChip(
                      icon: Icons.access_time,
                      label: '1h ${trail.duration}min',
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () {
                        // Toggle favorite
                      },
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.star_border, size: 20),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const Text(
                  'Fossils Found Here',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 140,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: trail.fossilsFound.length,
                    itemBuilder: (context, index) {
                      final fossil = trail.fossilsFound[index];
                      return Container(
                        width: 120,
                        margin: const EdgeInsets.only(right: 12),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          image: DecorationImage(
                            image: NetworkImage(fossil.imageUrl),
                            fit: BoxFit.cover,
                          ),
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withOpacity(0.7),
                              ],
                            ),
                          ),
                          alignment: Alignment.bottomLeft,
                          padding: const EdgeInsets.all(12),
                          child: Text(
                            fossil.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => _openInMaps(trail),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6CC26D),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.navigation, color: Colors.white, size: 20),
                        SizedBox(width: 8),
                        Text(
                          'Start',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip({required IconData icon, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 16),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openInMaps(Trail trail) async {
    // Try to open in Google Maps first, then Apple Maps
    final googleMapsUrl = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=${trail.lat},${trail.lng}',
    );
    final appleMapsUrl = Uri.parse(
      'https://maps.apple.com/?ll=${trail.lat},${trail.lng}&q=${trail.name}',
    );

    try {
      if (await canLaunchUrl(googleMapsUrl)) {
        await launchUrl(googleMapsUrl, mode: LaunchMode.externalApplication);
      } else if (await canLaunchUrl(appleMapsUrl)) {
        await launchUrl(appleMapsUrl, mode: LaunchMode.externalApplication);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not open maps application')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error opening maps: $e')));
      }
    }
  }
}

class Trail {
  final String name;
  final String location;
  final double distance;
  final int duration;
  final double lat;
  final double lng;
  final List<FossilPreview> fossilsFound;

  Trail({
    required this.name,
    required this.location,
    required this.distance,
    required this.duration,
    required this.lat,
    required this.lng,
    required this.fossilsFound,
  });
}

class FossilPreview {
  final String name;
  final String imageUrl;

  FossilPreview({required this.name, required this.imageUrl});
}

class FossilArea {
  final String city;
  final String type;
  final double lat;
  final double lng;

  FossilArea({
    required this.city,
    required this.type,
    required this.lat,
    required this.lng,
  });
}
