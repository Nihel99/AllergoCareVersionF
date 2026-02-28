import 'package:flutter/material.dart';
import 'package:frontend_allergocare/screens/auth/accueil_screen.dart';
import 'package:google_fonts/google_fonts.dart';

class TableauBordMagasin extends StatelessWidget {
  final String email;
  const TableauBordMagasin({super.key, required this.email});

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
          "Espace Magasin",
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
              Icons.storefront_rounded,
              size: 80,
              color: const Color(0xFF2E7D32).withOpacity(0.3),
            ),
            const SizedBox(height: 20),
            Text(
              "Bienvenue dans votre espace magasin",
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: Colors.grey[800],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              email,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: const Color(0xFF2E7D32),
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 5),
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