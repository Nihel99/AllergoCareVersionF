import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/magasin_service.dart';
import '../../models/allergie.dart';

class AjouterProduitScreen extends StatefulWidget {
  final String magasinId;
  const AjouterProduitScreen({super.key, required this.magasinId});

  @override
  State<AjouterProduitScreen> createState() => _AjouterProduitScreenState();
}

class _AjouterProduitScreenState extends State<AjouterProduitScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _prixController = TextEditingController();
  
  File? _imageFile;
  final List<String> _categoriesSelectionnees = [];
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
  void dispose() {
    _nomController.dispose();
    _descriptionController.dispose();
    _prixController.dispose();
    super.dispose();
  }

  // Fonction pour choisir une image depuis la galerie UNIQUEMENT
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
        setState(() {
          _imageFile = File(pickedFile.path);
        });
        
        _showMessage("🖼️ Image sélectionnée avec succès !", const Color(0xFF4CAF86));
      }
    } catch (e) {
      print("Erreur galerie: $e");
      _showMessage("❌ Erreur lors de la sélection", Colors.red);
    }
  }

  // Afficher un menu de choix (uniquement galerie maintenant)
  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: [
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(
                      "Choisir une photo",
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF4CAF86),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Divider(),
                    // Option UNIQUEMENT galerie (supprimé caméra)
                    ListTile(
                      leading: const Icon(Icons.photo_library, color: Color(0xFF50A5D5)),
                      title: Text(
                        "Choisir depuis la galerie",
                        style: GoogleFonts.poppins(),
                      ),
                      onTap: () {
                        Navigator.pop(context);
                        _choisirImage();
                      },
                    ),
                    if (_imageFile != null) ...[
                      const Divider(),
                      ListTile(
                        leading: const Icon(Icons.delete, color: Colors.red),
                        title: Text(
                          "Supprimer la photo",
                          style: GoogleFonts.poppins(color: Colors.red),
                        ),
                        onTap: () {
                          setState(() => _imageFile = null);
                          Navigator.pop(context);
                        },
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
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
      _showMessage("Veuillez sélectionner au moins une catégorie", Colors.orange);
      return;
    }

    if (_imageFile == null) {
      _showMessage("Veuillez ajouter une photo du produit", Colors.orange);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final resultat = await _magasinService.ajouterProduit(
        nom: _nomController.text.trim(),
        description: _descriptionController.text.trim(),
        prix: double.parse(_prixController.text.trim()),
        categories: _categoriesSelectionnees,
        magasinId: widget.magasinId,
        photo: _imageFile,
      );

      setState(() => _isLoading = false);

      if (resultat != null && resultat['success'] == true) {
        _showMessage("✅ Produit ajouté avec succès !", const Color(0xFF4CAF86));
        Navigator.pop(context, true);
      } else {
        _showMessage(resultat?['message'] ?? "❌ Erreur lors de l'ajout", Colors.red);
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
          "Nouveau Produit",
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
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Section Photo (modifiée - sans caméra)
              _buildPhotoSection(),

              const SizedBox(height: 25),

              // Nom du produit
              _buildLabel("Nom du produit"),
              const SizedBox(height: 5),
              _buildTextField(
                controller: _nomController,
                validator: (v) => v?.isEmpty ?? true ? "Le nom est requis" : null,
              ),

              const SizedBox(height: 20),

              // Prix du produit
              _buildLabel("Prix (TND)"),
              const SizedBox(height: 5),
              _buildTextField(
                controller: _prixController,
                keyboardType: TextInputType.number,
                hint: "0.000",
                prefix: const Text("TND "),
                validator: (v) {
                  if (v?.isEmpty ?? true) return "Le prix est requis";
                  final prix = double.tryParse(v!);
                  if (prix == null) return "Prix invalide";
                  if (prix <= 0) return "Le prix doit être positif";
                  return null;
                },
              ),

              const SizedBox(height: 20),

              // Catégories
              _buildLabel("Catégories"),
              const SizedBox(height: 5),
              
              _buildCategoriesDropdown(),

              const SizedBox(height: 10),

              // Affichage des catégories sélectionnées
              ..._categoriesParGroupe.entries.map((entry) {
                final groupe = entry.key;
                final categories = entry.value;
                
                final hasSelectedInGroup = categories.any(
                  (cat) => _categoriesSelectionnees.contains(cat['nom'])
                );
                
                if (!hasSelectedInGroup) return const SizedBox.shrink();
                
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 8, bottom: 4),
                      child: Text(
                        groupe,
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
                      children: categories.where((cat) => 
                        _categoriesSelectionnees.contains(cat['nom'])
                      ).map((cat) {
                        return Chip(
                          label: Text("${cat['icone']} ${cat['nom']}"),
                          labelStyle: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                          backgroundColor: const Color(0xFF4CAF86),
                          deleteIcon: const Icon(Icons.close, size: 18, color: Colors.white),
                          onDeleted: () => _retirerCategorie(cat['nom'] as String),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                );
              }),

              const SizedBox(height: 20),

              // Description
              _buildLabel("Description"),
              const SizedBox(height: 5),
              _buildTextField(
                controller: _descriptionController,
                maxLines: 4,
                hint: "Décrivez votre produit (ingrédients, caractéristiques...)",
                validator: (v) => v?.isEmpty ?? true ? "La description est requise" : null,
              ),

              const SizedBox(height: 30),

              // Bouton Créer
              _buildSubmitButton(),
            ],
          ),
        ),
      ),
    );
  }
  Widget _buildPhotoSection() {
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
            if (_imageFile != null)
              TextButton.icon(
                onPressed: () => setState(() => _imageFile = null),
                icon: const Icon(Icons.delete_outline, size: 16, color: Colors.red),
                label: Text(
                  "Supprimer",
                  style: GoogleFonts.poppins(
                    color: Colors.red,
                    fontSize: 12,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        GestureDetector(
          onTap: _showImageSourceDialog,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFFF8F9FA),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: _imageFile == null ? Colors.grey[200]! : const Color(0xFF4CAF86),
                width: _imageFile == null ? 1 : 2,
              ),
            ),
            child: Column(
              children: [
                if (_imageFile != null)
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        height: 180,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          image: DecorationImage(
                            image: FileImage(_imageFile!),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 10,
                        right: 10,
                        child: Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFF4CAF86),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.2),
                                blurRadius: 5,
                              ),
                            ],
                          ),
                          child: IconButton(
                            icon: const Icon(Icons.edit, color: Colors.white),
                            onPressed: _showImageSourceDialog,
                          ),
                        ),
                      ),
                    ],
                  )
                else
                  Container(
                    height: 120,
                    width: 120,
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.image_outlined,
                          size: 40,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 5),
                        Text(
                          "Aucune photo",
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  ),
                
                const SizedBox(height: 15),
                
                ElevatedButton.icon(
                  onPressed: _showImageSourceDialog,
                  icon: const Icon(Icons.photo_library_outlined, size: 18),
                  label: Text(
                    _imageFile == null ? "Ajouter une photo" : "Changer la photo",
                    style: GoogleFonts.poppins(fontSize: 14),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4CAF86),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: Colors.grey[700],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    int? maxLines,
    TextInputType? keyboardType,
    Widget? prefix,
    String? hint,
    required String? Function(String?) validator,
  }) {
    return TextFormField(
      controller: controller,
      style: GoogleFonts.poppins(fontSize: 15),
      maxLines: maxLines ?? 1,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.poppins(color: Colors.grey[400]),
        prefix: prefix,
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
    );
  }

  Widget _buildCategoriesDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(15),
      ),
      child: DropdownButtonFormField<String>(
        value: null,
        hint: Text(
          "Sélectionnez une catégorie",
          style: GoogleFonts.poppins(color: Colors.grey[400]),
        ),
        items: _categoriesDisponibles.map<DropdownMenuItem<String>>((cat) {
          return DropdownMenuItem<String>(
            value: cat['nom'] as String,
            child: Text(
              "${cat['icone']} ${cat['nom']}",
              style: GoogleFonts.poppins(),
            ),
          );
        }).toList(),
        onChanged: (String? value) {
          if (value != null) {
            _ajouterCategorie(value);
          }
        },
        decoration: const InputDecoration(
          border: InputBorder.none,
        ),
        icon: const Icon(Icons.arrow_drop_down, color: Color(0xFF4CAF86)),
        dropdownColor: Colors.white,
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _soumettre,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF4CAF86),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          elevation: 0,
        ),
        child: _isLoading
          ? const CircularProgressIndicator(color: Colors.white)
          : Text(
              "Créer le produit",
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
      ),
    );
  }
}