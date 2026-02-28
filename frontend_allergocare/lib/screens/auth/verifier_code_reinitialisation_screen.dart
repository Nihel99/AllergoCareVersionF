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
  int _tempsRestant = 300;
  bool _peutRenvoyer = false;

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
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Nouveau code envoyé !"),
        backgroundColor: const Color(0xFF50A5D5),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
                      color: const Color(0xFF50A5D5).withOpacity(0.1), 
                      shape: BoxShape.circle
                    ),
                    child: const Icon(Icons.mark_email_read_outlined, size: 60, color: Color(0xFF50A5D5)),
                  ),
                  const SizedBox(height: 25),
                  Text(
                    "Vérification", 
                    style: GoogleFonts.poppins(
                      fontSize: Responsive.isMobile(context) ? 24 : 28, 
                      fontWeight: FontWeight.bold, 
                      color: const Color(0xFF50A5D5)
                    )
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "Code envoyé à :", 
                    textAlign: TextAlign.center, 
                    style: GoogleFonts.poppins(color: Colors.grey[600], fontSize: 14)
                  ),
                  Text(
                    widget.email, 
                    textAlign: TextAlign.center, 
                    style: GoogleFonts.poppins(
                      color: const Color(0xFF4CAF86), 
                      fontSize: 14,
                      fontWeight: FontWeight.bold
                    )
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.timer_outlined, 
                        color: _tempsRestant < 60 ? Colors.red : const Color(0xFFFFC107), 
                        size: 18
                      ),
                      const SizedBox(width: 8),
                      Text(
                        "${(_tempsRestant ~/ 60).toString().padLeft(2, '0')}:${(_tempsRestant % 60).toString().padLeft(2, '0')}",
                        style: GoogleFonts.poppins(
                          color: _tempsRestant < 60 ? Colors.red : const Color(0xFFFFC107),
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  
                  if (_peutRenvoyer) ...[
                    const SizedBox(height: 15),
                    TextButton(
                      onPressed: _renvoyerCode,
                      child: Text(
                        "Renvoyer le code",
                        style: GoogleFonts.poppins(
                          color: const Color(0xFF50A5D5),
                          fontWeight: FontWeight.w600,
                          decoration: TextDecoration.underline
                        ),
                      ),
                    ),
                  ],
                  
                  const SizedBox(height: 40),
                  
                  // Bouton VERT
                  _buildButton("VÉRIFIER LE CODE", () => _verify()),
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
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _focusNodes[index].hasFocus 
            ? const Color(0xFFFFC107) 
            : (_codeControllers[index].text.isNotEmpty 
                ? const Color(0xFF4CAF86).withOpacity(0.5) 
                : Colors.grey[200]!),
          width: 2,
        ),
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
            color: const Color(0xFF4CAF86)
          ),
          decoration: const InputDecoration(
            counterText: "", 
            border: InputBorder.none,
          ),
          onChanged: (v) {
            setState(() {}); 
            if (v.isNotEmpty && index < 5) {
              _focusNodes[index + 1].requestFocus();
            } else if (v.isEmpty && index > 0) {
              _focusNodes[index - 1].requestFocus();
            }
            
            // Auto-vérification quand les 6 chiffres sont remplis
            if (index == 5 && v.isNotEmpty && _currentCode.length == 6) {
              _verify();
            }
          },
        ),
      ),
    );
  }

  Widget _buildButton(String text, VoidCallback action) {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        onPressed: _isLoading ? null : action,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF4CAF86),
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        ),
        child: _isLoading 
          ? const SizedBox(
              height: 20, 
              width: 20, 
              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
            )
          : Text(
              text, 
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold, 
                color: Colors.white,
                letterSpacing: 1.1,
              )
            ),
      ),
    );
  }

  void _verify() async {
    if (_currentCode.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Veuillez entrer le code complet"),
          backgroundColor: const Color(0xFFFFC107),
          behavior: SnackBarBehavior.floating,
        ),
      );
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
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NouveauMotDePasseScreen(
              email: widget.email,
              codeOTP: _currentCode,
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(resultat?['message'] ?? "Code incorrect"),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Erreur de connexion au serveur"),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
}