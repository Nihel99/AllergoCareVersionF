import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../respensives/responsive.dart';
import '../../services/auth_service.dart';
import 'connexion_screen.dart';

class NouveauMotDePasseScreen extends StatefulWidget {
  final String email;
  final String codeOTP;
  
  const NouveauMotDePasseScreen({
    super.key, 
    required this.email, 
    required this.codeOTP
  });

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

  // Constantes de couleurs
  static const Color bleuAllergo = Color(0xFF50A5D5);
  static const Color jauneAllergo = Color(0xFFFFC107);
  static const Color grisClair = Color(0xFFF8F9FA);

  @override
  void dispose() {
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);
    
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
                        color: bleuAllergo.withOpacity(0.1),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: jauneAllergo.withOpacity(0.3), 
                          width: 2,
                        ),
                      ),
                      child: Icon(
                        Icons.verified_user_rounded, 
                        size: isMobile ? 50 : 60, 
                        color: bleuAllergo,
                      ),
                    ),
                    
                    const SizedBox(height: 30),
                    
                    Text(
                      "Nouveau mot de passe",
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: Responsive.fontSize(
                          context: context,
                          mobile: 22,
                          tablet: 24,
                          desktop: 26,
                        ),
                        fontWeight: FontWeight.bold,
                        color: bleuAllergo,
                      ),
                    ),
                    
                    const SizedBox(height: 12),
                    
                    Text(
                      "Sécurisez votre compte avec un mot de passe robuste.",
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 14, 
                        color: Colors.grey[600],
                      ),
                    ),
                    
                    const SizedBox(height: 40),
                    
                    // Champ Nouveau mot de passe
                    _buildField(
                      "Nouveau mot de passe", 
                      _newController,
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // Champ Confirmation
                    _buildField(
                      "Confirmer le mot de passe", 
                      _confirmController, 
                      isConfirm: true,
                    ),
                    
                    const SizedBox(height: 40),
                    
                    // Bouton de réinitialisation
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _resetPassword,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: bleuAllergo,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                            side: BorderSide(
                              color: jauneAllergo.withOpacity(0.5), 
                              width: 1.5,
                            ),
                          ),
                        ),
                        child: _isLoading
                            ? SizedBox(
                                height: 20, 
                                width: 20, 
                                child: CircularProgressIndicator(
                                  color: jauneAllergo, 
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(
                                "RÉINITIALISER LE MOT DE PASSE", 
                                style: GoogleFonts.poppins(
                                  fontSize: 16, 
                                  fontWeight: FontWeight.bold,
                                  color: jauneAllergo,
                                ),
                              ),
                      ),
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // Lien vers la connexion
                    TextButton(
                      onPressed: () {
                        Navigator.pushAndRemoveUntil(
                          context, 
                          MaterialPageRoute(builder: (_) => const ConnexionScreen()), 
                          (route) => false,
                        );
                      },
                      child: Text(
                        "Retour à la connexion",
                        style: GoogleFonts.poppins(
                          color: Colors.grey[600],
                          fontSize: 14,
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

  Widget _buildField(
    String label, 
    TextEditingController controller, {
    bool isConfirm = false,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: !_showPassword,
      style: GoogleFonts.poppins(fontSize: 15),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.poppins(
          color: Colors.grey[600],
          fontSize: 14,
        ),
        hintStyle: GoogleFonts.poppins(
          color: Colors.grey[400],
          fontSize: 14,
        ),
        prefixIcon: Icon(
          Icons.lock_outline_rounded, 
          color: jauneAllergo,
          size: 22,
        ),
        suffixIcon: IconButton(
          icon: Icon(
            _showPassword ? Icons.visibility_rounded : Icons.visibility_off_rounded, 
            color: bleuAllergo,
            size: 22,
          ),
          onPressed: () => setState(() => _showPassword = !_showPassword),
        ),
        filled: true,
        fillColor: grisClair,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: jauneAllergo, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Colors.red, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Colors.red, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 16),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return "Ce champ est requis";
        }
        if (value.length < 6) {
          return "Minimum 6 caractères";
        }
        if (isConfirm && value != _newController.text) {
          return "Les mots de passe ne correspondent pas";
        }
        return null;
      },
    );
  }

  Future<void> _resetPassword() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    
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
        _showSnackBar(
          "✅ Mot de passe réinitialisé avec succès !", 
          bleuAllergo,
        );
        
        // Redirection après 1.5 secondes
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
        _showSnackBar(
          resultat?['message'] ?? "❌ Erreur de réinitialisation", 
          Colors.redAccent,
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      _showSnackBar(
        "❌ Erreur de connexion au serveur", 
        Colors.redAccent,
      );
      debugPrint("❌ Erreur réinitialisation: $e");
    }
  }

  void _showSnackBar(String message, Color bgColor) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message, 
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w500,
            color: bgColor == Colors.redAccent ? Colors.white : Colors.white,
          ),
        ),
        backgroundColor: bgColor,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(20),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        duration: const Duration(seconds: 3),
      ),
    );
  }
}