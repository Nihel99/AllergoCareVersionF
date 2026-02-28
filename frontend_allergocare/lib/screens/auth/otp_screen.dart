import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../respensives/responsive.dart';
import '../../services/auth_service.dart';
import '../personne_allergique/selection_allergies_screen.dart';
import '../medecin/tableau_bord_medecin.dart';
import '../magasin/tableau_bord_magasin.dart';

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

  String get _codeFinal => _codeControllers.map((c) => c.text).join();

  Future<void> _verifyCode() async {
    if (_codeFinal.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Veuillez entrer le code complet de 6 chiffres")),
      );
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
          if (widget.type == 'personneAllergique') {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => SelectionAllergiesScreen(email: widget.email)),
            );
          } 
          else if (widget.type == 'medecin') {
            _showSuccessSnackBar("Compte médecin vérifié avec succès !");
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const TableauBordMedecin()),
            );
          } 
          else if (widget.type == 'magasin') {
            _showSuccessSnackBar("Compte magasin vérifié avec succès !");
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => TableauBordMagasin(email: widget.email)),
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
      SnackBar(content: Text(msg), backgroundColor: const Color(0xFF4CAF86)),
    );
  }

  void _showErrorSnackBar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.redAccent),
    );
  }

  void _renvoyerCode() async {
    setState(() {
      _peutRenvoyer = false;
      _tempsRestant = 300;
      for (var controller in _codeControllers) { controller.clear(); }
    });
    await _authService.renvoyerOTP(widget.email, widget.type);
    _startTimer();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Nouveau code envoyé !"), backgroundColor: Color(0xFF50A5D5)),
    );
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
                  // Icône BLEUE
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF50A5D5).withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.mark_email_read_outlined, size: 60, color: Color(0xFF50A5D5)),
                  ),
                  const SizedBox(height: 30),
                  Text(
                    "Vérification",
                    style: GoogleFonts.poppins(
                      fontSize: Responsive.isMobile(context) ? 24 : 28, 
                      fontWeight: FontWeight.bold, 
                      color: const Color(0xFF50A5D5) // BLEU
                    ),
                  ),
                  const SizedBox(height: 10),
                  RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[600]),
                      children: [
                        const TextSpan(text: "Entrez le code envoyé à \n"),
                        TextSpan(
                          text: widget.email,
                          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),
                  
                  // CASES OTP (Responsive avec FittedBox)
                  FittedBox(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(6, (index) => _buildCodeField(index)),
                    ),
                  ),
                  
                  const SizedBox(height: 30),
                  
                  // TIMER
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.timer_outlined, 
                        size: 18, 
                        color: _tempsRestant < 60 ? Colors.redAccent : Colors.grey[400]
                      ),
                      const SizedBox(width: 8),
                      Text(
                        "${(_tempsRestant ~/ 60).toString().padLeft(2, '0')}:${(_tempsRestant % 60).toString().padLeft(2, '0')}",
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: _tempsRestant < 60 ? Colors.redAccent : Colors.black87,
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 15),
                  
                  if (_peutRenvoyer)
                    TextButton(
                      onPressed: _renvoyerCode,
                      child: Text(
                        "Renvoyer le code",
                        style: GoogleFonts.poppins(
                          color: const Color(0xFF4CAF86), // VERT pour l'action secondaire positive
                          fontWeight: FontWeight.bold,
                          decoration: TextDecoration.underline
                        ),
                      ),
                    ),
                  
                  const SizedBox(height: 40),
                  
                  // BOUTON VALIDER (VERT)
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _verifyCode,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4CAF86), // VERT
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
          // Focus en VERT
          color: _focusNodes[index].hasFocus ? const Color(0xFF4CAF86) : Colors.transparent,
          width: 2,
        ),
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
            color: const Color(0xFF50A5D5) // Chiffres en BLEU
          ),
          decoration: const InputDecoration(counterText: '', border: InputBorder.none),
          onChanged: (value) {
            if (value.isNotEmpty && index < 5) {
              _focusNodes[index + 1].requestFocus();
            } else if (value.isEmpty && index > 0) {
              _focusNodes[index - 1].requestFocus();
            }
            if (value.isNotEmpty && index == 5) {
              _verifyCode();
            }
            setState(() {}); 
          },
        ),
      ),
    );
  }
}