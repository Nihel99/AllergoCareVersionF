import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../respensives/responsive.dart';
import '../../services/auth_service.dart';
import 'en_attente_approbation_screen.dart';
import '../personne_allergique/selection_allergies_screen.dart';

class OTPScreen extends StatefulWidget {
  final String email;
  final String type;
  const OTPScreen({super.key, required this.email, required this.type});

  @override
  State<OTPScreen> createState() => _OTPScreenState();
}

class _OTPScreenState extends State<OTPScreen> {
  final List<TextEditingController> _codeControllers = List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());
  
  final AuthService _authService = AuthService();
  bool _isLoading = false;
  int _tempsRestant = 300; // 5 minutes en secondes
  bool _peutRenvoyer = false;

  // Palette de couleurs
  static const Color bleuAllergo = Color(0xFF50A5D5);
  static const Color vertAllergo = Color(0xFF4CAF86);
  static const Color jauneAllergo = Color(0xFFFBD85C);

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    Future.delayed(const Duration(seconds: 1), () {
      if (_tempsRestant > 0 && mounted) {
        setState(() => _tempsRestant--);
        _startTimer();
      } else if (mounted) {
        setState(() => _peutRenvoyer = true);
      }
    });
  }

  @override
  void dispose() {
    for (var controller in _codeControllers) { controller.dispose(); }
    for (var node in _focusNodes) { node.dispose(); }
    super.dispose();
  }

  String get _codeFinal => _codeControllers.map((c) => c.text).join();

  Future<void> _verifyCode() async {
    if (_codeFinal.length < 6) {
      _showErrorSnackBar("Veuillez entrer le code complet de 6 chiffres");
      return;
    }

    setState(() => _isLoading = true);

    try {
      final resultat = await _authService.verifierOTP(
        email: widget.email,
        codeOTP: _codeFinal,
        type: widget.type,
      );

      if (mounted) {
        setState(() => _isLoading = false);

        if (resultat != null && resultat['succes'] == true) {
          _showSuccessSnackBar("✅ Email vérifié avec succès !");
          
          // Pour les personnes allergiques, aller à la sélection d'allergies d'abord
          if (widget.type == 'personneAllergique') {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => SelectionAllergiesScreen(
                  email: widget.email,
                ),
              ),
            );
          } else {
            // Pour les autres types, aller directement à l'attente d'approbation
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => EnAttenteApprobationScreen(
                  email: widget.email,
                  type: widget.type,
                ),
              ),
            );
          }
        } else {
          _showErrorSnackBar(resultat?['message'] ?? "Code incorrect ou expiré");
        }
      }
    } catch (e) {
      setState(() => _isLoading = false);
      _showErrorSnackBar("Erreur de connexion au serveur");
    }
  }

  void _showSuccessSnackBar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: GoogleFonts.poppins()),
        backgroundColor: vertAllergo,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _showErrorSnackBar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: GoogleFonts.poppins()),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _renvoyerCode() async {
    setState(() {
      _peutRenvoyer = false;
      _tempsRestant = 300;
      for (var controller in _codeControllers) { controller.clear(); }
    });
    
    final resultat = await _authService.renvoyerOTP(widget.email, widget.type);
    if (resultat != null && resultat['succes'] == true) {
      _startTimer();
      _showSuccessSnackBar("✅ Nouveau code envoyé !");
    } else {
      _showErrorSnackBar("❌ Erreur lors de l'envoi du code");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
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
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Icône
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: bleuAllergo.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.mark_email_read_outlined, 
                      size: 60, 
                      color: bleuAllergo
                    ),
                  ),
                  const SizedBox(height: 30),
                  
                  Text(
                    "Vérification",
                    style: GoogleFonts.poppins(
                      fontSize: Responsive.isMobile(context) ? 24 : 28, 
                      fontWeight: FontWeight.bold, 
                      color: bleuAllergo
                    ),
                  ),
                  const SizedBox(height: 10),
                  
                  RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[600]),
                      children: [
                        const TextSpan(text: "Entrez le code à 6 chiffres envoyé à\n"),
                        TextSpan(
                          text: widget.email,
                          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 40),
                  
                  // Cases OTP
                  FittedBox(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(6, (index) => _buildCodeField(index)),
                    ),
                  ),
                  
                  const SizedBox(height: 30),
                  
                  // Timer
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                      color: _tempsRestant < 60 ? Colors.red.withOpacity(0.1) : Colors.grey[100],
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.timer_outlined, 
                          size: 18, 
                          color: _tempsRestant < 60 ? Colors.redAccent : Colors.grey[600]
                        ),
                        const SizedBox(width: 8),
                        Text(
                          "${(_tempsRestant ~/ 60).toString().padLeft(2, '0')}:${(_tempsRestant % 60).toString().padLeft(2, '0')}",
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: _tempsRestant < 60 ? Colors.redAccent : Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 15),
                  
                  if (_peutRenvoyer)
                    TextButton(
                      onPressed: _renvoyerCode,
                      style: TextButton.styleFrom(
                        foregroundColor: vertAllergo,
                      ),
                      child: Text(
                        "Renvoyer le code",
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.bold,
                          decoration: TextDecoration.underline
                        ),
                      ),
                    ),
                  
                  const SizedBox(height: 40),
                  
                  // Bouton Valider
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _verifyCode,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: vertAllergo,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                            )
                          : Text(
                              "VÉRIFIER",
                              style: GoogleFonts.poppins(
                                color: Colors.white, 
                                fontSize: 16, 
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.2
                              ),
                            ),
                    ),
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Message d'information
                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: jauneAllergo.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: jauneAllergo.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline, color: jauneAllergo, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            "Après vérification, votre compte sera soumis à l'approbation d'un administrateur.",
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: Colors.grey[700],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCodeField(int index) {
    return Container(
      width: 50,
      height: 60,
      margin: const EdgeInsets.symmetric(horizontal: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _focusNodes[index].hasFocus ? vertAllergo : Colors.transparent,
          width: 2,
        ),
        boxShadow: [
          if (_codeControllers[index].text.isNotEmpty)
            BoxShadow(
              color: vertAllergo.withOpacity(0.2),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
        ],
      ),
      child: Center(
        child: TextFormField(
          controller: _codeControllers[index],
          focusNode: _focusNodes[index],
          textAlign: TextAlign.center,
          keyboardType: TextInputType.number,
          maxLength: 1,
          style: GoogleFonts.poppins(
            fontSize: 22, 
            fontWeight: FontWeight.bold, 
            color: vertAllergo
          ),
          decoration: const InputDecoration(
            counterText: '', 
            border: InputBorder.none,
          ),
          onChanged: (value) {
            setState(() {});
            
            if (value.isNotEmpty && index < 5) {
              _focusNodes[index + 1].requestFocus();
            } else if (value.isEmpty && index > 0) {
              _focusNodes[index - 1].requestFocus();
            }
            
            // Vérification automatique quand tous les chiffres sont remplis
            if (index == 5 && value.isNotEmpty && _codeFinal.length == 6) {
              _verifyCode();
            }
          },
        ),
      ),
    );
  }
}