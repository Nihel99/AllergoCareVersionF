import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../respensives/responsive.dart';

class TableauBordPersonneAllergique extends StatefulWidget {
  const TableauBordPersonneAllergique({super.key});

  @override
  State<TableauBordPersonneAllergique> createState() => _TableauBordPersonneAllergiqueState();
}

class _TableauBordPersonneAllergiqueState extends State<TableauBordPersonneAllergique> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F5),
      appBar: AppBar(
        // --- AJOUT DE LA FLÈCHE DE RETOUR ---
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "AllergoCare",
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () {}, 
            icon: const Icon(Icons.notifications_none_rounded, color: Colors.white)
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header Courbe / Salutation
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 40),
              decoration: const BoxDecoration(
                color: Color(0xFF2E7D32),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(35),
                  bottomRight: Radius.circular(35),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Bonjour, 👋",
                    style: GoogleFonts.poppins(color: Colors.white70, fontSize: 16),
                  ),
                  Text(
                    "Votre espace est prêt",
                    style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),

            // Contenu centré
            Center(
              child: Container(
                constraints: BoxConstraints(maxWidth: Responsive.maxWidth(context)),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    const SizedBox(height: 25),

                    // Grille des catégories
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 4,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      children: [
                        _buildCategory(Icons.restaurant_menu_rounded, "Recettes", Colors.orange),
                        _buildCategory(Icons.local_hospital_rounded, "Médecins", Colors.blue),
                        _buildCategory(Icons.storefront_rounded, "Magasins", Colors.purple),
                        _buildCategory(Icons.tips_and_updates_rounded, "Conseils", Colors.teal),
                      ],
                    ),

                    const SizedBox(height: 35),

                    // Section Recommandations
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "Recommandations du jour",
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),

                    _buildFeatureCard(
                        "Analyse de produits",
                        "Scannez un code-barres pour vérifier les allergènes.",
                        Icons.qr_code_scanner_rounded,
                        const Color(0xFF2E7D32)),

                    const SizedBox(height: 15),

                    _buildFeatureCard(
                        "Recettes sans gluten",
                        "Découvrez de nouvelles saveurs adaptées.",
                        Icons.auto_awesome,
                        Colors.amber.shade800),

                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),

      // Bottom Navigation
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (i) => setState(() => _selectedIndex = i),
          selectedItemColor: const Color(0xFF2E7D32),
          unselectedItemColor: Colors.grey,
          showUnselectedLabels: true,
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: "Accueil"),
            BottomNavigationBarItem(icon: Icon(Icons.search_rounded), label: "Explorer"),
            BottomNavigationBarItem(icon: Icon(Icons.qr_code_scanner_rounded), label: "Scanner"),
            BottomNavigationBarItem(icon: Icon(Icons.person_outline_rounded), label: "Profil"),
          ],
        ),
      ),
    );
  }

  // --- WIDGETS DE CONSTRUCTION ---

  Widget _buildCategory(IconData icon, String label, Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 55,
          height: 55,
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Icon(icon, size: 26, color: color),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildFeatureCard(String title, String desc, IconData icon, Color accentColor) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 15,
              offset: const Offset(0, 5))
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: accentColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: accentColor, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                Text(
                  desc,
                  style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios_rounded, color: Colors.grey, size: 14),
        ],
      ),
    );
  }
}