class Produit {
  final String id;
  final String nom;
  final String description;
  final double prix; // AJOUT
  final List<String> categories;
  final String? photoUrl;
  final String magasinId;
  final DateTime dateAjout;

  Produit({
    required this.id,
    required this.nom,
    required this.description,
    required this.prix, // AJOUT
    required this.categories,
    this.photoUrl,
    required this.magasinId,
    required this.dateAjout,
  });

  factory Produit.fromJson(Map<String, dynamic> json) {
    return Produit(
      id: json['_id'] ?? '',
      nom: json['nom'] ?? '',
      description: json['description'] ?? '',
      prix: (json['prix'] ?? 0).toDouble(), // AJOUT
      categories: List<String>.from(json['categories'] ?? []),
      photoUrl: json['photoUrl'],
      magasinId: json['magasinId'] ?? '',
      dateAjout: DateTime.parse(json['dateAjout'] ?? DateTime.now().toIso8601String()),
    );
  }

  String get prixFormate => '${prix.toStringAsFixed(2)} TND';
}