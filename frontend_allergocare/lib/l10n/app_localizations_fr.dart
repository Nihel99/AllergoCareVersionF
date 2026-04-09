// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'AllergoCare';

  @override
  String get welcome => 'Bienvenue';

  @override
  String get welcomeBackLogin => 'Content de vous revoir !';

  @override
  String get loginPrompt => 'Connectez-vous pour continuer';

  @override
  String get email => 'Adresse Email';

  @override
  String get emailRequired => 'L\'email est requis';

  @override
  String get invalidEmail => 'Email invalide';

  @override
  String get password => 'Mot de passe';

  @override
  String get passwordRequired => 'Le mot de passe est requis';

  @override
  String get passwordMinChars => 'Minimum 6 caractères';

  @override
  String get forgotPassword => 'Mot de passe oublié ?';

  @override
  String get loginButton => 'Se connecter';

  @override
  String get loginSuccess => '✅ Connexion réussie !';

  @override
  String get loginError => '❌ Email ou mot de passe incorrect';

  @override
  String get serverError => '❌ Erreur de connexion au serveur';

  @override
  String get newUser => 'Nouveau ici ?';

  @override
  String get createAccount => 'Créer un compte';

  @override
  String get login => 'Connexion';

  @override
  String get scanProduct => 'Scanner un produit';

  @override
  String get history => 'Mon Historique';

  @override
  String get settings => 'Paramètres';

  @override
  String get safe => 'Produit Sûr ✅';

  @override
  String danger(String allergen) {
    return 'DANGER : $allergen détecté ⚠️';
  }

  @override
  String get unknown => 'Produit inconnu ❓';

  @override
  String get scanIngredients => 'Scanner les ingrédients (Photo)';

  @override
  String get selectLanguage => 'Sélectionner la langue';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageFrench => 'Français';

  @override
  String get languageArabic => 'العربية';

  @override
  String get language => 'Langue';

  @override
  String get welcomeTitle => 'Bienvenue sur AllergoCare';

  @override
  String get welcomeSubtitle => 'Gérez vos allergies alimentaires en toute simplicité. Connectez-vous avec des experts.';

  @override
  String get startButton => 'Commencer';

  @override
  String get logout => 'Déconnexion';

  @override
  String get confirmLogout => 'Êtes-vous sûr de vouloir vous déconnecter ?';

  @override
  String get cancel => 'Annuler';

  @override
  String get yesLogout => 'Oui, me déconnecter';

  @override
  String get profileUpdated => 'Profil mis à jour avec succès !';

  @override
  String get connectionError => 'Erreur de connexion : ';

  @override
  String get addedToFavorites => 'Ajouté aux favoris ❤️';

  @override
  String get scanningProduct => 'Scanner un produit';

  @override
  String get noNotifications => 'Aucune notification pour le moment';

  @override
  String get myProfile => 'Mon Profil';

  @override
  String get save => 'Sauvegarder';

  @override
  String get myActivity => 'Mon Activité';

  @override
  String get myFavorites => 'Mes Favoris';

  @override
  String get records => 'Enregistrements';

  @override
  String get loading => 'Chargement...';

  @override
  String get recommended => 'Recommandés';

  @override
  String get latestPublications => 'Dernières Publications';

  @override
  String get nearbyEmergency => 'Urgence Proche';

  @override
  String get noComments => 'Aucun commentaire';

  @override
  String get beFirstToComment => 'Soyez le premier à commenter';

  @override
  String get replyToComments => 'Répondre aux commentaires...';

  @override
  String get publicationAdded => 'Publication ajoutée et enregistrée ✅';

  @override
  String get errorAddingPublication => 'Erreur lors de l\'ajout de la publication';

  @override
  String get replyAdded => 'Réponse ajoutée';

  @override
  String get myAllergies => 'Mes Allergies';

  @override
  String get selectSensitivities => 'Sélectionnez vos sensibilités';

  @override
  String get willAnalyzeProducts => 'Nous analyserons les produits scannés en fonction de ces choix.';

  @override
  String get validateProfile => 'Valider mon profil';

  @override
  String get chooseAtLeastOne => 'Choisissez au moins une option';

  @override
  String get savingError => 'Erreur lors de l\'enregistrement : ';

  @override
  String get scanner => 'Scanner';

  @override
  String get cameraPermissionRequired => 'L\'accès à la caméra est requis';

  @override
  String get grantPermission => 'Donner la permission';

  @override
  String get scanProductCamera => 'Scanner un produit';

  @override
  String get unknownProduct => 'Produit inconnu';

  @override
  String get qrCodeContent => 'Contenu du code : ';

  @override
  String get safeProduct => 'Produit Sûr pour vous ✅';

  @override
  String get dangerProduct => 'DANGER : ';

  @override
  String get productNotInDatabase => 'Produit absent de la base mondiale.';

  @override
  String get scanAgain => 'Scanner à nouveau';

  @override
  String get search => 'Rechercher (ex: Lait de riz, gluten-free...)';

  @override
  String get all => 'Tous';

  @override
  String get doctors => 'Médecins';

  @override
  String get shops => 'Magasins';

  @override
  String get noResults => 'Aucun résultat';

  @override
  String get doctor => 'Médecin';

  @override
  String get shop => 'Magasin';

  @override
  String get noElementFound => 'Aucun élément trouvé';

  @override
  String get alertsPage => 'Page Alertes en développement';

  @override
  String get comments => 'Commentaires';

  @override
  String get yourReply => 'Votre réponse';

  @override
  String get selectError => 'Erreur lors de la sélection';

  @override
  String get logoUpdated => 'Logo mis à jour';

  @override
  String get uploadError => 'Erreur lors de l\'upload';

  @override
  String get phoneRequired => 'Le téléphone est requis';

  @override
  String get phoneDigits => 'Le téléphone doit contenir 8 chiffres';

  @override
  String get phoneUpdated => 'Téléphone mis à jour';

  @override
  String get addressRequired => 'L\'adresse est requise';

  @override
  String get validUrlRequired => 'Veuillez entrer une URL valide';

  @override
  String get addressUpdated => 'Adresse mise à jour';

  @override
  String get responsible => 'Responsable';

  @override
  String get phone => 'Téléphone';

  @override
  String get locationLink => 'Lien de localisation';

  @override
  String get loadingError => 'Erreur de chargement';

  @override
  String get retry => 'Réessayer';

  @override
  String get noPublicationsAvailable => 'Aucune publication disponible';

  @override
  String get bestPublicationsRanking => 'Classement des meilleures publications';

  @override
  String get clickToSeeComments => 'Cliquez sur une publication pour voir les commentaires';

  @override
  String get errorLoadingData => 'Erreur chargement données: ';

  @override
  String get publicationDeleted => 'Publication supprimée';

  @override
  String get deleteError => 'Erreur lors de la suppression';

  @override
  String get verification => 'Vérification';

  @override
  String get codeSentTo => 'Code envoyé à : ';

  @override
  String get resendCode => 'Renvoyer le code';

  @override
  String get verifyCode => 'VÉRIFIER LE CODE';

  @override
  String get notReceivedCode => 'Code non reçu ?';

  @override
  String get checkSpamOrRequest => 'Vérifiez vos spams ou demandez un nouveau code';

  @override
  String get enterCompleteCode => '❌ Veuillez entrer le code complet';

  @override
  String get validCode => '✅ Code valide !';

  @override
  String get incorrectCode => '❌ Code incorrect';

  @override
  String get newCodeSent => '📨 Nouveau code envoyé !';

  @override
  String get editProduct => 'Modifier le produit';

  @override
  String get productPhoto => 'Photo du produit';

  @override
  String get delete => 'Supprimer';

  @override
  String get productName => 'Nom du produit';

  @override
  String get nameRequired => 'Le nom est requis';

  @override
  String get price => 'Prix (TND)';

  @override
  String get priceRequired => 'Le prix est requis';

  @override
  String get invalidPrice => 'Prix invalide';

  @override
  String get positivePriceRequired => 'Le prix doit être positif';

  @override
  String get ingredients => 'Ingrédients';

  @override
  String get description => 'Description';

  @override
  String get describeProduct => 'Décrivez votre produit...';

  @override
  String get descriptionRequired => 'La description est requise';

  @override
  String get saveChanges => 'Enregistrer les modifications';

  @override
  String get touchToChangePhoto => 'Touchez pour changer la photo';

  @override
  String get chooseFromGallery => 'Choisir depuis la galerie';

  @override
  String get imageSwitched => '🖼️ Image sélectionnée';

  @override
  String get selectionError => '❌ Erreur lors de la sélection';

  @override
  String get selectAtLeastCategory => 'Sélectionnez au moins une catégorie';

  @override
  String get productModified => '✅ Produit modifié !';

  @override
  String get error => '❌ Erreur: ';

  @override
  String get enterVerificationCode => 'Entrez le code à 6 chiffres envoyé à';

  @override
  String get enterCompleteCodeError => 'Veuillez entrer le code complet de 6 chiffres';

  @override
  String get verify => 'VÉRIFIER';

  @override
  String get emailVerifiedSuccess => '✅ Email vérifié avec succès !';

  @override
  String get afterVerificationMessage => 'Après vérification, votre compte sera soumis à l\'approbation d\'un administrateur.';

  @override
  String get errorSendingCode => '❌ Erreur lors de l\'envoi du code';

  @override
  String get notifications => 'Notifications';
}
