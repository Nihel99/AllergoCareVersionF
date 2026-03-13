import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;

class CreerConseilScreen extends StatefulWidget {
  const CreerConseilScreen({super.key});

  @override
  _CreerConseilScreenState createState() => _CreerConseilScreenState();
}

class _CreerConseilScreenState extends State<CreerConseilScreen> {
  // Contrôleurs pour récupérer le texte saisi
  final TextEditingController _titreController = TextEditingController();
  final TextEditingController _contenuController = TextEditingController();
  
  // Gestion de l'image
  XFile? _imageFile;
  final ImagePicker _picker = ImagePicker();
  bool _isPublishing = false;

  // Fonction pour sélectionner une image
  Future<void> _pickImage() async {
    try {
      final XFile? selected = await _picker.pickImage(source: ImageSource.gallery);
      if (selected != null) {
        setState(() => _imageFile = selected);
      }
    } catch (e) {
      debugPrint("Erreur lors de la sélection de l'image : $e");
    }
  }

  // Fonction pour envoyer les données au serveur Node.js (Port 5000)
  Future<void> _publierLeConseil() async {
    // Validation simple
    if (_titreController.text.isEmpty || _contenuController.text.isEmpty) {
      _showSnackBar("Veuillez remplir le titre et le contenu", Colors.red);
      return;
    }

    setState(() => _isPublishing = true);

    try {
      // Configuration de la requête vers votre route spécifique
  var uri = Uri.parse('http://192.168.100.7:8000/api/posts/conseils/publier');
      var request = http.MultipartRequest('POST', uri);

      // Ajout des champs texte (doivent correspondre aux noms dans le controller Node)
      request.fields['titre'] = _titreController.text;
      request.fields['contenu'] = _contenuController.text;
      request.fields['auteurEmail'] = "nihelbenhamida27@gmail.com";

      // Ajout de l'image
      if (_imageFile != null) {
        if (kIsWeb) {
          // Pour le Web (localhost)
          var bytes = await _imageFile!.readAsBytes();
          request.files.add(http.MultipartFile.fromBytes(
            'image',
            bytes,
            filename: _imageFile!.name,
          ));
        } else {
          // Pour Mobile (Émulateur ou physique)
          request.files.add(await http.MultipartFile.fromPath('image', _imageFile!.path));
        }
      }

      // Envoi de la requête
      var response = await request.send();

      if (response.statusCode == 201) {
        _showSnackBar("✅ Conseil publié avec succès !", Colors.green);
        Navigator.pop(context); // Retourne à l'écran précédent
      } else {
        _showSnackBar("❌ Erreur serveur : ${response.statusCode}", Colors.red);
        debugPrint("Détails erreur : ${response.statusCode}");
      }
    } catch (e) {
      _showSnackBar("❌ Erreur de connexion au serveur", Colors.red);
      debugPrint("Erreur : $e");
    } finally {
      setState(() => _isPublishing = false);
    }
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: color),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      extendBody: true, // Nécessaire pour l'effet incurvé de la barre de navigation
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: const BackButton(color: Colors.black),
        title: const Text(
          "Tableau de bord - Nouveau Conseil",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 120),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Titre du conseil", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 10),
            _buildTextField(_titreController, "Ex: 5 astuces pour un petit-déjeuner...", maxLines: 1),
            
            const SizedBox(height: 25),
            
            const Text("Contenu du conseil", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 10),
            _buildTextField(_contenuController, "Partagez vos astuces ici...", maxLines: 6),
            
            const SizedBox(height: 25),
            
            const Text("Illustration", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 10),
            _buildImageZone(),
            
            const SizedBox(height: 35),
            
            _buildPublishButton(),
          ],
        ),
      ),

      // DESIGN ORIGINAL DE LA BARRE DE NAVIGATION
      floatingActionButton: FloatingActionButton(
        onPressed: () {}, // Action pour le bouton +
        backgroundColor: const Color(0xFF03A9F4),
        shape: const CircleBorder(),
        child: const Icon(Icons.add, color: Colors.white, size: 30),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8.0,
        child: Container(
          height: 60,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildNavItem(Icons.home_filled, "ACCUEIL"),
              const SizedBox(width: 40), // Espace pour le bouton central
              _buildNavItem(Icons.person, "PROFIL"),
            ],
          ),
        ),
      ),
    );
  }

  // --- WIDGETS DE COMPOSANTS ---

  Widget _buildTextField(TextEditingController controller, String hint, {int maxLines = 1}) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey[400]),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey[300]!)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey[300]!)),
        contentPadding: const EdgeInsets.all(15),
      ),
    );
  }

  Widget _buildImageZone() {
    return GestureDetector(
      onTap: _pickImage,
      child: Container(
        height: 180,
        width: double.infinity,
        decoration: BoxDecoration(
          color: const Color(0xFFF8F9FB),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[300]!, width: 1.5),
        ),
        child: _imageFile == null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_a_photo_outlined, size: 40, color: Colors.grey[400]),
                  const SizedBox(height: 10),
                  Text("Ajouter une image d'illustration", style: TextStyle(color: Colors.grey[500])),
                ],
              )
            : ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: kIsWeb 
                  ? Image.network(_imageFile!.path, fit: BoxFit.cover) 
                  : Image.file(File(_imageFile!.path), fit: BoxFit.cover),
              ),
      ),
    );
  }

  Widget _buildPublishButton() {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        onPressed: _isPublishing ? null : _publierLeConseil,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF03A9F4),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 0,
        ),
        child: _isPublishing 
          ? const CircularProgressIndicator(color: Colors.white) 
          : const Text("PUBLIER LE CONSEIL", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.grey[500], size: 26),
        Text(label, style: TextStyle(color: Colors.grey[500], fontSize: 10, fontWeight: FontWeight.bold)),
      ],
    );
  }
}