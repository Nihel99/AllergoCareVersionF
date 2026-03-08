import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/auth_service.dart';
import 'inscription_screen.dart';
import 'mot_de_passe_oublie_screen.dart';
import '../../respensives/responsive.dart';
import '../personne_allergique/tableau_bord_personne_allergique.dart';
import '../medecin/tableau_bord_medecin.dart';
import '../magasin/tableau_bord_magasin.dart';

class ConnexionScreen extends StatefulWidget {
  const ConnexionScreen({super.key});

  @override
  State<ConnexionScreen> createState() => _ConnexionScreenState();
}

class _ConnexionScreenState extends State<ConnexionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  
  static const Color bleuAllergo = Color(0xFF50A5D5);
  static const Color vertAllergo = Color(0xFF4CAF86);
  static const Color grisClair = Color(0xFFF5F5F5);

  bool _isLoading = false;
  bool _showPassword = false;
  final AuthService _authService = AuthService();

  String? _emailError;
  String? _passwordError;
  String? _generalError;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  bool _validateFields() {
    setState(() {
      _emailError = null;
      _passwordError = null;
      _generalError = null;
    });

    bool isValid = true;
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      setState(() => _emailError = "L'email est requis");
      isValid = false;
    } else if (!email.contains('@') || !email.contains('.')) {
      setState(() => _emailError = "Email invalide");
      isValid = false;
    }

    final password = _passwordController.text;
    if (password.isEmpty) {
      setState(() => _passwordError = "Le mot de passe est requis");
      isValid = false;
    } else if (password.length < 6) {
      setState(() => _passwordError = "6 caractères minimum");
      isValid = false;
    }

    return isValid;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent, 
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: Responsive.maxWidth(context)),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 10),
                    if (_generalError != null)
                      Container(
                        margin: const EdgeInsets.only(bottom: 15),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.error_outline, color: Colors.red, size: 18),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _generalError!,
                                style: GoogleFonts.poppins(color: Colors.red, fontSize: 13),
                              ),
                            ),
                          ],
                        ),
                      ),
                    
                    Text(
                      "Content de vous revoir!",
                      style: GoogleFonts.poppins(
                        fontSize: Responsive.isTablet(context) ? 35 : 28,
                        fontWeight: FontWeight.bold, 
                        color: bleuAllergo,
                      ),
                    ),
                    Text(
                      "Connectez-vous pour continuer",
                      style: GoogleFonts.poppins(
                        fontSize: Responsive.isTablet(context) ? 18 : 15, 
                        color: Colors.grey[600]
                      ),
                    ),
                    
                    const SizedBox(height: 40),
                    
                    _buildField("Email", Icons.email_outlined, _emailController),
                    if (_emailError != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 5, left: 12),
                        child: Text(_emailError!, style: GoogleFonts.poppins(color: Colors.red, fontSize: 12)),
                      ),
                    
                    const SizedBox(height: 20),
                    
                    _buildPasswordField(),
                    if (_passwordError != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 5, left: 12),
                        child: Text(_passwordError!, style: GoogleFonts.poppins(color: Colors.red, fontSize: 12)),
                      ),
                    
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => Navigator.push(
                          context, 
                          MaterialPageRoute(builder: (_) => const MotDePasseOublieScreen())
                        ),
                        child: Text(
                          "Mot de passe oublié ?", 
                          style: GoogleFonts.poppins(color: bleuAllergo, fontWeight: FontWeight.w600, fontSize: 13),
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 30),
                    _buildLoginButton(),
                    const SizedBox(height: 40),
                    _buildFooter(),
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

  // LOGIQUE DE CONNEXION CORRIGÉE
  Future<void> _handleLogin() async {
    if (!_validateFields()) return;
    
    setState(() => _isLoading = true);

    try {
      final resultat = await _authService.connexion(
        _emailController.text.trim(), 
        _passwordController.text.trim()
      );

      if (!mounted) return;
      setState(() => _isLoading = false);

      if (resultat != null && resultat['succes'] == true) {
        String type = resultat['type'];
        String userEmail = _emailController.text.trim();
        
        final userData = resultat['utilisateur'];

        _showMessage("✅ Connexion réussie !", vertAllergo);
        
        if (type == 'personneAllergique') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const TableauBordPersonneAllergique()),
          );
        } 
        else if (type == 'medecin') {
          print("Données utilisateur : $userData");

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => TableauBordMedecin(
                email: userEmail,
                nomMedecin: userData?['nom'] ?? "Docteur",
                specialite: userData?['specialite'] ?? "Médecin",
              ),
            ),
          );
        }
        else if (type == 'magasin') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => TableauBordMagasin(
                email: userEmail,
                magasinId: userData?['id'] ?? userData?['_id'] ?? '',
                nomMagasin: userData?['nomMagasin'] ?? 'Mon Magasin',
                initialLogoUrl: userData?['logoUrl'],
              ),
            ),
          );
        }
      } else {
        setState(() => _generalError = resultat?['message'] ?? "❌ Email ou mot de passe incorrect");
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _generalError = "❌ Erreur de connexion au serveur";
      });
    }
  }

  // --- WIDGETS DE CONSTRUCTION ---

  Widget _buildLoginButton() {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _handleLogin,
        style: ElevatedButton.styleFrom(
          backgroundColor: vertAllergo,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        ),
        child: _isLoading 
          ? const CircularProgressIndicator(color: Colors.white)
          : Text("Se connecter", style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
      ),
    );
  }

  Widget _buildFooter() {
    return Center(
      child: Wrap(
        children: [
          Text("Nouveau ici ? ", style: GoogleFonts.poppins(color: Colors.grey[600])),
          GestureDetector(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const InscriptionScreen())),
            child: Text("Créer un compte", style: GoogleFonts.poppins(color: vertAllergo, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildField(String label, IconData icon, TextEditingController controller) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: grisClair,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
      ),
    );
  }

  Widget _buildPasswordField() {
    return TextFormField(
      controller: _passwordController,
      obscureText: !_showPassword,
      decoration: InputDecoration(
        labelText: "Mot de passe",
        prefixIcon: const Icon(Icons.lock_outline_rounded),
        suffixIcon: IconButton(
          icon: Icon(_showPassword ? Icons.visibility : Icons.visibility_off),
          onPressed: () => setState(() => _showPassword = !_showPassword),
        ),
        filled: true,
        fillColor: grisClair,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
      ),
    );
  }

  void _showMessage(String message, Color bgColor) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: bgColor, behavior: SnackBarBehavior.floating),
    );
  }
}