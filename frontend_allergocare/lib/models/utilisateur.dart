class Utilisateur {
  final String id;
  final String nom;
  final String prenom;
  final String email;
  final String type; // 'personneAllergique', 'medecin', 'magasin'
  final List<String>? allergies;
  
  // Pour médecin
  final String? specialite;
  final String? adresseCabinet;
  final String? telephoneCabinet;
  
  // Pour magasin
  final String? typeMagasin;
  final String? numeroPatente;
  final String? adresseMagasin;
  final String? telephoneMagasin;
  final String? nomBoutique;

  Utilisateur({
    required this.id,
    required this.nom,
    required this.prenom,
    required this.email,
    required this.type,
    this.allergies,
    this.specialite,
    this.adresseCabinet,
    this.telephoneCabinet,
    this.typeMagasin,
    this.numeroPatente,
    this.adresseMagasin,
    this.telephoneMagasin,
    this.nomBoutique,
  });

  factory Utilisateur.fromJson(Map<String, dynamic> json) {
    return Utilisateur(
      id: json['id'] ?? '',
      nom: json['nom'] ?? '',
      prenom: json['prenom'] ?? '',
      email: json['email'] ?? '',
      type: json['type'] ?? 'personneAllergique',
      allergies: json['allergies'] != null 
          ? List<String>.from(json['allergies']) 
          : null,
      specialite: json['specialite'],
      adresseCabinet: json['adresseCabinet'],
      telephoneCabinet: json['telephoneCabinet'],
      typeMagasin: json['typeMagasin'],
      numeroPatente: json['numeroPatente'],
      adresseMagasin: json['adresseMagasin'],
      telephoneMagasin: json['telephoneMagasin'],
      nomBoutique: json['nomBoutique'],
    );
  }

  bool get estPersonneAllergique => type == 'personneAllergique';
  bool get estMedecin => type == 'medecin';
  bool get estMagasin => type == 'magasin';
}