class Recette {
  final String id;
  final String titre;
  final String imageUrl;
  final String auteurEmail;
  final List<dynamic> ingredients;
  final List<dynamic> etapes;

  Recette({required this.id, required this.titre, required this.imageUrl, 
           required this.auteurEmail, required this.ingredients, required this.etapes});

  factory Recette.fromJson(Map<String, dynamic> json) {
    return Recette(
      id: json['_id'],
      titre: json['titre'],
      imageUrl: json['imageUrl'],
      auteurEmail: json['auteurEmail'],
      ingredients: json['ingredients'] ?? [],
      etapes: json['etapes'] ?? [],
    );
  }
}