import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../../models/produit.dart';
import '../../services/magasin_service.dart';
import '../../models/allergie.dart';

class ModifierProduitScreen extends StatefulWidget {
  final Produit produit;
  final String magasinId;
  const ModifierProduitScreen({
    super.key, 
    required this.produit,
    required this.magasinId
  });

  @override
  State<ModifierProduitScreen> createState() => _ModifierProduitScreenState();
}

class _ModifierProduitScreenState extends State<ModifierProduitScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _prixController = TextEditingController();
  final _ingredientsController = TextEditingController();
  
  List<String> _ingredientsList = [];
  
  File? _imageFile;
  Uint8List? _webImageBytes;
  String? _webImageName;
  String? _existingPhotoUrl;
  
  List<String> _categoriesSelectionnees = [];
  bool _isLoading = false;

  final MagasinService _magasinService = MagasinService();
  
  final List<Map<String, dynamic>> _categoriesDisponibles = Allergie.allergiesListe
      .map((allergie) => ({
            'nom': 'Sans ${allergie.nom.toLowerCase()}',
            'icone': allergie.icone,
            'categorie': allergie.categorie,
          }))
      .toList()
    ..addAll([
      {'nom': 'Bio', 'icone': '🌱', 'categorie': 'Label'},
      {'nom': 'Sans additifs', 'icone': '🧪', 'categorie': 'Label'},
    ]);

  @override
  void initState() {
    super.initState();
    _initialiserDonnees();
  }

  void _initialiserDonnees() {
    _nomController.text = widget.produit.nom;
    _descriptionController.text = widget.produit.description;
    _prixController.text = widget.produit.prix.toString();
    _categoriesSelectionnees = List.from(widget.produit.categories);
    _existingPhotoUrl = widget.produit.photoUrl;
    _ingredientsList = List.from(widget.produit.ingredients);
  }

  @override
  void dispose() {
    _nomController.dispose();
    _descriptionController.dispose();
    _prixController.dispose();
    _ingredientsController.dispose();
    super.dispose();
  }

  void _ajouterIngredient() {
    if (_ingredientsController.text.trim().isNotEmpty) {
      setState(() {
        _ingredientsList.add(_ingredientsController.text.trim());
        _ingredientsController.clear();
      });
    }
  }

  void _supprimerIngredient(int index) {
    setState(() {
      _ingredientsList.removeAt(index);
    });
  }

  Future<void> _choisirImage() async {
    try {
      final picker = ImagePicker();
      final XFile? pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      
      if (pickedFile != null) {
        if (kIsWeb) {
          final bytes = await pickedFile.readAsBytes();
          setState(() {
            _webImageBytes = bytes;
            _webImageName = pickedFile.name;
            _imageFile = null;
          });
        } else {
          setState(() {
            _imageFile = File(pickedFile.path);
            _webImageBytes = null;
            _webImageName = null;
          });
        }
        _showMessage("🖼️ Image sélectionnée", const Color(0xFF4CAF86));
      }
    } catch (e) {
      _showMessage("❌ Erreur lors de la sélection", Colors.red);
    }
  }

  void _supprimerImage() {
    setState(() {
      _imageFile = null;
      _webImageBytes = null;
      _webImageName = null;
      _existingPhotoUrl = null;
    });
  }

  void _ajouterCategorie(String categorie) {
    if (!_categoriesSelectionnees.contains(categorie)) {
      setState(() {
        _categoriesSelectionnees.add(categorie);
      });
    }
  }

  void _retirerCategorie(String categorie) {
    setState(() {
      _categoriesSelectionnees.remove(categorie);
    });
  }

  Map<String, List<Map<String, dynamic>>> get _categoriesParGroupe {
    final Map<String, List<Map<String, dynamic>>> grouped = {};
    for (var cat in _categoriesDisponibles) {
      final groupe = cat['categorie'] as String;
      if (!grouped.containsKey(groupe)) {
        grouped[groupe] = [];
      }
      grouped[groupe]!.add(cat);
    }
    return grouped;
  }

  Future<void> _soumettre() async {
    if (!_formKey.currentState!.validate()) return;
    
    if (_categoriesSelectionnees.isEmpty) {
      _showMessage("Sélectionnez au moins une catégorie", Colors.orange);
      return;
    }

    setState(() => _isLoading = true);

    try {
      Map<String, dynamic>? resultat;
      
      if (kIsWeb) {
        resultat = await _magasinService.modifierProduitWeb(
          produitId: widget.produit.id,
          nom: _nomController.text.trim(),
          description: _descriptionController.text.trim(),
          ingredients: _ingredientsList,
          prix: double.parse(_prixController.text.trim()),
          categories: _categoriesSelectionnees,
          magasinId: widget.magasinId,
          imageBytes: _webImageBytes,
          imageName: _webImageName,
        );
      } else {
        resultat = await _magasinService.modifierProduit(
          produitId: widget.produit.id,
          nom: _nomController.text.trim(),
          description: _descriptionController.text.trim(),
          ingredients: _ingredientsList,
          prix: double.parse(_prixController.text.trim()),
          categories: _categoriesSelectionnees,
          magasinId: widget.magasinId,
          photo: _imageFile,
        );
      }

      setState(() => _isLoading = false);

      if (resultat != null && resultat['success'] == true) {
        _showMessage("✅ Produit modifié !", const Color(0xFF4CAF86));
        Navigator.pop(context, true);
      } else {
        _showMessage(resultat?['message'] ?? "❌ Erreur", Colors.red);
      }
    } catch (e) {
      setState(() => _isLoading = false);
      _showMessage("❌ Erreur: $e", Colors.red);
    }
  }

  void _showMessage(String message, Color bgColor) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.poppins()),
        backgroundColor: bgColor,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          "Modifier le produit",
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF4CAF86),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator(color: Color(0xFF4CAF86)))
        : SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildPhotoSection(),
                  const SizedBox(height: 25),
                  _buildTextField(
                    controller: _nomController,
                    label: "Nom du produit",
                    validator: (v) => v?.isEmpty ?? true ? "Le nom est requis" : null,
                  ),
                  const SizedBox(height: 20),
                  _buildTextField(
                    controller: _prixController,
                    label: "Prix (TND)",
                    keyboardType: TextInputType.number,
                    hint: "0.000",
                    prefix: "TND ",
                    validator: (v) {
                      if (v?.isEmpty ?? true) return "Le prix est requis";
                      final prix = double.tryParse(v!);
                      if (prix == null) return "Prix invalide";
                      if (prix <= 0) return "Le prix doit être positif";
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  _buildIngredientsSection(),
                  const SizedBox(height: 20),
                  _buildCategoriesSection(),
                  const SizedBox(height: 20),
                  _buildTextField(
                    controller: _descriptionController,
                    label: "Description",
                    maxLines: 4,
                    hint: "Décrivez votre produit...",
                    validator: (v) => v?.isEmpty ?? true ? "La description est requise" : null,
                  ),
                  const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      onPressed: _soumettre,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4CAF86),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      child: Text(
                        "Enregistrer les modifications",
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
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

  Widget _buildPhotoSection() {
    bool hasNewImage = (kIsWeb && _webImageBytes != null) || (!kIsWeb && _imageFile != null);
    bool hasExistingImage = _existingPhotoUrl != null && _existingPhotoUrl!.isNotEmpty;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Photo du produit",
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            if (hasNewImage || hasExistingImage)
              TextButton.icon(
                onPressed: _supprimerImage,
                icon: const Icon(Icons.delete_outline, size: 16, color: Colors.red),
                label: Text(
                  "Supprimer",
                  style: GoogleFonts.poppins(color: Colors.red, fontSize: 12),
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        GestureDetector(
          onTap: _showImageSourceDialog,
          child: Container(
            width: double.infinity,
            height: 200,
            decoration: BoxDecoration(
              color: const Color(0xFFF8F9FA),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: (hasNewImage || hasExistingImage) ? const Color(0xFF4CAF86) : Colors.grey[200]!,
                width: (hasNewImage || hasExistingImage) ? 2 : 1,
              ),
            ),
            child: _buildImagePreview(),
          ),
        ),
      ],
    );
  }

  Widget _buildImagePreview() {
    bool hasNewImage = (kIsWeb && _webImageBytes != null) || (!kIsWeb && _imageFile != null);
    bool hasExistingImage = _existingPhotoUrl != null && _existingPhotoUrl!.isNotEmpty;
    
    if (hasNewImage) {
      if (kIsWeb) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(15),
          child: Image.memory(
            _webImageBytes!,
            fit: BoxFit.cover,
          ),
        );
      } else {
        return ClipRRect(
          borderRadius: BorderRadius.circular(15),
          child: Image.file(
            _imageFile!,
            fit: BoxFit.cover,
          ),
        );
      }
    } else if (hasExistingImage) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: Image.network(
          _existingPhotoUrl!.startsWith('http')
              ? _existingPhotoUrl!
              : 'http://localhost:8000$_existingPhotoUrl',
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return _buildImagePlaceholder();
          },
        ),
      );
    }
    
    return _buildImagePlaceholder();
  }

  Widget _buildImagePlaceholder() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.add_photo_alternate_outlined,
          size: 50,
          color: Colors.grey[400],
        ),
        const SizedBox(height: 8),
        Text(
          "Touchez pour changer la photo",
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: Colors.grey[500],
          ),
        ),
      ],
    );
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library, color: Color(0xFF50A5D5)),
              title: Text("Choisir depuis la galerie", style: GoogleFonts.poppins()),
              onTap: () {
                Navigator.pop(context);
                _choisirImage();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    int? maxLines,
    TextInputType? keyboardType,
    String? hint,
    String? prefix,
    required String? Function(String?) validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.grey[700],
          ),
        ),
        const SizedBox(height: 5),
        TextFormField(
          controller: controller,
          style: GoogleFonts.poppins(fontSize: 15),
          maxLines: maxLines ?? 1,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: GoogleFonts.poppins(color: Colors.grey[400]),
            prefixText: prefix,
            filled: true,
            fillColor: const Color(0xFFF8F9FA),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(color: Color(0xFF4CAF86), width: 2),
            ),
          ),
          validator: validator,
        ),
      ],
    );
  }

  Widget _buildIngredientsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Ingrédients",
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.grey[700],
          ),
        ),
        const SizedBox(height: 5),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _ingredientsController,
                style: GoogleFonts.poppins(fontSize: 15),
                decoration: InputDecoration(
                  hintText: "Ajouter un ingrédient...",
                  hintStyle: GoogleFonts.poppins(color: Colors.grey[400]),
                  filled: true,
                  fillColor: const Color(0xFFF8F9FA),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: const BorderSide(color: Color(0xFF4CAF86), width: 2),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFF4CAF86),
                borderRadius: BorderRadius.circular(15),
              ),
              child: IconButton(
                icon: const Icon(Icons.add, color: Colors.white),
                onPressed: _ajouterIngredient,
              ),
            ),
          ],
        ),
        if (_ingredientsList.isNotEmpty) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(_ingredientsList.length, (index) {
              return Chip(
                label: Text(_ingredientsList[index]),
                labelStyle: GoogleFonts.poppins(color: Colors.white, fontSize: 12),
                backgroundColor: const Color(0xFF50A5D5),
                deleteIcon: const Icon(Icons.close, size: 16, color: Colors.white),
                onDeleted: () => _supprimerIngredient(index),
              );
            }),
          ),
        ],
      ],
    );
  }

  Widget _buildCategoriesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Catégories",
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.grey[700],
          ),
        ),
        const SizedBox(height: 5),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          decoration: BoxDecoration(
            color: const Color(0xFFF8F9FA),
            borderRadius: BorderRadius.circular(15),
          ),
          child: DropdownButtonFormField<String>(
            value: null,
            hint: Text("Sélectionnez une catégorie", style: GoogleFonts.poppins(color: Colors.grey[400])),
            items: _categoriesDisponibles.map<DropdownMenuItem<String>>((cat) {
              return DropdownMenuItem<String>(
                value: cat['nom'] as String,
                child: Text("${cat['icone']} ${cat['nom']}", style: GoogleFonts.poppins()),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) _ajouterCategorie(value);
            },
            decoration: const InputDecoration(border: InputBorder.none),
            icon: const Icon(Icons.arrow_drop_down, color: Color(0xFF4CAF86)),
          ),
        ),
        const SizedBox(height: 10),
        ..._categoriesParGroupe.entries.map((entry) {
          final categoriesInGroup = entry.value.where((cat) => 
            _categoriesSelectionnees.contains(cat['nom'])
          ).toList();
          
          if (categoriesInGroup.isEmpty) return const SizedBox();
          
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 8, bottom: 4),
                child: Text(
                  entry.key,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[600],
                  ),
                ),
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: categoriesInGroup.map((cat) {
                  return Chip(
                    label: Text("${cat['icone']} ${cat['nom']}"),
                    labelStyle: GoogleFonts.poppins(color: Colors.white, fontSize: 12),
                    backgroundColor: const Color(0xFF4CAF86),
                    deleteIcon: const Icon(Icons.close, size: 18, color: Colors.white),
                    onDeleted: () => _retirerCategorie(cat['nom']),
                  );
                }).toList(),
              ),
            ],
          );
        }),
      ],
    );
  }
}