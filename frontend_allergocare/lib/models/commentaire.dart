class Commentaire {
  final String id;
  final String referenceType; // 'publication' ou 'produit'
  final String referenceId;
  final String utilisateurId;
  final String utilisateurNom;
  final String message;
  final DateTime dateCreation;
  String? reponse;
  DateTime? dateReponse;
  String? reponseUtilisateur;
  DateTime? dateReponseUtilisateur;
  String? reponseUtilisateurAuteur;

  Commentaire({
    required this.id,
    required this.referenceType,
    required this.referenceId,
    required this.utilisateurId,
    required this.utilisateurNom,
    required this.message,
    required this.dateCreation,
    this.reponse,
    this.dateReponse,
    this.reponseUtilisateur,
    this.dateReponseUtilisateur,
    this.reponseUtilisateurAuteur,
  });

  factory Commentaire.fromJson(Map<String, dynamic> json) {
    return Commentaire(
      id: json['_id'] ?? json['id'] ?? '',
      referenceType: json['referenceType'] ?? '',
      referenceId: json['referenceId'] ?? '',
      utilisateurId: json['utilisateurId'] ?? '',
      utilisateurNom: json['utilisateurNom'] ?? 'Utilisateur',
      message: json['message'] ?? '',
      dateCreation: json['dateCreation'] != null 
          ? DateTime.parse(json['dateCreation']) 
          : DateTime.now(),
      reponse: json['reponse'],
      dateReponse: json['dateReponse'] != null 
          ? DateTime.parse(json['dateReponse']) 
          : null,
      reponseUtilisateur: json['reponseUtilisateur'],
      dateReponseUtilisateur: json['dateReponseUtilisateur'] != null 
          ? DateTime.parse(json['dateReponseUtilisateur']) 
          : null,
      reponseUtilisateurAuteur: json['reponseUtilisateurAuteur'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'referenceType': referenceType,
      'referenceId': referenceId,
      'utilisateurId': utilisateurId,
      'utilisateurNom': utilisateurNom,
      'message': message,
      'dateCreation': dateCreation.toIso8601String(),
      'reponse': reponse,
      'dateReponse': dateReponse?.toIso8601String(),
      'reponseUtilisateur': reponseUtilisateur,
      'dateReponseUtilisateur': dateReponseUtilisateur?.toIso8601String(),
      'reponseUtilisateurAuteur': reponseUtilisateurAuteur,
    };
  }
}