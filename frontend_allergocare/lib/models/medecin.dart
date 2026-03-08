class Medecin {
  final String id;
  final String nom;
  final String prenom;
  final String email;
  final String specialite;
  final String adresseCabinet;
  final String telephoneCabinet;
  final bool estVerifie;
  final bool estAccepte;
  final String statut;
  final String? messageRejet;

  Medecin({
    required this.id,
    required this.nom,
    required this.prenom,
    required this.email,
    required this.specialite,
    required this.adresseCabinet,
    required this.telephoneCabinet,
    required this.estVerifie,
    required this.estAccepte,
    required this.statut,
    this.messageRejet,
  });

  factory Medecin.fromJson(Map<String, dynamic> json) {
    return Medecin(
      id: json['_id'] ?? '',
      nom: json['nom'] ?? '',
      prenom: json['prenom'] ?? '',
      email: json['email'] ?? '',
      specialite: json['specialite'] ?? '',
      adresseCabinet: json['adresseCabinet'] ?? '',
      telephoneCabinet: json['telephoneCabinet'] ?? '',
      estVerifie: json['estVerifie'] ?? false,
      estAccepte: json['estAccepte'] ?? false,
      statut: json['statut'] ?? 'en_attente',
      messageRejet: json['messageRejet'],
    );
  }

  String get nomComplet => '$prenom $nom';
}