import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import 'allergy_selection_screen.dart'; 
import '../specialist/doctor_dashboard.dart';
import '../store/store_dashboard.dart';

class OTPScreen extends StatefulWidget {
  final String email;
  final String role; // On garde le rôle ici pour savoir où rediriger

  const OTPScreen({super.key, required this.email, required this.role});

  @override
  State<OTPScreen> createState() => _OTPScreenState();
}

class _OTPScreenState extends State<OTPScreen> {
  final TextEditingController _otpController = TextEditingController();
  bool _isLoading = false;

  void _verify() async {
    if (_otpController.text.trim().isEmpty) return;
    setState(() => _isLoading = true);
    
    bool success = await AuthService().verifyOTP(
      email: widget.email,
      otp: _otpController.text.trim(),
    );

    setState(() => _isLoading = false);

    if (success) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Email vérifié !")),
      );
      
      // LOGIQUE DE REDIRECTION :
      // On décide ici d'envoyer vers AllergySelection ou directement au Dashboard
      Widget destination;

      if (widget.role == 'specialist') {
        destination = const DoctorDashboard();
      } else if (widget.role == 'store') {
        destination = StoreDashboard(storeId: widget.email);
      } else {
        // Seul le patient va vers l'écran des allergies (qui ne prend plus le paramètre role)
        destination = AllergySelectionScreen(email: widget.email);
      }

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => destination),
        (route) => false,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Code invalide"), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Vérification")),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            const Text("Entrez le code envoyé à votre email"),
            const SizedBox(height: 10),
            TextField(
              controller: _otpController, 
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: "Code OTP",
              ),
            ),
            const SizedBox(height: 20),
            _isLoading 
              ? const CircularProgressIndicator() 
              : ElevatedButton(
                  onPressed: _verify, 
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                    backgroundColor: const Color(0xFF00C853),
                  ),
                  child: const Text("Valider", style: TextStyle(color: Colors.white)),
                ),
          ],
        ),
      ),
    );
  }
}