import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../respensives/responsive.dart';
import '../../services/magasin_service.dart';
import '../../services/auth_service.dart';
import 'ajouter_produit_screen.dart';
import 'profil_magasin_screen.dart';
import 'modifier_produit_screen.dart';
import 'liste_produits_screen.dart';
import '../../widgets/stats_card.dart';
import '../../models/produit.dart';
import '../../models/commentaire.dart';
import '../../models/notification_magasin.dart';

class TableauBordMagasin extends StatefulWidget {
  final String email;
  final String magasinId;
  final String nomMagasin;
  final String? initialLogoUrl;
  
  const TableauBordMagasin({
    super.key, 
    required this.email,
    required this.magasinId,
    required this.nomMagasin,
    this.initialLogoUrl,
  });

  @override
  State<TableauBordMagasin> createState() => _TableauBordMagasinState();
}

class _TableauBordMagasinState extends State<TableauBordMagasin> {
  int _selectedIndex = 0;
  final MagasinService _magasinService = MagasinService();
  final AuthService _authService = AuthService();
  
  Map<String, dynamic>? _stats;
  List<Produit>? _produitsRecents;
  List<Produit>? _tousLesProduits;
  bool _isLoading = true;
  String? _logoUrl;
  int _produitsCount = 0;
  Produit? _meilleurProduit;
  List<NotificationMagasin> _notifications = [];
  int _notificationsNonLues = 0;
  List<Map<String, dynamic>>? _commandesMagasin;

  @override
  void initState() {
    super.initState();
    _logoUrl = widget.initialLogoUrl;
    _chargerDonnees();
    if (widget.initialLogoUrl == null) {
      _chargerLogo();
    }
  }

  bool _estCetteSemaine(DateTime date) {
    final now = DateTime.now();
    final debutSemaine = now.subtract(Duration(days: now.weekday - 1));
    final finSemaine = debutSemaine.add(const Duration(days: 6));
    return date.isAfter(debutSemaine.subtract(const Duration(days: 1))) && 
           date.isBefore(finSemaine.add(const Duration(days: 1)));
  }

  Future<void> _chargerDonnees() async {
    setState(() => _isLoading = true);
    
    final statsData = await _magasinService.getStatsMagasin(widget.magasinId);
    final produits = await _magasinService.getProduitsMagasin(widget.magasinId);
    final notificationsData = await _magasinService.getNotificationsMagasin();
    final notificationsNonLues = await _magasinService.compterNotificationsNonLues();
    final commandesMagasin = await _magasinService.getCommandesMagasin(widget.magasinId);
    
    if (mounted) {
      final produitsCetteSemaine = produits.where((p) => _estCetteSemaine(p.dateAjout)).toList();
      
      Produit? meilleurProduit;
      if (produits.isNotEmpty) {
        meilleurProduit = produits.reduce((a, b) => (a.likes ?? 0) > (b.likes ?? 0) ? a : b);
      }
      
      final notifications = notificationsData
          .map((n) => NotificationMagasin.fromJson(n))
          .toList();
      
      setState(() {
        _stats = statsData?['stats'];
        _produitsCount = produits.length;
        _tousLesProduits = produits;
        _produitsRecents = produitsCetteSemaine.take(3).toList();
        _meilleurProduit = meilleurProduit;
        _notifications = notifications;
        _notificationsNonLues = notificationsNonLues;
        _commandesMagasin = commandesMagasin;
        _isLoading = false;
      });
    }
  }

  Future<void> _rafraichirDonnees() async {
    await _chargerDonnees();
  }

  Future<void> _chargerLogo() async {
    final magasin = await _magasinService.getProfilMagasin(widget.magasinId);
    if (mounted && magasin != null) {
      setState(() => _logoUrl = magasin.logoUrl);
    }
  }

  Future<void> _deconnexion() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text("Déconnexion", style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        content: Text("Voulez-vous vraiment vous déconnecter ?", style: GoogleFonts.poppins()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text("Annuler", style: GoogleFonts.poppins()),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFBD85C),
              foregroundColor: Colors.black87,
            ),
            child: Text("Déconnexion", style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _authService.logout();
      if (mounted) Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
    }
  }

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
    if (index == 3) _ouvrirProfil();
  }

  void _ouvrirProfil() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProfilMagasinScreen(
          email: widget.email,
          magasinId: widget.magasinId,
          nomMagasin: widget.nomMagasin,
        ),
      ),
    ).then((logoModifie) {
      if (logoModifie == true) _chargerLogo();
      if (mounted) setState(() => _selectedIndex = 0);
    });
  }

  void _showAlerteSnackbar() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Page Alertes en développement", style: GoogleFonts.poppins()),
        backgroundColor: const Color(0xFF50A5D5),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _ouvrirListeProduits() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ListeProduitsScreen(
          magasinId: widget.magasinId,
        ),
      ),
    ).then((result) {
      if (result == 'supprime' || result == true) _chargerDonnees();
    });
  }

  void _modifierProduit(Produit produit) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ModifierProduitScreen(
          produit: produit,
          magasinId: widget.magasinId,
        ),
      ),
    ).then((modified) {
      if (modified == true) _chargerDonnees();
    });
  }

  // Méthode pour afficher et gérer les commentaires
  Future<void> _afficherCommentaires(Produit produit) async {
    // Récupérer les commentaires du produit
    final commentaires = await _magasinService.getCommentairesProduit(produit.id);
    
    if (!mounted) return;
    
    final textEditingController = TextEditingController();
    
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          return Container(
            height: MediaQuery.of(context).size.height * 0.8,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Column(
              children: [
                // Handle bar
                Container(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                // Header
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: const Color(0xFF4CAF86).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(Icons.comment_outlined, color: const Color(0xFF4CAF86), size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Commentaires",
                              style: GoogleFonts.poppins(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              produit.nom,
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                // Liste des commentaires
                Expanded(
                  child: commentaires.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.chat_bubble_outline, size: 60, color: Colors.grey[300]),
                              const SizedBox(height: 16),
                              Text(
                                "Aucun commentaire",
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  color: Colors.grey[500],
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                "Soyez le premier à commenter",
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: Colors.grey[400],
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: commentaires.length,
                          itemBuilder: (context, index) {
                            final commentaire = commentaires[index];
                            return _buildCommentaireCard(commentaire, produit);
                          },
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildCommentaireCard(Commentaire commentaire, Produit produit) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Commentaire principal
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: const Color(0xFF4CAF86).withOpacity(0.1),
                      child: Text(
                        commentaire.utilisateurNom[0].toUpperCase(),
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF4CAF86),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            commentaire.utilisateurNom,
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            _formatDate(commentaire.dateCreation),
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  commentaire.message,
                  style: GoogleFonts.poppins(fontSize: 13),
                ),
              ],
            ),
          ),
          
          // Réponse du magasin (si existe)
          ...[
            if (commentaire.reponse != null && commentaire.reponse!.isNotEmpty)
              Container(
              margin: const EdgeInsets.only(left: 40, top: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [const Color(0xFF4CAF86).withOpacity(0.05), const Color(0xFF50A5D5).withOpacity(0.05)],
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF4CAF86).withOpacity(0.2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: const Color(0xFF4CAF86),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Icon(Icons.store, color: Colors.white, size: 14),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          "Votre réponse",
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF4CAF86),
                          ),
                        ),
                      ),
                      // Boutons d'action pour la réponse du magasin
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            onPressed: () => _modifierReponseCommentaire(commentaire, produit),
                            icon: const Icon(Icons.edit, size: 16),
                            color: const Color(0xFF4CAF86),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                          IconButton(
                            onPressed: () => _supprimerReponseCommentaire(commentaire, produit),
                            icon: const Icon(Icons.delete, size: 16),
                            color: Colors.red,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    commentaire.reponse!,
                    style: GoogleFonts.poppins(fontSize: 12),
                  ),
                  if (commentaire.dateReponse != null)
                    Text(
                      _formatDate(commentaire.dateReponse!),
                      style: GoogleFonts.poppins(
                        fontSize: 9,
                        color: Colors.grey[400],
                      ),
                    ),
                ],
              ),
            ),

          // Réponse de l'utilisateur à la réponse du magasin (si existe)
          if (commentaire.reponseUtilisateur != null && commentaire.reponseUtilisateur!.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(left: 80, top: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue[200]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 12,
                        backgroundColor: Colors.blue[100],
                        child: Text(
                          (commentaire.reponseUtilisateurAuteur ?? commentaire.utilisateurNom)[0].toUpperCase(),
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue[700],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        "Réponse de ${commentaire.reponseUtilisateurAuteur ?? commentaire.utilisateurNom}",
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Colors.blue[700],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    commentaire.reponseUtilisateur!,
                    style: GoogleFonts.poppins(fontSize: 12),
                  ),
                  if (commentaire.dateReponseUtilisateur != null)
                    Text(
                      _formatDate(commentaire.dateReponseUtilisateur!),
                      style: GoogleFonts.poppins(
                        fontSize: 9,
                        color: Colors.grey[400],
                      ),
                    ),
                ],
              ),
            ),
          ],
          
          // Bouton répondre (toujours visible pour permettre les échanges multiples)
          Padding(
            padding: const EdgeInsets.only(left: 40, top: 4),
            child: TextButton.icon(
              onPressed: () {
                _repondreACommentaire(commentaire, produit);
              },
              icon: Icon(Icons.reply, size: 14, color: const Color(0xFF4CAF86)),
              label: Text(
                commentaire.reponse == null || commentaire.reponse!.isEmpty
                    ? "Répondre"
                    : "Répondre à nouveau",
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: const Color(0xFF4CAF86),
                ),
              ),
              style: TextButton.styleFrom(
                minimumSize: Size.zero,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _repondreACommentaire(Commentaire commentaire, Produit produit) async {
    final textEditingController = TextEditingController();
    
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF4CAF86).withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.reply, color: Color(0xFF4CAF86), size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                "Répondre à ${commentaire.utilisateurNom}",
                style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Commentaire original :",
                    style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    commentaire.message,
                    style: GoogleFonts.poppins(fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: textEditingController,
              maxLines: 3,
              style: GoogleFonts.poppins(fontSize: 14),
              decoration: InputDecoration(
                hintText: "Votre réponse...",
                hintStyle: GoogleFonts.poppins(fontSize: 13, color: Colors.grey[400]),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFF4CAF86)),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Annuler", style: GoogleFonts.poppins()),
          ),
          ElevatedButton(
            onPressed: () async {
              final message = textEditingController.text.trim();
              if (message.isNotEmpty) {
                // Afficher un indicateur de chargement
                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder: (context) => Center(
                    child: CircularProgressIndicator(
                      valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF4CAF86)),
                    ),
                  ),
                );

                final success = await _magasinService.ajouterReponseCommentaire(
                  produitId: produit.id,
                  message: message,
                  magasinId: widget.magasinId,
                  commentaireId: commentaire.id,
                );

                if (mounted) {
                  Navigator.pop(context); // Fermer le chargement
                  if (success) {
                    Navigator.pop(context); // Fermer le dialog de réponse
                    _chargerDonnees();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text("Réponse ajoutée avec succès", style: GoogleFonts.poppins()),
                        backgroundColor: const Color(0xFF4CAF86),
                        behavior: SnackBarBehavior.floating,
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text("Erreur lors de l'envoi de la réponse", style: GoogleFonts.poppins()),
                        backgroundColor: Colors.red,
                        behavior: SnackBarBehavior.floating,
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  }
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4CAF86),
              foregroundColor: Colors.white,
            ),
            child: Text("Envoyer", style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    
    if (difference.inDays > 365) {
      return "${(difference.inDays / 365).floor()} an(s)";
    } else if (difference.inDays > 30) {
      return "${(difference.inDays / 30).floor()} mois";
    } else if (difference.inDays > 0) {
      return "${difference.inDays} jour(s)";
    } else if (difference.inHours > 0) {
      return "${difference.inHours} heure(s)";
    } else if (difference.inMinutes > 0) {
      return "${difference.inMinutes} minute(s)";
    } else {
      return "à l'instant";
    }
  }

  Future<void> _supprimerProduit(Produit produit) async {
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
        content: Text("Supprimer « ${produit.nom} » ?", style: GoogleFonts.poppins()),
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
      final success = await _magasinService.supprimerProduit(produit.id, widget.magasinId);
      if (success && mounted) {
        _chargerDonnees();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white),
                const SizedBox(width: 8),
                Text("Produit supprimé", style: GoogleFonts.poppins()),
              ],
            ),
            backgroundColor: const Color(0xFF4CAF86),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  // Méthode pour afficher la liste des meilleurs produits
  void _afficherMeilleursProduits() {
    if (_tousLesProduits == null || _tousLesProduits!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Aucun produit disponible", style: GoogleFonts.poppins()),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final produitsTries = List<Produit>.from(_tousLesProduits!)
      ..sort((a, b) => (b.likes ?? 0).compareTo(a.likes ?? 0));

    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          padding: const EdgeInsets.all(16),
          constraints: const BoxConstraints(maxHeight: 500),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF4CAF86), Color(0xFF50A5D5)],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.star_rounded, color: Colors.white, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      "Classement des meilleurs produits",
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Divider(color: Colors.grey[200]),
              const SizedBox(height: 8),
              
              Expanded(
                child: ListView.builder(
                  itemCount: produitsTries.length,
                  itemBuilder: (context, index) {
                    final produit = produitsTries[index];
                    final likes = produit.likes ?? 0;
                    final isTop = index == 0;
                    
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        color: isTop 
                          ? const Color(0xFFFBD85C).withOpacity(0.1)
                          : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isTop 
                            ? const Color(0xFFFBD85C)
                            : Colors.grey[200]!,
                        ),
                      ),
                      child: ListTile(
                        leading: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: isTop ? const Color(0xFFFBD85C) : Colors.grey[100],
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: isTop
                              ? const Icon(Icons.star, color: Colors.amber, size: 24)
                              : Text(
                                  "${index + 1}",
                                  style: GoogleFonts.poppins(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.grey[600],
                                  ),
                                ),
                          ),
                        ),
                        title: Text(
                          produit.nom,
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          produit.prixFormate,
                          style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600]),
                        ),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFF4CAF86).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.favorite,
                                size: 14,
                                color: isTop ? const Color(0xFF4CAF86) : Colors.grey[400],
                              ),
                              const SizedBox(width: 4),
                              Text(
                                "$likes",
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: isTop ? const Color(0xFF4CAF86) : Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                        onTap: () {
                          Navigator.pop(context);
                          _modifierProduit(produit);
                        },
                      ),
                    );
                  },
                ),
              ),
              
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.info_outline, size: 14, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Text(
                      "Cliquez sur un produit pour le modifier",
                      style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: _isLoading 
        ? _buildLoadingIndicator()
        : RefreshIndicator(
            onRefresh: _rafraichirDonnees,
            color: const Color(0xFF4CAF86),
            child: _buildBody(),
          ),
      bottomNavigationBar: _buildBottomNavigationBar(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => AjouterProduitScreen(magasinId: widget.magasinId)),
        ).then((_) => _chargerDonnees()),
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text("Ajouter", style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: Colors.white)),
        backgroundColor: const Color(0xFF4CAF86),
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  Widget _buildLoadingIndicator() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(colors: [Color(0xFF4CAF86), Color(0xFF50A5D5)]),
            ),
            child: const Padding(
              padding: EdgeInsets.all(12),
              child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Colors.white), strokeWidth: 3),
            ),
          ),
          const SizedBox(height: 16),
          Text("Chargement...", style: GoogleFonts.poppins(color: Colors.grey[600])),
        ],
      ),
    );
  }

  Widget _buildBody() {
    switch (_selectedIndex) {
      case 0:
        return _buildAccueil();
      case 1:
        return _buildCommandes();
      case 2:
        return _buildNotifications();
      default:
        return _buildAccueil();
    }
  }

  Widget _buildAccueil() {
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: Container(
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
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: _buildLogo(),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Bienvenue dans AllergoCare",
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: Colors.white70,
                        ),
                      ),
                      Text(
                        widget.nomMagasin,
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
                IconButton(
                  icon: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.logout_rounded, color: Colors.white, size: 18),
                  ),
                  onPressed: _deconnexion,
                ),
              ],
            ),
          ),
        ),

        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverToBoxAdapter(
            child: Row(
              children: [
                Expanded(child: StatsCard(
                  title: "PRODUITS",
                  value: "${_stats?['produitsActifs'] ?? 0}",
                  change: "+${_stats?['produitsCetteSemaine'] ?? 0}",
                  icon: Icons.inventory_2_outlined,
                  color: const Color(0xFF4CAF86),
                )),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: _afficherMeilleursProduits,
                    child: StatsCard(
                      title: "MEILLEUR PRODUIT",
                      value: _meilleurProduit != null ? "${(_meilleurProduit?.likes ?? 0)} " : "0",
                      change: _meilleurProduit != null ? _meilleurProduit!.nom : "Aucun",
                      icon: Icons.star_rounded,
                      color: const Color(0xFF50A5D5),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverToBoxAdapter(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Text(
                      "Nouveautés de la semaine",
                      style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFF50A5D5).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        "${_produitsRecents?.length ?? 0}",
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: const Color(0xFF50A5D5),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                TextButton(
                  onPressed: _ouvrirListeProduits,
                  child: Text("Voir tout", style: GoogleFonts.poppins(color: const Color(0xFF50A5D5), fontSize: 13)),
                ),
              ],
            ),
          ),
        ),

        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: _produitsRecents != null && _produitsRecents!.isNotEmpty
              ? SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final produit = _produitsRecents![index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _buildProductListItem(produit),
                      );
                    },
                    childCount: _produitsRecents!.length,
                  ),
                )
              : SliverToBoxAdapter(
                  child: Container(
                    height: 120,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.inventory_2_outlined, size: 40, color: Colors.grey[300]),
                          const SizedBox(height: 8),
                          Text(
                            "Aucun nouveau produit cette semaine",
                            style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey[500]),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
        ),

        const SliverPadding(padding: EdgeInsets.only(bottom: 80)),
      ],
    );
  }

  Widget _buildCommandes() {
    if (_isLoading) {
      return _buildLoadingIndicator();
    }

    if (_commandesMagasin == null || _commandesMagasin!.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.shopping_cart_outlined, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              "Aucune commande pour le moment",
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Les commandes des clients s'afficheront ici",
              style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[500]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _commandesMagasin!.length,
      itemBuilder: (context, index) {
        final commande = _commandesMagasin![index];
        final orderId = commande['_id'] ?? commande['id'] ?? commande['commandeId'] ?? 'N/A';
        final produitNom = commande['produitNom'] ??
            (commande['produit'] is Map ? commande['produit']['nom'] : null) ??
            'Produit inconnu';
        final clientNom = commande['utilisateurNom'] ?? commande['clientNom'] ?? 'Client';
        final quantite = commande['quantite']?.toString() ?? commande['quantiteCommande']?.toString() ?? '1';
        final statut = commande['statut'] ?? commande['status'] ?? 'En attente';
        final total = commande['total'] != null
            ? '${(commande['total']).toString()} TND'
            : commande['prixTotal'] != null
                ? '${commande['prixTotal'].toString()} TND'
                : '';

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            title: Text(
              produitNom,
              style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                Text(
                  "Client: $clientNom",
                  style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey[600]),
                ),
                const SizedBox(height: 4),
                Text(
                  "Quantité: $quantite",
                  style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey[600]),
                ),
                if (total.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    "Total: $total",
                    style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey[600]),
                  ),
                ],
                const SizedBox(height: 4),
                Text(
                  "Statut: $statut",
                  style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey[600]),
                ),
              ],
            ),
            trailing: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  orderId.toString(),
                  style: GoogleFonts.poppins(fontSize: 10, color: Colors.grey[500]),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF50A5D5).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    statut.toString(),
                    style: GoogleFonts.poppins(fontSize: 11, color: const Color(0xFF50A5D5)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildNotifications() {
    if (_isLoading) {
      return _buildLoadingIndicator();
    }

    if (_notifications.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.notifications_none_outlined, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              "Aucune notification",
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Vous serez notifié des nouveaux commentaires ou commandes",
              style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[500]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _notifications.length,
      itemBuilder: (context, index) {
        final notification = _notifications[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            leading: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: notification.estLue 
                  ? Colors.grey[200] 
                  : const Color(0xFFFBD85C).withOpacity(0.2),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Icon(
                Icons.comment,
                color: notification.estLue ? Colors.grey[600] : const Color(0xFFFBD85C),
              ),
            ),
            title: Text(
              notification.titre,
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: notification.estLue ? Colors.grey[700] : Colors.black87,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text(
                  notification.message,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _formatDate(notification.dateCreation),
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ),
            trailing: notification.estLue 
              ? null 
              : Container(
                  width: 12,
                  height: 12,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFBD85C),
                    shape: BoxShape.circle,
                  ),
                ),
            onTap: () async {
              if (!notification.estLue) {
                await _magasinService.marquerNotificationLue(notification.id);
                setState(() {
                  notification.estLue = true;
                  _notificationsNonLues = _notifications.where((n) => !n.estLue).length;
                });
              }

              if (notification.produitId.isNotEmpty) {
                final produit = Produit(
                  id: notification.produitId,
                  nom: notification.produitNom.isNotEmpty ? notification.produitNom : 'Produit',
                  description: '',
                  prix: 0.0,
                  categories: [],
                  ingredients: [],
                  magasinId: widget.magasinId,
                  dateAjout: DateTime.now(),
                  estActif: true,
                  likes: 0,
                  commentaires: 0,
                );
                await _afficherCommentaires(produit);
              }
            },
          ),
        );
      },
    );
  }

  Widget _buildLogo() {
    if (_logoUrl != null && _logoUrl!.isNotEmpty) {
      return ClipOval(
        child: Image.network(
          _logoUrl!.startsWith('http') ? _logoUrl! : 'http://localhost:8000$_logoUrl',
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Center(
            child: Text(
              widget.nomMagasin.isNotEmpty ? widget.nomMagasin[0].toUpperCase() : "M",
              style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF4CAF86)),
            ),
          ),
        ),
      );
    }
    return Center(
      child: Text(
        widget.nomMagasin.isNotEmpty ? widget.nomMagasin[0].toUpperCase() : "M",
        style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF4CAF86)),
      ),
    );
  }

  Widget _buildProductListItem(Produit produit) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 4, offset: const Offset(0, 1))],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(8),
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(8),
            image: produit.photoUrl != null && produit.photoUrl!.isNotEmpty
              ? DecorationImage(
                  image: NetworkImage(
                    produit.photoUrl!.startsWith('http')
                        ? produit.photoUrl!
                        : 'http://localhost:8000${produit.photoUrl}'
                  ),
                  fit: BoxFit.cover,
                )
              : null,
          ),
          child: produit.photoUrl == null || produit.photoUrl!.isEmpty
            ? const Icon(Icons.image_outlined, color: Colors.grey, size: 24)
            : null,
        ),
        title: Text(
          produit.nom,
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 13),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Row(
          children: [
            Text(
              produit.prixFormate,
              style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: const Color(0xFF4CAF86)),
            ),
            const Spacer(),
            Row(
              children: [
                Icon(Icons.favorite, size: 11, color: const Color(0xFF4CAF86)),
                const SizedBox(width: 2),
                Text(
                  "${produit.likes ?? 0}",
                  style: GoogleFonts.poppins(fontSize: 9, color: Colors.grey[600], fontWeight: FontWeight.w600),
                ),
                const SizedBox(width: 6),
                GestureDetector(
                  onTap: () => _afficherCommentaires(produit),
                  child: Row(
                    children: [
                      Icon(Icons.comment_outlined, size: 11, color: const Color(0xFF50A5D5)),
                      const SizedBox(width: 2),
                      Text(
                        "${produit.commentaires ?? 0}",
                        style: GoogleFonts.poppins(
                          fontSize: 9,
                          color: const Color(0xFF50A5D5),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFF50A5D5).withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: IconButton(
                icon: const Icon(Icons.edit_outlined, size: 14, color: Color(0xFF50A5D5)),
                onPressed: () => _modifierProduit(produit),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(maxWidth: 28, maxHeight: 28),
              ),
            ),
            const SizedBox(width: 2),
            Container(
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: IconButton(
                icon: const Icon(Icons.delete_outline, size: 14, color: Colors.red),
                onPressed: () => _supprimerProduit(produit),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(maxWidth: 28, maxHeight: 28),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAlertes() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.notifications_none_rounded, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text("Aucune alerte", style: GoogleFonts.poppins(fontSize: 16, color: Colors.grey[600])),
        ],
      ),
    );
  }

  Widget _buildBottomNavigationBar() {
    return Container(
      decoration: BoxDecoration(
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, -5))],
        borderRadius: const BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          selectedItemColor: const Color(0xFF4CAF86),
          unselectedItemColor: Colors.grey[400],
          type: BottomNavigationBarType.fixed,
          elevation: 0,
          items: [
            const BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: "Accueil"),
            const BottomNavigationBarItem(icon: Icon(Icons.shopping_cart_outlined), label: "Commandes"),
            BottomNavigationBarItem(
              icon: Icon(
                Icons.notifications_none_rounded,
                color: _notificationsNonLues > 0 ? Colors.red : (_selectedIndex == 2 ? const Color(0xFF4CAF86) : Colors.grey[400]),
              ), 
              label: "Alertes"
            ),
            const BottomNavigationBarItem(icon: Icon(Icons.person_outline_rounded), label: "Profil"),
          ],
        ),
      ),
    );
  }

  // Méthode pour modifier une réponse à un commentaire
  Future<void> _modifierReponseCommentaire(Commentaire commentaire, Produit produit) async {
    final TextEditingController controller = TextEditingController(text: commentaire.reponse);
    
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text("Modifier la réponse", style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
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

    if (result != null && result.isNotEmpty && result != commentaire.reponse) {
      final success = await _magasinService.modifierReponseCommentaire(
        produitId: produit.id, 
        commentaireId: commentaire.id, 
        nouvelleReponse: result
      );
      
      if (success && mounted) {
        _chargerDonnees();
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

  // Méthode pour supprimer une réponse à un commentaire
  Future<void> _supprimerReponseCommentaire(Commentaire commentaire, Produit produit) async {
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
        content: Text("Supprimer cette réponse ?", style: GoogleFonts.poppins()),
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
      final success = await _magasinService.supprimerReponse(
        produit.id, 
        commentaire.id
      );
      
      if (success && mounted) {
        _chargerDonnees();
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
}