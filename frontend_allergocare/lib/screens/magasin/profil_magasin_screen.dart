import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/magasin.dart';
import '../../services/magasin_service.dart';
import '../../respensives/responsive.dart';

class ProfilMagasinScreen extends StatefulWidget {
  final String email;
  final String magasinId;
  final String nomMagasin;
  
  const ProfilMagasinScreen({
    super.key, 
    required this.email,
    required this.magasinId,
    required this.nomMagasin,
  });

  @override
  State<ProfilMagasinScreen> createState() => _ProfilMagasinScreenState();
}

class _ProfilMagasinScreenState extends State<ProfilMagasinScreen> {
  final MagasinService _magasinService = MagasinService();
  Magasin? _magasin;
  bool _isLoading = true;
  
  // États pour les sections modifiables
  bool _isEditingPhone = false;
  bool _isEditingAddress = false;
  bool _isChangingLogo = false;
  
  // Contrôleurs
  final _telephoneController = TextEditingController();
  final _adresseController = TextEditingController();
  
  // Pour le logo
  File? _logoFile;
  Uint8List? _webLogoBytes;
  String? _webLogoName;

  @override
  void initState() {
    super.initState();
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
    final magasin = await _magasinService.getProfilMagasin(widget.magasinId);
    
    if (mounted) {
      setState(() {
        _magasin = magasin;
        if (magasin != null) {
          _telephoneController.text = magasin.telephoneMagasin;
          _adresseController.text = magasin.adresseMapUrl;
        }
        _isLoading = false;
      });
    }
  }

  Future<void> _choisirLogo() async {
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
            _webLogoBytes = bytes;
            _webLogoName = pickedFile.name;
            _isChangingLogo = true;
          });
        } else {
          setState(() {
            _logoFile = File(pickedFile.path);
            _isChangingLogo = true;
          });
        }
        _uploadLogo();
      }
    } catch (e) {
      _showMessage("Erreur lors de la sélection", Colors.red);
    }
  }

  Future<void> _uploadLogo() async {
    Map<String, dynamic>? logoResult;
    
    if (kIsWeb && _webLogoBytes != null) {
      logoResult = await _magasinService.uploadLogoWeb(
        magasinId: widget.magasinId,
        imageBytes: _webLogoBytes!,
        imageName: _webLogoName ?? 'logo.jpg',
      );
    } else if (!kIsWeb && _logoFile != null) {
      logoResult = await _magasinService.uploadLogo(
        magasinId: widget.magasinId,
        logoFile: _logoFile!,
      );
    }
    
    if (logoResult != null && logoResult['success'] == true) {
      await _chargerProfil();
      setState(() {
        _isChangingLogo = false;
        _logoFile = null;
        _webLogoBytes = null;
        _webLogoName = null;
      });
      _showMessage("Logo mis à jour", const Color(0xFF4CAF86));
      Navigator.pop(context, true);
    } else {
      _showMessage("Erreur lors de l'upload", Colors.red);
    }
  }

  Future<void> _sauvegarderTelephone() async {
    if (_telephoneController.text.trim().isEmpty) {
      _showMessage("Le téléphone est requis", Colors.orange);
      return;
    }

    // Validation du téléphone tunisien (8 chiffres)
    final telephone = _telephoneController.text.trim().replaceAll(RegExp(r'\s+'), '');
    if (!RegExp(r'^\d{8}$').hasMatch(telephone)) {
      _showMessage("Le téléphone doit contenir 8 chiffres", Colors.orange);
      return;
    }

    final updates = {
      'telephoneMagasin': telephone,
    };

    final resultat = await _magasinService.mettreAJourProfil(
      magasinId: widget.magasinId,
      updates: updates,
    );

    if (resultat != null && resultat['success'] == true) {
      setState(() => _isEditingPhone = false);
      await _chargerProfil();
      _showMessage("Téléphone mis à jour", const Color(0xFF4CAF86));
    } else {
      _showMessage("Erreur lors de la mise à jour", Colors.red);
    }
  }

  Future<void> _sauvegarderAdresse() async {
    if (_adresseController.text.trim().isEmpty) {
      _showMessage("L'adresse est requise", Colors.orange);
      return;
    }

    // Validation de l'URL
    if (!_isValidUrl(_adresseController.text.trim())) {
      _showMessage("Veuillez entrer une URL valide", Colors.orange);
      return;
    }

    final updates = {
      'adresseMapUrl': _adresseController.text.trim(),
    };

    final resultat = await _magasinService.mettreAJourProfil(
      magasinId: widget.magasinId,
      updates: updates,
    );

    if (resultat != null && resultat['success'] == true) {
      setState(() => _isEditingAddress = false);
      await _chargerProfil();
      _showMessage("Adresse mise à jour", const Color(0xFF4CAF86));
    } else {
      _showMessage("Erreur lors de la mise à jour", Colors.red);
    }
  }

  bool _isValidUrl(String url) {
    final urlPattern = r'^(https?:\/\/)?([\da-z\.-]+)\.([a-z\.]{2,6})([\/\w \.-]*)*\/?$';
    return RegExp(urlPattern).hasMatch(url);
  }

  void _showMessage(String message, Color bgColor) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.poppins()),
        backgroundColor: bgColor,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Widget _buildLogoImage() {
    if (_magasin!.logoUrl != null && _magasin!.logoUrl!.isNotEmpty) {
      return ClipOval(
        child: Image.network(
          _magasin!.logoUrl!.startsWith('http') 
              ? _magasin!.logoUrl! 
              : 'http://localhost:8000${_magasin!.logoUrl}',
          fit: BoxFit.cover,
          width: 70,
          height: 70,
          errorBuilder: (context, error, stackTrace) {
            return Center(
              child: Text(
                _magasin!.nomMagasin.isNotEmpty ? _magasin!.nomMagasin[0].toUpperCase() : "M",
                style: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.bold, color: const Color(0xFF4CAF86)),
              ),
            );
          },
        ),
      );
    }
    // Logo par défaut avec cercle clair
    return Container(
      width: 70,
      height: 70,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4CAF86).withOpacity(0.3),
            blurRadius: 15,
            spreadRadius: 2,
            offset: const Offset(0, 3),
          ),
        ],
        border: Border.all(
          color: const Color(0xFF4CAF86).withOpacity(0.2),
          width: 2,
        ),
      ),
      child: Center(
        child: Text(
          _magasin!.nomMagasin.isNotEmpty ? _magasin!.nomMagasin[0].toUpperCase() : "M",
          style: GoogleFonts.poppins(
            fontSize: 28, 
            fontWeight: FontWeight.bold, 
            color: const Color(0xFF4CAF86)
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      // ✅ APPBAR SUPPRIMÉE - PLUS DE NAVBAR
      body: _isLoading
        ? const Center(child: CircularProgressIndicator(color: Color(0xFF4CAF86)))
        : _magasin == null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 60, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text("Erreur de chargement", style: GoogleFonts.poppins()),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _chargerProfil,
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4CAF86)),
                    child: Text("Réessayer", style: GoogleFonts.poppins(color: Colors.white)),
                  ),
                ],
              ),
            )
          : SingleChildScrollView(
              child: Column(
                children: [
                  // ✅ HEADER AVEC FLÈCHE DE RETOUR INTÉGRÉE
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.only(top: 16, bottom: 40, left: 16, right: 16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF4CAF86), Color(0xFF50A5D5)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(20),
                        bottomRight: Radius.circular(20),
                      ),
                    ),
                    child: Column(
                      children: [
                        // ✅ FLÈCHE DE RETOUR DANS LE HEADER
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 24),
                              onPressed: () => Navigator.pop(context),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            ),
                            const Spacer(),
                          ],
                        ),
                        const SizedBox(height: 10),
                        // Logo et nom du magasin
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Stack(
                              children: [
                                _buildLogoImage(),
                                Positioned(
                                  bottom: 0,
                                  right: 0,
                                  child: GestureDetector(
                                    onTap: _choisirLogo,
                                    child: Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        shape: BoxShape.circle,
                                        border: Border.all(color: const Color(0xFF4CAF86), width: 2),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(0.1),
                                            blurRadius: 4,
                                          ),
                                        ],
                                      ),
                                      child: const Icon(Icons.camera_alt, color: Color(0xFF4CAF86), size: 14),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(width: 15),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _magasin!.nomMagasin,
                                  style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white),
                                ),
                                if (_isChangingLogo)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 2),
                                    child: Text(
                                      "Mise à jour...",
                                      style: GoogleFonts.poppins(fontSize: 12, color: Colors.white70),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        // Informations non modifiables
                        _buildInfoTile(
                          icon: Icons.person_outline,
                          title: "Responsable",
                          value: "${_magasin!.prenomresponsable} ${_magasin!.nomresponsable}",
                        ),
                        
                        // Email (affiché mais non modifiable)
                        _buildInfoTile(
                          icon: Icons.email_outlined,
                          title: "Email",
                          value: _magasin!.email,
                        ),
                        
                        // Téléphone (modifiable)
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
                              _telephoneController.text = _magasin!.telephoneMagasin;
                            });
                          },
                          controller: _telephoneController,
                          keyboardType: TextInputType.phone,
                        ),
                        
                        // Adresse (modifiable)
                        _buildEditableTile(
                          icon: Icons.map_outlined,
                          title: "Lien de localisation",
                          value: _adresseController.text,
                          isEditing: _isEditingAddress,
                          onEdit: () => setState(() => _isEditingAddress = true),
                          onSave: _sauvegarderAdresse,
                          onCancel: () {
                            setState(() {
                              _isEditingAddress = false;
                              _adresseController.text = _magasin!.adresseMapUrl;
                            });
                          },
                          controller: _adresseController,
                          keyboardType: TextInputType.url,
                          isLink: true,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildInfoTile({required IconData icon, required String title, required String value}) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF4CAF86).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 18, color: const Color(0xFF4CAF86)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey[600])),
                const SizedBox(height: 2),
                Text(value, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600)),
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
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isEditing ? const Color(0xFF4CAF86) : Colors.grey[200]!),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF4CAF86).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 18, color: const Color(0xFF4CAF86)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(title, style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey[600])),
              ),
              if (!isEditing)
                IconButton(
                  icon: const Icon(Icons.edit_outlined, size: 16, color: Color(0xFF50A5D5)),
                  onPressed: onEdit,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(maxWidth: 32, maxHeight: 32),
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (isEditing)
            Column(
              children: [
                TextFormField(
                  controller: controller,
                  style: GoogleFonts.poppins(fontSize: 13),
                  keyboardType: keyboardType,
                  decoration: InputDecoration(
                    hintText: "Entrez $title",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: const Color(0xFFF8F9FA),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: onCancel,
                      style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6)),
                      child: Text("Annuler", style: GoogleFonts.poppins(fontSize: 12)),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: onSave,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4CAF86),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      ),
                      child: Text("Sauvegarder", style: GoogleFonts.poppins(fontSize: 12, color: Colors.white)),
                    ),
                  ],
                ),
              ],
            )
          else
            Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 13,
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