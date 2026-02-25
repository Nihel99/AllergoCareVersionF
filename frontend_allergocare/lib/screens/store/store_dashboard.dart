import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/product_service.dart'; // Import du nouveau service

class StoreDashboard extends StatefulWidget {
  final String storeId; // On passe l'ID du magasin depuis le login
  const StoreDashboard({super.key, required this.storeId});

  @override
  State<StoreDashboard> createState() => _StoreDashboardState();
}

class _StoreDashboardState extends State<StoreDashboard> {
  final List<String> _categories = ['Sans Gluten', 'Sans Lactose', 'Sans Œufs', 'Vegan'];
  List<String> _selectedCategories = [];
  
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  bool _isPublishing = false;

  void _publishProduct() async {
    if (_nameController.text.isEmpty || _selectedCategories.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Veuillez remplir tous les champs")),
      );
      return;
    }

    setState(() => _isPublishing = true);

    // Appel au service ProductService
    bool success = await ProductService().uploadProduct(
      _nameController.text,
      _descController.text,
      _selectedCategories,
      widget.storeId,
    );

    setState(() => _isPublishing = false);

    if (success) {
      _nameController.clear();
      _descController.clear();
      setState(() => _selectedCategories = []);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Produit publié avec succès !"), backgroundColor: Colors.green),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Erreur lors de la publication"), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Ajouter un Produit"), backgroundColor: const Color(0xFF00C853)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: "Nom du produit", border: OutlineInputBorder()),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _descController,
              maxLines: 3,
              decoration: const InputDecoration(labelText: "Description", border: OutlineInputBorder()),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 8,
              children: _categories.map((cat) => FilterChip(
                label: Text(cat),
                selected: _selectedCategories.contains(cat),
                onSelected: (selected) {
                  setState(() {
                    selected ? _selectedCategories.add(cat) : _selectedCategories.remove(cat);
                  });
                },
              )).toList(),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: _isPublishing ? null : _publishProduct,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00C853),
                minimumSize: const Size(double.infinity, 50),
              ),
              child: _isPublishing 
                ? const CircularProgressIndicator(color: Colors.white) 
                : const Text("Publier le produit", style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}