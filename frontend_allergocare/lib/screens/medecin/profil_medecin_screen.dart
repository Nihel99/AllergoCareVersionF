import 'dart:io';
import 'dart:typed_data';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'modifier_profil_screen.dart';

class ProfilMedecinScreen extends StatefulWidget {
  final String nom;
  final String specialite;
  final String email;

  const ProfilMedecinScreen({
    super.key,
    required this.nom,
    required this.specialite,
    required this.email,
  });

  @override
  State<ProfilMedecinScreen> createState() => _ProfilMedecinScreenState();
}

class _ProfilMedecinScreenState extends State<ProfilMedecinScreen> {
  late String _nom;
  late String _specialite;
  XFile? _selectedImage;
  Uint8List? _imageBytes;

  @override
  void initState() {
    super.initState();
    _nom = widget.nom;
    _specialite = widget.specialite;
    _loadSavedImage();
  }

  Future<void> _loadSavedImage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final imageString = prefs.getString('profile_image_${widget.email}');
      if (imageString != null) {
        final bytes = base64Decode(imageString);
        setState(() {
          _imageBytes = bytes;
        });
        print('Image sauvegardée chargée avec succès: ${bytes.length} bytes');
      }
    } catch (e) {
      print('Erreur lors du chargement de l\'image sauvegardée: $e');
    }
  }

  Future<void> _saveImage(Uint8List bytes) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final imageString = base64Encode(bytes);
      await prefs.setString('profile_image_${widget.email}', imageString);
      print('Image sauvegardée avec succès: ${bytes.length} bytes');
    } catch (e) {
      print('Erreur lors de la sauvegarde de l\'image: $e');
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(source: source);
      if (image != null) {
        print('Image sélectionnée avec succès: ${image.path}');
        print('Platform: ${kIsWeb ? "Web" : "Mobile"}');

        // Charger les bytes de l'image
        final bytes = await image.readAsBytes();
        print('Bytes chargés: ${bytes.length}');

        // Sauvegarder l'image
        await _saveImage(bytes);

        setState(() {
          _selectedImage = image;
          _imageBytes = bytes;
        });

        print('État mis à jour, _selectedImage n\'est pas null: ${_selectedImage != null}');
        print('Bytes disponibles: ${_imageBytes?.length}');
      } else {
        print('Aucune image sélectionnée');
      }
    } catch (e) {
      print('Erreur lors de la sélection d\'image: $e');
    }
  }

  void _showImagePickerOptions() {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Galerie'),
                onTap: () {
                  _pickImage(ImageSource.gallery);
                  Navigator.of(context).pop();
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera),
                title: const Text('Caméra'),
                onTap: () {
                  _pickImage(ImageSource.camera);
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _allerVersModification() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ModifierProfilScreen(
          email: widget.email,
          nomActuel: _nom,
          specialiteActuelle: _specialite,
        ),
      ),
    );

    if (result != null && result is Map<String, String>) {
      setState(() {
        _nom = result['nom']!;
        _specialite = result['specialite']!;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    print('Construction du widget, _selectedImage: ${_selectedImage?.path}');
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF2D3142)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text("Profil", 
          style: GoogleFonts.poppins(color: const Color(0xFF2D3142), fontWeight: FontWeight.w600)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, color: Color(0xFF2D3142)),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView( // Correction de l'erreur d'overflow
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            const SizedBox(height: 20),
            // Avatar avec badge de vérification
            Center(
              child: GestureDetector(
                onTap: _showImagePickerOptions,
                child: Stack(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.blue.withOpacity(0.2), width: 2),
                      ),
                      child: CircleAvatar(
                        radius: 60,
                        backgroundImage: _imageBytes != null
                            ? MemoryImage(_imageBytes!)
                            : const AssetImage('assets/logo1.png'),
                        backgroundColor: Colors.grey,
                        onBackgroundImageError: (exception, stackTrace) {
                          print('Erreur de chargement d\'image: $exception');
                          print('Bytes disponibles: ${_imageBytes?.length}');
                        },
                      ),
                    ),
                    Positioned(
                      bottom: 5,
                      right: 5,
                      child: Container(
                        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                        padding: const EdgeInsets.all(2),
                        child: const Icon(Icons.verified, color: Color(0xFF03A9F4), size: 30),
                      ),
                    ),
                    Positioned(
                      bottom: 5,
                      left: 5,
                      child: Container(
                        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                        padding: const EdgeInsets.all(6),
                        child: Icon(
                          _selectedImage != null ? Icons.check_circle : Icons.camera_alt,
                          color: _selectedImage != null ? Colors.green : const Color(0xFF03A9F4),
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 15),
            Text("Dr. $_nom", 
              style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.bold, color: const Color(0xFF2D3142))),
            Text(_specialite, 
              style: GoogleFonts.poppins(fontSize: 16, color: const Color(0xFF03A9F4), fontWeight: FontWeight.w500)),
            
            const SizedBox(height: 25),
            
            // Bouton Éditer le profil
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _allerVersModification,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF03A9F4),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                child: Text("Éditer le profil", 
                  style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w600)),
              ),
            ),

            const SizedBox(height: 30),

            // Statistiques (Recettes, Conseils, Abonnés)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildStatItem("42", "RECETTES"),
                _buildStatItem("128", "CONSEILS"),
                _buildStatItem("1.5k", "ABONNÉS"),
              ],
            ),

            const SizedBox(height: 35),
            Align(
              alignment: Alignment.centerLeft,
              child: Text("Mes Informations", 
                style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF2D3142))),
            ),
            const SizedBox(height: 15),

            // Cartes d'informations
            _buildInfoCard("EMAIL PROFESSIONNEL", widget.email),
            _buildInfoCard("SPÉCIALITÉ", "Nutrition clinique et diabétologie"),
            _buildInfoCard("BIOGRAPHIE", 
              "Plus de 10 ans d'expérience dans l'accompagnement nutritionnel. Passionnée par l'éducation alimentaire."),
            
            const SizedBox(height: 100), // Espace pour le scroll
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String value, String label) {
    return Container(
      width: 105,
      padding: const EdgeInsets.symmetric(vertical: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 5))
        ],
      ),
      child: Column(
        children: [
          Text(value, style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold, color: const Color(0xFF2D3142))),
          Text(label, style: GoogleFonts.poppins(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildInfoCard(String label, String value) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFE0E0E0).withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Text(value, style: GoogleFonts.poppins(fontSize: 15, color: const Color(0xFF2D3142), height: 1.4)),
        ],
      ),
    );
  }
}