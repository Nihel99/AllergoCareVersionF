import 'package:flutter/material.dart';

class MapNearbyScreen extends StatelessWidget {
  const MapNearbyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("À proximité"), backgroundColor: Colors.teal),
      body: const Center(child: Text("La carte s'affichera ici (nécessite Google Maps)")),
    );
  }
}