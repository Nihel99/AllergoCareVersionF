import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/produit.dart';
import '../../models/commentaire.dart';
import '../../services/magasin_service.dart';
import '../../widgets/language_picker.dart';

class ProduitDetailScreen extends StatefulWidget {
  final Produit produit;
  final String utilisateurId;
  final String utilisateurNom;
  final List<String> allergiesUtilisateur; 

  const ProduitDetailScreen({
    super.key,
    required this.produit,
    required this.utilisateurId,
    required this.utilisateurNom,
    this.allergiesUtilisateur = const [],
  });

  @override
  State<ProduitDetailScreen> createState() => _ProduitDetailScreenState();
}

class _ProduitDetailScreenState extends State<ProduitDetailScreen> {
  final MagasinService _magasinService = MagasinService();
  final TextEditingController _commentController = TextEditingController();

  List<Commentaire> _commentaires = [];
  bool _isLoading = false;
  bool _isCommenting = false;
  bool _isOrdering = false;

  @override
  void initState() {
    super.initState();
    _chargerCommentaires();
  }

  Future<void> _chargerCommentaires() async {
    setState(() => _isLoading = true);
    try {
      final commentaires = await _magasinService.getCommentairesProduit(widget.produit.id);
      if (mounted) {
        setState(() {
          _commentaires = commentaires;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _rafraichirProduit() async {
    try {
      final produitMisAJour = await _magasinService.getProduitById(widget.produit.id);
      if (produitMisAJour != null && mounted) {
        // Note: Nous ne pouvons pas modifier widget.produit directement,
        // mais cela aidera pour les affichages futurs
        debugPrint("Produit rafraîchi - Commentaires: ${produitMisAJour.commentaires}");
      }
    } catch (e) {
      debugPrint("Erreur rafraîchissement produit: $e");
    }
  }

  Future<void> _passerCommande() async {
  setState(() => _isOrdering = true);
  try {
    // CORRECTION : Ajoutez les deux arguments ici
    final success = await _magasinService.creerCommande(
      widget.produit.id,         // Argument 1 : ID du produit
      widget.produit.magasinId,  // Argument 2 : ID du magasin
    );

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Commande enregistrée avec succès !", 
            style: GoogleFonts.poppins()),
          backgroundColor: const Color(0xFF4CAF86),
        ),
      );
    }
  } catch (e) {
    debugPrint("Erreur commande: $e");
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Erreur lors de la commande"), backgroundColor: Colors.red),
      );
    }
  } finally {
    if (mounted) setState(() => _isOrdering = false);
  }
}
  Future<void> _ajouterCommentaire() async {
    if (_commentController.text.trim().isEmpty) return;

    setState(() => _isCommenting = true);
    try {
      final success = await _magasinService.ajouterCommentaire(
        widget.produit.id,
        widget.produit.magasinId,
        widget.utilisateurId,
        widget.utilisateurNom,
        widget.produit.nom,
        _commentController.text.trim(),
      );

      if (success) {
        _commentController.clear();
        // Recharger les commentaires depuis le serveur pour s'assurer qu'ils sont bien sauvegardés
        await _chargerCommentaires();
        // Rafraîchir les détails du produit pour mettre à jour le compteur
        await _rafraichirProduit();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Commentaire ajouté avec succès", style: GoogleFonts.poppins()),
              backgroundColor: const Color(0xFF4CAF86),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Erreur lors de l'ajout du commentaire", style: GoogleFonts.poppins()),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    } catch (e) {
      debugPrint("Erreur ajout commentaire: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Erreur lors de l'ajout du commentaire", style: GoogleFonts.poppins()),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isCommenting = false);
    }
  }

  Future<void> _repondreCommentaire(Commentaire commentaire) async {
    final TextEditingController replyController = TextEditingController();

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          "Répondre à ${commentaire.utilisateurNom}",
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        content: TextField(
          controller: replyController,
          maxLines: 4,
          decoration: InputDecoration(
            hintText: "Écrire votre réponse...",
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Annuler", style: GoogleFonts.poppins()),
          ),
          ElevatedButton(
            onPressed: () async {
              final message = replyController.text.trim();
              if (message.isEmpty) return;

              final success = await _magasinService.repondreCommentaire(
                widget.produit.id,
                commentaire.id,
                message,
                widget.utilisateurId,
                widget.utilisateurNom,
              );

              if (!mounted) return;
              if (success) {
                Navigator.pop(context);
                await _chargerCommentaires();
                await _rafraichirProduit();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text("Réponse envoyée", style: GoogleFonts.poppins()),
                    backgroundColor: const Color(0xFF4CAF86),
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text("Impossible d'envoyer la réponse", style: GoogleFonts.poppins()),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4CAF86)),
            child: Text("Envoyer", style: GoogleFonts.poppins()),
          ),
        ],
      ),
    );
  }

  Future<void> _modifierCommentaire(Commentaire commentaire) async {
    final TextEditingController editController = TextEditingController(text: commentaire.message);

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Modifier le commentaire", style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        content: TextField(
          controller: editController,
          maxLines: 3,
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            hintText: "Votre nouveau commentaire...",
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Annuler", style: GoogleFonts.poppins()),
          ),
          ElevatedButton(
            onPressed: () async {
              if (editController.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text("Le commentaire ne peut pas être vide", style: GoogleFonts.poppins()),
                    backgroundColor: Colors.orange,
                  ),
                );
                return;
              }

              Navigator.pop(context);
              
              try {
                final success = await _magasinService.modifierCommentaireUtilisateur(
                  widget.produit.id,
                  commentaire.id,
                  editController.text.trim(),
                );

                if (success) {
                  await _chargerCommentaires();
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text("Commentaire modifié avec succès", style: GoogleFonts.poppins()),
                        backgroundColor: const Color(0xFF4CAF86),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                } else {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text("Erreur lors de la modification", style: GoogleFonts.poppins()),
                        backgroundColor: Colors.red,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text("Erreur: $e", style: GoogleFonts.poppins()),
                      backgroundColor: Colors.red,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4CAF86)),
            child: Text("Modifier", style: GoogleFonts.poppins(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _supprimerCommentaire(Commentaire commentaire) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Confirmation", style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        content: Text("Êtes-vous sûr de vouloir supprimer ce commentaire ?", style: GoogleFonts.poppins()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text("Annuler", style: GoogleFonts.poppins()),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text("Supprimer", style: GoogleFonts.poppins(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        final success = await _magasinService.supprimerCommentaireUtilisateur(
          widget.produit.id,
          commentaire.id,
        );

        if (success) {
          await _chargerCommentaires();
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text("Commentaire supprimé", style: GoogleFonts.poppins()),
                backgroundColor: const Color(0xFF4CAF86),
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text("Erreur lors de la suppression", style: GoogleFonts.poppins()),
                backgroundColor: Colors.red,
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Erreur: $e", style: GoogleFonts.poppins()),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    }
  }

  bool _contientAllergene() {
    return widget.produit.categories?.any((cat) => 
      widget.allergiesUtilisateur.contains(cat)) ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(widget.produit.nom, 
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: Colors.white)),
        backgroundColor: const Color(0xFF4CAF86),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: const [LanguagePicker()],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _isOrdering ? null : _passerCommande,
        backgroundColor: const Color(0xFF2E7D32),
        icon: _isOrdering 
          ? const SizedBox(width: 20, height: 20, 
              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
          : const Icon(Icons.shopping_basket_rounded, color: Colors.white),
        label: Text("Commander", 
          style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Container(
                  height: 300,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    image: widget.produit.photoUrl != null
                        ? DecorationImage(
                            image: NetworkImage(widget.produit.photoUrl!), 
                            fit: BoxFit.cover)
                        : null,
                  ),
                  child: widget.produit.photoUrl == null 
                    ? const Icon(Icons.fastfood, size: 100, color: Colors.grey) 
                    : null,
                ),
                if (_contientAllergene())
                  Positioned(
                    top: 20,
                    right: 20,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.red, 
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 4)]
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.warning_amber_rounded, color: Colors.white, size: 20),
                          const SizedBox(width: 8),
                          Text("ALLERGÈNE DÉTECTÉ", 
                            style: GoogleFonts.poppins(color: Colors.white, 
                            fontWeight: FontWeight.bold, fontSize: 12)),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(widget.produit.nom, 
                          style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.bold)),
                      ),
                      Text("${widget.produit.prix.toStringAsFixed(2)} DT", 
                        style: GoogleFonts.poppins(fontSize: 22, 
                        fontWeight: FontWeight.bold, color: const Color(0xFF4CAF86))),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(widget.produit.description, 
                    style: GoogleFonts.poppins(fontSize: 15, color: Colors.grey[600])),
                  const Divider(height: 40),
                  
                  _buildSectionTitle("Ingrédients"),
                  const SizedBox(height: 10),
                  _buildChips(widget.produit.ingredients ?? []),
                  
                  const SizedBox(height: 25),
                  _buildSectionTitle("Alertes de Sécurité"),
                  const SizedBox(height: 10),
                  _buildChips(widget.produit.categories ?? [], isAlert: true),
                  
                  const Divider(height: 40),
                  _buildCommentSection(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title, 
      style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold));
  }

  Widget _buildChips(List<String> items, {bool isAlert = false}) {
    if (items.isEmpty) return Text("Aucun détail spécifié", 
      style: GoogleFonts.poppins(color: Colors.grey, fontStyle: FontStyle.italic));
    
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: items.map((item) {
        bool estDangereux = widget.allergiesUtilisateur.contains(item);
        return Chip(
          label: Text(item),
          backgroundColor: estDangereux ? Colors.red.withOpacity(0.15) : Colors.grey[100],
          side: BorderSide(color: estDangereux ? Colors.red : Colors.transparent),
          labelStyle: GoogleFonts.poppins(
            color: estDangereux ? Colors.red : Colors.black87,
            fontWeight: estDangereux ? FontWeight.bold : FontWeight.normal,
            fontSize: 13,
          ),
        );
      }).toList(),
    );
  }

  Widget _buildCommentSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("Commentaires (${_commentaires.length})"),
        const SizedBox(height: 15),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _commentController,
                decoration: InputDecoration(
                  hintText: "Votre question ou avis...",
                  hintStyle: GoogleFonts.poppins(fontSize: 14),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                ),
              ),
            ),
            const SizedBox(width: 10),
            IconButton(
              onPressed: _isCommenting ? null : _ajouterCommentaire,
              icon: _isCommenting 
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.send, color: Color(0xFF4CAF86)),
            ),
          ],
        ),
        const SizedBox(height: 20),
        _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _commentaires.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Text(
                    "Aucun commentaire pour ce produit pour le moment.",
                    style: GoogleFonts.poppins(color: Colors.grey[600]),
                  ),
                )
              : ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _commentaires.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final commentaire = _commentaires[index];
                    return Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                commentaire.utilisateurNom,
                                style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 13),
                              ),
                              // Boutons d'action si c'est le commentaire de l'utilisateur
                              if (commentaire.utilisateurNom == widget.utilisateurNom)
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      onPressed: () => _modifierCommentaire(commentaire),
                                      icon: const Icon(Icons.edit, size: 16, color: Color(0xFF4CAF86)),
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(),
                                      tooltip: "Modifier",
                                    ),
                                    IconButton(
                                      onPressed: () => _supprimerCommentaire(commentaire),
                                      icon: const Icon(Icons.delete, size: 16, color: Colors.red),
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(),
                                      tooltip: "Supprimer",
                                    ),
                                  ],
                                ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            commentaire.message,
                            style: GoogleFonts.poppins(fontSize: 14),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              if (commentaire.reponse != null && commentaire.reponse!.trim().isNotEmpty && (commentaire.reponseUtilisateur == null || commentaire.reponseUtilisateur!.trim().isEmpty))
                                TextButton.icon(
                                  onPressed: () => _repondreCommentaire(commentaire),
                                  icon: const Icon(Icons.reply_all, size: 16, color: Color(0xFF4CAF86)),
                                  label: Text(
                                    "Répondre à la réponse",
                                    style: GoogleFonts.poppins(
                                      color: const Color(0xFF4CAF86),
                                      fontSize: 12,
                                    ),
                                  ),
                                  style: TextButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    minimumSize: Size.zero,
                                  ),
                                ),
                            ],
                          ),
                          if (commentaire.reponse != null && commentaire.reponse!.trim().isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFF4CAF86).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                                border: const Border(left: BorderSide(color: Color(0xFF4CAF86), width: 3)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Réponse du magasin",
                                    style: GoogleFonts.poppins(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                      color: const Color(0xFF4CAF86),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    commentaire.reponse!,
                                    style: GoogleFonts.poppins(fontSize: 13),
                                  ),
                                  if (commentaire.dateReponse != null)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 6),
                                      child: Text(
                                        "Répondu ${_formatDate(commentaire.dateReponse!)}",
                                        style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey[600]),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                          if (commentaire.reponse != null && commentaire.reponse!.trim().isNotEmpty && (commentaire.reponseUtilisateur == null || commentaire.reponseUtilisateur!.trim().isEmpty))
                            Padding(
                              padding: const EdgeInsets.only(top: 10),
                              child: TextButton.icon(
                                onPressed: () => _repondreCommentaire(commentaire),
                                icon: const Icon(Icons.reply_all, size: 16, color: Color(0xFF4CAF86)),
                                label: Text(
                                  "Répondre à la réponse",
                                  style: GoogleFonts.poppins(
                                    color: const Color(0xFF4CAF86),
                                    fontSize: 12,
                                  ),
                                ),
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  minimumSize: Size.zero,
                                ),
                              ),
                            ),
                          if (commentaire.reponseUtilisateur != null && commentaire.reponseUtilisateur!.trim().isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.grey[200]!),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          commentaire.reponseUtilisateurAuteur ?? 'Vous',
                                          style: GoogleFonts.poppins(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12,
                                            color: Colors.black87,
                                          ),
                                        ),
                                      ),
                                      // Boutons d'action pour la réponse utilisateur (si c'est la sienne)
                                      if (commentaire.reponseUtilisateurAuteur == widget.utilisateurNom) ...[
                                        IconButton(
                                          onPressed: () => _modifierReponseUtilisateur(commentaire),
                                          icon: const Icon(Icons.edit, size: 16),
                                          color: const Color(0xFF4CAF86),
                                          padding: EdgeInsets.zero,
                                          constraints: const BoxConstraints(),
                                        ),
                                        IconButton(
                                          onPressed: () => _supprimerReponseUtilisateur(commentaire),
                                          icon: const Icon(Icons.delete, size: 16),
                                          color: Colors.red,
                                          padding: EdgeInsets.zero,
                                          constraints: const BoxConstraints(),
                                        ),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    commentaire.reponseUtilisateur!,
                                    style: GoogleFonts.poppins(fontSize: 13),
                                  ),
                                  if (commentaire.dateReponseUtilisateur != null)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 6),
                                      child: Text(
                                        "Répondu ${_formatDate(commentaire.dateReponseUtilisateur!)}",
                                        style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey[600]),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
      ],
    );
  }

  // Méthode pour modifier une réponse utilisateur
  Future<void> _modifierReponseUtilisateur(Commentaire commentaire) async {
    final TextEditingController controller = TextEditingController(text: commentaire.reponseUtilisateur);
    
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text("Modifier votre réponse", style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: "Votre réponse...",
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Annuler", style: GoogleFonts.poppins()),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4CAF86),
              foregroundColor: Colors.white,
            ),
            child: Text("Modifier", style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );

    if (result != null && result.isNotEmpty && result != commentaire.reponseUtilisateur) {
      final success = await _magasinService.modifierReponseUtilisateur(
        widget.produit.id, 
        commentaire.id, 
        result, 
        widget.utilisateurNom
      );
      
      if (success && mounted) {
        _chargerCommentaires();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Réponse modifiée avec succès", style: GoogleFonts.poppins()),
            backgroundColor: const Color(0xFF4CAF86),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  // Méthode pour supprimer une réponse utilisateur
  Future<void> _supprimerReponseUtilisateur(Commentaire commentaire) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.orange[700], size: 24),
            const SizedBox(width: 8),
            Text("Confirmation", style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
          ],
        ),
        content: Text("Supprimer votre réponse ?", style: GoogleFonts.poppins()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text("Annuler", style: GoogleFonts.poppins()),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red[700]),
            child: Text("Supprimer", style: GoogleFonts.poppins(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final success = await _magasinService.supprimerReponseUtilisateur(
        widget.produit.id, 
        commentaire.id
      );
      
      if (success && mounted) {
        _chargerCommentaires();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Réponse supprimée avec succès", style: GoogleFonts.poppins()),
            backgroundColor: const Color(0xFF4CAF86),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 1) {
      return '${difference.inDays} jours';
    } else if (difference.inDays == 1) {
      return 'hier';
    } else if (difference.inHours > 1) {
      return '${difference.inHours} heures';
    } else if (difference.inHours == 1) {
      return 'il y a 1 heure';
    } else if (difference.inMinutes > 1) {
      return '${difference.inMinutes} minutes';
    } else {
      return 'à l\'instant';
    }
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }
}