import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:frontend_allergocare/l10n/app_localizations.dart';
import 'package:frontend_allergocare/widgets/language_picker.dart';

import 'scanner_page.dart';
import 'map_page.dart';
import 'notifications_page.dart';
import 'liste_page.dart';
import 'produit_detail_screen.dart';
import '../../services/allergie_service.dart';
import '../../services/auth_service.dart';
import '../../services/magasin_service.dart';
import '../../models/publication.dart';
import '../../models/produit.dart';
class TableauBordPersonneAllergique extends StatefulWidget {
  const TableauBordPersonneAllergique({super.key});

  @override
  State<TableauBordPersonneAllergique> createState() =>
      _TableauBordPersonneAllergiqueState();
}

class _TableauBordPersonneAllergiqueState
    extends State<TableauBordPersonneAllergique> {
  int _selectedIndex = 0;
  int selectedTab = 0; // 0 produits / 1 publication

  LatLng? currentPosition;
  Set<Marker> markers = {};
  bool mapLoading = false;

  List<String> _userAllergies = [];

  // Identifiant de l'utilisateur
  String? userEmail;
  String? userId;
  String nomComplet = ""; // Stockage du nom complet

  // Service pour produits et commandes magasin
  final MagasinService _magasinService = MagasinService();
  final AuthService _authService = AuthService();
  List<Produit> _produits = [];
  bool _isLoadingProduits = false;

  // Controllers pour le profil
  final TextEditingController _nomController = TextEditingController();
  final TextEditingController _prenomController = TextEditingController();

  // Listes activité
  List<dynamic> favoris = [];
  List<dynamic> enregistrements = [];
  List<dynamic> historique = [];
  List<dynamic> panier = [];
  List<dynamic> notifications = [];

  @override
  void initState() {
    super.initState();
    _initData().then((_) async {
      await _loadProduits(); // Charger les produits en premier
      getFavoris();
      getEnregistrements();
      getHistorique();
      getPanier();
      getNotifications();
      // Recharger la carte si besoin
      _loadNearbyPlaces();
    });
  }

  Future<void> _initData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      userEmail = prefs.getString("userEmail") ?? prefs.getString("user_email");
      userId = prefs.getString("userId") ?? prefs.getString("user_id");
      
      // Récupérer rapidement le nom/prénom depuis SharedPreferences
      String nom = prefs.getString("user_nom") ?? "";
      String prenom = prefs.getString("user_prenom") ?? "";
      
      // Afficher immédiatement le nom
      setState(() {
        nomComplet = "$prenom $nom".trim();
        _nomController.text = nom;
        _prenomController.text = prenom;
      });

      if (userEmail != null) {
        // Appel API en arrière-plan pour mettre à jour les données
        _recupererDonneesUtilisateur();
      }

      final allergies = await AllergieService.getAllergies();
      setState(() {
        _userAllergies = allergies;
      });

      LocationPermission permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
        debugPrint('Location access denied or denied forever');
        return;
      }

      Position position = await Geolocator.getCurrentPosition();

      setState(() {
        currentPosition = LatLng(position.latitude, position.longitude);
      });

      await _loadNearbyPlaces();
    } catch (e) {
      debugPrint("Erreur init: $e");
      // Fallback: charger depuis SharedPreferences ou location par défaut
    }
  }

  // ---------------- LOGIQUE API ----------------

  Future<void> _recupererDonneesUtilisateur() async {
    if (userEmail == null) return;

    final encodedEmail = Uri.encodeComponent(userEmail!);
    final url = Uri.parse(
      "http://localhost:8000/api/auth/profil-complet/$encodedEmail",
    );

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['succes'] == true && data['utilisateur'] != null) {
          String nom = data['utilisateur']['nom'] ?? "";
          String prenom = data['utilisateur']['prenom'] ?? "";
          String id = data['utilisateur']['id'] ?? data['utilisateur']['_id'] ?? "";

          // Sauvegarder dans SharedPreferences
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString("user_nom", nom);
          await prefs.setString("user_prenom", prenom);

          setState(() {
            _nomController.text = nom;
            _prenomController.text = prenom;
            userId = id.isNotEmpty ? id : userId;
            nomComplet = "$prenom $nom".trim();
          });
        }
      }
    } catch (e) {
      debugPrint("Erreur lors de la récupération du profil : $e");
    }
  }

  Future<void> _loadProduits() async {
    setState(() => _isLoadingProduits = true);
    try {
      final produits = await _magasinService.getTousLesProduits();
      setState(() {
        _produits = produits;
        _isLoadingProduits = false;
      });
    } catch (e) {
      debugPrint("Erreur chargement produits: $e");
      setState(() => _isLoadingProduits = false);
    }
  }

  Future<void> _loadNearbyPlaces() async {
    if (currentPosition == null) return;
    
    String apiKey = "AIzaSyD3k2dZspIesIThA9_gDSoYLn-pCcsptak";
    markers.clear();

    // Recherche des médecins (docteurs, cliniques)
    await _searchNearbyPlaces(
      keywords: "doctor|clinic|hospital|pediatrician|allergist",
      color: BitmapDescriptor.hueRed,
      label: "👨‍⚕️ Médecin",
      apiKey: apiKey,
    );

    // Recherche des pharmacies et magasins de produits allergiques
    await _searchNearbyPlaces(
      keywords: "pharmacy|allergen-free store|gluten-free|health food store",
      color: BitmapDescriptor.hueGreen,
      label: "🏪 Magasin",
      apiKey: apiKey,
    );

    setState(() {});
  }

  Future<void> _searchNearbyPlaces({
    required String keywords,
    required double color,
    required String label,
    required String apiKey,
  }) async {
    if (kIsWeb) {
      debugPrint('⚠️ Web build: Google Places API proxied by CORS, recherche locale désactivée.');
      return;
    }

    final url =
        "https://maps.googleapis.com/maps/api/place/nearbysearch/json"
        "?location=${currentPosition!.latitude},${currentPosition!.longitude}"
        "&radius=15000&keyword=${Uri.encodeComponent(keywords)}&language=fr&key=$apiKey";

    try {
      final response = await http.get(Uri.parse(url));
      final data = json.decode(response.body);

      if (data['results'] != null && data['results'].isNotEmpty) {
        // Limiter à 5 résultats par type pour ne pas surcharger
        final results = (data['results'] as List).take(5);
        
        for (var place in results) {
          final loc = place['geometry']['location'];
          final name = place['name'] ?? 'Lieu';
          final rating = place['rating']?.toString() ?? 'N/A';
          
          markers.add(
            Marker(
              markerId: MarkerId(place['place_id']),
              position: LatLng(loc['lat'], loc['lng']),
              infoWindow: InfoWindow(
                title: name,
                snippet: "$label - Rating: $rating ⭐",
              ),
              icon: BitmapDescriptor.defaultMarkerWithHue(color),
            ),
          );
        }
      }
    } catch (e) {
      debugPrint("Erreur recherche $label: $e");
    }
  }

  Future<void> _updateProfileOnServer() async {
    final t = AppLocalizations.of(context)!;
    
    final url =
        Uri.parse("http://localhost:8000/api/auth/modifier-profil");
    try {
      final response = await http.put(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "email": userEmail,
          "nom": _nomController.text,
          "prenom": _prenomController.text,
        }),
      );

      if (response.statusCode == 200) {
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(t.profileUpdated),
              backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text("${t.connectionError}$e"),
            backgroundColor: Colors.red),
      );
    }
  }

  // ---------------- FAVORIS / ENREGISTREMENT / HISTORIQUE ----------------

  Future<void> getFavoris() async {
    if (userEmail == null) return;

    try {
      final response = await http.get(
        Uri.parse("http://localhost:8000/api/personne-allergique/favoris/$userEmail"),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          favoris = data['favoris'] ?? [];
        });
      } else {
        debugPrint("Erreur récupération favoris: ${response.statusCode}");
        setState(() {
          favoris = [];
        });
      }
    } catch (e) {
      debugPrint("Erreur récupération favoris: $e");
      setState(() {
        favoris = [];
      });
    }
  }

  Future<void> getEnregistrements() async {
    if (userEmail == null) return;

    try {
      final response = await http.get(
        Uri.parse("http://localhost:8000/api/personne-allergique/enregistrements/$userEmail"),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          enregistrements = data['enregistrements'] ?? [];
        });
      } else {
        debugPrint("Erreur récupération enregistrements: ${response.statusCode}");
        setState(() {
          enregistrements = [];
        });
      }
    } catch (e) {
      debugPrint("Erreur récupération enregistrements: $e");
      setState(() {
        enregistrements = [];
      });
    }
  }

  Future<void> getHistorique() async {
    if (userEmail == null) return;

    try {
      final response = await http.get(
        Uri.parse("http://localhost:8000/api/personne-allergique/historique/$userEmail"),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          historique = data['historique'] ?? [];
        });
      } else {
        debugPrint("Erreur récupération historique: ${response.statusCode}");
        setState(() {
          historique = [];
        });
      }
    } catch (e) {
      debugPrint("Erreur récupération historique: $e");
      setState(() {
        historique = [];
      });
    }
  }

  Future<void> getPanier() async {
    if (userEmail == null) return;

    try {
      debugPrint("🛒 [getPanier] Fetching panier for: $userEmail");
      
      final response = await http.get(
        Uri.parse("http://localhost:8000/api/personne-allergique/panier/$userEmail"),
      );

      debugPrint("🛒 [getPanier] Status: ${response.statusCode}, Body: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final panierData = data['panier'] ?? [];
        debugPrint("🛒 [getPanier] Updated panier with ${panierData.length} items");
        
        setState(() {
          panier = panierData;
        });
      } else {
        debugPrint("❌ [getPanier] Error: ${response.statusCode}");
        setState(() {
          panier = [];
        });
      }
    } catch (e) {
      debugPrint("❌ [getPanier] Exception: $e");
      setState(() {
        panier = [];
      });
    }
  }

  Future<void> ajouterAuPanier(String produitId) async {
    final t = AppLocalizations.of(context)!;

    if (userEmail == null) {
      debugPrint("❌ Erreur: userEmail est null!");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur: Vous devez être connecté"), backgroundColor: Colors.red),
      );
      return;
    }

    debugPrint("🛒 Tentative d'ajout au panier - Email: $userEmail, ProduitId: $produitId");

    try {
      final response = await http.post(
        Uri.parse("http://localhost:8000/api/personne-allergique/panier"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "email": userEmail,
          "produitId": produitId,
        }),
      );

      debugPrint("📥 Réponse du serveur - Status: ${response.statusCode}");
      debugPrint("📥 Body: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Produit ajouté au panier")),
        );
        await ajouterHistorique("Ajout produit au panier");
        // Recharger le panier ET les produits pour mettre à jour l'affichage
        await Future.wait([
          getPanier(),
          _loadProduits(),
        ]);
      } else {
        debugPrint("❌ Erreur réponse: ${response.statusCode} - ${response.body}");
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Erreur lors de l'ajout au panier: ${response.statusCode}"), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      debugPrint("❌ Erreur ajout panier: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur de connexion: $e"), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _commanderProduit(Produit produit) async {
    final quantiteController = TextEditingController(text: '1');
    final adresseController = TextEditingController();

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: EdgeInsets.only(
          top: 20,
          left: 20,
          right: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Commander ${produit.nom}', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            TextFormField(
              controller: quantiteController,
              decoration: const InputDecoration(labelText: 'Quantité', border: OutlineInputBorder()),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: adresseController,
              decoration: const InputDecoration(labelText: 'Adresse de livraison', border: OutlineInputBorder()),
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2E7D32)),
              onPressed: () async {
                final quantite = int.tryParse(quantiteController.text) ?? 1;
                final adresse = adresseController.text.trim();
                if (adresse.isEmpty || quantite <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Veuillez remplir tous les champs')));
                  return;
                }

                // Vérifier que userId est disponible
                String? currentUserId = userId;
                if (currentUserId == null || currentUserId.isEmpty) {
                  // Essayer de récupérer l'ID utilisateur
                  currentUserId = await _authService.getUserId();
                  if (currentUserId == null || currentUserId.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Erreur: utilisateur non identifié. Veuillez vous reconnecter.')),
                    );
                    return;
                  }
                }

                // Créer la commande
                final success = await _magasinService.creerCommande(
                  produit.id,
                  produit.magasinId,
                  utilisateurId: currentUserId,
                  quantite: quantite,
                  adresseLivraison: adresse,
                );
                
                if (success && mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Commande passée avec succès!')),
                  );
                  Navigator.pop(context);
                  await ajouterHistorique("Commande passée pour ${produit.nom}");
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Erreur lors de la commande')),
                  );
                }
              },
              child: const Text('Passer commande'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _likeProduit(Produit produit) async {
    if (userId == null || userId!.isEmpty) {
      userId = await _authService.getUserId();
      if (userId == null || userId!.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Veuillez vous connecter pour liker le produit')),
        );
        return;
      }
    }

    final success = await _magasinService.likerProduit(
      produit.id,
      userId!,
      magasinId: produit.magasinId,
    );
    if (success) {
      setState(() {
        final index = _produits.indexWhere((p) => p.id == produit.id);
        if (index != -1) {
          _produits[index] = produit.copyWith(likes: (produit.likes ?? 0) + 1);
        }
      });
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Produit liké !')));
      await ajouterHistorique("Like sur le produit ${produit.nom}");
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Erreur lors du like')));
    }
  }

  Future<void> _commenterProduit(Produit produit) async {
    if (userId == null || userId!.isEmpty) {
      userId = await _authService.getUserId();
      if (userId == null || userId!.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Utilisateur non authentifié, connectez-vous pour commenter'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
    }

    // Naviguer vers l'écran de détail du produit
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProduitDetailScreen(
          produit: produit,
          utilisateurId: userId!,
          utilisateurNom: nomComplet.isNotEmpty ? nomComplet : "Utilisateur",
        ),
      ),
    );

    // Recharger les produits après retour pour mettre à jour les compteurs
    await _loadProduits();
  }

  Future<void> getNotifications() async {
    if (userEmail == null) return;

    try {
      final response = await http.get(
        Uri.parse("http://localhost:8000/api/personne-allergique/notifications/$userEmail"),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          notifications = data['notifications'] ?? [];
        });
      } else {
        debugPrint("Erreur récupération notifications: ${response.statusCode}");
        setState(() {
          notifications = [];
        });
      }
    } catch (e) {
      debugPrint("Erreur récupération notifications: $e");
      setState(() {
        notifications = [];
      });
    }
  }

  Future<void> marquerNotificationCommeLue(String notificationId) async {
    if (userEmail == null) return;

    await http.put(
      Uri.parse("http://localhost:8000/api/personne-allergique/notifications/lire"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "email": userEmail,
        "notificationId": notificationId,
      }),
    );

    getNotifications();
  }

  Future<void> _ouvrirNotification(Map<String, dynamic> notification) async {
    if (notification['id'] == null) return;

    if (!(notification['lue'] ?? false)) {
      await marquerNotificationCommeLue(notification['id'].toString());
      setState(() {
        notification['lue'] = true;
      });
    }

    final type = notification['type']?.toString() ?? '';
    if (type != 'commentaire') return;

    final produitId = notification['produitId']?.toString() ?? '';
    if (produitId.isEmpty) return;

    final produit = _produits.firstWhere(
      (p) => p.id == produitId,
      orElse: () {
        return Produit(
          id: produitId,
          nom: notification['produitNom']?.toString() ?? 'Produit',
          description: notification['produitDescription']?.toString() ?? '',
          prix: 0.0,
          categories: const [],
          ingredients: const [],
          magasinId: notification['magasinId']?.toString() ?? '',
          dateAjout: DateTime.now(),
          estActif: true,
        );
      },
    );

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProduitDetailScreen(
          produit: produit,
          utilisateurId: userId ?? '',
          utilisateurNom: nomComplet.isNotEmpty ? nomComplet : 'Utilisateur',
        ),
      ),
    );

    await _loadProduits();
    await getNotifications();
  }

  Future<void> ajouterAuxFavoris(String publicationId) async {
    final t = AppLocalizations.of(context)!;
    
    if (userEmail == null) return;

    await http.post(
      Uri.parse("http://localhost:8000/api/favoris/ajouter"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "email": userEmail,
        "publicationId": publicationId,
      }),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(t.addedToFavorites)),
    );

    getFavoris();
  }

  Future<void> enregistrer(String publicationId) async {
  if (userEmail == null) return;

  await http.post(
    Uri.parse("http://localhost:8000/api/personne-allergique/enregistrements"),
    headers: {"Content-Type": "application/json"},
    body: jsonEncode({
      "email": userEmail,
      "publicationId": publicationId,
    }),
  );

  getEnregistrements();
}

  Future<void> ajouterHistorique(String action) async {
    if (userEmail == null) return;

    try {
      final response = await http.post(
        Uri.parse("http://localhost:8000/api/personne-allergique/historique"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "email": userEmail,
          "action": action,
          "date": DateTime.now().toIso8601String(),
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        getHistorique();
      } else {
        debugPrint("Erreur ajout historique: ${response.statusCode}");
      }
    } catch (e) {
      debugPrint("Erreur ajout historique: $e");
    }
  }

  void _openScanner() {
    ajouterHistorique("Scan produit");
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ScannerPage()),
    );
  }

  Future<void> _logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
    } catch (e) {
      debugPrint("Erreur lors de la déconnexion: $e");
    }
  }

  void _confirmLogout(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.logout),
        content: Text(t.confirmLogout),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(t.cancel)),
          TextButton(
              onPressed: _logout,
              child: Text(t.yesLogout, style: const TextStyle(color: Colors.red))),
        ],
      ),
    );
  }
  Future<void> publierEtEnregistrer(Publication pub) async {
  final t = AppLocalizations.of(context)!;
  
  if (userEmail == null) return;

  try {
    // 1. Publier la publication sur le backend MongoDB
    final response = await http.post(
      Uri.parse("http://localhost:8000/api/publications/ajouter"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(pub.toJson()),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      // 2. Ajouter automatiquement dans les enregistrements de l'utilisateur
      await enregistrer(pub.id);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(t.publicationAdded),
          backgroundColor: Colors.green,
        ),
      );

      // 3. Rafraîchir les listes
      await getEnregistrements();
      await getFavoris();
      await getHistorique();
    } else {
      throw Exception(t.errorAddingPublication);
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("${t.error}: $e"),
        backgroundColor: Colors.red,
      ),
    );
  }
}

  // ---------------- INTERFACE ----------------

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F5),
      body: SafeArea(
        child: _selectedIndex == 2 ? _buildProfilePage(context) : _buildHomePage(context),
      ),
      bottomNavigationBar: _buildBottomNav(context),
    );
  }

  Widget _buildHomePage(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    
    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: 20),
          _buildTopHeader(context),
          const SizedBox(height: 20),
          _buildToggleButtons(),
          const SizedBox(height: 25),
          _buildSectionTitle(t.nearbyEmergency, onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const MapPage()),
            );
          }),
          const SizedBox(height: 15),
          _buildMapCard(),
          const SizedBox(height: 25),
          _buildSectionTitle(
              selectedTab == 0 ? t.recommended : t.latestPublications,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ListePage(
                      title: selectedTab == 0 ? "Produits recommandés" : "Publications récentes",
                      items: [],
                      keyLabel: 'id',
                    ),
                  ),
                );
              }),
          const SizedBox(height: 15),
          selectedTab == 0 ? _buildProductCard() : _buildArticleCard(context),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildTopHeader(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    
    String prenom = _prenomController.text;
    String nom = _nomController.text;
    String nomComplet = "$prenom $nom".trim();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 22,
            backgroundColor: Color(0xFF2E7D32),
            child: Icon(Icons.person, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 10),
          Text(
            nomComplet.isNotEmpty ? nomComplet : t.loading,
            style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.language, size: 28, color: Color(0xFF50A5D5)),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => const LanguagePicker(),
              );
            },
          ),
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_none, size: 28),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => NotificationsPage(
                        notifications: notifications,
                        onMarkAsRead: marquerNotificationCommeLue,
                        onNotificationTap: _ouvrirNotification,
                      ),
                    ),
                  );
                },
              ),
              if (notifications.where((n) => !(n['lue'] ?? false)).isNotEmpty)
                Positioned(
                  right: 0,
                  top: 0,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 20,
                      minHeight: 20,
                    ),
                    child: Text(
                      '${notifications.where((n) => !(n['lue'] ?? false)).length}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProfilePage(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Text(t.myProfile,
              style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 30),
          Stack(
            children: [
              const CircleAvatar(
                  radius: 60,
                  backgroundColor: Colors.white,
                  child: Icon(Icons.person, size: 80, color: Colors.green)),
              Positioned(
                bottom: 0,
                right: 0,
                child: CircleAvatar(
                  backgroundColor: Colors.green,
                  radius: 18,
                  child: IconButton(
                      icon: const Icon(Icons.camera_alt,
                          size: 18, color: Colors.white),
                      onPressed: () {}),
                ),
              ),
            ],
          ),
          const SizedBox(height: 30),
          _buildProfileField("Nom", _nomController),
          _buildProfileField("Prénom", _prenomController),
          const SizedBox(height: 20),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2E7D32),
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            ),
            onPressed: _updateProfileOnServer,
            child: Text(t.save, style: GoogleFonts.poppins(color: Colors.white)),
          ),
          const SizedBox(height: 40),
          _buildActivitySection(context),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            ),
            onPressed: () => _confirmLogout(context),
            icon: const Icon(Icons.logout, color: Colors.white),
            label: Text(t.logout, style: GoogleFonts.poppins(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileField(String label, TextEditingController controller) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: GoogleFonts.poppins(),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
    );
  }

  Widget _buildActivitySection(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(t.myActivity,
            style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 15),
        _buildActivityItem(Icons.favorite, t.myFavorites, Colors.redAccent, () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ListePage(title: t.myFavorites, items: favoris, keyLabel: 'publicationId'),
            ),
          );
        }),
        _buildActivityItem(Icons.bookmark, t.records, Colors.blue, () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ListePage(title: t.records, items: enregistrements, keyLabel: 'publicationId'),
            ),
          );
        }),
        _buildActivityItem(Icons.history, t.history, Colors.orange, () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ListePage(title: 'Historique', items: historique, keyLabel: 'action'),
            ),
          );
        }),
        _buildActivityItem(Icons.shopping_cart, 'Panier', Colors.green, () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ListePage(
                title: 'Panier',
                items: panier,
                keyLabel: 'produitId',
                customBuilder: (item) {
                  // Gérer à la fois les string IDs et les objets avec produitId
                  debugPrint("🛒 [CartBuilder] Item: $item (type: ${item.runtimeType})");
                  
                  final produitId = (item is String) ? item : (item is Map ? item['_id'] ?? item['produitId'] : null);
                  
                  if (produitId == null) {
                    debugPrint("❌ [CartBuilder] produitId is null for item: $item");
                    return const SizedBox.shrink();
                  }
                  
                  debugPrint("🛒 [CartBuilder] Looking for produitId: $produitId in ${_produits.length} products");
                  
                  // Si c'est un objet complet retourné par le backend, l'utiliser directement
                  final Produit produit;
                  if (item is Map && item.containsKey('nom') && item.containsKey('prix')) {
                    debugPrint("🛒 [CartBuilder] Using complete product object from backend");
                    produit = Produit(
                      id: item['_id'] ?? produitId as String,
                      nom: item['nom'] ?? 'Produit',
                      description: item['description'] ?? '',
                      prix: (item['prix'] ?? 0).toDouble(),
                      categories: (item['categories'] as List?)?.cast<String>() ?? [],
                      ingredients: (item['ingredients'] as List?)?.cast<String>() ?? [],
                      magasinId: item['magasinId'] ?? '',
                      dateAjout: item['dateAjout'] != null ? DateTime.parse(item['dateAjout']) : DateTime.now(),
                      estActif: item['estActif'] ?? true,
                    );
                  } else {
                    // Sinon chercher dans _produits
                    produit = _produits.firstWhere(
                      (p) => p.id == produitId,
                      orElse: () => Produit(
                        id: produitId as String,
                        nom: 'Produit inconnu',
                        description: '',
                        prix: 0.0,
                        categories: [],
                        ingredients: [],
                        magasinId: '',
                        dateAjout: DateTime.now(),
                        estActif: true,
                      ),
                    );
                  }

                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      leading: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.green.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.shopping_cart, color: Color(0xFF2E7D32)),
                      ),
                      title: Text(
                        produit.nom,
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "${produit.prixFormate}",
                            style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600]),
                          ),
                          if (produit.magasinId.isNotEmpty)
                            Text(
                              "Magasin: ${produit.magasinId}",
                              style: GoogleFonts.poppins(fontSize: 10, color: Colors.grey[500]),
                            ),
                        ],
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Fonction de suppression à implémenter')),
                          );
                        },
                      ),
                    ),
                  );
                },
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildActivityItem(
      IconData icon, String title, Color color, VoidCallback onTap) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(title, style: GoogleFonts.poppins()),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }


  Widget _buildToggleButtons() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() => selectedTab = 0);
                if (_produits.isEmpty && !_isLoadingProduits) {
                  _loadProduits();
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: selectedTab == 0 ? const Color(0xFF2E7D32) : Colors.grey[200],
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Center(
                  child: Text("Produits",
                      style: GoogleFonts.poppins(
                          color: selectedTab == 0 ? Colors.white : Colors.grey,
                          fontWeight: FontWeight.bold)),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => selectedTab = 1),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: selectedTab == 1 ? const Color(0xFF2E7D32) : Colors.grey[200],
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Center(
                  child: Text("Publication",
                      style: GoogleFonts.poppins(
                          color: selectedTab == 1 ? Colors.white : Colors.grey,
                          fontWeight: FontWeight.bold)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, {VoidCallback? onTap}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Text(title,
              style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
          const Spacer(),
          GestureDetector(
            onTap: onTap ?? () {
              // Default action: show a message
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Fonctionnalité à venir")),
              );
            },
            child: Text("Voir tout",
                style: GoogleFonts.poppins(
                    color: Colors.blue,
                    fontWeight: FontWeight.w600,
                    decoration: TextDecoration.underline)),
          ),
        ],
      ),
    );
  }

  Widget _buildMapCard() {
    return GestureDetector(
      onTap: () {
        // Navigate to full map page on tap
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const MapPage()),
        );
      },
      child: Container(
        height: 220,
        margin: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned.fill(child: _buildMapSection()),
            // Afficher le nombre de résultats trouvés
            Positioned(
              bottom: 10,
              right: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 5)],
                ),
                child: Text(
                  "${markers.length} lieux trouvés",
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.blue),
                ),
              ),
            ),
            // Overlay hint
            Positioned(
              top: 10,
              left: 10,
              right: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Text(
                  "Appuyez pour explorer",
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMapSection() {
    if (currentPosition == null) {
      return const Center(child: CircularProgressIndicator(color: Colors.white));
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(25),
      child: GoogleMap(
        initialCameraPosition: CameraPosition(target: currentPosition!, zoom: 14),
        myLocationEnabled: true,
        markers: markers,
        zoomControlsEnabled: true,
        myLocationButtonEnabled: true,
        mapType: MapType.normal,
        compassEnabled: true,
        liteModeEnabled: false,
      ),
    );
  }
  Widget _buildProductCard() {
    if (_isLoadingProduits) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_produits.isEmpty) {
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Center(
          child: Text(
            'Aucun produit trouvé pour le moment.',
            style: GoogleFonts.poppins(color: Colors.grey[700]),
          ),
        ),
      );
    }

    return Column(
      children: _produits.map((produit) {
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.inventory_2, color: Color(0xFF2E7D32)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(produit.nom, style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text('${produit.prixFormate}', style: GoogleFonts.poppins(color: Colors.green, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text('Magasin: ${produit.magasinId}', style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600])),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    ElevatedButton(
                      onPressed: () => _commanderProduit(produit),
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2E7D32)),
                      child: const Text('Commander'),
                    ),
                    const SizedBox(width: 10),
                    OutlinedButton(
                      onPressed: () => ajouterAuPanier(produit.id),
                      child: const Text('Ajouter au panier'),
                    ),
                    const SizedBox(width: 10),
                    IconButton(
                      icon: const Icon(Icons.favorite_outline, color: Colors.redAccent),
                      onPressed: () => _likeProduit(produit),
                      tooltip: 'J’aime',
                    ),
                    Text('${produit.likes ?? 0}', style: GoogleFonts.poppins(fontSize: 12)),
                    const SizedBox(width: 14),
                    IconButton(
                      icon: const Icon(Icons.chat_bubble_outline, color: Colors.grey),
                      onPressed: () => _commenterProduit(produit),
                      tooltip: 'Commenter',
                    ),
                    Text('${produit.commentaires ?? 0}', style: GoogleFonts.poppins(fontSize: 12)),
                    const Spacer(),
                    if (panier.any((item) => 
                      (item is String && item == produit.id) ||
                      (item is Map && (item['_id'] == produit.id || item['produitId'] == produit.id))
                    ))
                      Chip(
                        label: const Text('✅ En panier', style: TextStyle(fontSize: 11, color: Color(0xFF2E7D32))),
                        backgroundColor: const Color(0xFF2E7D32).withOpacity(0.15),
                        elevation: 0,
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildArticleCard(BuildContext context) {
    // This is a demo article card - hardcoded for now
    // In a real app, this would display actual publication data
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          const CircleAvatar(radius: 30, backgroundColor: Colors.orangeAccent),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("NUTRITION",
                    style: TextStyle(color: Colors.blue, fontSize: 12)),
                Text("Régime anti-inflammatoire",
                    style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    
    return BottomNavigationBar(
      currentIndex: _selectedIndex,
      onTap: (index) {
        if (index == 1) {
          _openScanner();
        } else {
          setState(() => _selectedIndex = index);
        }
      },
      selectedItemColor: const Color(0xFF2E7D32),
      items: [
        BottomNavigationBarItem(icon: const Icon(Icons.home), label: t.welcomeTitle),
        const BottomNavigationBarItem(icon: Icon(Icons.qr_code), label: "Scanner"),
        BottomNavigationBarItem(icon: const Icon(Icons.person), label: t.myProfile),
      ],
    );
  }
}
