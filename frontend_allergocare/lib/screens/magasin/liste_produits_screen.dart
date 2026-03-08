import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/produit.dart';
import '../../services/magasin_service.dart';
import 'ajouter_produit_screen.dart';

class ListeProduitsScreen extends StatefulWidget {
  final String magasinId;
  const ListeProduitsScreen({super.key, required this.magasinId});

  @override
  State<ListeProduitsScreen> createState() => _ListeProduitsScreenState();
}

class _ListeProduitsScreenState extends State<ListeProduitsScreen> {
  final MagasinService _magasinService = MagasinService();
  List<Produit> _produits = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _chargerProduits();
  }

  Future<void> _chargerProduits() async {
    setState(() => _isLoading = true);
    final produits = await _magasinService.getProduitsMagasin(widget.magasinId);
    if (mounted) {
      setState(() {
        _produits = produits;
        _isLoading = false;
      });
    }
  }

  Future<void> _supprimerProduit(String produitId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Confirmation", style: GoogleFonts.poppins()),
        content: Text("Voulez-vous vraiment supprimer ce produit ?", style: GoogleFonts.poppins()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text("Annuler", style: GoogleFonts.poppins()),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text("Supprimer", style: GoogleFonts.poppins(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final success = await _magasinService.supprimerProduit(produitId, widget.magasinId);
      if (success && mounted) {
        await _chargerProduits();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Produit supprimé")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Mes Produits",
          style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AjouterProduitScreen(magasinId: widget.magasinId),
                ),
              ).then((_) => _chargerProduits());
            },
          ),
        ],
      ),
      body: _isLoading
        ? const Center(child: CircularProgressIndicator())
        : _produits.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inventory_2_outlined, size: 80, color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  Text(
                    "Aucun produit",
                    style: GoogleFonts.poppins(fontSize: 18, color: Colors.grey),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Commencez par ajouter un produit",
                    style: GoogleFonts.poppins(color: Colors.grey),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _produits.length,
              itemBuilder: (context, index) {
                final produit = _produits[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(12),
                    leading: Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(10),
                        image: produit.photoUrl != null
                          ? DecorationImage(
                              image: NetworkImage(produit.photoUrl!),
                              fit: BoxFit.cover,
                            )
                          : null,
                      ),
                      child: produit.photoUrl == null
                        ? const Icon(Icons.image_outlined, color: Colors.grey)
                        : null,
                    ),
                    title: Text(
                      produit.nom,
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text(
                          produit.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600]),
                        ),
                        const SizedBox(height: 4),
                        Wrap(
                          spacing: 4,
                          children: produit.categories.map((cat) {
                            return Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFF4CAF86).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                cat,
                                style: GoogleFonts.poppins(fontSize: 10, color: const Color(0xFF4CAF86)),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: () => _supprimerProduit(produit.id),
                    ),
                  ),
                );
              },
            ),
    );
  }
}