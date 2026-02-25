import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class MapSection extends StatefulWidget {
  const MapSection({super.key});

  @override
  State<MapSection> createState() => _MapSectionState();
}

class _MapSectionState extends State<MapSection> {
  late GoogleMapController mapController;

  // Position par défaut sur Sousse (à adapter selon tes besoins)
  final LatLng _center = const LatLng(35.8256, 10.6084);

  void _onMapCreated(GoogleMapController controller) {
    mapController = controller;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200, // Un peu plus haut pour une meilleure visibilité
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10)],
      ),
      // ClipRRect est nécessaire pour que la carte respecte les bords arrondis du Container
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: GoogleMap(
          onMapCreated: _onMapCreated,
          initialCameraPosition: CameraPosition(
            target: _center,
            zoom: 13.0,
          ),
          // Désactiver le scroll si tu veux que la carte soit fixe dans l'accueil
          scrollGesturesEnabled: true, 
          zoomGesturesEnabled: true,
          markers: {
            const Marker(
              markerId: MarkerId('default'),
              position: LatLng(35.8256, 10.6084),
              infoWindow: InfoWindow(title: 'Votre Position'),
            ),
          },
        ),
      ),
    );
  }
}