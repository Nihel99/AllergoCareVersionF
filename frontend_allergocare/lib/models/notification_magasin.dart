class NotificationMagasin {
  final String id;
  final String magasinId;
  final String type; // 'commande', 'commentaire', 'like'
  final String titre;
  final String message;
  final String utilisateurId;
  final String utilisateurNom;
  final String produitId;
  final String produitNom;
  final String? commandeId;
  final String? commentaireId;
  bool estLue; // Changé de final à mutable
  final DateTime dateCreation;

  NotificationMagasin({
    required this.id,
    required this.magasinId,
    required this.type,
    required this.titre,
    required this.message,
    required this.utilisateurId,
    required this.utilisateurNom,
    required this.produitId,
    required this.produitNom,
    this.commandeId,
    this.commentaireId,
    required this.estLue,
    required this.dateCreation,
  });

  factory NotificationMagasin.fromJson(Map<String, dynamic> json) {
    return NotificationMagasin(
      id: json['_id'] is String ? json['_id'] : json['_id']?.toString() ?? '',
      magasinId: json['magasinId'] is String ? json['magasinId'] : json['magasinId']?.toString() ?? '',
      type: json['type'] ?? '',
      titre: json['titre'] ?? '',
      message: json['message'] ?? '',
      utilisateurId: json['utilisateurId'] is String
          ? json['utilisateurId']
          : json['utilisateurId'] is Map
              ? (json['utilisateurId']['_id'] ?? '').toString()
              : '',
      utilisateurNom: json['utilisateurNom'] ?? '',
      produitId: json['produitId'] is String
          ? json['produitId']
          : json['produitId'] is Map
              ? (json['produitId']['_id'] ?? '').toString()
              : '',
      produitNom: json['produitNom'] ?? '',
      commandeId: json['commandeId'] is String ? json['commandeId'] : json['commandeId']?.toString(),
      commentaireId: json['commentaireId'] is String ? json['commentaireId'] : json['commentaireId']?.toString(),
      estLue: json['estLue'] ?? false,
      dateCreation: json['dateCreation'] != null
          ? DateTime.parse(json['dateCreation'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'magasinId': magasinId,
      'type': type,
      'titre': titre,
      'message': message,
      'utilisateurId': utilisateurId,
      'utilisateurNom': utilisateurNom,
      'produitId': produitId,
      'produitNom': produitNom,
      'commandeId': commandeId,
      'commentaireId': commentaireId,
      'estLue': estLue,
      'dateCreation': dateCreation.toIso8601String(),
    };
  }

  // Helper methods
  bool get isCommande => type == 'commande';
  bool get isCommentaire => type == 'commentaire';
  bool get isLike => type == 'like';

  String get typeIcon {
    switch (type) {
      case 'commande':
        return '🛒';
      case 'commentaire':
        return '💬';
      case 'like':
        return '❤️';
      default:
        return '📢';
    }
  }

  String get formattedDate {
    final now = DateTime.now();
    final difference = now.difference(dateCreation);

    if (difference.inDays > 0) {
      return '${difference.inDays}j';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}min';
    } else {
      return 'À l\'instant';
    }
  }
}