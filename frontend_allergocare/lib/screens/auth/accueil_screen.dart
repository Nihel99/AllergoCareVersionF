import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../respensives/responsive.dart';
import 'inscription_screen.dart';
import 'connexion_screen.dart';

class AccueilScreen extends StatelessWidget {
  const AccueilScreen({super.key});

  // Palette officielle adaptée au logo
  static const Color vertAllergo = Color(0xFF4CAF86); // Vert du logo
  static const Color bleuAllergo = Color(0xFF50A5D5); // Bleu du logo

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Container(
          constraints: BoxConstraints(maxWidth: Responsive.maxWidth(context)),
          child: SingleChildScrollView(
            padding: Responsive.paddingH(context),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 40),
                // Logo Circulaire avec ombre légère
                Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: bleuAllergo.withOpacity(0.1), 
                        blurRadius: 20,
                        spreadRadius: 5,
                      )
                    ],
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      'assets/logo1.png', 
                      width: 120, 
                      height: 120, 
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                
                Text(
                  "Bienvenue sur AllergoCare",
                  style: GoogleFonts.poppins(
                    fontSize: 22, 
                    fontWeight: FontWeight.bold, 
                    color: bleuAllergo, // Utilisation du Bleu pour le titre
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  "Gérez vos allergies alimentaires en toute simplicité. Connectez-vous avec des experts.",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 14, 
                    color: Colors.grey[600],
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 50),
                
                // Bouton principal en Vert
                _btn(context, "Commencer", vertAllergo, Colors.white, () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const InscriptionScreen()));
                }),
                
                const SizedBox(height: 15),
                
                // Bouton secondaire avec bordure Bleue pour varier
                _btn(context, "Se connecter", Colors.white, bleuAllergo, () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const ConnexionScreen()));
                }, isOutlined: true),
                
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _btn(BuildContext context, String text, Color bg, Color fg, VoidCallback press, {bool isOutlined = false}) {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: isOutlined 
        ? OutlinedButton(
            onPressed: press,
            style: OutlinedButton.styleFrom(
              foregroundColor: fg, 
              side: BorderSide(color: fg, width: 2), // Bordure en Bleu ou Vert
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            ),
            child: Text(text, style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600)),
          )
        : ElevatedButton(
            onPressed: press,
            style: ElevatedButton.styleFrom(
              backgroundColor: bg, // Fond en Vert
              foregroundColor: fg,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            ),
            child: Text(text, style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600)),
          ),
    );
  }
}