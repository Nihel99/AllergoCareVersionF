// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'AllergoCare';

  @override
  String get welcome => 'Welcome';

  @override
  String get welcomeBackLogin => 'Welcome back!';

  @override
  String get loginPrompt => 'Sign in to continue';

  @override
  String get email => 'Email Address';

  @override
  String get emailRequired => 'Email is required';

  @override
  String get invalidEmail => 'Invalid email address';

  @override
  String get password => 'Password';

  @override
  String get passwordRequired => 'Password is required';

  @override
  String get passwordMinChars => 'Minimum 6 characters';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get loginButton => 'Sign in';

  @override
  String get loginSuccess => '✅ Login successful!';

  @override
  String get loginError => '❌ Email or password incorrect';

  @override
  String get serverError => '❌ Server connection error';

  @override
  String get newUser => 'New here?';

  @override
  String get createAccount => 'Create an account';

  @override
  String get login => 'Login';

  @override
  String get scanProduct => 'Scan a product';

  @override
  String get history => 'My History';

  @override
  String get settings => 'Settings';

  @override
  String get safe => 'Safe Product ✅';

  @override
  String danger(String allergen) {
    return 'DANGER: $allergen detected ⚠️';
  }

  @override
  String get unknown => 'Unknown product ❓';

  @override
  String get scanIngredients => 'Scan ingredients (Photo)';

  @override
  String get selectLanguage => 'Select Language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageFrench => 'Français';

  @override
  String get languageArabic => 'العربية';

  @override
  String get language => 'Language';

  @override
  String get welcomeTitle => 'Welcome to AllergoCare';

  @override
  String get welcomeSubtitle => 'Manage your food allergies with ease. Connect with experts.';

  @override
  String get startButton => 'Get Started';

  @override
  String get logout => 'Logout';

  @override
  String get confirmLogout => 'Are you sure you want to logout?';

  @override
  String get cancel => 'Cancel';

  @override
  String get yesLogout => 'Yes, logout';

  @override
  String get profileUpdated => 'Profile updated successfully!';

  @override
  String get connectionError => 'Connection error: ';

  @override
  String get addedToFavorites => 'Added to favorites ❤️';

  @override
  String get scanningProduct => 'Scanning product';

  @override
  String get noNotifications => 'No notifications for now';

  @override
  String get myProfile => 'My Profile';

  @override
  String get save => 'Save';

  @override
  String get myActivity => 'My Activity';

  @override
  String get myFavorites => 'My Favorites';

  @override
  String get records => 'Records';

  @override
  String get loading => 'Loading...';

  @override
  String get recommended => 'Recommended';

  @override
  String get latestPublications => 'Latest Publications';

  @override
  String get nearbyEmergency => 'Nearby Emergency';

  @override
  String get noComments => 'No comments';

  @override
  String get beFirstToComment => 'Be the first to comment';

  @override
  String get replyToComments => 'Reply to comments...';

  @override
  String get publicationAdded => 'Publication added and saved ✅';

  @override
  String get errorAddingPublication => 'Error adding publication';

  @override
  String get replyAdded => 'Reply added';

  @override
  String get myAllergies => 'My Allergies';

  @override
  String get selectSensitivities => 'Select your sensitivities';

  @override
  String get willAnalyzeProducts => 'We will analyze scanned products based on these choices.';

  @override
  String get validateProfile => 'Validate my profile';

  @override
  String get chooseAtLeastOne => 'Choose at least one option';

  @override
  String get savingError => 'Error saving: ';

  @override
  String get scanner => 'Scanner';

  @override
  String get cameraPermissionRequired => 'Camera permission is required';

  @override
  String get grantPermission => 'Grant Permission';

  @override
  String get scanProductCamera => 'Scan a product with camera';

  @override
  String get unknownProduct => 'Unknown product';

  @override
  String get qrCodeContent => 'QR Code content: ';

  @override
  String get safeProduct => 'Safe product for you ✅';

  @override
  String get dangerProduct => 'DANGER: ';

  @override
  String get productNotInDatabase => 'Product not in global database.';

  @override
  String get scanAgain => 'Scan again';

  @override
  String get search => 'Search (ex: Rice milk, gluten-free...)';

  @override
  String get all => 'All';

  @override
  String get doctors => 'Doctors';

  @override
  String get shops => 'Shops';

  @override
  String get noResults => 'No results';

  @override
  String get doctor => 'Doctor';

  @override
  String get shop => 'Shop';

  @override
  String get noElementFound => 'No element found';

  @override
  String get alertsPage => 'Alerts page in development';

  @override
  String get comments => 'Comments';

  @override
  String get yourReply => 'Your reply';

  @override
  String get selectError => 'Error during selection';

  @override
  String get logoUpdated => 'Logo updated';

  @override
  String get uploadError => 'Error during upload';

  @override
  String get phoneRequired => 'Phone is required';

  @override
  String get phoneDigits => 'Phone must contain 8 digits';

  @override
  String get phoneUpdated => 'Phone updated';

  @override
  String get addressRequired => 'Address is required';

  @override
  String get validUrlRequired => 'Please enter a valid URL';

  @override
  String get addressUpdated => 'Address updated';

  @override
  String get responsible => 'Responsible';

  @override
  String get phone => 'Phone';

  @override
  String get locationLink => 'Location link';

  @override
  String get loadingError => 'Loading error';

  @override
  String get retry => 'Retry';

  @override
  String get noPublicationsAvailable => 'No publications available';

  @override
  String get bestPublicationsRanking => 'Ranking of best publications';

  @override
  String get clickToSeeComments => 'Click on a publication to see comments';

  @override
  String get errorLoadingData => 'Error loading data: ';

  @override
  String get publicationDeleted => 'Publication deleted';

  @override
  String get deleteError => 'Error during deletion';

  @override
  String get verification => 'Verification';

  @override
  String get codeSentTo => 'Code sent to: ';

  @override
  String get resendCode => 'Resend code';

  @override
  String get verifyCode => 'VERIFY CODE';

  @override
  String get notReceivedCode => 'Code not received?';

  @override
  String get checkSpamOrRequest => 'Check your spam or request a new code';

  @override
  String get enterCompleteCode => '❌ Please enter the complete code';

  @override
  String get validCode => '✅ Valid code!';

  @override
  String get incorrectCode => '❌ Incorrect code';

  @override
  String get newCodeSent => '📨 New code sent!';

  @override
  String get editProduct => 'Edit product';

  @override
  String get productPhoto => 'Product photo';

  @override
  String get delete => 'Delete';

  @override
  String get productName => 'Product name';

  @override
  String get nameRequired => 'Name is required';

  @override
  String get price => 'Price (TND)';

  @override
  String get priceRequired => 'Price is required';

  @override
  String get invalidPrice => 'Invalid price';

  @override
  String get positivePriceRequired => 'Price must be positive';

  @override
  String get ingredients => 'Ingredients';

  @override
  String get description => 'Description';

  @override
  String get describeProduct => 'Describe your product...';

  @override
  String get descriptionRequired => 'Description is required';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get touchToChangePhoto => 'Touch to change photo';

  @override
  String get chooseFromGallery => 'Choose from gallery';

  @override
  String get imageSwitched => '🖼️ Image selected';

  @override
  String get selectionError => '❌ Error during selection';

  @override
  String get selectAtLeastCategory => 'Select at least one category';

  @override
  String get productModified => '✅ Product modified!';

  @override
  String get error => '❌ Error: ';

  @override
  String get enterVerificationCode => 'Enter the 6-digit code sent to';

  @override
  String get enterCompleteCodeError => 'Please enter the complete 6-digit code';

  @override
  String get verify => 'VERIFY';

  @override
  String get emailVerifiedSuccess => '✅ Email verified successfully!';

  @override
  String get afterVerificationMessage => 'After verification, your account will be submitted for admin approval.';

  @override
  String get errorSendingCode => '❌ Error sending code';

  @override
  String get notifications => 'Notifications';
}
