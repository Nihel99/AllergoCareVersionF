import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Écrans
import 'profil_medecin_screen.dart';
import 'creer_publication_screen.dart';
import 'modifier_publication_screen.dart';

// Logique et Modèles
import '../../services/post_service.dart';
import '../../services/auth_service.dart';
import '../../models/publication.dart';
import '../../models/commentaire.dart';
import '../../widgets/publication_card.dart';

class TableauBordMedecin extends StatefulWidget {
  final String nomMedecin;
  final String specialite;
  final String email;
  final String? photoUrl;

  const TableauBordMedecin({
    super.key,
    required this.nomMedecin,
    required this.specialite,
    required this.email,
    this.photoUrl,
  });

  @override
  State<TableauBordMedecin> createState() => _TableauBordMedecinState();
}

class _TableauBordMedecinState extends State<TableauBordMedecin> {
  int _selectedIndex = 0;
  String? _photoUrl;
  late String _nomAffiche;
  late String _specialiteAffichee;
  final AuthService _authService = AuthService();
  
  List<Publication> _publications = [];
  List<Publication> _meilleuresPublications = [];
  bool _isLoading = true;
  String? _currentUserId;
  bool _isDeleting = false;

  // Statistiques
  Map<String, dynamic> _stats = {
    'vues': '0',
    'croissance': '+0%'
  };

  @override
  void initState() {
    super.initState();
    _nomAffiche = widget.nomMedecin;
    _specialiteAffichee = widget.specialite;
    _photoUrl = widget.photoUrl;
    _loadCurrentUser();
    _chargerPublications();
    _loadUserData();
  }

  Future<void> _loadCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _currentUserId = prefs.getString('userId') ?? prefs.getString('id');
    });
  }

  Future<void> _loadUserData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        _nomAffiche = prefs.getString('medecin_nom_${widget.email}') ?? widget.nomMedecin;
        _specialiteAffichee = prefs.getString('medecin_spec_${widget.email}') ?? widget.specialite;
        _photoUrl = prefs.getString('medecin_photo_${widget.email}') ?? widget.photoUrl;
      });
    } catch (e) {
      print('Erreur chargement données: $e');
    }
  }

  Future<void> _chargerPublications() async {
    setState(() => _isLoading = true);
    final publications = await PostService.getPublicationsParAuteur(widget.email);
    if (mounted) {
      final meilleures = List<Publication>.from(publications);
      meilleures.sort((a, b) => b.likes.compareTo(a.likes));
      
      setState(() {
        _publications = publications;
        _meilleuresPublications = meilleures.take(3).toList();
        _isLoading = false;
        
        if (publications.isNotEmpty) {
          _stats = {
            'vues': '${publications.length * 120}',
            'croissance': '+${publications.length * 5}%'
          };
        } else {
          _stats = {'vues': '0', 'croissance': '+0%'};
        }
      });
    }
  }

  Future<void> _refreshData() async {
    await _chargerPublications();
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

  void _afficherMeilleuresPublications() {
    if (_publications.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Aucune publication disponible", style: GoogleFonts.poppins()),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    
    final publicationsTriees = List<Publication>.from(_publications)
      ..sort((a, b) => b.likes.compareTo(a.likes));
    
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
                      "Classement des meilleures publications",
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
                  itemCount: publicationsTriees.length,
                  itemBuilder: (context, index) {
                    final publication = publicationsTriees[index];
                    final likes = publication.likes;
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
                          publication.titre,
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          publication.contenu.length > 50 
                              ? '${publication.contenu.substring(0, 50)}...' 
                              : publication.contenu,
                          style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600]),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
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
                          _afficherCommentaires(publication);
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
                      "Cliquez sur une publication pour voir les commentaires",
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

  Future<void> _modifierPublication(Publication publication) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ModifierPublicationScreen(
          publication: publication,
        ),
      ),
    );
    
    if (result == true) {
      _chargerPublications();
    }
  }

  Future<void> _supprimerPublication(Publication publication) async {
    if (_isDeleting) return;
    
    setState(() => _isDeleting = true);
    
    final success = await PostService.supprimerPublication(publication.id);
    
    if (success && mounted) {
      setState(() {
        _publications.removeWhere((p) => p.id == publication.id);
        _meilleuresPublications = _publications.take(3).toList();
        _isDeleting = false;
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white),
              const SizedBox(width: 8),
              Text("Publication supprimée", style: GoogleFonts.poppins()),
            ],
          ),
          backgroundColor: const Color(0xFF4CAF86),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
      
      _chargerPublications();
    } else if (mounted) {
      setState(() => _isDeleting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Erreur lors de la suppression", style: GoogleFonts.poppins()),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _afficherCommentaires(Publication publication) async {
    final commentaires = await PostService.getCommentairesPublication(publication.id);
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
                Container(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: const Color(0xFF50A5D5).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(Icons.comment_outlined, color: const Color(0xFF50A5D5), size: 20),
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
                              publication.titre,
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
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: commentaires.length,
                          itemBuilder: (context, index) {
                            final commentaire = commentaires[index];
                            return _buildCommentaireCard(commentaire, publication);
                          },
                        ),
                ),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border(
                      top: BorderSide(color: Colors.grey[200]!),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: Colors.grey[50],
                            borderRadius: BorderRadius.circular(25),
                            border: Border.all(color: Colors.grey[200]!),
                          ),
                          child: TextField(
                            controller: textEditingController,
                            maxLines: null,
                            style: GoogleFonts.poppins(fontSize: 14),
                            decoration: InputDecoration(
                              hintText: "Répondre aux commentaires...",
                              hintStyle: GoogleFonts.poppins(fontSize: 13, color: Colors.grey[400]),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF4CAF86), Color(0xFF50A5D5)],
                          ),
                          borderRadius: BorderRadius.circular(25),
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.send_rounded, color: Colors.white),
                          onPressed: () async {
                            final message = textEditingController.text.trim();
                            if (message.isNotEmpty) {
                              final success = await PostService.ajouterReponseCommentaire(
                                publicationId: publication.id,
                                message: message,
                                auteurId: widget.email,
                              );
                              if (success && mounted) {
                                textEditingController.clear();
                                final nouveauxCommentaires = await PostService.getCommentairesPublication(publication.id);
                                setModalState(() {
                                  commentaires.clear();
                                  commentaires.addAll(nouveauxCommentaires);
                                });
                                _chargerPublications();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text("Réponse ajoutée", style: GoogleFonts.poppins()),
                                    backgroundColor: const Color(0xFF4CAF86),
                                    behavior: SnackBarBehavior.floating,
                                    duration: const Duration(seconds: 2),
                                  ),
                                );
                              }
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildCommentaireCard(Commentaire commentaire, Publication publication) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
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
                Row(
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: const Color(0xFF50A5D5).withOpacity(0.1),
                      child: Text(
                        commentaire.utilisateurNom[0].toUpperCase(),
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF50A5D5),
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
                        child: const Icon(Icons.medical_services, color: Colors.white, size: 14),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        "Votre réponse",
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF4CAF86),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    commentaire.reponse!,
                    style: GoogleFonts.poppins(fontSize: 12),
                  ),
                ],
              ),
            ),
          
          if (commentaire.reponse == null || commentaire.reponse!.isEmpty)
            Padding(
              padding: const EdgeInsets.only(left: 40, top: 4),
              child: TextButton.icon(
                onPressed: () {
                  _repondreACommentaire(commentaire, publication);
                },
                icon: Icon(Icons.reply, size: 14, color: const Color(0xFF4CAF86)),
                label: Text(
                  "Répondre",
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

  Future<void> _repondreACommentaire(Commentaire commentaire, Publication publication) async {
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
            Text(
              "Répondre à ${commentaire.utilisateurNom}",
              style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold),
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
                    "Commentaire :",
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
                final success = await PostService.ajouterReponseCommentaire(
                  publicationId: publication.id,
                  message: message,
                  auteurId: widget.email,
                  commentaireId: commentaire.id,
                );
                if (success && mounted) {
                  Navigator.pop(context);
                  _chargerPublications();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text("Réponse ajoutée", style: GoogleFonts.poppins()),
                      backgroundColor: const Color(0xFF4CAF86),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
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
    
    if (difference.inDays > 30) {
      return '${(difference.inDays / 30).floor()} mois';
    } else if (difference.inDays > 0) {
      return '${difference.inDays} jour${difference.inDays > 1 ? 's' : ''}';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} heure${difference.inHours > 1 ? 's' : ''}';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minute${difference.inMinutes > 1 ? 's' : ''}';
    } else {
      return 'à l\'instant';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: RefreshIndicator(
        onRefresh: _refreshData,
        color: const Color(0xFF4CAF86),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // Header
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
                    GestureDetector(
                      onTap: () => _onTabTapped(1),
                      child: Container(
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
                        child: _buildPhotoProfil(),
                      ),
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
                            "Dr. $_nomAffiche",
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

            // STATISTIQUES (VUES et MEILLEURE PUBLICATION côte à côte) - CORRIGÉ
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverToBoxAdapter(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Carte VUES
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Icon(Icons.visibility_outlined, color: const Color(0xFF4CAF86), size: 24),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF4CAF86).withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      _stats['croissance'],
                                      style: GoogleFonts.poppins(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFF4CAF86),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                "VUES",
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _stats['vues'],
                                style: GoogleFonts.poppins(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF50A5D5),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Carte MEILLEURE PUBLICATION
                    Expanded(
                      child: GestureDetector(
                        onTap: _afficherMeilleuresPublications,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 10,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Icon(Icons.star_rounded, color: Colors.amber, size: 24),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: Colors.amber.withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        "${_publications.length}",
                                        style: GoogleFonts.poppins(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.amber[800],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  "MEILLEURE PUBLICATION",
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _meilleuresPublications.isNotEmpty
                                      ? _meilleuresPublications[0].titre
                                      : "Aucune",
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: const Color(0xFF50A5D5),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                if (_meilleuresPublications.isNotEmpty)
                                  Text(
                                    "${_meilleuresPublications[0].likes} ❤️",
                                    style: GoogleFonts.poppins(
                                      fontSize: 11,
                                      color: Colors.grey[500],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Section Toutes mes publications
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverToBoxAdapter(
                child: Text(
                  "Toutes mes publications",
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

            // Liste de toutes les publications
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: _isLoading
                  ? const SliverToBoxAdapter(
                      child: Center(
                        child: Padding(
                          padding: EdgeInsets.all(12),
                          child: CircularProgressIndicator(color: Color(0xFF50A5D5)),
                        ),
                      ),
                    )
                  : _publications.isEmpty
                      ? SliverToBoxAdapter(
                          child: Container(
                            height: 159,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.post_add_outlined,
                                    size: 50,
                                    color: Colors.grey[400],
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    "Aucune publication",
                                    style: GoogleFonts.poppins(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "Commencez par publier votre premier post",
                                    style: GoogleFonts.poppins(
                                      fontSize: 13,
                                      color: Colors.grey[500],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                      : SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final publication = _publications[index];
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: PublicationCard(
                                  publication: publication,
                                  onDelete: () => _supprimerPublication(publication),
                                  onUpdate: _chargerPublications,
                                  showSaveIcon: false,
                                  onCommentTap: () => _afficherCommentaires(publication),
                                  onEditTap: () => _modifierPublication(publication),
                                ),
                              );
                            },
                            childCount: _publications.length,
                          ),
                        ),
            ),

            const SliverPadding(padding: EdgeInsets.only(bottom: 80)),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
      floatingActionButton: FloatingActionButton(
        onPressed: _creerPublication,
        backgroundColor: const Color(0xFF50A5D5),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  Widget _buildPhotoProfil() {
    if (_photoUrl != null && _photoUrl!.isNotEmpty) {
      return ClipOval(
        child: Image.network(
          _photoUrl!.startsWith('http') ? _photoUrl! : 'http://localhost:8000$_photoUrl',
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Center(
            child: Text(
              _nomAffiche.isNotEmpty ? _nomAffiche[0].toUpperCase() : "D",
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
        _nomAffiche.isNotEmpty ? _nomAffiche[0].toUpperCase() : "D",
        style: GoogleFonts.poppins(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: const Color(0xFF4CAF86),
        ),
      ),
    );
  }

  void _creerPublication() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CreerPublicationScreen(email: widget.email),
      ),
    ).then((_) => _chargerPublications());
  }

  void _onTabTapped(int index) {
    if (index == 1) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ProfilMedecinScreen(
            email: widget.email,
            nom: _nomAffiche,
            specialite: _specialiteAffichee,
            photoUrl: _photoUrl,
          ),
        ),
      ).then((_) {
        _loadUserData();
        _chargerPublications();
      });
    } else if (index == 2) {
      _showAlerteSnackbar();
    } else {
      setState(() => _selectedIndex = index);
    }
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

  Widget _buildBottomNavigationBar() {
    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: _onTabTapped,
          selectedItemColor: const Color(0xFF50A5D5),
          unselectedItemColor: Colors.grey[400],
          type: BottomNavigationBarType.fixed,
          elevation: 0,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_rounded),
              label: "Accueil",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline_rounded),
              label: "Profil",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.notifications_none_rounded),
              label: "Alertes",
            ),
          ],
        ),
      ),
    );
  }
}