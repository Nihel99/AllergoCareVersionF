class Publication {
  final String id;
  final String titre;
  final String contenu;
  final String auteurEmail;
  final String auteurNom;  // Ajouter ce champ
  final String? auteurPhoto;
  final DateTime dateCreation;
  int likes;
  int commentaires;
  final String? imageUrl;
  final String couleur;
  final int taillePolice;

  Publication({
    required this.id,
    required this.titre,
    required this.contenu,
    required this.auteurEmail,
    required this.auteurNom,
    this.auteurPhoto,
    required this.dateCreation,
    required this.likes,
    required this.commentaires,
    this.imageUrl,
    this.couleur = '#4CAF86',
    this.taillePolice = 14,
  });

  factory Publication.fromJson(Map<String, dynamic> json) {
    return Publication(
      id: json['_id'] ?? json['id'] ?? '',
      titre: json['titre'] ?? '',
      contenu: json['contenu'] ?? '',
      auteurEmail: json['auteurEmail'] ?? '',
      auteurNom: json['auteurNom'] ?? json['auteurEmail']?.split('@')[0] ?? 'Utilisateur',
      auteurPhoto: json['auteurPhoto'],
      dateCreation: json['createdAt'] != null 
          ? DateTime.parse(json['createdAt']) 
          : (json['dateCreation'] != null ? DateTime.parse(json['dateCreation']) : DateTime.now()),
      likes: json['likes'] ?? 0,
      commentaires: json['commentaires'] ?? 0,
      imageUrl: json['imageUrl'],
      couleur: json['couleur'] ?? '#4CAF86',
      taillePolice: json['taillePolice'] ?? 14,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'titre': titre,
      'contenu': contenu,
      'auteurEmail': auteurEmail,
      'auteurNom': auteurNom,
      'auteurPhoto': auteurPhoto,
      'dateCreation': dateCreation.toIso8601String(),
      'likes': likes,
      'commentaires': commentaires,
      'imageUrl': imageUrl,
      'couleur': couleur,
      'taillePolice': taillePolice,
    };
  }
}