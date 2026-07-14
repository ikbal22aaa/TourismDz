import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../models/tourist_spot.dart';
import '../services/database_service.dart';
import 'spot_detail_screen.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  List<TouristSpot> _spots = [];
  bool _loading = true;
  final Set<Marker> _markers = {};
  static const LatLng _algeriaCenter = LatLng(28.0339, 1.6596);

  @override
  void initState() {
    super.initState();
    _loadSpots();
  }

  Future<void> _loadSpots() async {
    final spots = await DatabaseService.instance.getSpots();
    if (mounted) {
      setState(() {
        _spots = spots;
        _loading = false;
        _buildMarkers();
      });
    }
  }

  void _buildMarkers() {
    final categoryIcons = {
      'Oasis': BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
      'Montagne': BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
      'Art rupestre': BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueViolet),
      'Ruines': BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueYellow),
      'Randonnée': BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
      'Hébergement': BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
    };

    _markers.clear();
    for (final spot in _spots) {
      final hue = categoryIcons[spot.category] ?? BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange);
      _markers.add(
        Marker(
          markerId: MarkerId(spot.id ?? spot.name),
          position: LatLng(spot.latitude, spot.longitude),
          infoWindow: InfoWindow(
            title: spot.name,
            snippet: '${spot.category} • ${spot.wilaya}',
            onTap: () {
              Navigator.push(context, MaterialPageRoute(
                builder: (_) => SpotDetailScreen(spot: spot),
              ));
            },
          ),
          icon: hue,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Carte')),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFD48037)))
          : GoogleMap(
              initialCameraPosition: const CameraPosition(
                target: _algeriaCenter,
                zoom: 5.0,
              ),
              markers: _markers,
              myLocationEnabled: true,
              myLocationButtonEnabled: true,
              mapType: MapType.normal,
            ),
    );
  }
}
