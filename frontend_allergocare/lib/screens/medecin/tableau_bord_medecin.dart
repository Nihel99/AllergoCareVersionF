import 'package:flutter/material.dart';
import 'package:frontend_allergocare/screens/auth/accueil_screen.dart';
import 'package:google_fonts/google_fonts.dart';

class TableauBordMedecin extends StatelessWidget {
  const TableauBordMedecin({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
          onPressed: () {
            // Retourner à l'écran d'accueil (connexion)
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => const AccueilScreen()),
              (route) => false, // Supprime toutes les routes précédentes
            );
          },
        ),
        title: Text(
          "Espace Médecin",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.medical_services_rounded,
              size: 80,
              color: const Color(0xFF2E7D32).withOpacity(0.3),
            ),
            const SizedBox(height: 20),
            Text(
              "Bienvenue dans votre espace médecin",
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: Colors.grey[800],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              "Cette section est en cours de développement",
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// N'oubliez pas d'importer ConnexionScreen en haut du fichier
// import 'package:votre_app/screens/auth/connexion_screen.dart';