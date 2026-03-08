class Magasin {
  final String id;
  final String nomresponsable;
  final String prenomresponsable;
  final String email;
  final String nomMagasin; // Changé de nomBoutique à nomMagasin
  final String typeMagasin;
  final String adresseMagasin;
  final String telephoneMagasin;
  final String emailMagasin; // Nouveau champ
  final int produitsActifs;
  final String? logoUrl;
  final DateTime dateInscription;
  final bool estVerifie;
  final bool estAccepte;
  final String statut;

  Magasin({
    required this.id,
    required this.nomresponsable,
    required this.prenomresponsable,
    required this.email,
    required this.nomMagasin,
    required this.typeMagasin,
    required this.adresseMagasin,
    required this.telephoneMagasin,
    required this.emailMagasin,
    required this.produitsActifs,
    this.logoUrl,
    required this.dateInscription,
    required this.estVerifie,
    required this.estAccepte,
    required this.statut,
  });

  factory Magasin.fromJson(Map<String, dynamic> json) {
    return Magasin(
      id: json['_id'] ?? '',
      nomresponsable: json['nomresponsable'] ?? '',
      prenomresponsable: json['prenomresponsable'] ?? '',
      email: json['email'] ?? '',
      nomMagasin: json['nomMagasin'] ?? json['nomBoutique'] ?? '', // Compatibilité avec anciennes données
      typeMagasin: json['typeMagasin'] ?? '',
      adresseMagasin: json['adresseMagasin'] ?? '',
      telephoneMagasin: json['telephoneMagasin'] ?? '',
      emailMagasin: json['emailMagasin'] ?? json['email'] ?? '', // Fallback sur email principal
      produitsActifs: json['produitsActifs'] ?? 0,
      logoUrl: json['logoUrl'],
      dateInscription: json['dateInscription'] != null 
          ? DateTime.parse(json['dateInscription']) 
          : DateTime.now(),
      estVerifie: json['estVerifie'] ?? false,
      estAccepte: json['estAccepte'] ?? false,
      statut: json['statut'] ?? 'en_attente',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nomresponsable': nomresponsable,
      'prenomresponsable': prenomresponsable,
      'email': email,
      'nomMagasin': nomMagasin,
      'typeMagasin': typeMagasin,
      'adresseMagasin': adresseMagasin,
      'telephoneMagasin': telephoneMagasin,
      'emailMagasin': emailMagasin,
    };
  }
}