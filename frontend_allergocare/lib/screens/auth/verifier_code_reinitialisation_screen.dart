import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../respensives/responsive.dart';
import '../../services/auth_service.dart';
import 'nouveau_mot_de_passe_screen.dart';

class VerifierCodeReinitialisationScreen extends StatefulWidget {
  final String email;
  const VerifierCodeReinitialisationScreen({super.key, required this.email});

  @override
  State<VerifierCodeReinitialisationScreen> createState() => _VerifierCodeReinitialisationScreenState();
}

class _VerifierCodeReinitialisationScreenState extends State<VerifierCodeReinitialisationScreen> {
  final List<TextEditingController> _codeControllers = List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());
  final AuthService _authService = AuthService();
  
  bool _isLoading = false;
  int _tempsRestant = 300; // 5 minutes en secondes
  bool _peutRenvoyer = false;

  // Constantes de couleurs
  static const Color bleuAllergo = Color(0xFF50A5D5);
  static const Color vertAllergo = Color(0xFF4CAF86);
  static const Color jauneAllergo = Color(0xFFFFC107);
  static const Color grisClair = Color(0xFFF8F9FA);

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

  String get _formattedTime {
    final minutes = (_tempsRestant ~/ 60).toString().padLeft(2, '0');
    final seconds = (_tempsRestant % 60).toString().padLeft(2, '0');
    return "$minutes:$seconds";
  }

  Color get _timerColor => _tempsRestant < 60 ? Colors.red : jauneAllergo;

  @override
  void dispose() {
    for (var controller in _codeControllers) { controller.dispose(); }
    for (var node in _focusNodes) { node.dispose(); }
    super.dispose();
  }

  String get _currentCode => _codeControllers.map((c) => c.text).join();

  Future<void> _renvoyerCode() async {
    setState(() {
      _peutRenvoyer = false;
      _tempsRestant = 300;
      for (var controller in _codeControllers) {
        controller.clear();
      }
    });

    await _authService.motDePasseOublie(widget.email);
    _startTimer();
    
    _showSnackBar("📨 Nouveau code envoyé !", bleuAllergo);
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);
    
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0, 
        backgroundColor: Colors.transparent, 
        iconTheme: const IconThemeData(color: Colors.black87),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: Responsive.maxWidth(context)),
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
                      Icons.mark_email_read_outlined, 
                      size: isMobile ? 50 : 60, 
                      color: bleuAllergo,
                    ),
                  ),
                  
                  const SizedBox(height: 25),
                  
                  Text(
                    "Vérification", 
                    style: GoogleFonts.poppins(
                      fontSize: Responsive.fontSize(
                        context: context,
                        mobile: 24,
                        tablet: 26,
                        desktop: 28,
                      ), 
                      fontWeight: FontWeight.bold, 
                      color: bleuAllergo,
                    ),
                  ),
                  
                  const SizedBox(height: 10),
                  
                  Text(
                    "Code envoyé à :", 
                    textAlign: TextAlign.center, 
                    style: GoogleFonts.poppins(
                      color: Colors.grey[600], 
                      fontSize: 14,
                    ),
                  ),
                  
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: vertAllergo.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      widget.email, 
                      textAlign: TextAlign.center, 
                      style: GoogleFonts.poppins(
                        color: vertAllergo, 
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 40),
                  
                  // Grille OTP
                  FittedBox(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(6, (index) => _buildOtpBox(index)),
                    ),
                  ),
                  
                  const SizedBox(height: 35),
                  
                  // Timer
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: _timerColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.timer_outlined, 
                          color: _timerColor, 
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _formattedTime,
                          style: GoogleFonts.poppins(
                            color: _timerColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  if (_peutRenvoyer) ...[
                    const SizedBox(height: 15),
                    TextButton(
                      onPressed: _renvoyerCode,
                      style: TextButton.styleFrom(
                        foregroundColor: bleuAllergo,
                      ),
                      child: Text(
                        "Renvoyer le code",
                        style: GoogleFonts.poppins(
                          color: bleuAllergo,
                          fontWeight: FontWeight.w600,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                  
                  const SizedBox(height: 40),
                  
                  // Bouton VERT
                  _buildButton("VÉRIFIER LE CODE", _verify),
                  
                  const SizedBox(height: 20),
                  
                  // Lien d'aide
                  TextButton(
                    onPressed: () {
                      _showSnackBar("Vérifiez vos spams ou demandez un nouveau code", jauneAllergo);
                    },
                    child: Text(
                      "Code non reçu ?",
                      style: GoogleFonts.poppins(
                        color: Colors.grey[600],
                        fontSize: 13,
                      ),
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

  Widget _buildOtpBox(int index) {
    return Container(
      width: 50,
      height: 60,
      margin: const EdgeInsets.symmetric(horizontal: 5),
      decoration: BoxDecoration(
        color: grisClair,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _getBorderColor(index),
          width: 2,
        ),
        boxShadow: [
          if (_focusNodes[index].hasFocus)
            BoxShadow(
              color: jauneAllergo.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
        ],
      ),
      child: Center(
        child: TextField(
          controller: _codeControllers[index],
          focusNode: _focusNodes[index],
          textAlign: TextAlign.center,
          keyboardType: TextInputType.number,
          maxLength: 1,
          style: GoogleFonts.poppins(
            fontSize: 22, 
            fontWeight: FontWeight.bold, 
            color: vertAllergo,
          ),
          decoration: const InputDecoration(
            counterText: "", 
            border: InputBorder.none,
          ),
          onChanged: (value) {
            setState(() {}); 
            
            if (value.isNotEmpty && index < 5) {
              _focusNodes[index + 1].requestFocus();
            } else if (value.isEmpty && index > 0) {
              _focusNodes[index - 1].requestFocus();
            }
            
            // Auto-vérification quand les 6 chiffres sont remplis
            if (index == 5 && value.isNotEmpty && _currentCode.length == 6) {
              _verify();
            }
          },
        ),
      ),
    );
  }

  Color _getBorderColor(int index) {
    if (_focusNodes[index].hasFocus) {
      return jauneAllergo;
    } else if (_codeControllers[index].text.isNotEmpty) {
      return vertAllergo.withOpacity(0.5);
    }
    return Colors.grey[200]!;
  }

  Widget _buildButton(String text, VoidCallback action) {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        onPressed: _isLoading ? null : action,
        style: ElevatedButton.styleFrom(
          backgroundColor: vertAllergo,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
            side: BorderSide(color: jauneAllergo.withOpacity(0.5), width: 1),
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
              text, 
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold, 
                color: jauneAllergo,
                letterSpacing: 1.1,
              ),
            ),
      ),
    );
  }

  void _showSnackBar(String message, Color bgColor) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.poppins(
            color: bgColor == jauneAllergo ? Colors.black : Colors.white,
          ),
        ),
        backgroundColor: bgColor,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _verify() async {
    if (_currentCode.length < 6) {
      _showSnackBar("❌ Veuillez entrer le code complet", jauneAllergo);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final resultat = await _authService.verifierCodeReinitialisation(
        email: widget.email,
        codeOTP: _currentCode,
      );

      if (!mounted) return;

      setState(() => _isLoading = false);

      if (resultat != null && resultat['succes'] == true) {
        _showSnackBar("✅ Code valide !", vertAllergo);
        
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => NouveauMotDePasseScreen(
                  email: widget.email,
                  codeOTP: _currentCode,
                ),
              ),
            );
          }
        });
      } else {
        _showSnackBar(
          resultat?['message'] ?? "❌ Code incorrect", 
          Colors.redAccent,
        );
        
        // Effacer les champs en cas d'erreur
        for (var controller in _codeControllers) {
          controller.clear();
        }
        _focusNodes[0].requestFocus();
      }
    } catch (e) {
      setState(() => _isLoading = false);
      _showSnackBar("❌ Erreur de connexion au serveur", Colors.redAccent);
      debugPrint("❌ Erreur vérification code: $e");
    }
  }
}