class Medecin {
  final String nom;
  final String prenom;
  final String email;
  final String specialite;
  final String adresseCabinet;
  final String telephoneCabinet;
  final String? photoUrl;

  Medecin({
    required this.nom,
    required this.prenom,
    required this.email,
    required this.specialite,
    required this.adresseCabinet,
    required this.telephoneCabinet,
    this.photoUrl,
  });

  factory Medecin.fromJson(Map<String, dynamic> json) {
    return Medecin(
      nom: json['nom'] ?? '',
      prenom: json['prenom'] ?? '',
      email: json['email'] ?? '',
      specialite: json['specialite'] ?? '',
      adresseCabinet: json['adresseCabinet'] ?? '',
      telephoneCabinet: json['telephoneCabinet'] ?? '',
      photoUrl: json['photoUrl'],
    );
  }

  String get nomComplet => "Dr. $nom $prenom";
}