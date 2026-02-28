class Allergie {
  final String nom;
  final String icone;
  final String categorie;

  const Allergie({
    required this.nom,
    required this.icone,
    required this.categorie,
  });

  static const List<Allergie> allergiesListe = [
    Allergie(nom: "Arachides", icone: "🥜", categorie: "Fruits à coque"),
    Allergie(nom: "Lait", icone: "🥛", categorie: "Produits laitiers"),
    Allergie(nom: "Gluten", icone: "🌾", categorie: "Céréales"),
    Allergie(nom: "Œufs", icone: "🥚", categorie: "Œufs"),
    Allergie(nom: "Fruits de mer", icone: "🦐", categorie: "Fruits de mer"),
    Allergie(nom: "Soja", icone: "🫘", categorie: "Légumineuses"),
    Allergie(nom: "Noix", icone: "🌰", categorie: "Fruits à coque"),
    Allergie(nom: "Poisson", icone: "🐟", categorie: "Poissons"),
    Allergie(nom: "Sésame", icone: "🌱", categorie: "Graines"),
    Allergie(nom: "Moutarde", icone: "🫙", categorie: "Condiments"),
    Allergie(nom: "Céleri", icone: "🥬", categorie: "Légumes"),
    Allergie(nom: "Lupin", icone: "🌼", categorie: "Légumineuses"),
  ];

  static List<String> get noms => allergiesListe.map((a) => a.nom).toList();
}