import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../../services/post_service.dart';

class CreerRecetteScreen extends StatefulWidget {
  final String email;
  const CreerRecetteScreen({super.key, required this.email});

  @override
  State<CreerRecetteScreen> createState() => _CreerRecetteScreenState();
}

class _CreerRecetteScreenState extends State<CreerRecetteScreen> {
  final _titreCtrl = TextEditingController();
  XFile? _imageFile;
  final ImagePicker _picker = ImagePicker();
  bool _isPublishing = false;

  // Listes pour gérer les ingrédients et les étapes
  final List<Map<String, TextEditingController>> _ingredients = [
    {'quantite': TextEditingController(), 'nom': TextEditingController()},
    {'quantite': TextEditingController(), 'nom': TextEditingController()},
  ];

  final List<TextEditingController> _etapes = [
    TextEditingController(),
    TextEditingController(),
  ];

  @override
  void dispose() {
    _titreCtrl.dispose();
    for (var ing in _ingredients) {
      ing['quantite']?.dispose();
      ing['nom']?.dispose();
    }
    for (var etape in _etapes) {
      etape.dispose();
    }
    super.dispose();
  }

  // --- LOGIQUE ---

  Future<void> _pickImage() async {
    try {
      final XFile? selected = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (selected != null) {
        setState(() => _imageFile = selected);
      }
    } catch (e) {
      _showSnackBar("Erreur lors de la sélection de l'image", Colors.red);
    }
  }

  void _addIngredient() {
    setState(() => _ingredients.add({
      'quantite': TextEditingController(), 
      'nom': TextEditingController()
    }));
  }
  
  void _addEtape() {
    setState(() => _etapes.add(TextEditingController()));
  }

  void _removeIngredient(int index) {
    _ingredients[index]['quantite']?.dispose();
    _ingredients[index]['nom']?.dispose();
    setState(() => _ingredients.removeAt(index));
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _publier() async {
    // Validation
    if (_titreCtrl.text.trim().isEmpty) {
      _showSnackBar("Veuillez saisir un titre", Colors.orange);
      return;
    }
    
    if (_imageFile == null) {
      _showSnackBar("Veuillez ajouter une photo", Colors.orange);
      return;
    }

    final hasIngredients = _ingredients.any((i) => i['nom']!.text.isNotEmpty);
    if (!hasIngredients) {
      _showSnackBar("Ajoutez au moins un ingrédient", Colors.orange);
      return;
    }

    final hasEtapes = _etapes.any((e) => e.text.isNotEmpty);
    if (!hasEtapes) {
      _showSnackBar("Ajoutez au moins une étape", Colors.orange);
      return;
    }

    setState(() => _isPublishing = true);

    List<String> ingFinal = _ingredients
        .where((i) => i['nom']!.text.trim().isNotEmpty)
        .map((i) {
          final quantite = i['quantite']!.text.trim();
          final nom = i['nom']!.text.trim();
          return quantite.isNotEmpty ? "$quantite $nom" : nom;
        })
        .toList();

    List<String> etapesFinal = _etapes
        .where((e) => e.text.trim().isNotEmpty)
        .map((e) => e.text.trim())
        .toList();

    try {
      final result = await PostService.envoyerRecette(
        titre: _titreCtrl.text.trim(),
        email: widget.email,
        image: _imageFile!,
        ingredients: ingFinal,
        etapes: etapesFinal,
      );

      if (mounted) {
        if (result['success'] == true) {
          _showSnackBar("✅ Recette publiée avec succès !", Colors.green);
          Navigator.pop(context, true);
        } else {
          _showSnackBar(result['message'] ?? "❌ Erreur lors de la publication", Colors.red);
        }
      }
    } catch (e) {
      if (mounted) {
        _showSnackBar("❌ Erreur de connexion", Colors.red);
      }
    } finally {
      if (mounted) {
        setState(() => _isPublishing = false);
      }
    }
  }

  // --- DESIGN ---

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: const BackButton(color: Colors.black),
        title: const Text(
          "Nouvelle Recette", 
          style: TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: ElevatedButton(
              onPressed: _isPublishing ? null : _publier,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF03A9F4),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                minimumSize: const Size(80, 40),
              ),
              child: _isPublishing 
                ? const SizedBox(
                    width: 20, 
                    height: 20, 
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                  )
                : const Text(
                    "Publier", 
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
            ),
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader(Icons.edit_note, "Titre de la recette"),
            const SizedBox(height: 10),
            _buildTextField(_titreCtrl, "Ex: Tarte aux pommes maison"),
            const Padding(
              padding: EdgeInsets.only(top: 8, bottom: 25),
              child: Text(
                "Choisissez un titre accrocheur pour votre création culinaire.", 
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ),

            _buildSectionHeader(Icons.camera_alt_outlined, "Photo culinaire"),
            const SizedBox(height: 10),
            _buildImageZone(),
            const SizedBox(height: 30),

            _buildSectionHeaderWithAction(
              Icons.restaurant_menu, 
              "Ingrédients", 
              "Ajouter", 
              _addIngredient
            ),
            const SizedBox(height: 10),
            ..._ingredients.asMap().entries.map(
              (entry) => _buildIngredientRow(entry.key)
            ),
            const SizedBox(height: 30),

            _buildSectionHeaderWithAction(
              Icons.format_list_numbered, 
              "Étapes de préparation", 
              "Ajouter une étape", 
              _addEtape
            ),
            const SizedBox(height: 10),
            ..._etapes.asMap().entries.map(
              (entry) => _buildEtapeRow(entry.key)
            ),
            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }

  // --- COMPOSANTS DE STYLE ---

  Widget _buildSectionHeader(IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF03A9F4), size: 28),
        const SizedBox(width: 10),
        Text(
          title, 
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildSectionHeaderWithAction(
    IconData icon, 
    String title, 
    String actionLabel, 
    VoidCallback onAction
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildSectionHeader(icon, title),
        TextButton.icon(
          onPressed: onAction,
          icon: const Icon(Icons.add_circle_outline, size: 20, color: Color(0xFF03A9F4)),
          label: Text(
            actionLabel, 
            style: const TextStyle(color: Color(0xFF03A9F4), fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }

  Widget _buildTextField(TextEditingController ctrl, String hint) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: TextField(
        controller: ctrl,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.grey),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
        ),
      ),
    );
  }

  Widget _buildImageZone() {
    return GestureDetector(
      onTap: _pickImage,
      child: Container(
        height: 200,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.blue.withOpacity(0.1)),
        ),
        child: _imageFile == null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.cloud_upload_outlined, size: 50, color: Colors.blue),
                  const SizedBox(height: 10),
                  const Text(
                    "Cliquez pour télécharger une photo",
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              )
            : ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: kIsWeb 
                    ? Image.network(_imageFile!.path, fit: BoxFit.cover)
                    : Image.file(File(_imageFile!.path), fit: BoxFit.cover),
              ),
      ),
    );
  }

  Widget _buildIngredientRow(int index) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        children: [
          Expanded(
            flex: 2, 
            child: _buildTextField(_ingredients[index]['quantite']!, "Quantité"),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 5, 
            child: _buildTextField(_ingredients[index]['nom']!, "Ingrédient"),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.grey),
            onPressed: () => _removeIngredient(index),
          )
        ],
      ),
    );
  }

  Widget _buildEtapeRow(int index) {
    return Padding(
      padding: const EdgeInsets.only(top: 15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: const Color(0xFFE1F5FE),
            child: Text(
              "${index + 1}", 
              style: const TextStyle(
                color: Color(0xFF03A9F4), 
                fontSize: 12, 
                fontWeight: FontWeight.bold
              ),
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: _buildTextField(
              _etapes[index], 
              "Décrivez l'étape de préparation..."
            ),
          ),
        ],
      ),
    );
  }
}