class Personne {
  final String id;
  final String nom;
  final String prenom;
  final String email;
  final List<String> allergies;
  final bool estVerifie;

  Personne({
    required this.id,
    required this.nom,
    required this.prenom,
    required this.email,
    required this.allergies,
    required this.estVerifie,
  });

  factory Personne.fromJson(Map<String, dynamic> json) {
    return Personne(
      id: json['_id'] ?? '',
      nom: json['nom'] ?? '',
      prenom: json['prenom'] ?? '',
      email: json['email'] ?? '',
      allergies: List<String>.from(json['allergies'] ?? []),
      estVerifie: json['estVerifie'] ?? false,
    );
  }
}