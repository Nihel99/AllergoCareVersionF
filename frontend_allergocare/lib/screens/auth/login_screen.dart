import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/auth_service.dart';
import '../user/patient_dashboard.dart';
import '../specialist/doctor_dashboard.dart';
import '../store/store_dashboard.dart';
import 'forgot_password_screen.dart'; // Vérifiez le chemin exact

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  void _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      // Appel au service AuthService
      final response = await AuthService().login(
        _emailController.text.trim(),
        _passwordController.text.trim(),
      );

      if (!mounted) return;
      setState(() => _isLoading = false);

      if (response != null && response['success'] == true) {
        // Extraction du rôle et de l'ID utilisateur depuis la réponse
        String role = response['role'];
        String userId = response['userId'] ?? "";

        Widget nextScreen;

        // Logique de redirection selon le rôle
        switch (role) {
          case 'specialist':
            nextScreen = const DoctorDashboard();
            break;
          case 'store':
            // On passe l'ID pour que le magasin puisse publier ses produits
            nextScreen = StoreDashboard(storeId: userId);
            break;
          case 'patient':
          default:
            nextScreen = const PatientDashboard();
            break;
        }

        // Navigation finale : on remplace l'écran actuel (on vide la pile)
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => nextScreen),
          (route) => false,
        );
      } else {
        // Message d'erreur si les identifiants sont faux ou problème serveur
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response?['message'] ?? "Échec de la connexion"),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5FBF9),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Column(
                  children: [
                    const Icon(Icons.lock_person_rounded, size: 80, color: Color(0xFF00C853)),
                    const SizedBox(height: 15),
                    Text(
                      "Bon retour !",
                      style: GoogleFonts.poppins(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      "Connectez-vous à votre compte AllergoCare",
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),

              _inputLabel("Email"),
              _buildTextField(
                controller: _emailController,
                hint: "votre.email@exemple.com",
                icon: Icons.email_outlined,
                validator: (val) => (val == null || !val.contains('@')) ? "Email invalide" : null,
              ),

              const SizedBox(height: 20),

              _inputLabel("Mot de passe"),
              _buildTextField(
                controller: _passwordController,
                hint: "********",
                icon: Icons.lock_outline,
                obscure: true,
                validator: (val) => (val == null || val.length < 6) ? "Mot de passe trop court" : null,
              ),

Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const ForgotPasswordScreen()),
                    );
                  },
                  child: const Text(
                    "Mot de passe oublié ?", 
                    style: TextStyle(color: Colors.grey, fontWeight: FontWeight.w500)
                  ),
                ),
              ),

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleLogin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00C853),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    elevation: 2,
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          "Se connecter",
                          style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                ),
              ),

              const SizedBox(height: 30),

              Center(
                child: TextButton(
                  onPressed: () => Navigator.pop(context), // Retour au Register/Welcome
                  child: RichText(
                    text: TextSpan(
                      text: "Pas encore de compte ? ",
                      style: GoogleFonts.poppins(color: Colors.black54),
                      children: const [
                        TextSpan(
                          text: "S'inscrire",
                          style: TextStyle(color: Color(0xFF00C853), fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _inputLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        label,
        style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool obscure = false,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: Colors.grey),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 15),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Color(0xFF00C853), width: 2),
        ),
      ),
      validator: validator,
    );
  }
}