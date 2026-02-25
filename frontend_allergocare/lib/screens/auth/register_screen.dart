import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import 'login_screen.dart';
import 'otp_screen.dart'; // 1. Importation du nouvel écran OTP

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  _RegisterScreenState createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomController = TextEditingController();
  final _prenomController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _specController = TextEditingController(); 
  final _storeController = TextEditingController(); 

  String _selectedRole = 'patient';
  bool _isLoading = false;

  void _handleRegister() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      bool success = await AuthService().register(
        nom: _nomController.text.trim(),
        prenom: _prenomController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
        role: _selectedRole,
        specialite: _selectedRole == 'specialist' ? _specController.text : null,
        nomBoutique: _selectedRole == 'store' ? _storeController.text : null,
      );

      setState(() => _isLoading = false);

      if (success) {
        // 2. Redirection vers l'écran OTP au lieu du Login
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Utilisateur créé ! Vérifiez votre email pour le code.")),
        );
        
      Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => OTPScreen(
      email: _emailController.text.trim(),
      role: _selectedRole, // <--- Ajoutez cette ligne (assurez-vous que _selectedRole contient 'patient', 'specialist' ou 'store')
    ),
  ),
);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Erreur lors de l'inscription"), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Créer un compte")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              DropdownButtonFormField<String>(
                value: _selectedRole,
                items: const [
                  DropdownMenuItem(value: 'patient', child: Text("Patient")),
                  DropdownMenuItem(value: 'specialist', child: Text("Médecin / Spécialiste")),
                  DropdownMenuItem(value: 'store', child: Text("Magasin / Boutique")),
                ],
                onChanged: (val) => setState(() => _selectedRole = val!),
                decoration: const InputDecoration(labelText: "Je suis un..."),
              ),
              const SizedBox(height: 20),
              TextFormField(controller: _nomController, decoration: const InputDecoration(labelText: "Nom")),
              TextFormField(controller: _prenomController, decoration: const InputDecoration(labelText: "Prénom")),
              TextFormField(controller: _emailController, decoration: const InputDecoration(labelText: "Email")),
              TextFormField(controller: _passwordController, obscureText: true, decoration: const InputDecoration(labelText: "Mot de passe")),
              
              if (_selectedRole == 'specialist')
                TextFormField(controller: _specController, decoration: const InputDecoration(labelText: "Spécialité (ex: Allergologue)")),
              if (_selectedRole == 'store')
                TextFormField(controller: _storeController, decoration: const InputDecoration(labelText: "Nom de la boutique")),
              
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleRegister,
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00C853)),
                  child: _isLoading 
                      ? const CircularProgressIndicator(color: Colors.white) 
                      : const Text("S'inscrire", style: TextStyle(color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}