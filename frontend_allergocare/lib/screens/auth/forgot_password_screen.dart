import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/auth_service.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  _ForgotPasswordScreenState createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>(); // Ajout indispensable pour valider
  bool _isLoading = false;

  void _handleReset() async {
    // Vérification de la validité du formulaire
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      
      // Appel réel au backend via votre service
      final response = await AuthService().sendForgotPasswordLink(_emailController.text.trim());
      
      if (!mounted) return;
      setState(() => _isLoading = false);

      if (response != null && response['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Email envoyé ! Vérifiez votre boîte mail."), 
            backgroundColor: Colors.green
          ),
        );
        Navigator.pop(context); // Retour à l'écran de login
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response?['message'] ?? "Erreur lors de l'envoi"), 
            backgroundColor: Colors.red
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
        iconTheme: const IconThemeData(color: Colors.black)
      ),
      body: SingleChildScrollView( // Ajout pour éviter les erreurs de pixels sur petit écran
        padding: const EdgeInsets.all(30.0),
        child: Form( // Utilisation du widget Form
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Réinitialisation", 
                style: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.bold)
              ),
              const SizedBox(height: 10),
              Text(
                "Entrez votre email pour recevoir un nouveau mot de passe.", 
                style: GoogleFonts.poppins(color: Colors.grey)
              ),
              const SizedBox(height: 40),
              
              // Remplacement de TextField par TextFormField pour la validation
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  hintText: "Email",
                  prefixIcon: const Icon(Icons.email_outlined),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                ),
                validator: (val) => (val == null || !val.contains('@')) 
                    ? "Veuillez entrer un email valide" 
                    : null,
              ),
              
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleReset,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00C853), 
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))
                  ),
                  child: _isLoading 
                      ? const CircularProgressIndicator(color: Colors.white) 
                      : const Text("Envoyer", style: TextStyle(color: Colors.white, fontSize: 18)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}