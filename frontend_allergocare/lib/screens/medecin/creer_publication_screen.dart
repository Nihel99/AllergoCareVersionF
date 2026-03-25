import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import '../../services/post_service.dart';

class CreerPublicationScreen extends StatefulWidget {
  final String email;

  const CreerPublicationScreen({super.key, required this.email});

  @override
  State<CreerPublicationScreen> createState() => _CreerPublicationScreenState();
}

class _CreerPublicationScreenState extends State<CreerPublicationScreen> {
  final _titreController = TextEditingController();
  final _contenuController = TextEditingController();
  
  // Options de personnalisation
  Color _selectedColor = const Color(0xFF50A5D5);
  double _taillePolice = 14;
  bool _isBold = false;
  bool _isItalic = false;
  bool _isUnderline = false;
  TextAlign _selectedAlign = TextAlign.left;
  
  // Fichiers
  XFile? _selectedImage;
  Uint8List? _imageBytes;
  List<PlatformFile> _joinedFiles = [];
  bool _isLoading = false;

  // ✅ ALLERGIES SÉLECTIONNÉES (pour filtrage uniquement, pas dans le contenu)
  List<String> _selectedAllergies = [];

  // Variable pour le dropdown
  String? _selectedAllergieDropdown;

  // ✅ LISTE DES ALLERGIES AVEC ICÔNES
  final List<Map<String, dynamic>> _allergiesListe = [
    {'nom': 'Sans gluten', 'icone': '🌾', 'couleur': Colors.orange},
    {'nom': 'Sans lactose', 'icone': '🥛', 'couleur': Colors.amber},
    {'nom': 'Sans arachides', 'icone': '🥜', 'couleur': Colors.brown},
    {'nom': 'Sans fruits à coque', 'icone': '🥜', 'couleur': Colors.purple},
    {'nom': 'Sans œufs', 'icone': '🥚', 'couleur': Colors.yellow[700]!},
    {'nom': 'Sans soja', 'icone': '🌱', 'couleur': Colors.green},
    {'nom': 'Sans fruits de mer', 'icone': '🦐', 'couleur': Colors.blue},
    {'nom': 'Sans poisson', 'icone': '🐟', 'couleur': Colors.indigo},
    {'nom': 'Sans sésame', 'icone': '🌱', 'couleur': Colors.grey},
    {'nom': 'Sans moutarde', 'icone': '🌿', 'couleur': Colors.red},
  ];

  // Validation
  bool _isTitreValid = true;
  bool _isAllergiesValid = true;
  bool _isContentOrFileValid = true;

  final List<Color> _couleursDisponibles = [
    const Color(0xFF4CAF86), const Color(0xFF50A5D5), 
    const Color(0xFFF44336), const Color(0xFFFF9800),
    const Color(0xFF9C27B0), const Color(0xFF795548),
    const Color(0xFF2196F3), const Color(0xFFE91E63),
    const Color(0xFF000000), const Color(0xFF757575),
  ];

  final List<double> _taillesPolice = [12, 14, 16, 18, 20, 22, 24];
  final List<TextAlign> _alignements = [
    TextAlign.left, TextAlign.center, TextAlign.right, TextAlign.justify
  ];
  final List<IconData> _iconesAlignement = [
    Icons.format_align_left, Icons.format_align_center, 
    Icons.format_align_right, Icons.format_align_justify
  ];

  @override
  void dispose() {
    _titreController.dispose();
    _contenuController.dispose();
    super.dispose();
  }

  // ✅ Ajouter une allergie depuis le dropdown
  void _ajouterAllergie(String allergie) {
    if (!_selectedAllergies.contains(allergie)) {
      setState(() {
        _selectedAllergies.add(allergie);
        _selectedAllergieDropdown = null;
        _isAllergiesValid = true;
      });
    }
  }

  // ✅ Retirer une allergie
  void _retirerAllergie(String allergie) {
    setState(() {
      _selectedAllergies.remove(allergie);
      _isAllergiesValid = _selectedAllergies.isNotEmpty;
    });
  }

  Future<void> _pickerImage() async {
    try {
      final picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image != null) {
        final bytes = await image.readAsBytes();
        setState(() {
          _selectedImage = image;
          _imageBytes = bytes;
          _isContentOrFileValid = true;
        });
      }
    } catch (e) {
      _showMessage("Erreur: $e", Colors.red);
    }
  }

  Future<void> _pickerFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.any,
        allowMultiple: true,
      );

      if (result != null) {
        setState(() {
          _joinedFiles.addAll(result.files);
          _isContentOrFileValid = true;
        });
        _showMessage("${result.files.length} fichier(s) ajouté(s)", const Color(0xFF50A5D5));
      }
    } catch (e) {
      _showMessage("Erreur: $e", Colors.red);
    }
  }

  void _removeFile(int index) {
    setState(() {
      _joinedFiles.removeAt(index);
      if (_joinedFiles.isEmpty && _contenuController.text.isEmpty && _selectedImage == null) {
        _isContentOrFileValid = false;
      }
    });
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  bool _validateForm() {
    setState(() {
      _isTitreValid = _titreController.text.trim().isNotEmpty;
      _isAllergiesValid = _selectedAllergies.isNotEmpty;
      
      bool hasContent = _contenuController.text.trim().isNotEmpty;
      bool hasImage = _selectedImage != null;
      bool hasFiles = _joinedFiles.isNotEmpty;
      
      _isContentOrFileValid = hasContent || hasImage || hasFiles;
    });

    return _isTitreValid && _isAllergiesValid && _isContentOrFileValid;
  }

  Future<void> _publier() async {
    if (!_validateForm()) {
      if (!_isTitreValid) {
        _showMessage("Le titre est requis", Colors.orange);
      } else if (!_isAllergiesValid) {
        _showMessage("Veuillez sélectionner au moins une allergie", Colors.orange);
      } else if (!_isContentOrFileValid) {
        _showMessage("Ajoutez du contenu, une image ou des fichiers", Colors.orange);
      }
      return;
    }

    setState(() => _isLoading = true);

    // ✅ Contenu SANS les allergies - uniquement le texte saisi par l'utilisateur
    String contenuFinal = _contenuController.text.trim();
    
    // Ajouter les fichiers joints au contenu (si présents)
    if (_joinedFiles.isNotEmpty) {
      if (contenuFinal.isNotEmpty) contenuFinal += "\n\n";
      contenuFinal += "--- Fichiers joints ---\n";
      for (var file in _joinedFiles) {
        contenuFinal += "📎 ${file.name} (${_formatFileSize(file.size)})\n";
      }
    }

    Map<String, dynamic> resultat;
    
    if (_selectedImage != null) {
      resultat = await PostService.publierPublication(
        titre: _titreController.text.trim(),
        contenu: contenuFinal,
        email: widget.email,
        couleur: '#${_selectedColor.value.toRadixString(16).substring(2, 8)}',
        taillePolice: _taillePolice.toInt(),
        image: _selectedImage,
        allergies: _selectedAllergies, // ✅ Passer les allergies séparément
      );
    } else {
      resultat = await PostService.publierPublicationSansImage(
        titre: _titreController.text.trim(),
        contenu: contenuFinal,
        email: widget.email,
        couleur: '#${_selectedColor.value.toRadixString(16).substring(2, 8)}',
        taillePolice: _taillePolice.toInt(),
        allergies: _selectedAllergies, // ✅ Passer les allergies séparément
      );
    }

    setState(() => _isLoading = false);

    if (resultat['success'] == true) {
      Navigator.pop(context, true);
      _showMessage("✅ Publication réussie !", const Color(0xFF4CAF86));
    } else {
      _showMessage(resultat['message'] ?? "Erreur lors de la publication", Colors.red);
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
    FontWeight fontWeight = _isBold ? FontWeight.bold : FontWeight.normal;
    FontStyle fontStyle = _isItalic ? FontStyle.italic : FontStyle.normal;
    TextDecoration decoration = _isUnderline ? TextDecoration.underline : TextDecoration.none;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          "Créer une publication",
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: Colors.white, fontSize: 16),
        ),
        backgroundColor: const Color(0xFF50A5D5),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF50A5D5)))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ✅ SECTION ALLERGIES (obligatoire pour filtrage, mais n'apparaît PAS dans le contenu)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _isAllergiesValid ? Colors.grey[300]! : Colors.red,
                        width: _isAllergiesValid ? 1 : 2,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.warning_amber_rounded, 
                              size: 18, 
                              color: _isAllergiesValid ? Colors.orange[700] : Colors.red,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              "Allergies concernées",
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                                color: _isAllergiesValid ? Colors.black87 : Colors.red,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "Sélectionnez les allergies pour le filtrage (n'apparaîtra pas dans le contenu)",
                          style: GoogleFonts.poppins(
                            fontSize: 11, 
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 12),
                        
                        // Dropdown pour sélectionner les allergies
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: _isAllergiesValid ? Colors.grey[300]! : Colors.red,
                            ),
                          ),
                          child: DropdownButtonFormField<String>(
                            value: _selectedAllergieDropdown,
                            hint: Text(
                              "Choisir une allergie",
                              style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey[500]),
                            ),
                            isExpanded: true,
                            icon: const Icon(Icons.arrow_drop_down, color: Color(0xFF50A5D5)),
                            items: _allergiesListe.map((allergie) {
                              return DropdownMenuItem<String>(
                                value: allergie['nom'],
                                child: Row(
                                  children: [
                                    Text(
                                      allergie['icone'],
                                      style: const TextStyle(fontSize: 18),
                                    ),
                                    const SizedBox(width: 10),
                                    Text(
                                      allergie['nom'],
                                      style: GoogleFonts.poppins(fontSize: 13),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                            onChanged: (String? newValue) {
                              if (newValue != null) {
                                _ajouterAllergie(newValue);
                              }
                            },
                            decoration: const InputDecoration(
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                        
                        const SizedBox(height: 16),
                        
                        // Liste des allergies sélectionnées
                        if (_selectedAllergies.isNotEmpty) ...[
                          Text(
                            "Allergies sélectionnées pour le filtrage :",
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: Colors.grey[700],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: _selectedAllergies.map((allergieName) {
                              final allergie = _allergiesListe.firstWhere(
                                (a) => a['nom'] == allergieName,
                                orElse: () => {'icone': '⚠️', 'couleur': Colors.grey},
                              );
                              
                              return Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: allergie['couleur'].withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: allergie['couleur'].withOpacity(0.3),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      allergie['icone'],
                                      style: const TextStyle(fontSize: 14),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      allergieName,
                                      style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        color: allergie['couleur'],
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    GestureDetector(
                                      onTap: () => _retirerAllergie(allergieName),
                                      child: Icon(
                                        Icons.close,
                                        size: 14,
                                        color: allergie['couleur'],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ] else ...[
                          // Message si aucune allergie sélectionnée
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.red.withOpacity(0.05),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.error_outline, size: 14, color: Colors.red),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    "Vous devez sélectionner au moins une allergie pour le filtrage",
                                    style: GoogleFonts.poppins(
                                      fontSize: 11,
                                      color: Colors.red,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Image
                  GestureDetector(
                    onTap: _pickerImage,
                    child: Container(
                      height: 150,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _selectedImage != null ? const Color(0xFF50A5D5) : Colors.grey[300]!,
                          width: _selectedImage != null ? 2 : 1,
                        ),
                        image: _imageBytes != null
                            ? DecorationImage(image: MemoryImage(_imageBytes!), fit: BoxFit.cover)
                            : null,
                      ),
                      child: _imageBytes == null
                          ? Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.add_photo_alternate_outlined, size: 40, color: Colors.grey[400]),
                                const SizedBox(height: 4),
                                Text("Ajouter une image", style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey[600])),
                              ],
                            )
                          : Stack(
                              fit: StackFit.expand,
                              children: [
                                Positioned(
                                  top: 8, right: 8,
                                  child: GestureDetector(
                                    onTap: () => setState(() { 
                                      _selectedImage = null; 
                                      _imageBytes = null; 
                                    }),
                                    child: Container(
                                      padding: const EdgeInsets.all(6),
                                      decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                                      child: const Icon(Icons.close, color: Colors.white, size: 14),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Titre (obligatoire)
                  TextField(
                    controller: _titreController,
                    style: GoogleFonts.poppins(fontSize: 14),
                    decoration: InputDecoration(
                      labelText: "Titre",
                      labelStyle: GoogleFonts.poppins(
                        color: _isTitreValid ? Colors.grey[600] : Colors.red,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: _isTitreValid ? Colors.grey[300]! : Colors.red,
                        ),
                      ),
                      filled: true,
                      fillColor: Colors.grey[100],
                      errorText: _isTitreValid ? null : "Le titre est requis",
                    ),
                    onChanged: (value) {
                      if (_isTitreValid == false && value.isNotEmpty) {
                        setState(() => _isTitreValid = true);
                      }
                    },
                  ),
                  const SizedBox(height: 16),

                  // Barre d'outils
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: List.generate(_couleursDisponibles.length, (index) {
                              return GestureDetector(
                                onTap: () => setState(() => _selectedColor = _couleursDisponibles[index]),
                                child: Container(
                                  margin: const EdgeInsets.only(right: 6),
                                  padding: const EdgeInsets.all(2),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: _selectedColor == _couleursDisponibles[index] ? _selectedColor : Colors.transparent,
                                      width: 2,
                                    ),
                                  ),
                                  child: CircleAvatar(
                                    radius: 12,
                                    backgroundColor: _couleursDisponibles[index],
                                    child: _selectedColor == _couleursDisponibles[index]
                                        ? const Icon(Icons.check, color: Colors.white, size: 12)
                                        : null,
                                  ),
                                ),
                              );
                            }),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 4,
                          runSpacing: 4,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                              child: DropdownButton<double>(
                                value: _taillePolice,
                                items: _taillesPolice.map((double taille) {
                                  return DropdownMenuItem<double>(
                                    value: taille, 
                                    child: Text('$taille', style: GoogleFonts.poppins(fontSize: 12))
                                  );
                                }).toList(),
                                onChanged: (double? newValue) => setState(() => _taillePolice = newValue ?? 14),
                                underline: const SizedBox(),
                                icon: const Icon(Icons.arrow_drop_down, size: 18),
                              ),
                            ),
                            _buildStyleButton(
                              icon: Icons.format_bold,
                              isActive: _isBold,
                              onTap: () => setState(() => _isBold = !_isBold),
                            ),
                            _buildStyleButton(
                              icon: Icons.format_italic,
                              isActive: _isItalic,
                              onTap: () => setState(() => _isItalic = !_isItalic),
                            ),
                            _buildStyleButton(
                              icon: Icons.format_underline,
                              isActive: _isUnderline,
                              onTap: () => setState(() => _isUnderline = !_isUnderline),
                            ),
                            ...List.generate(_alignements.length, (index) {
                              return _buildStyleButton(
                                icon: _iconesAlignement[index],
                                isActive: _selectedAlign == _alignements[index],
                                onTap: () => setState(() => _selectedAlign = _alignements[index]),
                              );
                            }),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Contenu
                  TextField(
                    controller: _contenuController,
                    style: GoogleFonts.poppins(
                      fontSize: _taillePolice,
                      color: _selectedColor,
                      fontWeight: fontWeight,
                      fontStyle: fontStyle,
                      decoration: decoration,
                    ),
                    textAlign: _selectedAlign,
                    maxLines: 6,
                    decoration: InputDecoration(
                      labelText: "Contenu",
                      labelStyle: GoogleFonts.poppins(fontSize: 12),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      filled: true,
                      fillColor: Colors.grey[100],
                    ),
                    onChanged: (value) {
                      if (_isContentOrFileValid == false && 
                          (value.isNotEmpty || _selectedImage != null || _joinedFiles.isNotEmpty)) {
                        setState(() => _isContentOrFileValid = true);
                      }
                    },
                  ),
                  const SizedBox(height: 16),

                  // Section fichiers joints
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _isContentOrFileValid && _joinedFiles.isEmpty && _contenuController.text.isEmpty && _selectedImage == null
                            ? const Color(0xFF50A5D5)
                            : Colors.grey[300]!,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Fichiers joints",
                              style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14),
                            ),
                            ElevatedButton.icon(
                              onPressed: _pickerFile,
                              icon: const Icon(Icons.attach_file, size: 14),
                              label: Text("Joindre", style: GoogleFonts.poppins(fontSize: 12)),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF50A5D5),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              ),
                            ),
                          ],
                        ),
                        if (_joinedFiles.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          ...List.generate(_joinedFiles.length, (index) {
                            final file = _joinedFiles[index];
                            return Container(
                              margin: const EdgeInsets.only(bottom: 6),
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: Colors.grey[200]!),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.insert_drive_file, size: 16, color: Color(0xFF4CAF86)),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          file.name,
                                          style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w500),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        Text(
                                          _formatFileSize(file.size),
                                          style: GoogleFonts.poppins(fontSize: 9, color: Colors.grey[600]),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.close, size: 14, color: Color(0xFF50A5D5)),
                                    onPressed: () => _removeFile(index),
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                  ),
                                ],
                              ),
                            );
                          }),
                        ],
                        if (_joinedFiles.isEmpty && _contenuController.text.isEmpty && _selectedImage == null && !_isContentOrFileValid)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              "Ajoutez du contenu, une image ou des fichiers",
                              style: GoogleFonts.poppins(fontSize: 11, color: Colors.red),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),

                  // Bouton Publier
                  Center(
                    child: ElevatedButton(
                      onPressed: _publier,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF50A5D5),
                        foregroundColor: Colors.white,
                        minimumSize: const Size(200, 45),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                      ),
                      child: Text(
                        "Publier",
                        style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
    );
  }

  Widget _buildStyleButton({
    required IconData icon,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isActive ? const Color(0xFF50A5D5).withOpacity(0.1) : Colors.transparent,
        borderRadius: BorderRadius.circular(20),
      ),
      child: IconButton(
        onPressed: onTap,
        icon: Icon(icon, size: 16, color: isActive ? const Color(0xFF50A5D5) : Colors.grey[600]),
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(maxWidth: 32, maxHeight: 32),
      ),
    );
  }
}