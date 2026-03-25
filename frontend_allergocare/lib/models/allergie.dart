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
    Allergie(nom: 'Gluten', icone: '🌾', categorie: 'Allergies alimentaires'),
    Allergie(nom: 'Lactose', icone: '🥛', categorie: 'Allergies alimentaires'),
    Allergie(nom: 'Arachides', icone: '🥜', categorie: 'Allergies alimentaires'),
    Allergie(nom: 'Fruits à coque', icone: '🥜', categorie: 'Allergies alimentaires'),
    Allergie(nom: 'Œufs', icone: '🥚', categorie: 'Allergies alimentaires'),
    Allergie(nom: 'Soja', icone: '🌱', categorie: 'Allergies alimentaires'),
    Allergie(nom: 'Fruits de mer', icone: '🦐', categorie: 'Allergies alimentaires'),
    Allergie(nom: 'Poisson', icone: '🐟', categorie: 'Allergies alimentaires'),
    Allergie(nom: 'Sésame', icone: '🌱', categorie: 'Allergies alimentaires'),
    Allergie(nom: 'Moutarde', icone: '🌿', categorie: 'Allergies alimentaires'),
  ];
}