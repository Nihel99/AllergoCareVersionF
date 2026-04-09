import 'dart:convert';
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import 'package:google_fonts/google_fonts.dart';

class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  GoogleMapController? _mapController;
  LatLng? currentPosition;
  List<dynamic> places = [];
  Set<Marker> markers = {};
  bool isLoading = true;

  // Filtres
  String selectedType = "all"; // "all", "pediatrician", "allergist", "store"
  String selectedCity = "Tunis";

  final String _googleApiKey = "AIzaSyD3k2dZspIesIThA9_gDSoYLn-pCcsptak";

  // Villes disponibles simples
  final Map<String, LatLng> cities = {
    "Tunis": const LatLng(36.8065, 10.1686),
    "Ariana": const LatLng(36.8667, 10.1667),
    "Sousse": const LatLng(35.8245, 10.6369),
    "Sfax": const LatLng(34.7406, 10.7603),
    "Kairouan": const LatLng(35.6781, 9.9197),
    "Gafsa": const LatLng(34.4269, 8.7869),
    "Tozeur": const LatLng(33.9197, 8.1353),
    "Djerba": const LatLng(33.8869, 10.9425),
    "Monastir": const LatLng(35.7708, 10.8268),
    "Msaken": const LatLng(35.7667, 10.6000),
  };

  // Données statiques des spécialistes par ville
  final Map<String, List<Map<String, dynamic>>> specialistsByCity = {
    "Tunis": [
      {
        "name": "Clinique Habib Bourguiba",
        "lat": 36.8050,
        "lng": 10.1670,
        "type": "allergist",
        "rating": 4.5
      },
      {
        "name": "Hôpital Charles Nicolle",
        "lat": 36.8100,
        "lng": 10.1700,
        "type": "pediatrician",
        "rating": 4.8
      },
      {
        "name": "Clinique de l'Allergie",
        "lat": 36.8000,
        "lng": 10.1600,
        "type": "allergist",
        "rating": 4.7
      },
      {
        "name": "Pédiatrie Tunis",
        "lat": 36.8080,
        "lng": 10.1750,
        "type": "pediatrician",
        "rating": 4.6
      },
    ],
    "Ariana": [
      {
        "name": "Centre Médical Ariana",
        "lat": 36.8650,
        "lng": 10.1650,
        "type": "allergist",
        "rating": 4.4
      },
    ],
    "Sousse": [
      {
        "name": "Hôpital Farhat Hached",
        "lat": 35.8260,
        "lng": 10.6380,
        "type": "general",
        "rating": 4.6
      },
      {
        "name": "Clinique Sousse Allergie",
        "lat": 35.8200,
        "lng": 10.6350,
        "type": "allergist",
        "rating": 4.5
      },
      {
        "name": "Pédiatrie Sousse",
        "lat": 35.8300,
        "lng": 10.6400,
        "type": "pediatrician",
        "rating": 4.3
      },
    ],
    "Sfax": [
      {
        "name": "Hôpital Habib Thameur",
        "lat": 34.7420,
        "lng": 10.7620,
        "type": "general",
        "rating": 4.5
      },
      {
        "name": "Clinique Allergie Sfax",
        "lat": 34.7390,
        "lng": 10.7580,
        "type": "allergist",
        "rating": 4.4
      },
    ],
    "Monastir": [
      {
        "name": "Clinique Hédi Chaker",
        "lat": 35.7750,
        "lng": 10.8250,
        "type": "allergist",
        "rating": 4.6
      },
      {
        "name": "Centre Pédiatrique Monastir",
        "lat": 35.7695,
        "lng": 10.8300,
        "type": "pediatrician",
        "rating": 4.4
      },
      {
        "name": "Cabinet Allergologie Monastir",
        "lat": 35.7725,
        "lng": 10.8280,
        "type": "allergist",
        "rating": 4.3
      },
    ],
  };

  // Données statiques des magasins/pharmacies par ville
  final Map<String, List<Map<String, dynamic>>> storesByCity = {
    "Tunis": [
      {
        "name": "Pharmacie de la République",
        "lat": 36.8075,
        "lng": 10.1678,
        "type": "store",
        "rating": 4.4
      },
      {
        "name": "Magasin Santé Plus",
        "lat": 36.8090,
        "lng": 10.1692,
        "type": "store",
        "rating": 4.3
      },
      {
        "name": "Pharmacie des Banques",
        "lat": 36.8020,
        "lng": 10.1620,
        "type": "store",
        "rating": 4.5
      },
    ],
    "Ariana": [
      {
        "name": "Pharmacie Ariana Centre",
        "lat": 36.8680,
        "lng": 10.1670,
        "type": "store",
        "rating": 4.4
      },
    ],
    "Sousse": [
      {
        "name": "Pharmacie Sousse Plage",
        "lat": 35.8250,
        "lng": 10.6390,
        "type": "store",
        "rating": 4.3
      },
    ],
    "Sfax": [
      {
        "name": "Pharmacie Sfax Centre",
        "lat": 34.7410,
        "lng": 10.7600,
        "type": "store",
        "rating": 4.2
      },
    ],
    "Monastir": [
      {
        "name": "Pharmacie Monastir Centre",
        "lat": 35.7727,
        "lng": 10.8264,
        "type": "store",
        "rating": 4.5
      },
      {
        "name": "Pharmacie de la Marina",
        "lat": 35.7710,
        "lng": 10.8205,
        "type": "store",
        "rating": 4.4
      },
    ],
  };

  @override
  void initState() {
    super.initState();
    initLocation();
  }

  Future<void> initLocation() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        debugPrint('Service de localisation désactivé, utilisation de Tunis par défaut.');
        currentPosition = cities[selectedCity];
      } else {
        LocationPermission permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) {
          permission = await Geolocator.requestPermission();
        }
        if (permission == LocationPermission.denied ||
            permission == LocationPermission.deniedForever) {
          debugPrint('Permission localisation refusée, utilisation de Tunis par défaut.');
          currentPosition = cities[selectedCity];
        } else {
          final position = await Geolocator.getCurrentPosition(
              desiredAccuracy: LocationAccuracy.high);
          currentPosition = LatLng(position.latitude, position.longitude);
          final nearestCity = _findNearestCity(currentPosition!);
          if (nearestCity != null) {
            selectedCity = nearestCity;
          }
        }
      }

      setState(() {
        isLoading = false;
      });

      await loadPlaces();

      if (_mapController != null && currentPosition != null) {
        _mapController!.animateCamera(CameraUpdate.newCameraPosition(
            CameraPosition(target: currentPosition!, zoom: 13)));
      }
    } catch (e) {
      debugPrint("Erreur initLocation: $e");
      setState(() {
        currentPosition = cities[selectedCity];
        isLoading = false;
      });
      await loadPlaces();
    }
  }

  String? _findNearestCity(LatLng user) {
    String? nearest;
    double minDistance = double.infinity;

    cities.forEach((city, latLng) {
      final dist = Geolocator.distanceBetween(
        user.latitude,
        user.longitude,
        latLng.latitude,
        latLng.longitude,
      );
      if (dist < minDistance) {
        minDistance = dist;
        nearest = city;
      }
    });

    return nearest;
  }

  Future<void> changeCity(String city) async {
    setState(() {
      selectedCity = city;
      currentPosition = cities[city];
      isLoading = true;
      markers.clear();
      places.clear();
    });

    if (_mapController != null && currentPosition != null) {
      await _mapController!.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(target: currentPosition!, zoom: 13),
        ),
      );
    }

    await loadPlaces();
  }

  Future<void> loadPlaces() async {
    if (currentPosition == null) return;

    setState(() {
      isLoading = true;
      markers.clear();
      places.clear();
    });

    // Mode local gratuit (API Google Places n'est pas gratuit)
    await _loadLocalPlaces();

    setState(() {
      isLoading = false;
    });

    _showMessage('✅ Données locales chargées');
  }

  Future<void> fetchNearbyPlaces(String type) async {
    if (currentPosition == null) return;

    // Paramètres optimisés pour Nearby Search API
    String keyword = '';
    String searchType = type;
    int radius = 5000; // 5km par défaut

    if (selectedType == 'pediatrician') {
      keyword = 'pediatrician|pediatre|child doctor';
      searchType = 'doctor';
      radius = 8000;
    } else if (selectedType == 'allergist') {
      keyword = 'allergist|allergologue|allergy clinic';
      searchType = 'doctor';
      radius = 8000;
    } else if (selectedType == 'store') {
      searchType = 'pharmacy';
      radius = 5000;
    } else {
      keyword = 'health|medical|clinic|doctor|pharmacy';
      radius = 10000;
    }

    final location = '${currentPosition!.latitude},${currentPosition!.longitude}';
    
    // Construction de l'URL avec tous les paramètres
    String url =
        'https://maps.googleapis.com/maps/api/place/nearbysearch/json'
        '?location=$location'
        '&radius=$radius'
        '&type=$searchType'
        '&key=$_googleApiKey';

    if (kIsWeb) {
      debugPrint('⚠️ Web build: Google Places API est bloqué par CORS. Chargement des données locales.');
      await _loadLocalPlaces();
      return;
    }

    if (keyword.isNotEmpty) {
      url += '&keyword=${Uri.encodeComponent(keyword)}';
    }

    try {
      debugPrint('🔍 Appel API Nearby Search');
      debugPrint('📍 Position: $location');
      debugPrint('🎯 Type: $searchType, Rayon: ${radius}m');
      debugPrint('🔑 Keyword: $keyword');
      debugPrint('🔗 URL: $url');

      final response = await http
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 10));

      debugPrint('📊 Réponse HTTP: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final status = data['status'] ?? 'UNKNOWN';
        debugPrint('🏷️ Statut API: $status');

        if (status == 'OK' || status == 'ZERO_RESULTS') {
          final List results = data['results'] ?? [];
          debugPrint('✅ ${results.length} lieux trouvés via Nearby Search');

          if (results.isNotEmpty) {
            setState(() {
              markers.clear();
              places.clear();

              for (var place in results) {
                try {
                  final lat = place['geometry']['location']['lat'];
                  final lng = place['geometry']['location']['lng'];
                  final distance = calculateDistance(lat, lng);
                  final rating = (place['rating'] as num?)?.toDouble() ?? 0.0;
                  final name = place['name'] ?? 'Lieu';
                  final placeTypes =
                      (place['types'] as List<dynamic>?)?.cast<String>() ?? [];

                  double color = BitmapDescriptor.hueOrange;
                  String icon = '🛒';

                  if (selectedType == 'pediatrician') {
                    color = BitmapDescriptor.hueBlue;
                    icon = '🩺';
                  } else if (selectedType == 'allergist') {
                    color = BitmapDescriptor.hueRed;
                    icon = '🧬';
                  } else {
                    color = BitmapDescriptor.hueOrange;
                    icon = '🛒';
                  }

                  markers.add(
                    Marker(
                      markerId: MarkerId(
                          name + lat.toString() + lng.toString()),
                      position: LatLng(lat, lng),
                      infoWindow: InfoWindow(
                        title: name,
                        snippet:
                            "${distance.toStringAsFixed(1)} km - ⭐ $rating",
                      ),
                      icon: BitmapDescriptor.defaultMarkerWithHue(color),
                    ),
                  );

                  places.add({
                    'name': name,
                    'geometry': {
                      'location': {'lat': lat, 'lng': lng}
                    },
                    'rating': rating,
                    'distance': distance,
                    'category': selectedType,
                    'icon': icon,
                    'types': placeTypes,
                  });
                } catch (e) {
                  debugPrint('⚠️ Erreur parsing place: $e');
                }
              }

              places.sort((a, b) =>
                  (a['distance'] as double)
                      .compareTo(b['distance'] as double));
            });

            _showMessage('✅ ${results.length} lieux chargés via Google Nearby');
          } else {
            debugPrint('⚠️ ZERO_RESULTS: Aucun lieu trouvé');
            _showMessage(
                '⚠️ Aucun résultat, affichage des données locales');
            await _loadLocalPlaces();
          }
        } else if (status == 'REQUEST_DENIED') {
          debugPrint('❌ REQUEST_DENIED: Clé API invalide ou restrictions');
          _showMessage(
              '❌ Clé API invalide, affichage des données locales');
          await _loadLocalPlaces();
        } else if (status == 'OVER_QUERY_LIMIT') {
          debugPrint('⚠️ OVER_QUERY_LIMIT: Quota dépassé');
          _showMessage('⚠️ Quota API dépassé, affichage local');
          await _loadLocalPlaces();
        } else {
          debugPrint('❌ API Error: $status');
          _showMessage(
              '⚠️ Erreur API ($status), affichage des données locales');
          await _loadLocalPlaces();
        }
      } else {
        debugPrint('❌ Erreur HTTP: ${response.statusCode}');
        _showMessage('❌ Erreur HTTP, affichage local');
        await _loadLocalPlaces();
      }
    } on TimeoutException {
      debugPrint('⏱️ Timeout: Réponse API trop lente');
      _showMessage('⏱️ API timeout, affichage des données locales');
      await _loadLocalPlaces();
    } catch (e) {
      debugPrint('❌ Exception: $e');
      _showMessage('❌ Erreur: $e');
      await _loadLocalPlaces();
    }
  }

  Future<void> _loadLocalPlaces() async {
    final citySpecialists = specialistsByCity[selectedCity] ?? [];
    final cityStores = storesByCity[selectedCity] ?? [];
    final List<Map<String, dynamic>> results = [];

    void addPlace(Map<String, dynamic> source, String icon, double hue) {
      if (selectedType != 'all' && selectedType != source['type']) return;

      final lat = source['lat'] as double;
      final lng = source['lng'] as double;
      final placeLatLng = LatLng(lat, lng);
      final distance = calculateDistance(lat, lng);

      markers.add(Marker(
        markerId: MarkerId(source['name']),
        position: placeLatLng,
        infoWindow: InfoWindow(
          title: source['name'],
          snippet: '${distance.toStringAsFixed(1)} km - ⭐ ${source['rating']}',
        ),
        icon: BitmapDescriptor.defaultMarkerWithHue(hue),
      ));

      results.add({
        'name': source['name'],
        'geometry': {
          'location': {'lat': lat, 'lng': lng}
        },
        'rating': source['rating'],
        'category': source['type'],
        'distance': distance,
        'icon': icon,
      });
    }

    for (var specialist in citySpecialists) {
      final type = specialist['type'];
      if (type == 'allergist') {
        addPlace(specialist, '🧬', BitmapDescriptor.hueRed);
      } else if (type == 'pediatrician') {
        addPlace(specialist, '🩺', BitmapDescriptor.hueBlue);
      } else {
        addPlace(specialist, '🏥', BitmapDescriptor.hueGreen);
      }
    }

    for (var store in cityStores) {
      addPlace(store, '🛒', BitmapDescriptor.hueOrange);
    }

    results.sort((a, b) => (a['distance'] as double).compareTo(b['distance'] as double));

    setState(() {
      places = results;
    });
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  double calculateDistance(double lat, double lng) {
    if (currentPosition == null) return 0;

    return Geolocator.distanceBetween(
          currentPosition!.latitude,
          currentPosition!.longitude,
          lat,
          lng,
        ) /
        1000;
  }

  void openNavigation(double lat, double lng) async {
    final url = "https://www.google.com/maps/search/?api=1&query=$lat,$lng";
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    } else {
      debugPrint('Impossible d’ouvrir la navigation vers $lat,$lng');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Spécialistes Proches", style: GoogleFonts.poppins()),
        elevation: 2,
        backgroundColor: const Color(0xFF2E7D32),
      ),
      body: Stack(
        children: [
          // Carte
          if (currentPosition != null)
            GoogleMap(
              initialCameraPosition:
                  CameraPosition(target: currentPosition!, zoom: 13),
              myLocationEnabled: true,
              markers: markers,
              onMapCreated: (controller) => _mapController = controller,
              zoomControlsEnabled: true,
            )
          else
            const Center(child: CircularProgressIndicator()),

          // Filtre Ville en haut
          Positioned(
            top: 15,
            left: 15,
            right: 15,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 8,
                  ),
                ],
              ),
              child: DropdownButton<String>(
                value: selectedCity,
                isExpanded: true,
                underline: const SizedBox(),
                items: cities.keys.map((city) {
                  return DropdownMenuItem(
                    value: city,
                    child: Text(city, style: GoogleFonts.poppins()),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    changeCity(value);
                  }
                },
              ),
            ),
          ),

          // Filtres Spécialistes et Magasins
          Positioned(
            top: 75,
            left: 15,
            right: 15,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterButton("Tous", "all"),
                  const SizedBox(width: 10),
                  _buildFilterButton("🩺 Pédiatres", "pediatrician"),
                  const SizedBox(width: 10),
                  _buildFilterButton("🧬 Allergologues", "allergist"),
                  const SizedBox(width: 10),
                  _buildFilterButton("🛒 Magasins", "store"),
                ],
              ),
            ),
          ),

          // Liste des résultats en bas
          DraggableScrollableSheet(
            initialChildSize: 0.25,
            minChildSize: 0.15,
            maxChildSize: 0.7,
            builder: (context, scrollController) {
              return Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(25),
                  ),
                  boxShadow: [
                    BoxShadow(color: Colors.black12, blurRadius: 10),
                  ],
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 8),
                    Container(
                      width: 40,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Text(
                        "${places.length} spécialistes trouvés",
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : places.isEmpty
                              ? Center(
                                  child: Text(
                                    "Aucun spécialiste trouvé",
                                    style: GoogleFonts.poppins(),
                                  ),
                                )
                              : ListView.builder(
                                  controller: scrollController,
                                  itemCount: places.length,
                                  itemBuilder: (context, index) {
                                    final place = places[index];
                                    final loc =
                                        place['geometry']['location'];
                                    final rating =
                                        place['rating'] ?? 0.0;

                                    return Card(
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      child: ListTile(
                                        leading: Container(
                                          width: 45,
                                          height: 45,
                                          decoration: BoxDecoration(
                                            color: place['category'] == "pediatrician"
                                                ? Colors.blue[100]
                                                : place['category'] == "allergist"
                                                    ? Colors.red[100]
                                                    : Colors.orange[100],
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                          child: Icon(
                                            place['category'] == "pediatrician"
                                                ? Icons.child_care
                                                : place['category'] == "allergist"
                                                    ? Icons.healing
                                                    : Icons.store,
                                            color: place['category'] == "pediatrician"
                                                ? Colors.blue
                                                : place['category'] == "allergist"
                                                    ? Colors.red
                                                    : Colors.orange,
                                          ),
                                        ),
                                        title: Text(
                                          place['name'],
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                          ),
                                        ),
                                        subtitle: Text(
                                          "${place['distance'].toStringAsFixed(1)} km | ⭐ $rating",
                                          style: const TextStyle(fontSize: 12),
                                        ),
                                        trailing: IconButton(
                                          icon: const Icon(
                                            Icons.directions,
                                            color: Colors.green,
                                          ),
                                          onPressed: () => openNavigation(
                                            loc['lat'],
                                            loc['lng'],
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFilterButton(String label, String type) {
    bool isSelected = selectedType == type;
    return ElevatedButton(
      onPressed: () {
        setState(() => selectedType = type);
        loadPlaces();
      },
      style: ElevatedButton.styleFrom(
        backgroundColor:
            isSelected ? const Color(0xFF2E7D32) : Colors.white,
        foregroundColor: isSelected ? Colors.white : Colors.black,
        elevation: isSelected ? 5 : 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: isSelected
                ? const Color(0xFF2E7D32)
                : Colors.grey[300]!,
          ),
        ),
      ),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
        ),
      ),
    );
  }
}