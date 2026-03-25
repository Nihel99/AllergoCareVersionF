import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/post_service.dart';
import '../models/publication.dart';

class PublicationCard extends StatefulWidget {
  final Publication publication;
  final VoidCallback? onDelete;
  final VoidCallback? onUpdate;
  final bool showSaveIcon;
  final VoidCallback? onCommentTap;
  final VoidCallback? onEditTap;

  const PublicationCard({
    super.key,
    required this.publication,
    this.onDelete,
    this.onUpdate,
    this.showSaveIcon = false,
    this.onCommentTap,
    this.onEditTap,
  });

  @override
  State<PublicationCard> createState() => _PublicationCardState();
}

class _PublicationCardState extends State<PublicationCard> {
  bool _isLiked = false;
  bool _isSaved = false;
  int _likeCount = 0;
  int _commentCount = 0;
  bool _isDeleting = false;

  @override
  void initState() {
    super.initState();
    _likeCount = widget.publication.likes;
    _commentCount = widget.publication.commentaires;
  }

  Future<void> _handleLike() async {
    setState(() {
      _isLiked = !_isLiked;
      _likeCount += _isLiked ? 1 : -1;
    });

    final success = await PostService.ajouterLike(widget.publication.id);
    if (!success && mounted) {
      setState(() {
        _isLiked = !_isLiked;
        _likeCount += _isLiked ? 1 : -1;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Erreur lors du like", style: GoogleFonts.poppins()),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      widget.onUpdate?.call();
    }
  }

  Future<void> _handleSave() async {
    setState(() {
      _isSaved = !_isSaved;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isSaved ? "Publication enregistrée" : "Publication retirée des enregistrements",
          style: GoogleFonts.poppins(),
        ),
        backgroundColor: _isSaved ? const Color(0xFF4CAF86) : Colors.grey,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _handleDelete() {
    if (_isDeleting) return;
    setState(() => _isDeleting = true);
    widget.onDelete?.call();
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    if (difference.inDays > 0) {
      return 'il y a ${difference.inDays} j';
    } else if (difference.inHours > 0) {
      return 'il y a ${difference.inHours} h';
    } else if (difference.inMinutes > 0) {
      return 'il y a ${difference.inMinutes} min';
    } else {
      return 'à l\'instant';
    }
  }

  String _getImageUrl(String url) {
    if (url.startsWith('http')) return url;
    if (url.startsWith('/')) return 'http://localhost:8000$url';
    return 'http://localhost:8000/$url';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: const Color(0xFF4CAF86).withOpacity(0.1),
                  child: Text(
                    widget.publication.auteurNom.isNotEmpty
                        ? widget.publication.auteurNom[0].toUpperCase()
                        : "D",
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
                        widget.publication.auteurNom,
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                          color: Colors.black87,
                        ),
                      ),
                      Text(
                        _formatDate(widget.publication.dateCreation),
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                ),
                // Boutons Modifier et Supprimer
                if (widget.onEditTap != null || widget.onDelete != null)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.onEditTap != null && !_isDeleting)
                        GestureDetector(
                          onTap: widget.onEditTap,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.grey[100],
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(Icons.edit_outlined, color: const Color(0xFF50A5D5), size: 16),
                          ),
                        ),
                      if (widget.onEditTap != null && widget.onDelete != null)
                        const SizedBox(width: 6),
                      if (widget.onDelete != null && !_isDeleting)
                        GestureDetector(
                          onTap: _handleDelete,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.grey[100],
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: _isDeleting
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : Icon(Icons.delete_outline, color: Colors.red, size: 16),
                          ),
                        ),
                    ],
                  ),
              ],
            ),
          ),

          // Titre
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 4),
            child: Text(
              widget.publication.titre,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          
          // Contenu
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
            child: Text(
              widget.publication.contenu,
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: Colors.grey[700],
                height: 1.3,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ),

          // Image - AFFICHAGE CORRIGÉ
          if (widget.publication.imageUrl != null && widget.publication.imageUrl!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: double.infinity,
                  constraints: const BoxConstraints(
                    maxHeight: 250,
                    minHeight: 120,
                  ),
                  child: Image.network(
                    _getImageUrl(widget.publication.imageUrl!),
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Container(
                        height: 160,
                        color: Colors.grey[100],
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CircularProgressIndicator(
                                value: loadingProgress.expectedTotalBytes != null
                                    ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                                    : null,
                                strokeWidth: 2,
                                color: const Color(0xFF4CAF86),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                "Chargement de l'image...",
                                style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey[500]),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) {
                      print('❌ Erreur chargement image: $error');
                      return Container(
                        height: 140,
                        color: Colors.grey[100],
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.broken_image, color: Colors.grey[400], size: 40),
                              const SizedBox(height: 8),
                              Text(
                                "Image non disponible",
                                style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[500]),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),

          // Actions (like, commentaire, enregistrement)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
            child: Row(
              children: [
                GestureDetector(
                  onTap: _handleLike,
                  child: Row(
                    children: [
                      Icon(
                        _isLiked ? Icons.favorite : Icons.favorite_border,
                        color: _isLiked ? Colors.red : Colors.grey[500],
                        size: 18,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        "$_likeCount",
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 20),
                GestureDetector(
                  onTap: widget.onCommentTap ?? () {},
                  child: Row(
                    children: [
                      Icon(
                        Icons.comment_outlined,
                        color: Colors.grey[500],
                        size: 18,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        "$_commentCount",
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                if (widget.showSaveIcon)
                  GestureDetector(
                    onTap: _handleSave,
                    child: Icon(
                      _isSaved ? Icons.bookmark : Icons.bookmark_border,
                      color: _isSaved ? const Color(0xFF4CAF86) : Colors.grey[500],
                      size: 18,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}