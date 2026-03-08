import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ModifierProfilScreen extends StatefulWidget {
  final String email;
  final String nomActuel;
  final String specialiteActuelle;

  const ModifierProfilScreen({
    super.key,
    required this.email,
    required this.nomActuel,
    required this.specialiteActuelle,
  });

  @override
  State<ModifierProfilScreen> createState() => _ModifierProfilScreenState();
}

class _ModifierProfilScreenState extends State<ModifierProfilScreen> {
  late TextEditingController _nomController;
  late TextEditingController _specController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nomController = TextEditingController(text: widget.nomActuel);
    _specController = TextEditingController(text: widget.specialiteActuelle);
  }

  @override
  void dispose() {
    _nomController.dispose();
    _specController.dispose();
    super.dispose();
  }

  void _sauvegarder() async {
    setState(() => _isSaving = true);

    // Ici, vous pourriez ajouter l'appel API vers votre backend Node.js
    // PostService.updateProfil(widget.email, _nomController.text, _specController.text);

    await Future.delayed(const Duration(seconds: 1)); // Simulation délai réseau

    setState(() => _isSaving = false);

    // On renvoie les nouvelles valeurs à l'écran précédent
    Navigator.pop(context, {
      'nom': _nomController.text,
      'specialite': _specController.text,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text("Modifier Profil", 
          style: GoogleFonts.poppins(color: Colors.black, fontWeight: FontWeight.w600, fontSize: 18)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(25.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildLabel("Nom complet"),
            _buildTextField(_nomController, "Ex: Ahmed Ben Ali"),
            const SizedBox(height: 25),
            _buildLabel("Spécialité"),
            _buildTextField(_specController, "Ex: Allergologue"),
            const SizedBox(height: 40),
            _buildSubmitButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Text(text, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: Colors.grey[700])),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        filled: true,
        fillColor: const Color(0xFFF8FAFF),
        hintText: hint,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        onPressed: _isSaving ? null : _sauvegarder,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF4CAF86),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          elevation: 0,
        ),
        child: _isSaving 
          ? const CircularProgressIndicator(color: Colors.white)
          : Text("Enregistrer les modifications", 
              style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 16)),
      ),
    );
  }
}