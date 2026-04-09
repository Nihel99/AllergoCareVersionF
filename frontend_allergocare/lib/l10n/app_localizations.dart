import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'AllergoCare'**
  String get appTitle;

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get welcome;

  /// No description provided for @welcomeBackLogin.
  ///
  /// In en, this message translates to:
  /// **'Welcome back!'**
  String get welcomeBackLogin;

  /// No description provided for @loginPrompt.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue'**
  String get loginPrompt;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get email;

  /// No description provided for @emailRequired.
  ///
  /// In en, this message translates to:
  /// **'Email is required'**
  String get emailRequired;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Invalid email address'**
  String get invalidEmail;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @passwordRequired.
  ///
  /// In en, this message translates to:
  /// **'Password is required'**
  String get passwordRequired;

  /// No description provided for @passwordMinChars.
  ///
  /// In en, this message translates to:
  /// **'Minimum 6 characters'**
  String get passwordMinChars;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @loginButton.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginButton;

  /// No description provided for @loginSuccess.
  ///
  /// In en, this message translates to:
  /// **'✅ Login successful!'**
  String get loginSuccess;

  /// No description provided for @loginError.
  ///
  /// In en, this message translates to:
  /// **'❌ Email or password incorrect'**
  String get loginError;

  /// No description provided for @serverError.
  ///
  /// In en, this message translates to:
  /// **'❌ Server connection error'**
  String get serverError;

  /// No description provided for @newUser.
  ///
  /// In en, this message translates to:
  /// **'New here?'**
  String get newUser;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get createAccount;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @scanProduct.
  ///
  /// In en, this message translates to:
  /// **'Scan a product'**
  String get scanProduct;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'My History'**
  String get history;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @safe.
  ///
  /// In en, this message translates to:
  /// **'Safe Product ✅'**
  String get safe;

  /// No description provided for @danger.
  ///
  /// In en, this message translates to:
  /// **'DANGER: {allergen} detected ⚠️'**
  String danger(String allergen);

  /// No description provided for @unknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown product ❓'**
  String get unknown;

  /// No description provided for @scanIngredients.
  ///
  /// In en, this message translates to:
  /// **'Scan ingredients (Photo)'**
  String get scanIngredients;

  /// No description provided for @selectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select Language'**
  String get selectLanguage;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageFrench.
  ///
  /// In en, this message translates to:
  /// **'Français'**
  String get languageFrench;

  /// No description provided for @languageArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to AllergoCare'**
  String get welcomeTitle;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage your food allergies with ease. Connect with experts.'**
  String get welcomeSubtitle;

  /// No description provided for @startButton.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get startButton;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @confirmLogout.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to logout?'**
  String get confirmLogout;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @yesLogout.
  ///
  /// In en, this message translates to:
  /// **'Yes, logout'**
  String get yesLogout;

  /// No description provided for @profileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile updated successfully!'**
  String get profileUpdated;

  /// No description provided for @connectionError.
  ///
  /// In en, this message translates to:
  /// **'Connection error: '**
  String get connectionError;

  /// No description provided for @addedToFavorites.
  ///
  /// In en, this message translates to:
  /// **'Added to favorites ❤️'**
  String get addedToFavorites;

  /// No description provided for @scanningProduct.
  ///
  /// In en, this message translates to:
  /// **'Scanning product'**
  String get scanningProduct;

  /// No description provided for @noNotifications.
  ///
  /// In en, this message translates to:
  /// **'No notifications for now'**
  String get noNotifications;

  /// No description provided for @myProfile.
  ///
  /// In en, this message translates to:
  /// **'My Profile'**
  String get myProfile;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @myActivity.
  ///
  /// In en, this message translates to:
  /// **'My Activity'**
  String get myActivity;

  /// No description provided for @myFavorites.
  ///
  /// In en, this message translates to:
  /// **'My Favorites'**
  String get myFavorites;

  /// No description provided for @records.
  ///
  /// In en, this message translates to:
  /// **'Records'**
  String get records;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @recommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get recommended;

  /// No description provided for @latestPublications.
  ///
  /// In en, this message translates to:
  /// **'Latest Publications'**
  String get latestPublications;

  /// No description provided for @nearbyEmergency.
  ///
  /// In en, this message translates to:
  /// **'Nearby Emergency'**
  String get nearbyEmergency;

  /// No description provided for @noComments.
  ///
  /// In en, this message translates to:
  /// **'No comments'**
  String get noComments;

  /// No description provided for @beFirstToComment.
  ///
  /// In en, this message translates to:
  /// **'Be the first to comment'**
  String get beFirstToComment;

  /// No description provided for @replyToComments.
  ///
  /// In en, this message translates to:
  /// **'Reply to comments...'**
  String get replyToComments;

  /// No description provided for @publicationAdded.
  ///
  /// In en, this message translates to:
  /// **'Publication added and saved ✅'**
  String get publicationAdded;

  /// No description provided for @errorAddingPublication.
  ///
  /// In en, this message translates to:
  /// **'Error adding publication'**
  String get errorAddingPublication;

  /// No description provided for @replyAdded.
  ///
  /// In en, this message translates to:
  /// **'Reply added'**
  String get replyAdded;

  /// No description provided for @myAllergies.
  ///
  /// In en, this message translates to:
  /// **'My Allergies'**
  String get myAllergies;

  /// No description provided for @selectSensitivities.
  ///
  /// In en, this message translates to:
  /// **'Select your sensitivities'**
  String get selectSensitivities;

  /// No description provided for @willAnalyzeProducts.
  ///
  /// In en, this message translates to:
  /// **'We will analyze scanned products based on these choices.'**
  String get willAnalyzeProducts;

  /// No description provided for @validateProfile.
  ///
  /// In en, this message translates to:
  /// **'Validate my profile'**
  String get validateProfile;

  /// No description provided for @chooseAtLeastOne.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one option'**
  String get chooseAtLeastOne;

  /// No description provided for @savingError.
  ///
  /// In en, this message translates to:
  /// **'Error saving: '**
  String get savingError;

  /// No description provided for @scanner.
  ///
  /// In en, this message translates to:
  /// **'Scanner'**
  String get scanner;

  /// No description provided for @cameraPermissionRequired.
  ///
  /// In en, this message translates to:
  /// **'Camera permission is required'**
  String get cameraPermissionRequired;

  /// No description provided for @grantPermission.
  ///
  /// In en, this message translates to:
  /// **'Grant Permission'**
  String get grantPermission;

  /// No description provided for @scanProductCamera.
  ///
  /// In en, this message translates to:
  /// **'Scan a product with camera'**
  String get scanProductCamera;

  /// No description provided for @unknownProduct.
  ///
  /// In en, this message translates to:
  /// **'Unknown product'**
  String get unknownProduct;

  /// No description provided for @qrCodeContent.
  ///
  /// In en, this message translates to:
  /// **'QR Code content: '**
  String get qrCodeContent;

  /// No description provided for @safeProduct.
  ///
  /// In en, this message translates to:
  /// **'Safe product for you ✅'**
  String get safeProduct;

  /// No description provided for @dangerProduct.
  ///
  /// In en, this message translates to:
  /// **'DANGER: '**
  String get dangerProduct;

  /// No description provided for @productNotInDatabase.
  ///
  /// In en, this message translates to:
  /// **'Product not in global database.'**
  String get productNotInDatabase;

  /// No description provided for @scanAgain.
  ///
  /// In en, this message translates to:
  /// **'Scan again'**
  String get scanAgain;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search (ex: Rice milk, gluten-free...)'**
  String get search;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @doctors.
  ///
  /// In en, this message translates to:
  /// **'Doctors'**
  String get doctors;

  /// No description provided for @shops.
  ///
  /// In en, this message translates to:
  /// **'Shops'**
  String get shops;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'No results'**
  String get noResults;

  /// No description provided for @doctor.
  ///
  /// In en, this message translates to:
  /// **'Doctor'**
  String get doctor;

  /// No description provided for @shop.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get shop;

  /// No description provided for @noElementFound.
  ///
  /// In en, this message translates to:
  /// **'No element found'**
  String get noElementFound;

  /// No description provided for @alertsPage.
  ///
  /// In en, this message translates to:
  /// **'Alerts page in development'**
  String get alertsPage;

  /// No description provided for @comments.
  ///
  /// In en, this message translates to:
  /// **'Comments'**
  String get comments;

  /// No description provided for @yourReply.
  ///
  /// In en, this message translates to:
  /// **'Your reply'**
  String get yourReply;

  /// No description provided for @selectError.
  ///
  /// In en, this message translates to:
  /// **'Error during selection'**
  String get selectError;

  /// No description provided for @logoUpdated.
  ///
  /// In en, this message translates to:
  /// **'Logo updated'**
  String get logoUpdated;

  /// No description provided for @uploadError.
  ///
  /// In en, this message translates to:
  /// **'Error during upload'**
  String get uploadError;

  /// No description provided for @phoneRequired.
  ///
  /// In en, this message translates to:
  /// **'Phone is required'**
  String get phoneRequired;

  /// No description provided for @phoneDigits.
  ///
  /// In en, this message translates to:
  /// **'Phone must contain 8 digits'**
  String get phoneDigits;

  /// No description provided for @phoneUpdated.
  ///
  /// In en, this message translates to:
  /// **'Phone updated'**
  String get phoneUpdated;

  /// No description provided for @addressRequired.
  ///
  /// In en, this message translates to:
  /// **'Address is required'**
  String get addressRequired;

  /// No description provided for @validUrlRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid URL'**
  String get validUrlRequired;

  /// No description provided for @addressUpdated.
  ///
  /// In en, this message translates to:
  /// **'Address updated'**
  String get addressUpdated;

  /// No description provided for @responsible.
  ///
  /// In en, this message translates to:
  /// **'Responsible'**
  String get responsible;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @locationLink.
  ///
  /// In en, this message translates to:
  /// **'Location link'**
  String get locationLink;

  /// No description provided for @loadingError.
  ///
  /// In en, this message translates to:
  /// **'Loading error'**
  String get loadingError;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @noPublicationsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No publications available'**
  String get noPublicationsAvailable;

  /// No description provided for @bestPublicationsRanking.
  ///
  /// In en, this message translates to:
  /// **'Ranking of best publications'**
  String get bestPublicationsRanking;

  /// No description provided for @clickToSeeComments.
  ///
  /// In en, this message translates to:
  /// **'Click on a publication to see comments'**
  String get clickToSeeComments;

  /// No description provided for @errorLoadingData.
  ///
  /// In en, this message translates to:
  /// **'Error loading data: '**
  String get errorLoadingData;

  /// No description provided for @publicationDeleted.
  ///
  /// In en, this message translates to:
  /// **'Publication deleted'**
  String get publicationDeleted;

  /// No description provided for @deleteError.
  ///
  /// In en, this message translates to:
  /// **'Error during deletion'**
  String get deleteError;

  /// No description provided for @verification.
  ///
  /// In en, this message translates to:
  /// **'Verification'**
  String get verification;

  /// No description provided for @codeSentTo.
  ///
  /// In en, this message translates to:
  /// **'Code sent to: '**
  String get codeSentTo;

  /// No description provided for @resendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get resendCode;

  /// No description provided for @verifyCode.
  ///
  /// In en, this message translates to:
  /// **'VERIFY CODE'**
  String get verifyCode;

  /// No description provided for @notReceivedCode.
  ///
  /// In en, this message translates to:
  /// **'Code not received?'**
  String get notReceivedCode;

  /// No description provided for @checkSpamOrRequest.
  ///
  /// In en, this message translates to:
  /// **'Check your spam or request a new code'**
  String get checkSpamOrRequest;

  /// No description provided for @enterCompleteCode.
  ///
  /// In en, this message translates to:
  /// **'❌ Please enter the complete code'**
  String get enterCompleteCode;

  /// No description provided for @validCode.
  ///
  /// In en, this message translates to:
  /// **'✅ Valid code!'**
  String get validCode;

  /// No description provided for @incorrectCode.
  ///
  /// In en, this message translates to:
  /// **'❌ Incorrect code'**
  String get incorrectCode;

  /// No description provided for @newCodeSent.
  ///
  /// In en, this message translates to:
  /// **'📨 New code sent!'**
  String get newCodeSent;

  /// No description provided for @editProduct.
  ///
  /// In en, this message translates to:
  /// **'Edit product'**
  String get editProduct;

  /// No description provided for @productPhoto.
  ///
  /// In en, this message translates to:
  /// **'Product photo'**
  String get productPhoto;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @productName.
  ///
  /// In en, this message translates to:
  /// **'Product name'**
  String get productName;

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get nameRequired;

  /// No description provided for @price.
  ///
  /// In en, this message translates to:
  /// **'Price (TND)'**
  String get price;

  /// No description provided for @priceRequired.
  ///
  /// In en, this message translates to:
  /// **'Price is required'**
  String get priceRequired;

  /// No description provided for @invalidPrice.
  ///
  /// In en, this message translates to:
  /// **'Invalid price'**
  String get invalidPrice;

  /// No description provided for @positivePriceRequired.
  ///
  /// In en, this message translates to:
  /// **'Price must be positive'**
  String get positivePriceRequired;

  /// No description provided for @ingredients.
  ///
  /// In en, this message translates to:
  /// **'Ingredients'**
  String get ingredients;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @describeProduct.
  ///
  /// In en, this message translates to:
  /// **'Describe your product...'**
  String get describeProduct;

  /// No description provided for @descriptionRequired.
  ///
  /// In en, this message translates to:
  /// **'Description is required'**
  String get descriptionRequired;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @touchToChangePhoto.
  ///
  /// In en, this message translates to:
  /// **'Touch to change photo'**
  String get touchToChangePhoto;

  /// No description provided for @chooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get chooseFromGallery;

  /// No description provided for @imageSwitched.
  ///
  /// In en, this message translates to:
  /// **'🖼️ Image selected'**
  String get imageSwitched;

  /// No description provided for @selectionError.
  ///
  /// In en, this message translates to:
  /// **'❌ Error during selection'**
  String get selectionError;

  /// No description provided for @selectAtLeastCategory.
  ///
  /// In en, this message translates to:
  /// **'Select at least one category'**
  String get selectAtLeastCategory;

  /// No description provided for @productModified.
  ///
  /// In en, this message translates to:
  /// **'✅ Product modified!'**
  String get productModified;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'❌ Error: '**
  String get error;

  /// No description provided for @enterVerificationCode.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code sent to'**
  String get enterVerificationCode;

  /// No description provided for @enterCompleteCodeError.
  ///
  /// In en, this message translates to:
  /// **'Please enter the complete 6-digit code'**
  String get enterCompleteCodeError;

  /// No description provided for @verify.
  ///
  /// In en, this message translates to:
  /// **'VERIFY'**
  String get verify;

  /// No description provided for @emailVerifiedSuccess.
  ///
  /// In en, this message translates to:
  /// **'✅ Email verified successfully!'**
  String get emailVerifiedSuccess;

  /// No description provided for @afterVerificationMessage.
  ///
  /// In en, this message translates to:
  /// **'After verification, your account will be submitted for admin approval.'**
  String get afterVerificationMessage;

  /// No description provided for @errorSendingCode.
  ///
  /// In en, this message translates to:
  /// **'❌ Error sending code'**
  String get errorSendingCode;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return AppLocalizationsEn();
    case 'fr': return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
