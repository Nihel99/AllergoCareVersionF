import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../respensives/responsive.dart';
import '../../services/auth_service.dart';
import 'connexion_screen.dart';

class NouveauMotDePasseScreen extends StatefulWidget {
  final String email;
  final String codeOTP;
  const NouveauMotDePasseScreen({super.key, required this.email, required this.codeOTP});

  @override
  State<NouveauMotDePasseScreen> createState() => _NouveauMotDePasseScreenState();
}

class _NouveauMotDePasseScreenState extends State<NouveauMotDePasseScreen> {
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  bool _showPassword = false;
  final AuthService _authService = AuthService();

  @override
  void dispose() {
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: Responsive.maxWidth(context)),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Icône en BLEU
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0xFF50A5D5).withOpacity(0.1),
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFFFFC107).withOpacity(0.2), width: 2), // Bordure légère JAUNE
                      ),
                      child: const Icon(
                        Icons.verified_user_rounded, 
                        size: 60, 
                        color: Color(0xFF50A5D5)
                      ),
                    ),
                    const SizedBox(height: 30),
                    Text(
                      "Nouveau mot de passe",
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: Responsive.isMobile(context) ? 22 : 26,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF50A5D5), // BLEU
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "Sécurisez votre compte avec un mot de passe robuste.",
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 14, 
                        color: Colors.grey[600]
                      ),
                    ),
                    const SizedBox(height: 40),
                    
                    _buildField("Nouveau mot de passe", _newController),
                    const SizedBox(height: 20),
                    _buildField("Confirmer le mot de passe", _confirmController, isConfirm: true),
                    
                    const SizedBox(height: 40),
                    
                    // Bouton d'action en BLEU (Identité) avec texte JAUNE ou Blanc
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _resetPassword,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF50A5D5), // BLEU
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                            side: const BorderSide(color: Color(0xFFFFC107), width: 1), // Ligne JAUNE discrète
                          ),
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                height: 20, 
                                width: 20, 
                                child: CircularProgressIndicator(color: Color(0xFFFFC107), strokeWidth: 2) // Loader JAUNE
                              )
                            : Text(
                                "RÉINITIALISER LE COMPTE", 
                                style: GoogleFonts.poppins(
                                  fontSize: 16, 
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFFFFC107), // Texte JAUNE pour le contraste
                                )
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField(String label, TextEditingController ctrl, {bool isConfirm = false}) {
    return TextFormField(
      controller: ctrl,
      obscureText: !_showPassword,
      style: GoogleFonts.poppins(fontSize: 15),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.grey[600]),
        prefixIcon: const Icon(Icons.lock_open_rounded, color: Color(0xFFFFC107)), // Icône JAUNE
        suffixIcon: IconButton(
          icon: Icon(
            _showPassword ? Icons.visibility : Icons.visibility_off, 
            color: const Color(0xFF50A5D5), // Eye icon en BLEU
            size: 20,
          ),
          onPressed: () => setState(() => _showPassword = !_showPassword),
        ),
        filled: true,
        fillColor: const Color(0xFFF8F9FA),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
        // Bordure JAUNE lors du focus pour attirer l'attention
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Color(0xFFFFC107), width: 2),
        ),
      ),
      validator: (v) {
        if (v == null || v.isEmpty) return "Ce champ est requis";
        if (v.length < 6) return "Minimum 6 caractères";
        if (isConfirm && v != _newController.text) return "Les mots de passe ne correspondent pas";
        return null;
      },
    );
  }

  Future<void> _resetPassword() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final resultat = await _authService.reinitialiserMotDePasse(
        email: widget.email,
        codeOTP: widget.codeOTP,
        nouveauMotDePasse: _newController.text.trim(),
      );

      if (!mounted) return;
      setState(() => _isLoading = false);

      if (resultat != null && resultat['succes'] == true) {
        _showSnackBar("✅ Mot de passe mis à jour.", const Color(0xFF50A5D5)); // Fond BLEU
        
        Future.delayed(const Duration(milliseconds: 1500), () {
          if (mounted) {
            Navigator.pushAndRemoveUntil(
              context, 
              MaterialPageRoute(builder: (_) => const ConnexionScreen()), 
              (route) => false,
            );
          }
        });
      } else {
        _showSnackBar(resultat?['message'] ?? "Erreur de réinitialisation", const Color(0xFFFFC107)); // Fond JAUNE
      }
    } catch (e) {
      setState(() => _isLoading = false);
      _showSnackBar("Erreur de connexion au serveur", Colors.redAccent);
    }
  }

  void _showSnackBar(String message, Color bgColor) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message, 
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w500,
            color: bgColor == const Color(0xFFFFC107) ? Colors.black : Colors.white
          )
        ),
        backgroundColor: bgColor,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}