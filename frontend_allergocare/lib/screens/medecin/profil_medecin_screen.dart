import 'dart:io';
import 'dart:typed_data';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/medecin_service.dart';
import '../../models/medecin.dart';

class ProfilMedecinScreen extends StatefulWidget {
  final String email;
  final String nom;
  final String specialite;
  final String? photoUrl;

  const ProfilMedecinScreen({
    super.key,
    required this.email,
    required this.nom,
    required this.specialite,
    this.photoUrl,
  });

  @override
  State<ProfilMedecinScreen> createState() => _ProfilMedecinScreenState();
}

class _ProfilMedecinScreenState extends State<ProfilMedecinScreen> {
  final MedecinService _medecinService = MedecinService();
  
  late TextEditingController _telephoneController;
  late TextEditingController _adresseController;
  
  String? _photoUrl;
  bool _isEditingPhone = false;
  bool _isEditingAddress = false;
  bool _isChangingPhoto = false;
  bool _isLoading = false;

  File? _photoFile;
  Uint8List? _webPhotoBytes;
  String? _webPhotoName;

  @override
  void initState() {
    super.initState();
    _photoUrl = widget.photoUrl;
    _telephoneController = TextEditingController();
    _adresseController = TextEditingController();
    _chargerProfil();
  }

  @override
  void dispose() {
    _telephoneController.dispose();
    _adresseController.dispose();
    super.dispose();
  }

  Future<void> _chargerProfil() async {
    setState(() => _isLoading = true);
    final medecin = await _medecinService.getProfilMedecin(widget.email);
    
    if (mounted && medecin != null) {
      setState(() {
        _telephoneController.text = medecin.telephoneCabinet;
        _adresseController.text = medecin.adresseCabinet;
        _photoUrl = medecin.photoUrl ?? widget.photoUrl;
        _isLoading = false;
      });
      _sauvegarderDansPrefs(medecin);
    } else {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _sauvegarderDansPrefs(Medecin medecin) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('medecin_nom_${widget.email}', medecin.nom);
    await prefs.setString('medecin_spec_${widget.email}', medecin.specialite);
    if (medecin.photoUrl != null) {
      await prefs.setString('medecin_photo_${widget.email}', medecin.photoUrl!);
    }
  }

  Future<void> _choisirPhoto() async {
    try {
      final picker = ImagePicker();
      final XFile? pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );
      
      if (pickedFile != null) {
        if (kIsWeb) {
          final bytes = await pickedFile.readAsBytes();
          setState(() {
            _webPhotoBytes = bytes;
            _webPhotoName = pickedFile.name;
            _isChangingPhoto = true;
          });
        } else {
          setState(() {
            _photoFile = File(pickedFile.path);
            _isChangingPhoto = true;
          });
        }
        _uploadPhoto();
      }
    } catch (e) {
      _showMessage("Erreur lors de la sélection", Colors.red);
    }
  }

  Future<void> _uploadPhoto() async {
    Map<String, dynamic>? result;
    
    if (kIsWeb && _webPhotoBytes != null) {
      result = await _medecinService.uploadPhotoProfilWeb(
        email: widget.email,
        imageBytes: _webPhotoBytes!,
        imageName: _webPhotoName ?? 'photo.jpg',
      );
    } else if (!kIsWeb && _photoFile != null) {
      result = await _medecinService.uploadPhotoProfil(
        email: widget.email,
        photoFile: _photoFile!,
      );
    }
    
    if (result != null && result['succes'] == true) {
      final prefs = await SharedPreferences.getInstance();
      final String? nouvellePhotoUrl = result['photoUrl'];
      if (nouvellePhotoUrl != null) {
        await prefs.setString('medecin_photo_${widget.email}', nouvellePhotoUrl);
      }
      
      setState(() {
        _photoUrl = nouvellePhotoUrl ?? _photoUrl;
        _isChangingPhoto = false;
        _photoFile = null;
        _webPhotoBytes = null;
        _webPhotoName = null;
      });
      
      _showMessage("Photo mise à jour", const Color(0xFF4CAF86));
      Navigator.pop(context, true);
    } else {
      _showMessage("Erreur lors de l'upload", Colors.red);
      setState(() => _isChangingPhoto = false);
    }
  }

  Future<void> _sauvegarderTelephone() async {
    if (_telephoneController.text.trim().isEmpty) {
      _showMessage("Le téléphone est requis", Colors.orange);
      return;
    }

    final telephone = _telephoneController.text.trim().replaceAll(RegExp(r'\s+'), '');
    if (!RegExp(r'^\d{8}$').hasMatch(telephone)) {
      _showMessage("Le téléphone doit contenir 8 chiffres", Colors.orange);
      return;
    }

    setState(() => _isLoading = true);
    final result = await _medecinService.mettreAJourProfil(
      email: widget.email,
      telephone: telephone,
    );
    setState(() => _isLoading = false);

    if (result != null && result['succes'] == true) {
      setState(() => _isEditingPhone = false);
      _showMessage("Téléphone mis à jour", const Color(0xFF4CAF86));
      await _chargerProfil();
    } else {
      _showMessage("Erreur lors de la mise à jour", Colors.red);
    }
  }

  Future<void> _sauvegarderAdresse() async {
    if (_adresseController.text.trim().isEmpty) {
      _showMessage("L'adresse est requise", Colors.orange);
      return;
    }

    final adresse = _adresseController.text.trim();
    final isValidMapLink = adresse.startsWith('https://maps.app.goo.gl/') || 
                          adresse.startsWith('https://www.google.com/maps/') ||
                          adresse.startsWith('http://maps.google.com/') ||
                          adresse.startsWith('https://goo.gl/maps/');
    
    if (!isValidMapLink) {
      _showMessage("L'adresse doit être un lien de partage Google Maps valide", Colors.orange);
      return;
    }

    setState(() => _isLoading = true);
    final result = await _medecinService.mettreAJourProfil(
      email: widget.email,
      adresse: adresse,
    );
    setState(() => _isLoading = false);

    if (result != null && result['succes'] == true) {
      setState(() => _isEditingAddress = false);
      _showMessage("Adresse mise à jour", const Color(0xFF4CAF86));
      await _chargerProfil();
    } else {
      _showMessage("Erreur lors de la mise à jour", Colors.red);
    }
  }

  void _showMessage(String message, Color bgColor) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.poppins(fontSize: 13)),
        backgroundColor: bgColor,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      // ✅ PLUS D'APPBAR - UNIQUEMENT LE HEADER RÉDUIT
      body: _isLoading
        ? const Center(child: CircularProgressIndicator(color: Color(0xFF4CAF86)))
        : SingleChildScrollView(
            child: Column(
              children: [
                // ✅ HEADER RÉDUIT (comme le dashboard)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(16, 40, 16, 16),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF4CAF86), Color(0xFF50A5D5)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(20),
                      bottomRight: Radius.circular(20),
                    ),
                  ),
                  child: Row(
                    children: [
                      // Flèche de retour
                      IconButton(
                        icon: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 20),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const SizedBox(width: 12),
                      
                      // Photo de profil
                      GestureDetector(
                        onTap: _choisirPhoto,
                        child: Stack(
                          children: [
                            Container(
                              width: 45,
                              height: 45,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 2),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.1),
                                    blurRadius: 4,
                                    offset: const Offset(0, 1),
                                  ),
                                ],
                              ),
                              child: _buildPhotoProfil(),
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: Container(
                                padding: const EdgeInsets.all(2),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: const Color(0xFF4CAF86), width: 1.5),
                                ),
                                child: Icon(
                                  Icons.camera_alt,
                                  color: _isChangingPhoto ? Colors.orange : const Color(0xFF4CAF86),
                                  size: 8,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      
                      // Informations
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Mon Profil",
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                color: Colors.white70,
                              ),
                            ),
                            Text(
                              "Dr. ${widget.nom}",
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: Colors.white,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      
                      // Spécialité
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          widget.specialite,
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      
                      if (_isChangingPhoto)
                        Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _buildInfoTile(
                        icon: Icons.email_outlined,
                        title: "Email professionnel",
                        value: widget.email,
                      ),
                      _buildEditableTile(
                        icon: Icons.phone_outlined,
                        title: "Téléphone",
                        value: _telephoneController.text,
                        isEditing: _isEditingPhone,
                        onEdit: () => setState(() => _isEditingPhone = true),
                        onSave: _sauvegarderTelephone,
                        onCancel: () {
                          setState(() {
                            _isEditingPhone = false;
                            _chargerProfil();
                          });
                        },
                        controller: _telephoneController,
                        keyboardType: TextInputType.phone,
                        hintText: "12345678",
                        isLink: false,
                      ),
                      _buildEditableTile(
                        icon: Icons.map_outlined,
                        title: "Adresse du cabinet",
                        value: _adresseController.text,
                        isEditing: _isEditingAddress,
                        onEdit: () => setState(() => _isEditingAddress = true),
                        onSave: _sauvegarderAdresse,
                        onCancel: () {
                          setState(() {
                            _isEditingAddress = false;
                            _chargerProfil();
                          });
                        },
                        controller: _adresseController,
                        keyboardType: TextInputType.url,
                        isLink: true,
                        hintText: "https://maps.app.goo.gl/...",
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
    );
  }

  Widget _buildPhotoProfil() {
    if (_photoUrl != null && _photoUrl!.isNotEmpty) {
      return ClipOval(
        child: Image.network(
          _photoUrl!.startsWith('http') ? _photoUrl! : 'http://localhost:8000$_photoUrl',
          fit: BoxFit.cover,
          width: 45,
          height: 45,
          errorBuilder: (_, __, ___) => Center(
            child: Text(
              widget.nom.isNotEmpty ? widget.nom[0].toUpperCase() : "D",
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF4CAF86),
              ),
            ),
          ),
        ),
      );
    }
    return Center(
      child: Text(
        widget.nom.isNotEmpty ? widget.nom[0].toUpperCase() : "D",
        style: GoogleFonts.poppins(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: const Color(0xFF4CAF86),
        ),
      ),
    );
  }

  Widget _buildInfoTile({required IconData icon, required String title, required String value}) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: const Color(0xFF4CAF86).withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(icon, size: 16, color: const Color(0xFF4CAF86)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: GoogleFonts.poppins(fontSize: 10, color: Colors.grey[600])),
                const SizedBox(height: 1),
                Text(value, style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditableTile({
    required IconData icon,
    required String title,
    required String value,
    required bool isEditing,
    required VoidCallback onEdit,
    required VoidCallback onSave,
    required VoidCallback onCancel,
    required TextEditingController controller,
    TextInputType? keyboardType,
    bool isLink = false,
    String? hintText,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: isEditing ? const Color(0xFF4CAF86) : Colors.grey[200]!),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFF4CAF86).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(icon, size: 16, color: const Color(0xFF4CAF86)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(title, style: GoogleFonts.poppins(fontSize: 10, color: Colors.grey[600])),
              ),
              if (!isEditing)
                IconButton(
                  icon: const Icon(Icons.edit_outlined, size: 14, color: Color(0xFF50A5D5)),
                  onPressed: onEdit,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(maxWidth: 28, maxHeight: 28),
                ),
            ],
          ),
          const SizedBox(height: 6),
          if (isEditing)
            Column(
              children: [
                TextFormField(
                  controller: controller,
                  style: GoogleFonts.poppins(fontSize: 12),
                  keyboardType: keyboardType,
                  decoration: InputDecoration(
                    hintText: hintText ?? "Entrez $title",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: const Color(0xFFF8F9FA),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: onCancel,
                      style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4)),
                      child: Text("Annuler", style: GoogleFonts.poppins(fontSize: 11)),
                    ),
                    const SizedBox(width: 6),
                    ElevatedButton(
                      onPressed: onSave,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4CAF86),
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      ),
                      child: Text("Sauvegarder", style: GoogleFonts.poppins(fontSize: 11, color: Colors.white)),
                    ),
                  ],
                ),
              ],
            )
          else
            Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isLink ? const Color(0xFF50A5D5) : Colors.black87,
                decoration: isLink ? TextDecoration.underline : null,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
        ],
      ),
    );
  }
}