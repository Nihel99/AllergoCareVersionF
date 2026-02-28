import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/auth_service.dart';
import 'verifier_code_reinitialisation_screen.dart';
import '../../respensives/responsive.dart';

class MotDePasseOublieScreen extends StatefulWidget {
  const MotDePasseOublieScreen({super.key});

  @override
  State<MotDePasseOublieScreen> createState() => _MotDePasseOublieScreenState();
}

class _MotDePasseOublieScreenState extends State<MotDePasseOublieScreen> {
  final _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  // Palette de couleurs
  static const Color bleuAllergo = Color(0xFF50A5D5);
  static const Color vertAllergo = Color(0xFF4CAF86);
  static const Color grisClair = Color(0xFFF5F5F5);

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double iconSize = Responsive.isMobile(context) ? 60 : 80;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 30),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: Responsive.maxWidth(context)),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Icône en BLEU - CORRIGÉE avec Icons.vpn_key_rounded
                    Container(
                      padding: const EdgeInsets.all(25),
                      decoration: BoxDecoration(
                        color: bleuAllergo.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.vpn_key_rounded, // ✅ Icône valide dans Flutter
                        size: iconSize, 
                        color: bleuAllergo
                      ),
                    ),
                    const SizedBox(height: 30),
                    
                    // Titre en BLEU
                    Text(
                      "Mot de passe oublié",
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: Responsive.isMobile(context) ? 24 : 28,
                        fontWeight: FontWeight.bold,
                        color: bleuAllergo,
                      ),
                    ),
                    const SizedBox(height: 12),
                    
                    Text(
                      "Entrez votre email pour recevoir le code de réinitialisation",
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        color: Colors.grey[600],
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 40),

                    // Champ Email
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      style: GoogleFonts.poppins(fontSize: 15),
                      validator: (v) {
                        if (v == null || v.isEmpty) return "Email requis";
                        if (!v.contains('@') || !v.contains('.')) return "Email invalide";
                        return null;
                      },
                      decoration: InputDecoration(
                        labelText: "Adresse Email",
                        labelStyle: GoogleFonts.poppins(color: Colors.grey[600]),
                        prefixIcon: Icon(Icons.email_outlined, color: bleuAllergo),
                        filled: true,
                        fillColor: grisClair,
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: BorderSide(color: vertAllergo, width: 2),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(vertical: 18),
                      ),
                    ),
                    const SizedBox(height: 30),

                    // Bouton VERT
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _envoyerCode,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: vertAllergo,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                              )
                            : Text(
                                "ENVOYER LE CODE",
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  letterSpacing: 1.1,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _envoyerCode() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);
    
    try {
      final resultat = await AuthService().motDePasseOublie(_emailController.text.trim());
      
      if (!mounted) return;
      
      if (resultat != null && resultat['succes'] == true) {
        // Succès - Aller à l'écran de vérification
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => VerifierCodeReinitialisationScreen(
              email: _emailController.text.trim()
            ),
          ),
        );
        // Ne pas remettre _isLoading à false ici car on change d'écran
      } else {
        // Erreur
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(resultat?['message'] ?? "❌ Erreur lors de l'envoi"),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.all(20),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("❌ Erreur de connexion au serveur"),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(20),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }
}