import 'dart:typed_data';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Écrans
import 'CreerConseilScreen.dart';
import 'CreerRecetteScreen.dart'; 
import 'DetailsRecetteScreen.dart';
import 'profil_medecin_screen.dart'; 

// Logique et Modèles
import '../../models/recette.dart';
import '../../services/post_service.dart'; 

class TableauBordMedecin extends StatefulWidget {
  final String nomMedecin;
  final String specialite;
  final String email;

  const TableauBordMedecin({
    super.key,
    required this.nomMedecin,
    required this.specialite,
    required this.email,
  });

  @override
  State<TableauBordMedecin> createState() => _TableauBordMedecinState();
}

class _TableauBordMedecinState extends State<TableauBordMedecin> {
  late Future<List<Recette>> _futureRecettes;
  int _selectedIndex = 0;
  Uint8List? _imageBytes;

  // Variables dynamiques pour l'affichage automatique
  late String _nomAffiche;
  late String _specialiteAffichee;

  @override
  void initState() {
    super.initState();
    // 1. Initialisation immédiate avec les données du Login
    _nomAffiche = widget.nomMedecin;
    _specialiteAffichee = widget.specialite;
    
    // 2. Chargement des données asynchrones
    _refreshData();
    _loadUserData(); 
  }

  // Charge les données mises à jour (Nom, Spé, Image) depuis SharedPreferences
  Future<void> _loadUserData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        // Chargement de l'image de profil
        final imageString = prefs.getString('profile_image_${widget.email}');
        if (imageString != null) {
          _imageBytes = base64Decode(imageString);
        }

        // Vérification si le nom/spécialité ont été modifiés en local
        _nomAffiche = prefs.getString('user_nom_${widget.email}') ?? widget.nomMedecin;
        _specialiteAffichee = prefs.getString('user_spec_${widget.email}') ?? widget.specialite;
      });
    } catch (e) {
      print('Erreur chargement données: $e');
    }
  }

  void _refreshData() {
    setState(() {
      _futureRecettes = PostService.getMesRecettes(widget.email);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFF),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async => _refreshData(),
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(), // Affiche dynamiquement le Nom et la Spécialité
                const SizedBox(height: 25),
                _buildSectionHeader("Impact Professionnel", badge: "Ce mois-ci"),
                const SizedBox(height: 15),
                _buildImpactGrid(),
                const SizedBox(height: 30),
                _buildSectionHeader("Outils Professionnels"),
                const SizedBox(height: 15),
                _buildActionCards(),
                const SizedBox(height: 30),
                _buildSectionHeader("Mes Contributions", actionLabel: "Tout afficher"),
                const SizedBox(height: 15),
                _buildContributionsList(),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        GestureDetector(
          onTap: () => _onTabTapped(1), // Ouvre le profil
          child: CircleAvatar(
            radius: 28,
            backgroundColor: const Color(0xFFE8F5E9),
            backgroundImage: _imageBytes != null ? MemoryImage(_imageBytes!) : null,
            child: _imageBytes == null 
                ? Text(
                    _nomAffiche.isNotEmpty ? _nomAffiche[0].toUpperCase() : "?",
                    style: const TextStyle(color: Color(0xFF4CAF86), fontWeight: FontWeight.bold, fontSize: 20),
                  ) 
                : null,
          ),
        ),
        const SizedBox(width: 15),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Dr. $_nomAffiche",
                style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF1A1C1E)),
              ),
              Text(
                _specialiteAffichee.toUpperCase(),
                style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
        const Icon(Icons.notifications_none, color: Colors.grey, size: 26),
      ],
    );
  }

  // --- COMPOSANTS DE L'INTERFACE ---

  Widget _buildImpactGrid() {
    return GridView.count(
      crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 15, mainAxisSpacing: 15, childAspectRatio: 1.4,
      children: [
        _buildStatCard("VUES DES POSTS", "12.4K", "+12%", Icons.visibility_outlined, Colors.blue),
        _buildStatCard("J'AIME", "3.8K", "+5%", Icons.favorite_border, Colors.red),
        _buildStatCard("ENREGISTREMENTS", "892", "+18%", Icons.bookmark_border, Colors.blueGrey),
        _buildStatCard("NOUVEAUX ABONNÉS", "156", "Stable", Icons.people_outline, Colors.teal),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, String growth, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(children: [Icon(icon, size: 16, color: color), const SizedBox(width: 5), Text(label, style: const TextStyle(fontSize: 9, color: Colors.grey))]),
          Text(value, style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
          Text(growth, style: const TextStyle(fontSize: 8, color: Colors.green)),
        ],
      ),
    );
  }

  Widget _buildActionCards() {
    return Row(
      children: [
        Expanded(
          child: _buildLargeActionCard(
            "Publier une\nRecette", Icons.menu_book, const Color(0xFF5AB2E2), true, 
            () => Navigator.push(context, MaterialPageRoute(builder: (c) => CreerRecetteScreen(email: widget.email))).then((_) => _refreshData()),
          ),
        ),
        const SizedBox(width: 15),
        Expanded(
          child: _buildLargeActionCard(
            "Partager un\nConseil", Icons.lightbulb_outline, Colors.white, false, 
            () => Navigator.push(context, MaterialPageRoute(builder: (c) => CreerConseilScreen())),
          ),
        ),
      ],
    );
  }

  Widget _buildLargeActionCard(String title, IconData icon, Color bgColor, bool isPrimary, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(25),
      child: Container(
        height: 140, 
        decoration: BoxDecoration(
          color: bgColor, borderRadius: BorderRadius.circular(25), 
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)]
        ),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, color: isPrimary ? Colors.white : const Color(0xFF5AB2E2), size: 35),
          const SizedBox(height: 12),
          Text(title, textAlign: TextAlign.center, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.bold, color: isPrimary ? Colors.white : Colors.black87)),
        ]),
      ),
    );
  }

  Widget _buildContributionsList() {
    return FutureBuilder<List<Recette>>(
      future: _futureRecettes,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        if (!snapshot.hasData || snapshot.data!.isEmpty) return const Center(child: Text("Aucune contribution."));

        return ListView.separated(
          shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
          itemCount: snapshot.data!.length,
          separatorBuilder: (c, i) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final item = snapshot.data![index];
            return Container(
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)),
              child: ListTile(
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(item.imageUrl, width: 50, height: 50, fit: BoxFit.cover, 
                    errorBuilder: (c,e,s) => Container(color: Colors.grey[200], child: const Icon(Icons.image))),
                ),
                title: Text(item.titre, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (c) => DetailsRecetteScreen(recette: item))),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSectionHeader(String title, {String? badge, String? actionLabel}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: GoogleFonts.poppins(fontSize: 17, fontWeight: FontWeight.bold)),
        if (actionLabel != null) Text(actionLabel, style: const TextStyle(color: Color(0xFF5AB2E2), fontSize: 12, fontWeight: FontWeight.bold)),
      ],
    );
  }

  void _onTabTapped(int index) {
    if (index == 1) {
      Navigator.push(
        context, 
        MaterialPageRoute(builder: (c) => ProfilMedecinScreen(nom: _nomAffiche, email: widget.email, specialite: _specialiteAffichee))
      ).then((_) => _loadUserData()); // Se rafraîchit automatiquement au retour du profil
    } else {
      setState(() => _selectedIndex = index);
    }
  }

  Widget _buildBottomNav() {
    return BottomNavigationBar(
      currentIndex: _selectedIndex,
      onTap: _onTabTapped,
      selectedItemColor: const Color(0xFF5AB2E2),
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: "Accueil"),
        BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: "Profil"),
      ],
    );
  }
}