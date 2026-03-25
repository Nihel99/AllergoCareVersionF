class Magasin {
  final String id;
  final String nomresponsable;
  final String prenomresponsable;
  final String email;
  final String nomMagasin;
  final String adresseMapUrl;
  final String telephoneMagasin;
  final String? emailMagasin;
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
    required this.adresseMapUrl,
    required this.telephoneMagasin,
    this.emailMagasin,
    required this.produitsActifs,
    this.logoUrl,
    required this.dateInscription,
    required this.estVerifie,
    required this.estAccepte,
    required this.statut,
  });

  factory Magasin.fromJson(Map<String, dynamic> json) {
    return Magasin(
      id: json['_id'] ?? json['id'] ?? '',
      nomresponsable: json['nomresponsable'] ?? '',
      prenomresponsable: json['prenomresponsable'] ?? '',
      email: json['email'] ?? '',
      nomMagasin: json['nomMagasin'] ?? json['nomBoutique'] ?? '',
      adresseMapUrl: json['adresseMapUrl'] ?? json['lienLocalisation'] ?? '',
      telephoneMagasin: json['telephoneMagasin'] ?? '',
      emailMagasin: json['emailMagasin'],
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

  String get nomCompletResponsable => '$prenomresponsable $nomresponsable';
  
  String get initiales {
    if (nomMagasin.isNotEmpty) {
      return nomMagasin[0].toUpperCase();
    }
    return 'M';
  }
}