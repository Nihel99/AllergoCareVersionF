class Produit {
  final String id;
  final String nom;
  final String description;
  final double prix;
  final List<String> categories;
  final List<String> ingredients;
  final String? photoUrl;
  final String magasinId;
  final DateTime dateAjout;
  final bool estActif;
  final int likes;        // NOUVEAU
  final int commentaires; // NOUVEAU

  Produit({
    required this.id,
    required this.nom,
    required this.description,
    required this.prix,
    required this.categories,
    required this.ingredients,
    this.photoUrl,
    required this.magasinId,
    required this.dateAjout,
    required this.estActif,
    this.likes = 0,        // Valeur par défaut
    this.commentaires = 0, // Valeur par défaut
  });

  factory Produit.fromJson(Map<String, dynamic> json) {
    return Produit(
      id: json['_id'] ?? json['id'] ?? '',
      nom: json['nom'] ?? '',
      description: json['description'] ?? '',
      prix: (json['prix'] ?? 0).toDouble(),
      categories: List<String>.from(json['categories'] ?? []),
      ingredients: List<String>.from(json['ingredients'] ?? []),
      photoUrl: json['photoUrl'],
      magasinId: json['magasinId'] ?? '',
      dateAjout: json['dateAjout'] != null 
          ? DateTime.parse(json['dateAjout']) 
          : DateTime.now(),
      estActif: json['estActif'] ?? true,
      likes: json['likes'] ?? 0,
      commentaires: json['commentaires'] ?? 0,
    );
  }

  String get prixFormate => '${prix.toStringAsFixed(3)} TND';
}