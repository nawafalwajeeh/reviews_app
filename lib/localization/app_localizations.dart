import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class GlobalLocaleHelper {
  static AppLocalizations get _loc {
    final context = Get.key.currentContext;
    if (context != null) {
      try {
        return AppLocalizations.of(context);
      } catch (_) {
        // Fallback if context exists but Localizations not yet available
      }
    }
    // Return a default instance with English locale as fallback
    return AppLocalizations(const Locale('ar', 'SA'));
  }
}

// Create a short alias for even quicker access
AppLocalizations get txt => GlobalLocaleHelper._loc;

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        AppLocalizations(const Locale('ar', 'SA'));
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static final Map<String, Map<String, String>> _localizedValues = {
    'en': {},
    'ar': {},
    'de': {},
    'es': {},
    'fr': {},
    'it': {},
    'ja': {},
    'ko': {},
    'pt': {},
    'ru': {},
    'zh': {},
  };

  Future<bool> load() async {
    // Load English strings
    String enData = await rootBundle.loadString('assets/l10n/intl_en.arb');
    _localizedValues['en'] = _parseArbFile(enData);

    // Load Arabic strings
    String arData = await rootBundle.loadString('assets/l10n/intl_ar.arb');
    _localizedValues['ar'] = _parseArbFile(arData);

    // Load German strings
    String deData = await rootBundle.loadString('assets/l10n/intl_de.arb');
    _localizedValues['de'] = _parseArbFile(deData);

    // Load Spanish strings
    String esData = await rootBundle.loadString('assets/l10n/intl_es.arb');
    _localizedValues['es'] = _parseArbFile(esData);

    // Load French strings
    String frData = await rootBundle.loadString('assets/l10n/intl_fr.arb');
    _localizedValues['fr'] = _parseArbFile(frData);

    // Load Hindi strings
    String hiData = await rootBundle.loadString('assets/l10n/intl_hi.arb');
    _localizedValues['hi'] = _parseArbFile(hiData);

    // Load Italian strings
    String itData = await rootBundle.loadString('assets/l10n/intl_it.arb');
    _localizedValues['it'] = _parseArbFile(itData);

    // Load Japanese strings
    String jaData = await rootBundle.loadString('assets/l10n/intl_ja.arb');
    _localizedValues['ja'] = _parseArbFile(jaData);

    // Load Korean strings
    String koData = await rootBundle.loadString('assets/l10n/intl_ko.arb');
    _localizedValues['ko'] = _parseArbFile(koData);

    // Load Portuguese strings
    String ptData = await rootBundle.loadString('assets/l10n/intl_pt.arb');
    _localizedValues['pt'] = _parseArbFile(ptData);

    // Load Russian strings
    String ruData = await rootBundle.loadString('assets/l10n/intl_ru.arb');
    _localizedValues['ru'] = _parseArbFile(ruData);

    // Load Chinese strings
    String zhData = await rootBundle.loadString('assets/l10n/intl_zh.arb');
    _localizedValues['zh'] = _parseArbFile(zhData);

    return true;
  }

  Map<String, String> _parseArbFile(String data) {
    Map<String, dynamic> json = _parseJson(data);
    Map<String, String> result = {};

    json.forEach((key, value) {
      if (!key.startsWith('@@') && key != '@locale' && value is String) {
        result[key] = value;
      }
    });

    return result;
  }

  Map<String, dynamic> _parseJson(String data) {
    // Simple JSON parser for ARB files
    // In a real app, you'd use dart:convert jsonDecode
    // This is a simplified version
    data = data.replaceAll('\n', '').replaceAll('\r', '');
    Map<String, dynamic> result = {};
    RegExp pattern = RegExp(r'"([^"]+)":\s*"([^"]*)"');

    for (var match in pattern.allMatches(data)) {
      if (match.groupCount >= 2) {
        String key = match.group(1)!;
        String value = match.group(2)!;
        result[key] = value;
      }
    }

    return result;
  }

  String get appName =>
      _localizedValues[locale.languageCode]?['appName'] ?? 'Places';
  String get skip => _localizedValues[locale.languageCode]?['skip'] ?? 'Skip';
  String get done => _localizedValues[locale.languageCode]?['done'] ?? 'Done';
  String get submit =>
      _localizedValues[locale.languageCode]?['submit'] ?? 'Submit';
  String get continueText =>
      _localizedValues[locale.languageCode]?['continue'] ?? 'Continue';
  String get logout =>
      _localizedValues[locale.languageCode]?['logout'] ?? 'Logout';
  String get searchInStore =>
      _localizedValues[locale.languageCode]?['searchInStore'] ??
      'Search in Store';

  // OnBoarding Texts
  String get onBoardingTitle1 =>
      _localizedValues[locale.languageCode]?['onBoardingTitle1'] ??
      'Discover Local Gems';
  String get onBoardingTitle2 =>
      _localizedValues[locale.languageCode]?['onBoardingTitle2'] ??
      'Share Your Honest Reviews';
  String get onBoardingTitle3 =>
      _localizedValues[locale.languageCode]?['onBoardingTitle3'] ??
      'Build a Trusted Community';
  String get loggedInWithGoogle =>
      _localizedValues[locale.languageCode]?['loggedInWithGoogle'] ??
      'Logged in with Google';
  String get roleAdmin =>
      _localizedValues[locale.languageCode]?['roleAdmin'] ?? 'Admin';
  String get roleCreator =>
      _localizedValues[locale.languageCode]?['roleCreator'] ?? 'Creator';
  String get roleSuperAdmin =>
      _localizedValues[locale.languageCode]?['roleSuperAdmin'] ?? 'Super Admin';
  String get roleSystem =>
      _localizedValues[locale.languageCode]?['roleSystem'] ?? 'System';
  String get roleUser =>
      _localizedValues[locale.languageCode]?['roleUser'] ?? 'User';
  String get chartGst =>
      _localizedValues[locale.languageCode]?['chartGst'] ?? 'Gst';
  String get chartPlc =>
      _localizedValues[locale.languageCode]?['chartPlc'] ?? 'Plc';
  String get chartPnd =>
      _localizedValues[locale.languageCode]?['chartPnd'] ?? 'Pnd';
  String get chartPst =>
      _localizedValues[locale.languageCode]?['chartPst'] ?? 'Pst';
  String get chartReg =>
      _localizedValues[locale.languageCode]?['chartReg'] ?? 'Reg';
  String get chartRes =>
      _localizedValues[locale.languageCode]?['chartRes'] ?? 'Res';
  String get admin =>
      _localizedValues[locale.languageCode]?['admin'] ?? 'Admin';
  String get user => _localizedValues[locale.languageCode]?['user'] ?? 'User';
  String get superAdmin =>
      _localizedValues[locale.languageCode]?['superAdmin'] ?? 'Super Admin';
  String get warningMessage =>
      _localizedValues[locale.languageCode]?['warningMessage'] ??
      'Warning Message';
  String get writeMessage =>
      _localizedValues[locale.languageCode]?['writeMessage'] ?? 'Write Message';
  String get sendToAll =>
      _localizedValues[locale.languageCode]?['sendToAll'] ?? 'Send to All';
  String get sendCustomNotification =>
      _localizedValues[locale.languageCode]?['sendCustomNotification'] ??
      'Send Custom Notification';
  String sendToUsersCount(int count) =>
      (_localizedValues[locale.languageCode]?['sendToUsersCount'] ??
              'Send to {count} users')
          .replaceAll('{count}', count.toString());
  String get yourLocation =>
      _localizedValues[locale.languageCode]?['yourLocation'] ?? 'Your Location';
  String get couldNotLoadPlaces =>
      _localizedValues[locale.languageCode]?['couldNotLoadPlaces'] ??
      'Could not load places';

  String get deleteUser =>
      _localizedValues[locale.languageCode]?['deleteUser'] ?? 'Delete User';
  String get deleteUserConfirm =>
      _localizedValues[locale.languageCode]?['deleteUserConfirm'] ??
      'Are you sure you want to delete this user?';

  String get onBoardingSubTitle1 =>
      _localizedValues[locale.languageCode]?['onBoardingSubTitle1'] ??
      'Explore a world of unique places...';
  String get onBoardingSubTitle2 =>
      _localizedValues[locale.languageCode]?['onBoardingSubTitle2'] ??
      'Your insights help others...';
  String get onBoardingSubTitle3 =>
      _localizedValues[locale.languageCode]?['onBoardingSubTitle3'] ??
      'Join fellow explorers...';

  String get removeQuestion =>
      _localizedValues[locale.languageCode]?['removeQuestion'] ??
      'Remove Question';

  // Authentication Forms
  String get name => _localizedValues[locale.languageCode]?['name'] ?? 'Name';
  String get firstName =>
      _localizedValues[locale.languageCode]?['firstName'] ?? 'First Name';
  String get lastName =>
      _localizedValues[locale.languageCode]?['lastName'] ?? 'Last Name';
  String get email =>
      _localizedValues[locale.languageCode]?['email'] ?? 'E-Mail';
  String get password =>
      _localizedValues[locale.languageCode]?['password'] ?? 'Password';
  String get newPassword =>
      _localizedValues[locale.languageCode]?['newPassword'] ?? 'New Password';
  String get username =>
      _localizedValues[locale.languageCode]?['username'] ?? 'Username';
  String get gender =>
      _localizedValues[locale.languageCode]?['gender'] ?? 'Gender';
  String get birthDate =>
      _localizedValues[locale.languageCode]?['birthDate'] ?? 'Birth Date';
  String get phoneNo =>
      _localizedValues[locale.languageCode]?['phoneNo'] ?? 'Phone Number';
  String get rememberMe =>
      _localizedValues[locale.languageCode]?['rememberMe'] ?? 'Remember Me';
  String get forgetPassword =>
      _localizedValues[locale.languageCode]?['forgetPassword'] ??
      'Forget Password?';
  String get signIn =>
      _localizedValues[locale.languageCode]?['signIn'] ?? 'Sign In';
  String get createAccount =>
      _localizedValues[locale.languageCode]?['createAccount'] ??
      'Create Account';
  String get orSignInWith =>
      _localizedValues[locale.languageCode]?['orSignInWith'] ??
      'or sign in with';
  String get orSignUpWith =>
      _localizedValues[locale.languageCode]?['orSignUpWith'] ??
      'or sign up with';
  String get iAgreeTo =>
      _localizedValues[locale.languageCode]?['iAgreeTo'] ?? 'I agree to';
  String get privacyPolicy =>
      _localizedValues[locale.languageCode]?['privacyPolicy'] ??
      'Privacy Policy';
  String get termsOfUse =>
      _localizedValues[locale.languageCode]?['termsOfUse'] ?? 'Terms of use';
  String get verificationCode =>
      _localizedValues[locale.languageCode]?['verificationCode'] ??
      'verificationCode';
  String get resendEmail =>
      _localizedValues[locale.languageCode]?['resendEmail'] ?? 'Resend Email';
  String get resendEmailIn =>
      _localizedValues[locale.languageCode]?['resendEmailIn'] ??
      'Resend email in';

  // Authentication Headings
  String get loginTitle =>
      _localizedValues[locale.languageCode]?['loginTitle'] ?? 'Welcome back,';
  String get loginSubTitle =>
      _localizedValues[locale.languageCode]?['loginSubTitle'] ??
      'Login to continue reviewing your favorite places.';
  String get signupTitle =>
      _localizedValues[locale.languageCode]?['signupTitle'] ??
      "Let's create your account";
  String get forgetPasswordTitle =>
      _localizedValues[locale.languageCode]?['forgetPasswordTitle'] ??
      'Forget password';
  String get forgetPasswordSubTitle =>
      _localizedValues[locale.languageCode]?['forgetPasswordSubTitle'] ??
      "Don't worry sometimes people can forget too...";

  // Places
  String get popularPlaces =>
      _localizedValues[locale.languageCode]?['popularPlaces'] ??
      'Popular Places';
  String get homeAppbarTitle =>
      _localizedValues[locale.languageCode]?['homeAppbarTitle'] ??
      'Good day for discovering';
  String get homeAppbarSubTitle =>
      _localizedValues[locale.languageCode]?['homeAppbarSubTitle'] ??
      'Nawaf Alwajeeh';

  // Navigation
  String get navigationHome =>
      _localizedValues[locale.languageCode]?['navigationHome'] ?? 'Home';
  String get navigationPlaces =>
      _localizedValues[locale.languageCode]?['navigationPlaces'] ?? 'Places';
  String get navigationMap =>
      _localizedValues[locale.languageCode]?['navigationMap'] ?? 'Map';
  String get navigationWishlist =>
      _localizedValues[locale.languageCode]?['navigationWishlist'] ??
      'Wishlist';
  String get navigationPosts =>
      _localizedValues[locale.languageCode]?['navigationPosts'] ?? 'Posts';
  String get navigationProfile =>
      _localizedValues[locale.languageCode]?['navigationProfile'] ?? 'Profile';

  // Favorites
  String get favorites =>
      _localizedValues[locale.languageCode]?['favorites'] ?? 'Favorites';
  String get searchForFavoritePlace =>
      _localizedValues[locale.languageCode]?['searchForFavoritePlace'] ??
      'Search for favorite place';
  String get wishlistEmpty =>
      _localizedValues[locale.languageCode]?['wishlistEmpty'] ??
      'Whoops! Wishlist is Empty...';
  String get letsAddSome =>
      _localizedValues[locale.languageCode]?['letsAddSome'] ?? "Let's add some";

  // Search
  String get searchPlaces =>
      _localizedValues[locale.languageCode]?['searchPlaces'] ?? 'Search Places';
  String get searchPlacesCategories =>
      _localizedValues[locale.languageCode]?['searchPlacesCategories'] ??
      'Search places, categories...';
  String get changeLayout =>
      _localizedValues[locale.languageCode]?['changeLayout'] ?? 'Change Layout';
  String get contentNotFound =>
      _localizedValues[locale.languageCode]?['contentNotFound'] ??
      'Content Not Found';
  String get contentProbablyDeleted =>
      _localizedValues[locale.languageCode]?['contentProbablyDeleted'] ??
      'This content is seemingly deleted or removed';
  String get cancel =>
      _localizedValues[locale.languageCode]?['cancel'] ?? 'Cancel';
  String get noPlacesFound =>
      _localizedValues[locale.languageCode]?['noPlacesFound'] ??
      'No places found';
  String get tryDifferentKeywords =>
      _localizedValues[locale.languageCode]?['tryDifferentKeywords'] ??
      'Try searching with different keywords...';
  String get clearSearch =>
      _localizedValues[locale.languageCode]?['clearSearch'] ?? 'Clear Search';
  String get browseCategories =>
      _localizedValues[locale.languageCode]?['browseCategories'] ??
      'Browse Categories';
  String get trendingPlaces =>
      _localizedValues[locale.languageCode]?['trendingPlaces'] ??
      'Trending Places';
  String get allCategories =>
      _localizedValues[locale.languageCode]?['allCategories'] ??
      'All Categories';
  String get viewAll =>
      _localizedValues[locale.languageCode]?['viewAll'] ?? 'View All';
  String get exploreAllCategories =>
      _localizedValues[locale.languageCode]?['exploreAllCategories'] ??
      'Explore all categories';

  // Reviews & Comments
  String get ratingReviews =>
      _localizedValues[locale.languageCode]?['ratingReviews'] ??
      'Rating & Reviews';
  String get ratingsVerified =>
      _localizedValues[locale.languageCode]?['ratingsVerified'] ??
      'Ratings and reviews are verified...';
  String get reviews =>
      _localizedValues[locale.languageCode]!['reviews'] ?? 'reviews';
  String get review =>
      _localizedValues[locale.languageCode]!['review'] ?? 'review';
  String get noReviewsFound =>
      _localizedValues[locale.languageCode]?['noReviewsFound'] ??
      'No reviews found for this place.';

  String get comments =>
      _localizedValues[locale.languageCode]?['comments'] ?? 'Comments';
  String get noCommentsYet =>
      _localizedValues[locale.languageCode]?['noCommentsYet'] ??
      'No comments yet';
  String get beFirstToComment =>
      _localizedValues[locale.languageCode]?['beFirstToComment'] ??
      'Be the first to comment!';

  // Place Details
  String get description =>
      _localizedValues[locale.languageCode]?['description'] ?? 'Description';
  String get tags => _localizedValues[locale.languageCode]?['tags'] ?? 'Tags';
  String get locationOnMap =>
      _localizedValues[locale.languageCode]?['locationOnMap'] ??
      'Location on Map';
  String get locationCoordinates =>
      _localizedValues[locale.languageCode]?['locationCoordinates'] ??
      'Location Coordinates';

  // Review Writing
  String get writeReview =>
      _localizedValues[locale.languageCode]?['writeReview'] ?? 'Write a Review';
  String get editReview =>
      _localizedValues[locale.languageCode]?['editReview'] ??
      'Edit Your Review';
  String get yourReviewSubmitted =>
      _localizedValues[locale.languageCode]?['yourReviewSubmitted'] ??
      'Your Review (Submitted)';
  String get rateExperience =>
      _localizedValues[locale.languageCode]?['rateExperience'] ??
      'Rate your experience *';
  String get shareExperience =>
      _localizedValues[locale.languageCode]?['shareExperience'] ??
      'Share your experience... *';
  String get additionalQuestions =>
      _localizedValues[locale.languageCode]?['additionalQuestions'] ??
      'Additional Questions';
  String get updateReview =>
      _localizedValues[locale.languageCode]?['updateReview'] ?? 'Update Review';
  String get deleteReview =>
      _localizedValues[locale.languageCode]?['deleteReview'] ?? 'Delete Review';
  String get deleteReviewConfirmation =>
      _localizedValues[locale.languageCode]?['deleteReviewConfirmation'] ??
      'Are you sure you want to delete your review?...';

  // QR Code
  String get placeQRCode =>
      _localizedValues[locale.languageCode]?['placeQRCode'] ?? 'Place QR Code';
  String get scanToView =>
      _localizedValues[locale.languageCode]?['scanToView'] ??
      'Scan to view this place';
  String get sharePDF =>
      _localizedValues[locale.languageCode]?['sharePDF'] ?? 'Share PDF';
  String get savePDF =>
      _localizedValues[locale.languageCode]?['savePDF'] ?? 'Save PDF';

  // Place Creation
  String get discoverPlaces =>
      _localizedValues[locale.languageCode]?['discoverPlaces'] ??
      'Discover Places';
  String get createNewPlace =>
      _localizedValues[locale.languageCode]?['createNewPlace'] ??
      'Create New Place';
  String get shareFavoriteSpot =>
      _localizedValues[locale.languageCode]?['shareFavoriteSpot'] ??
      'Share your favorite spot with the community';
  String get editPlace =>
      _localizedValues[locale.languageCode]?['editPlace'] ?? 'Edit Place';
  String get updatePlaceInfo =>
      _localizedValues[locale.languageCode]?['updatePlaceInfo'] ??
      'Update your place information';

  // Form Fields
  String get placeName =>
      _localizedValues[locale.languageCode]?['placeName'] ?? 'Place Name';
  String get enterPlaceName =>
      _localizedValues[locale.languageCode]?['enterPlaceName'] ??
      'Enter the name of this place';
  String get selectCategory =>
      _localizedValues[locale.languageCode]?['selectCategory'] ??
      'Select Category';
  String get placeAddress =>
      _localizedValues[locale.languageCode]?['placeAddress'] ?? 'Place Address';
  String get placeDescription =>
      _localizedValues[locale.languageCode]?['placeDescription'] ??
      'Place Description';
  String get change =>
      _localizedValues[locale.languageCode]?['change'] ?? 'Change';
  String get selectAddress =>
      _localizedValues[locale.languageCode]?['selectAddress'] ??
      'Select Address';
  String get enterDescription =>
      _localizedValues[locale.languageCode]?['enterDescription'] ??
      'Tell us what makes this place special...';
  String get enterPhoneNumber =>
      _localizedValues[locale.languageCode]?['enterPhoneNumber'] ??
      'Enter your phone number';
  String get websiteUrlOptional =>
      _localizedValues[locale.languageCode]?['websiteUrlOptional'] ??
      'Website URL (Optional)';

  // Guidelines
  String get communityGuidelines =>
      _localizedValues[locale.languageCode]?['communityGuidelines'] ??
      'Community Guidelines';
  String get ensureAppropriate =>
      _localizedValues[locale.languageCode]?['ensureAppropriate'] ??
      'Please ensure your place is appropriate...';

  // Photos
  String get addPhotos =>
      _localizedValues[locale.languageCode]?['addPhotos'] ??
      'Add Photos or Videos';

  String get addVideos =>
      _localizedValues[locale.languageCode]?['addVideos'] ?? 'Add Videos';

  //     (_localizedValues[locale.languageCode]?['uploadPhotos'] ??
  //             'Upload up to {maxImages} photos and {maxVideos} of this place')
  //         .replaceAll('{maxImages}', maxImages.toString());

  String get existingPhotos =>
      _localizedValues[locale.languageCode]?['existingPhotos'] ??
      'Existing Photos';

  String get newPhotos =>
      _localizedValues[locale.languageCode]?['newPhotos'] ?? 'New Photos';

  // Custom Questions
  String get customQuestionsOptional =>
      _localizedValues[locale.languageCode]?['customQuestionsOptional'] ??
      'Custom Questions (Optional)';
  String get addQuestion =>
      _localizedValues[locale.languageCode]?['addQuestion'] ?? 'Add Question';
  String get noCustomQuestions =>
      _localizedValues[locale.languageCode]?['noCustomQuestions'] ??
      'No custom questions added';
  String get addUpToQuestions =>
      _localizedValues[locale.languageCode]?['addUpToQuestions'] ??
      'Tap the + button to add up to 4 optional questions';
  String get question =>
      _localizedValues[locale.languageCode]?['question'] ?? 'Question';
  String get enterQuestion =>
      _localizedValues[locale.languageCode]?['enterQuestion'] ??
      'Enter your question here...';
  String get answerType =>
      _localizedValues[locale.languageCode]?['answerType'] ?? 'Answer Type';
  String get required =>
      _localizedValues[locale.languageCode]?['required'] ?? 'Required';
  String get starRating =>
      _localizedValues[locale.languageCode]?['starRating'] ?? 'Star Rating';
  String get yesNo =>
      _localizedValues[locale.languageCode]?['yesNo'] ?? 'Yes/No';
  String get textAnswer =>
      _localizedValues[locale.languageCode]?['textAnswer'] ?? 'Text Answer';

  // Premium Features
  String get premiumFeatures =>
      _localizedValues[locale.languageCode]?['premiumFeatures'] ??
      'Premium Features';
  String get unlockPremium =>
      _localizedValues[locale.languageCode]?['unlockPremium'] ??
      'Unlock Premium';
  String get getUnlimitedAccess =>
      _localizedValues[locale.languageCode]?['getUnlimitedAccess'] ??
      'Get unlimited access to premium features...';
  String get everythingYouNeed =>
      _localizedValues[locale.languageCode]?['everythingYouNeed'] ??
      'Everything you need for the perfect review experience';

  // Subscription
  String get subscriptionStatus =>
      _localizedValues[locale.languageCode]?['subscriptionStatus'] ??
      'Subscription Status';
  String get manage =>
      _localizedValues[locale.languageCode]?['manage'] ?? 'Manage';
  String get premiumMember =>
      _localizedValues[locale.languageCode]?['premiumMember'] ??
      'Premium Member';
  String get expires =>
      _localizedValues[locale.languageCode]?['expires'] ?? 'Expires';
  String get active =>
      _localizedValues[locale.languageCode]?['active'] ?? 'ACTIVE';
  String get createPlaces =>
      _localizedValues[locale.languageCode]?['createPlaces'] ?? 'Create Places';
  String get upgrade =>
      _localizedValues[locale.languageCode]?['upgrade'] ?? 'Upgrade';
  String get premiumFeature =>
      _localizedValues[locale.languageCode]?['premiumFeature'] ??
      'Premium Feature';
  String get upgradeToCreate =>
      _localizedValues[locale.languageCode]?['upgradeToCreate'] ??
      'Upgrade to create unlimited places';

  // Network
  String get internetConnected =>
      _localizedValues[locale.languageCode]?['internetConnected'] ??
      'Internet is Connected';
  String get noInternetConnection =>
      _localizedValues[locale.languageCode]?['noInternetConnection'] ??
      'No Internet Connection';

  // Validation Messages
  String validationRequired(String fieldName) =>
      (_localizedValues[locale.languageCode]?['validationRequired'] ??
              '{fieldName} is required.')
          .replaceAll('{fieldName}', fieldName);
  String get validationUsername =>
      _localizedValues[locale.languageCode]?['validationUsername'] ??
      'Username is not valid.';
  String get validationEmail =>
      _localizedValues[locale.languageCode]?['validationEmail'] ??
      'Invalid email address.';
  String get validationPassword =>
      _localizedValues[locale.languageCode]?['validationPassword'] ??
      'Password must be at least 6 characters long...';
  String get validationPhone =>
      _localizedValues[locale.languageCode]?['validationPhone'] ??
      'Invalid phone number format (12 digits required).';
  String get validationWebsite =>
      _localizedValues[locale.languageCode]?['validationWebsite'] ??
      'Please enter a valid website URL...';
  // Profile Screen Getters
  String get profile =>
      _localizedValues[locale.languageCode]?['profile'] ?? 'Profile';
  String get changeProfilePicture =>
      _localizedValues[locale.languageCode]?['changeProfilePicture'] ??
      'Change Profile Picture';
  String get profileInformation =>
      _localizedValues[locale.languageCode]?['profileInformation'] ??
      'Profile Information';
  String get personalInformation =>
      _localizedValues[locale.languageCode]?['personalInformation'] ??
      'Personal Information';
  String get userId =>
      _localizedValues[locale.languageCode]?['userId'] ?? 'User ID';
  String get phoneNumber =>
      _localizedValues[locale.languageCode]?['phoneNumber'] ?? 'Phone Number';
  String get dateOfBirth =>
      _localizedValues[locale.languageCode]?['dateOfBirth'] ?? 'Date of Birth';
  String get closeAccount =>
      _localizedValues[locale.languageCode]?['closeAccount'] ?? 'Close Account';
  String get copied =>
      _localizedValues[locale.languageCode]?['copied'] ?? 'Copied';
  String get userIdCopied =>
      _localizedValues[locale.languageCode]?['userIdCopied'] ??
      'User ID copied to clipboard';
  String get notSet =>
      _localizedValues[locale.languageCode]?['notSet'] ?? 'Not set';
  String get male => _localizedValues[locale.languageCode]?['male'] ?? 'Male';
  String get female =>
      _localizedValues[locale.languageCode]?['female'] ?? 'Female';
  String get other =>
      _localizedValues[locale.languageCode]?['other'] ?? 'Other';

  // Bio
  String get bio => _localizedValues[locale.languageCode]?['bio'] ?? 'Bio';
  String get changeBio =>
      _localizedValues[locale.languageCode]?['changeBio'] ?? 'Change Bio';
  String get clickToAddBio =>
      _localizedValues[locale.languageCode]?['clickToAddBio'] ??
      'Click to add bio';
  String get bioDescription =>
      _localizedValues[locale.languageCode]?['bioDescription'] ??
      'Use this space to tell others about yourself, what you love, etc.';
  String get profileUpdated =>
      _localizedValues[locale.languageCode]?['profileUpdated'] ??
      'Profile information updated successfully';
  // Settings Screen Getters
  String get account =>
      _localizedValues[locale.languageCode]?['account'] ?? 'Account';
  String get accountSettings =>
      _localizedValues[locale.languageCode]?['accountSettings'] ??
      'Account Settings';
  String get appSettings =>
      _localizedValues[locale.languageCode]?['appSettings'] ?? 'App Settings';
  String get darkMode =>
      _localizedValues[locale.languageCode]?['darkMode'] ?? 'Dark Mode';
  String get lightMode =>
      _localizedValues[locale.languageCode]?['lightMode'] ?? 'Light Mode';
  String get switchTheme =>
      _localizedValues[locale.languageCode]?['switchTheme'] ??
      'Switch dark or light mode';

  // Account Settings Getters
  String get myAddresses =>
      _localizedValues[locale.languageCode]?['myAddresses'] ?? 'My Addresses';
  String get setDeliveryAddress =>
      _localizedValues[locale.languageCode]?['setDeliveryAddress'] ??
      'Set shopping delivery address';
  String get bankAccount =>
      _localizedValues[locale.languageCode]?['bankAccount'] ?? 'Bank Account';
  String get withdrawBalance =>
      _localizedValues[locale.languageCode]?['withdrawBalance'] ??
      'Withdraw balance to registered bank account';
  String get myCoupons =>
      _localizedValues[locale.languageCode]?['myCoupons'] ?? 'My Coupons';
  String get discountedCoupons =>
      _localizedValues[locale.languageCode]?['discountedCoupons'] ??
      'List of all the discounted coupons';
  String get notifications =>
      _localizedValues[locale.languageCode]?['notifications'] ??
      'Notifications';
  String get setNotifications =>
      _localizedValues[locale.languageCode]?['setNotifications'] ??
      'Set any kind of notification message';
  String get accountPrivacy =>
      _localizedValues[locale.languageCode]?['accountPrivacy'] ??
      'Account Privacy';
  String get manageDataUsage =>
      _localizedValues[locale.languageCode]?['manageDataUsage'] ??
      'Manage data usage and connected accounts';

  // App Settings Getters
  String get loadData =>
      _localizedValues[locale.languageCode]?['loadData'] ?? 'Load Data';
  String get uploadDataToCloud =>
      _localizedValues[locale.languageCode]?['uploadDataToCloud'] ??
      'Upload Data to your Cloud Firebase';
  String get geolocation =>
      _localizedValues[locale.languageCode]?['geolocation'] ?? 'Geolocation';
  String get recommendationBasedOnLocation =>
      _localizedValues[locale.languageCode]?['recommendationBasedOnLocation'] ??
      'Set recommendation based on location';
  String get safeMode =>
      _localizedValues[locale.languageCode]?['safeMode'] ?? 'Safe Mode';
  String get safeForAllAges =>
      _localizedValues[locale.languageCode]?['safeForAllAges'] ??
      'Search result is safe for all ages';
  String get hdImageQuality =>
      _localizedValues[locale.languageCode]?['hdImageQuality'] ??
      'HD Image Quality';
  String get setImageQuality =>
      _localizedValues[locale.languageCode]?['setImageQuality'] ??
      'Set image quality to be seen';

  // User Profile Editing Getters
  String get reAuthenticate =>
      _localizedValues[locale.languageCode]?['reAuthenticate'] ??
      'Re-Authenticate User';
  String get verify =>
      _localizedValues[locale.languageCode]?['verify'] ?? 'Verify';
  String get changeUsername =>
      _localizedValues[locale.languageCode]?['changeUsername'] ??
      'Change Username';
  String get chooseUniqueUsername =>
      _localizedValues[locale.languageCode]?['chooseUniqueUsername'] ??
      'Choose a unique username that represents you.';
  String get usernameHint =>
      _localizedValues[locale.languageCode]?['usernameHint'] ??
      'e.g., john_doe123';
  String get newText => _localizedValues[locale.languageCode]?['new'] ?? 'New';
  String get changePhoneNumber =>
      _localizedValues[locale.languageCode]?['changePhoneNumber'] ??
      'Change Phone Number';
  String get addPhoneForVerification =>
      _localizedValues[locale.languageCode]?['addPhoneForVerification'] ??
      'Add your phone number for verification and contact purposes.';
  String get phoneNumberHint =>
      _localizedValues[locale.languageCode]?['phoneNumberHint'] ??
      'e.g., +967 234 567 8900';
  String get changeName =>
      _localizedValues[locale.languageCode]?['changeName'] ?? 'Change Name';
  String get useRealNameForVerification =>
      _localizedValues[locale.languageCode]?['useRealNameForVerification'] ??
      'Use real name for easy verification. This name will appear on several pages.';
  String get selectGender =>
      _localizedValues[locale.languageCode]?['selectGender'] ?? 'Select Gender';
  String get selectBirthDate =>
      _localizedValues[locale.languageCode]?['selectBirthDate'] ??
      'Select Birth Date';
  String get selected =>
      _localizedValues[locale.languageCode]?['selected'] ?? 'Selected';
  String get noDateSelected =>
      _localizedValues[locale.languageCode]?['noDateSelected'] ??
      'No date selected';
  String get clearSelection =>
      _localizedValues[locale.languageCode]?['clearSelection'] ??
      'Clear Selection';
  String get save => _localizedValues[locale.languageCode]?['save'] ?? 'Save';

  // Address Screen Getters
  String get addNewAddress =>
      _localizedValues[locale.languageCode]?['addNewAddress'] ??
      'Add New Address';
  String get pickLocationFromMap =>
      _localizedValues[locale.languageCode]?['pickLocationFromMap'] ??
      'Pick Location from Map';
  String get addressName =>
      _localizedValues[locale.languageCode]?['addressName'] ?? 'Address Name';
  String get addressNameHint =>
      _localizedValues[locale.languageCode]?['addressNameHint'] ??
      'Home, Work, Office, etc.';
  String get street =>
      _localizedValues[locale.languageCode]?['street'] ?? 'Street';
  String get postalCode =>
      _localizedValues[locale.languageCode]?['postalCode'] ?? 'Postal Code';
  String get city => _localizedValues[locale.languageCode]?['city'] ?? 'City';
  String get state =>
      _localizedValues[locale.languageCode]?['state'] ?? 'State';
  String get country =>
      _localizedValues[locale.languageCode]?['country'] ?? 'Country';
  String get saveAddress =>
      _localizedValues[locale.languageCode]?['saveAddress'] ?? 'Save Address';
  String get locationFromMap =>
      _localizedValues[locale.languageCode]?['locationFromMap'] ??
      'Location from Map';
  String get clearMapLocation =>
      _localizedValues[locale.languageCode]?['clearMapLocation'] ??
      'Clear map location';
  String get coordinates =>
      _localizedValues[locale.languageCode]?['coordinates'] ?? 'Coordinates';
  String get addressFromMap =>
      _localizedValues[locale.languageCode]?['addressFromMap'] ??
      'Address from map';
  String get mapLocation =>
      _localizedValues[locale.languageCode]?['mapLocation'] ?? 'Map Location';

  // Forgot Password & Authentication Getters
  String get passwordResetEmailSent =>
      _localizedValues[locale.languageCode]?['passwordResetEmailSent'] ??
      'Password Reset Email Sent';
  String get accountSecurityPriority =>
      _localizedValues[locale.languageCode]?['accountSecurityPriority'] ??
      'Your Account Security is Our Priority! We\'ve Sent You a Secure Link to Safely Change Your Password and Keep Your Account Protected.';
  String get verifyEmailAddress =>
      _localizedValues[locale.languageCode]?['verifyEmailAddress'] ??
      'Verify your email address!';
  String get congratulationsAccountAwaits =>
      _localizedValues[locale.languageCode]?['congratulationsAccountAwaits'] ??
      'Congratulations! Your Account Awaits: Verify Your Email to Start Shopping and Experience a World of Unrivaled Deals and Personalized Offers.';
  String get emailNotReceived =>
      _localizedValues[locale.languageCode]?['emailNotReceived'] ??
      'Didn\'t get the email? Check your junk/spam or resend it.';
  String get accountCreatedSuccess =>
      _localizedValues[locale.languageCode]?['accountCreatedSuccess'] ??
      'Your account successfully created!';
  String get welcomeToDestination =>
      _localizedValues[locale.languageCode]?['welcomeToDestination'] ??
      'Welcome to Your Ultimate Shopping Destination: Your Account is Created, Unleash the Joy of Seamless Online Shopping!';

  // Authentication Success Getters
  String get changeYourPasswordTitle =>
      _localizedValues[locale.languageCode]?['changeYourPasswordTitle'] ??
      'Password Reset Email Sent';
  String get changeYourPasswordSubTitle =>
      _localizedValues[locale.languageCode]?['changeYourPasswordSubTitle'] ??
      'Your Account Security is Our Priority! We\'ve Sent You a Secure Link to Safely Change Your Password and Keep Your Account Protected.';
  String get confirmEmail =>
      _localizedValues[locale.languageCode]?['confirmEmail'] ??
      'Verify your email address!';
  String get confirmEmailSubTitle =>
      _localizedValues[locale.languageCode]?['confirmEmailSubTitle'] ??
      'Congratulations! Your Account Awaits: Verify Your Email to Start Shopping and Experience a World of Unrivaled Deals and Personalized Offers.';
  String get emailNotReceivedMessage =>
      _localizedValues[locale.languageCode]?['emailNotReceivedMessage'] ??
      'Didn\'t get the email? Check your junk/spam or resend it.';
  String get yourAccountCreatedTitle =>
      _localizedValues[locale.languageCode]?['yourAccountCreatedTitle'] ??
      'Your account successfully created!';
  String get yourAccountCreatedSubTitle =>
      _localizedValues[locale.languageCode]?['yourAccountCreatedSubTitle'] ??
      'Welcome to Your Ultimate Shopping Destination: Your Account is Created, Unleash the Joy of Seamless Online Shopping!';
  String get and => _localizedValues[locale.languageCode]?['and'] ?? 'And';
  String get anyCountry =>
      _localizedValues[locale.languageCode]?['anyCountry'] ?? 'Any Country';
  String get anyCity =>
      _localizedValues[locale.languageCode]?['anyCity'] ?? 'Any City';
  String get selectCreator =>
      _localizedValues[locale.languageCode]?['selectCreator'] ??
      'Select Creator';
  String get all => _localizedValues[locale.languageCode]?['all'] ?? 'All';
  String get filterByArea =>
      _localizedValues[locale.languageCode]?['filterByArea'] ??
      'Filter by Area';
  String get searchInThisArea =>
      _localizedValues[locale.languageCode]?['searchInThisArea'] ??
      'Search in This Area';

  // Add these to your existing AppLocalizations class
  String get loading =>
      _localizedValues[locale.languageCode]?['loading'] ?? 'Loading...';
  String get hello =>
      _localizedValues[locale.languageCode]?['hello'] ?? 'Hello';
  String get welcomeExplorer =>
      _localizedValues[locale.languageCode]?['welcomeExplorer'] ??
      'Welcome Explorer';
  String get guestUser =>
      _localizedValues[locale.languageCode]?['guestUser'] ?? 'Guest User';
  String get signInRequired =>
      _localizedValues[locale.languageCode]?['signInRequired'] ??
      'Sign In Required';
  String get signInMessage =>
      _localizedValues[locale.languageCode]?['signInMessage'] ??
      'Please sign in to access this feature and enjoy the full experience.';
  // String get signIn =>
  //     _localizedValues[locale.languageCode]?['signIn'] ?? 'Sign In';
  String get accountRestricted =>
      _localizedValues[locale.languageCode]?['accountRestricted'] ??
      'Access Restricted';
  String get accountBannedMessage =>
      _localizedValues[locale.languageCode]?['accountBannedMessage'] ??
      'Your account has been restricted by the administrator. Please contact support for more details.';
  String get understand =>
      _localizedValues[locale.languageCode]?['understand'] ?? 'Understand';
  // String get cancel =>
  //     _localizedValues[locale.languageCode]?['cancel'] ?? 'Cancel';
  String get broadcastNotification =>
      _localizedValues[locale.languageCode]?['broadcastNotification'] ??
      'Broadcast Notification';
  String get sendWarning =>
      _localizedValues[locale.languageCode]?['sendWarning'] ?? 'Send Warning';
  String get promoteToAdmin =>
      _localizedValues[locale.languageCode]?['promoteToAdmin'] ??
      'Promote to Admin';
  String get revokeAdmin =>
      _localizedValues[locale.languageCode]?['revokeAdmin'] ?? 'Revoke Admin';
  String get chatWithUser =>
      _localizedValues[locale.languageCode]?['chatWithUser'] ??
      'Chat with User';
  String get reportPlace =>
      _localizedValues[locale.languageCode]?['reportPlace'] ?? 'Report Place';
  String get blockUser =>
      _localizedValues[locale.languageCode]?['blockUser'] ?? 'Block User';

  // Rating & Reviews Section
  String get loadingReviews =>
      _localizedValues[locale.languageCode]?['loadingReviews'] ??
      'Loading reviews...';
  String get errorLoadingReviews =>
      _localizedValues[locale.languageCode]?['errorLoadingReviews'] ??
      'Error loading reviews';

  // Plural-aware reviews count
  String reviewsCount(int count) {
    final key = 'reviewsCount';
    final pluralKey = count == 1 ? key : '${key}_other';

    final template =
        _localizedValues[locale.languageCode]?[pluralKey] ??
        _localizedValues[locale.languageCode]?[key] ??
        '{count} reviews';

    return template.replaceAll('{count}', count.toString());
  }

  // Notifications

  String get stayUpdated =>
      _localizedValues[locale.languageCode]?['stayUpdated'] ??
      'Stay updated with reviews and recommendations';
  String get noNotifications =>
      _localizedValues[locale.languageCode]?['noNotifications'] ??
      'No notifications yet';
  String get noNotificationsMessage =>
      _localizedValues[locale.languageCode]?['noNotificationsMessage'] ??
      'When you get notifications, they\'ll appear here';
  String get viewReview =>
      _localizedValues[locale.languageCode]?['viewReview'] ?? 'View Review';
  String get followBack =>
      _localizedValues[locale.languageCode]?['followBack'] ?? 'Follow Back';
  String get featured =>
      _localizedValues[locale.languageCode]?['featured'] ?? 'Featured';

  // Notification Titles
  String get notificationTitlePlaceFeatured =>
      _localizedValues[locale
          .languageCode]!['notificationTitlePlaceFeatured'] ??
      'Your Place is Featured!';
  String get notificationTitlePlaceLiked =>
      _localizedValues[locale.languageCode]?['notificationTitlePlaceLiked'] ??
      'New Like on Your Place';
  String get notificationTitleNewComment =>
      _localizedValues[locale.languageCode]?['notificationTitleNewComment'] ??
      'New Comment on Your Place';
  String get notificationTitleReply =>
      _localizedValues[locale.languageCode]?['notificationTitleReply'] ??
      'New Reply to Your Comment';
  String get notificationTitleCommentLiked =>
      _localizedValues[locale.languageCode]?['notificationTitleCommentLiked'] ??
      'Your Comment Got Liked';
  String get notificationTitleNewReview =>
      _localizedValues[locale.languageCode]?['notificationTitleNewReview'] ??
      'New Review on Your Place';
  String get notificationTitleReviewLiked =>
      _localizedValues[locale.languageCode]?['notificationTitleReviewLiked'] ??
      'Your Review Got Liked';
  String get notificationTitleNewFollower =>
      _localizedValues[locale.languageCode]?['notificationTitleNewFollower'] ??
      'New Follower';
  String get notificationTitleNewCommentOnReview =>
      _localizedValues[locale
          .languageCode]!['notificationTitleNewCommentOnReview'] ??
      'New Comment on Your Review';
  String get markAsRead =>
      _localizedValues[locale.languageCode]?['markAsRead'] ?? 'Marked as Read';
  String get notificationMarkedAsRead =>
      _localizedValues[locale.languageCode]?['notificationMarkedAsRead'] ??
      'Notification marked as read';
  String get markAllAsRead =>
      _localizedValues[locale.languageCode]?['markAllAsRead'] ??
      'Mark all as read';
  // String get notifications =>
  //     _localizedValues[locale.languageCode]?['notifications'] ??
  //     'Notifications';
  String get replySent =>
      _localizedValues[locale.languageCode]?['replySent'] ?? 'Reply Sent';
  String get replySentMessage =>
      _localizedValues[locale.languageCode]?['replySentMessage'] ??
      'Your reply has been sent';
  String get failedToLoadNotifications =>
      _localizedValues[locale.languageCode]?['failedToLoadNotifications'] ??
      'Failed to load notifications';

  // Notification Bodies (Parameterized)
  // String notificationBodyPlaceFeatured(String placeName) {
  //   final template =
  //       _localizedValues[locale
  //           .languageCode]!['notificationBodyPlaceFeatured'] ??
  //       '{placeName} is now featured on the homepage';
  //   return template.replaceAll('{placeName}', placeName);
  // }

  // String notificationBodyPlaceLiked(String userName, String placeName) {
  //   final template =
  //       _localizedValues[locale.languageCode]?['notificationBodyPlaceLiked'] ??
  //       '{userName} liked {placeName}';
  //   return template
  //       .replaceAll('{userName}', userName)
  //       .replaceAll('{placeName}', placeName);
  // }

  // String notificationBodyNewComment(String userName, String placeName) {
  //   final template =
  //       _localizedValues[locale.languageCode]?['notificationBodyNewComment'] ??
  //       '{userName} commented on {placeName}';
  //   return template
  //       .replaceAll('{userName}', userName)
  //       .replaceAll('{placeName}', placeName);
  // }

  // String notificationBodyReply(String replierName) {
  //   final template =
  //       _localizedValues[locale.languageCode]?['notificationBodyReply'] ??
  //       '{replierName} replied to your comment';
  //   return template.replaceAll('{replierName}', replierName);
  // }

  // String notificationBodyCommentLiked(String userName) {
  //   final template =
  //       _localizedValues[locale
  //           .languageCode]!['notificationBodyCommentLiked'] ??
  //       '{userName} liked your comment';
  //   return template.replaceAll('{userName}', userName);
  // }

  // String notificationBodyNewReview(String reviewerName, String placeName) {
  //   final template =
  //       _localizedValues[locale.languageCode]?['notificationBodyNewReview'] ??
  //       '{reviewerName} reviewed "{placeName}"';
  //   return template
  //       .replaceAll('{reviewerName}', reviewerName)
  //       .replaceAll('{placeName}', placeName);
  // }

  // String notificationBodyReviewLiked(String userName) {
  //   final template =
  //       _localizedValues[locale.languageCode]?['notificationBodyReviewLiked'] ??
  //       '{userName} liked your review';
  //   return template.replaceAll('{userName}', userName);
  // }

  // String notificationBodyNewFollower(String followerName) {
  //   final template =
  //       _localizedValues[locale.languageCode]?['notificationBodyNewFollower'] ??
  //       '{followerName} started following you';
  //   return template.replaceAll('{followerName}', followerName);
  // }

  // String notificationBodyNewCommentOnReview(String commenterName) {
  //   final template =
  //       _localizedValues[locale
  //           .languageCode]!['notificationBodyNewCommentOnReview'] ??
  //       '{commenterName} commented on your review';
  //   return template.replaceAll('{commenterName}', commenterName);
  // }

  // Business Card
  String get listYourBusiness =>
      _localizedValues[locale.languageCode]?['listYourBusiness'] ??
      'List Your Business';
  String get getDiscoveredByMillions =>
      _localizedValues[locale.languageCode]?['getDiscoveredByMillions'] ??
      'Get discovered by millions of customers and grow your business';
  String get getStarted =>
      _localizedValues[locale.languageCode]?['getStarted'] ?? 'Get Started';

  // Categories
  String get popularCategories =>
      _localizedValues[locale.languageCode]?['popularCategories'] ??
      'Popular Categories';
  String get noCategoriesFound =>
      _localizedValues[locale.languageCode]?['noCategoriesFound'] ??
      'No categories found';

  String get posts =>
      _localizedValues[locale.languageCode]?['posts'] ?? 'Posts';

  // QR Scanner
  String get scanQRCode =>
      _localizedValues[locale.languageCode]?['scanQRCode'] ?? 'Scan QR Code';
  String get alignQRCode =>
      _localizedValues[locale.languageCode]?['alignQRCode'] ??
      'Align QR code within the frame';
  String get processingQRCode =>
      _localizedValues[locale.languageCode]?['processingQRCode'] ??
      'Processing QR Code...';
  String get lookingUpPlace =>
      _localizedValues[locale.languageCode]?['lookingUpPlace'] ??
      '🔍 Looking Up Place...';
  String get checkingDatabase =>
      _localizedValues[locale.languageCode]?['checkingDatabase'] ??
      'Checking our database...';
  String get success =>
      _localizedValues[locale.languageCode]?['success'] ?? '✅ Success!';
  String get scanError =>
      _localizedValues[locale.languageCode]?['scanError'] ?? 'Scan Error';
  String get tryAgain =>
      _localizedValues[locale.languageCode]?['tryAgain'] ?? 'Try Again';
  String get invalidQRCode =>
      _localizedValues[locale.languageCode]?['invalidQRCode'] ??
      'Invalid QR Code';
  String get unrecognizedFormat =>
      _localizedValues[locale.languageCode]?['unrecognizedFormat'] ??
      'Unrecognized format.';
  String get viewDetails =>
      _localizedValues[locale.languageCode]?['viewDetails'] ?? 'View Details';
  String get noTrendingPlacesFound =>
      _localizedValues[locale.languageCode]?['noTrendingPlacesFound'] ??
      'No trending places found.';

  // Method for dynamic text with placeholders
  String redirectingTo(String placeName) {
    final template =
        _localizedValues[locale.languageCode]?['redirectingTo'] ??
        'Redirecting to {placeName}';
    return template.replaceAll('{placeName}', placeName);
  }

  // Error and loading states
  String get retry =>
      _localizedValues[locale.languageCode]?['retry'] ?? 'Retry';
  String get beFirstToReview =>
      _localizedValues[locale.languageCode]?['beFirstToReview'] ??
      'Be the first to write a review!';
  String get unknownError =>
      _localizedValues[locale.languageCode]?['unknownError'] ??
      'Unknown error occurred';

  String get ohSnap =>
      _localizedValues[locale.languageCode]?['ohSnap'] ?? 'Oh Snap!';
  String get somethingWentWrong =>
      _localizedValues[locale.languageCode]?['somethingWentWrong'] ??
      'Something went wrong. Please try again.';
  String get error =>
      _localizedValues[locale.languageCode]?['error'] ?? 'Error';
  String get warning =>
      _localizedValues[locale.languageCode]?['warning'] ?? 'Warning';
  // Error and Loading States
  String get errorLoading =>
      _localizedValues[locale.languageCode]?['errorLoading'] ?? 'Error Loading';
  String get categoryNotFound =>
      _localizedValues[locale.languageCode]?['categoryNotFound'] ??
      'Category Not Found';
  String get noDataFound =>
      _localizedValues[locale.languageCode]?['noDataFound'] ?? 'No Data Found';
  String get tapToRetry =>
      _localizedValues[locale.languageCode]?['tapToRetry'] ?? 'Tap to retry';
  // ReadMore Text variations
  String get showMore =>
      _localizedValues[locale.languageCode]?['showMore'] ?? 'Show more';
  String get showLess =>
      _localizedValues[locale.languageCode]?['showLess'] ?? 'Show less';
  String get readMore =>
      _localizedValues[locale.languageCode]?['readMore'] ?? 'Read more';
  String get readLess =>
      _localizedValues[locale.languageCode]?['readLess'] ?? 'Read less';
  String get viewMore =>
      _localizedValues[locale.languageCode]?['viewMore'] ?? 'View more';
  String get viewLess =>
      _localizedValues[locale.languageCode]?['viewLess'] ?? 'View less';

  // Places saved with proper pluralization
  String placesSaved(int count) {
    if (locale.languageCode == 'ar') {
      // Arabic pluralization
      final key = count == 1 ? 'placeSaved' : 'placesSaved';
      final template =
          _localizedValues[locale.languageCode]?[key] ??
          (count == 1 ? 'تم حفظ {count} مكان' : 'تم حفظ {count} أماكن');
      return template.replaceAll('{count}', count.toString());
    } else {
      // English pluralization
      final key = count == 1 ? 'placeSaved' : 'placesSaved';
      final template =
          _localizedValues[locale.languageCode]?[key] ??
          (count == 1 ? '{count} place saved' : '{count} places saved');
      return template.replaceAll('{count}', count.toString());
    }
  }

  // Search Screen
  String get voiceSearch =>
      _localizedValues[locale.languageCode]?['voiceSearch'] ?? 'Voice Search';
  String get listening =>
      _localizedValues[locale.languageCode]?['listening'] ?? 'Listening...';

  String get viewAllCategories =>
      _localizedValues[locale.languageCode]?['viewAllCategories'] ??
      'View All Categories';
  String get categories =>
      _localizedValues[locale.languageCode]?['categories'] ?? 'Categories';
  String get filterPlaces =>
      _localizedValues[locale.languageCode]?['filterPlaces'] ?? 'Filter Places';
  String get sortBy =>
      _localizedValues[locale.languageCode]?['sortBy'] ?? 'Sort by';
  String get minimumRating =>
      _localizedValues[locale.languageCode]?['minimumRating'] ??
      'Minimum Rating';
  String get starsAndAbove =>
      _localizedValues[locale.languageCode]?['starsAndAbove'] ??
      'stars and above';
  String get featuredPlacesOnly =>
      _localizedValues[locale.languageCode]?['featuredPlacesOnly'] ??
      'Featured Places Only';
  String get applyFilters =>
      _localizedValues[locale.languageCode]?['applyFilters'] ?? 'Apply Filters';
  String get left => _localizedValues[locale.languageCode]?['left'] ?? 'left';
  String get noCategoriesAvailable =>
      _localizedValues[locale.languageCode]?['noCategoriesAvailable'] ??
      'No categories available';

  // Sorting Options
  String get relevance =>
      _localizedValues[locale.languageCode]?['relevance'] ?? 'Relevance';
  String get highestRated =>
      _localizedValues[locale.languageCode]?['highestRated'] ?? 'Highest Rated';
  String get mostReviewed =>
      _localizedValues[locale.languageCode]?['mostReviewed'] ?? 'Most Reviewed';
  String get mostLiked =>
      _localizedValues[locale.languageCode]?['mostLiked'] ?? 'Most Liked';
  String get newest =>
      _localizedValues[locale.languageCode]?['newest'] ?? 'Newest';
  String get nameAZ =>
      _localizedValues[locale.languageCode]?['nameAZ'] ?? 'Name (A-Z)';
  String get nameZA =>
      _localizedValues[locale.languageCode]?['nameZA'] ?? 'Name (Z-A)';
  String foundPlacesIn(int count) {
    final template =
        _localizedValues[locale.languageCode]?['foundPlacesIn'] ??
        'Found {count} places in';
    return template.replaceAll('{count}', _formatNumber(count));
  }

  String foundPlacesFor(int count) {
    final template =
        _localizedValues[locale.languageCode]?['foundPlacesFor'] ??
        'Found {count} places for';
    return template.replaceAll('{count}', _formatNumber(count));
  }

  String get trending =>
      _localizedValues[locale.languageCode]?['trending'] ?? 'Trending';
  // String get all => _localizedValues[locale.languageCode]?['all'] ?? 'All';
  // String get listening =>
  // _localizedValues[locale.languageCode]?['listening'] ?? 'Listening...';
  String get clear =>
      _localizedValues[locale.languageCode]?['clear'] ?? 'Clear';
  String get searchHistory =>
      _localizedValues[locale.languageCode]?['searchHistory'] ??
      'Search History';
  // String get viewMore =>
  //     _localizedValues[locale.languageCode]?['viewMore'] ?? 'View More';
  // String get noDataFound =>
  // _localizedValues[locale.languageCode]?['noDataFound'] ?? 'No data found';
  String get searchSuggestions =>
      _localizedValues[locale.languageCode]?['searchSuggestions'] ??
      'Search Suggestions';
  // String get viewAll =>
  //     _localizedValues[locale.languageCode]?['viewAll'] ?? 'View All';
  // String get viewAllCategories =>
  //     _localizedValues[locale.languageCode]?['viewAllCategories'] ??
  //     'View All Categories';

  // Review Form Texts
  String get yes => _localizedValues[locale.languageCode]?['yes'] ?? 'Yes';
  String get no => _localizedValues[locale.languageCode]?['no'] ?? 'No';
  String get typeYourAnswer =>
      _localizedValues[locale.languageCode]?['typeYourAnswer'] ??
      'Type your answer...';
  String get submitReview =>
      _localizedValues[locale.languageCode]?['submitReview'] ?? 'Submit Review';
  String get validationReviewTextRequired =>
      _localizedValues[locale.languageCode]?['validationReviewTextRequired'] ??
      'Review text is required.';

  // Add to your existing AppLocalizations class

  // Contact & Phone Options
  String get contactOptions =>
      _localizedValues[locale.languageCode]?['contactOptions'] ??
      'Contact Options';
  String get chooseHowToContact =>
      _localizedValues[locale.languageCode]?['chooseHowToContact'] ??
      'Choose how to contact';
  String get call => _localizedValues[locale.languageCode]?['call'] ?? 'Call';
  String get whatsApp =>
      _localizedValues[locale.languageCode]?['whatsApp'] ?? 'WhatsApp';
  String get message =>
      _localizedValues[locale.languageCode]?['message'] ?? 'Message';
  String get noMessagingApp =>
      _localizedValues[locale.languageCode]?['noMessagingApp'] ??
      'No Messaging App';
  String get couldNotFindMessagingApp =>
      _localizedValues[locale.languageCode]?['couldNotFindMessagingApp'] ??
      'We couldn\'t find a messaging app on your device. Choose an option below:';
  String get installMessagingApp =>
      _localizedValues[locale.languageCode]?['installMessagingApp'] ??
      'Install Messaging App';
  String get getMessagingAppFromPlayStore =>
      _localizedValues[locale.languageCode]?['getMessagingAppFromPlayStore'] ??
      'Get a messaging app from Play Store';
  String get useWhatsApp =>
      _localizedValues[locale.languageCode]?['useWhatsApp'] ?? 'Use WhatsApp';
  String get sendMessageViaWhatsApp =>
      _localizedValues[locale.languageCode]?['sendMessageViaWhatsApp'] ??
      'Send message via WhatsApp';
  String get copyNumber =>
      _localizedValues[locale.languageCode]?['copyNumber'] ?? 'Copy Number';
  String get copyPhoneNumberToClipboard =>
      _localizedValues[locale.languageCode]?['copyPhoneNumberToClipboard'] ??
      'Copy phone number to clipboard';
  String get cannotOpenStore =>
      _localizedValues[locale.languageCode]?['cannotOpenStore'] ??
      'Cannot Open Store';
  String get installMessagingAppManually =>
      _localizedValues[locale.languageCode]?['installMessagingAppManually'] ??
      'Please install a messaging app manually from Play Store';
  String get storeError =>
      _localizedValues[locale.languageCode]?['storeError'] ?? 'Store Error';
  String get failedToOpenAppStore =>
      _localizedValues[locale.languageCode]?['failedToOpenAppStore'] ??
      'Failed to open app store';
  String get copyFailed =>
      _localizedValues[locale.languageCode]?['copyFailed'] ?? 'Copy Failed';
  String get couldNotCopyPhoneNumber =>
      _localizedValues[locale.languageCode]?['couldNotCopyPhoneNumber'] ??
      'Could not copy phone number';
  String get whatsAppNotInstalled =>
      _localizedValues[locale.languageCode]?['whatsAppNotInstalled'] ??
      'WhatsApp is not installed';
  String get failedToOpenWhatsApp =>
      _localizedValues[locale.languageCode]?['failedToOpenWhatsApp'] ??
      'Failed to open WhatsApp';
  String get failedToMakeCall =>
      _localizedValues[locale.languageCode]?['failedToMakeCall'] ??
      'Failed to make call';
  String get failedToLaunchPhoneOptions =>
      _localizedValues[locale.languageCode]?['failedToLaunchPhoneOptions'] ??
      'Failed to launch phone options';
  String get couldNotMakeCall =>
      _localizedValues[locale.languageCode]?['couldNotMakeCall'] ??
      'Could not make call to';
  String get messageFailed =>
      _localizedValues[locale.languageCode]?['messageFailed'] ??
      'Message Failed';
  String get couldNotOpenMessagingApp =>
      _localizedValues[locale.languageCode]?['couldNotOpenMessagingApp'] ??
      'Could not open messaging app';
  String get cannotOpenLink =>
      _localizedValues[locale.languageCode]?['cannotOpenLink'] ??
      'Cannot Open Link';
  String get couldNotLaunchWebsite =>
      _localizedValues[locale.languageCode]?['couldNotLaunchWebsite'] ??
      'Could not launch the website';

  // Date Formatting
  String get today =>
      _localizedValues[locale.languageCode]?['today'] ?? 'Today';
  String get yesterday =>
      _localizedValues[locale.languageCode]?['yesterday'] ?? 'Yesterday';
  String get daysAgo =>
      _localizedValues[locale.languageCode]?['daysAgo'] ?? 'days ago';
  String get weeksAgo =>
      _localizedValues[locale.languageCode]?['weeksAgo'] ?? 'weeks ago';
  String get weekAgo =>
      _localizedValues[locale.languageCode]?['weekAgo'] ?? 'week ago';
  String get unknownDate =>
      _localizedValues[locale.languageCode]?['unknownDate'] ?? 'Unknown date';

  // Plural-aware date formatting method
  String formatRelativeDate(DateTime? date) {
    if (date == null) return unknownDate;

    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return today;
    } else if (difference.inDays == 1) {
      return yesterday;
    } else if (difference.inDays < 7) {
      return '${difference.inDays} $daysAgo';
    } else if (difference.inDays < 30) {
      final weeks = (difference.inDays / 7).floor();
      final weekText = weeks == 1 ? weekAgo : weeksAgo;
      return '$weeks $weekText';
    } else {
      final day = date.day.toString().padLeft(2, '0');
      final month = date.month.toString().padLeft(2, '0');
      final year = date.year.toString();
      return '$day/$month/$year';
    }
  }

  // Add to your existing AppLocalizations class

  // Subscription Screen Texts
  String get placesReviewsPremium =>
      _localizedValues[locale.languageCode]?['placesReviewsPremium'] ??
      'Places Reviews Premium';
  String get unlimitedPlaceReviews =>
      _localizedValues[locale.languageCode]?['unlimitedPlaceReviews'] ??
      'Unlimited place reviews & ratings';
  String get advancedSearchFiltering =>
      _localizedValues[locale.languageCode]?['advancedSearchFiltering'] ??
      'Advanced search & filtering';
  String get priorityCustomerSupport =>
      _localizedValues[locale.languageCode]?['priorityCustomerSupport'] ??
      'Priority customer support';
  String get exclusiveInsiderRecommendations =>
      _localizedValues[locale
          .languageCode]!['exclusiveInsiderRecommendations'] ??
      'Exclusive insider recommendations';
  String get adFreeExperience =>
      _localizedValues[locale.languageCode]?['adFreeExperience'] ??
      'Ad-free experience';
  String get earlyAccessNewFeatures =>
      _localizedValues[locale.languageCode]?['earlyAccessNewFeatures'] ??
      'Early access to new features';
  String get choose =>
      _localizedValues[locale.languageCode]?['choose'] ?? 'Choose';
  String get freeTrialFooter =>
      _localizedValues[locale.languageCode]?['freeTrialFooter'] ??
      '✨ 7-day free trial • Cancel anytime • No hidden fees';
  String get bySubscribingAgree =>
      _localizedValues[locale.languageCode]?['bySubscribingAgree'] ??
      'By subscribing, you agree to our';
  String get termsOfService =>
      _localizedValues[locale.languageCode]?['termsOfService'] ??
      'Terms of Service';
  String get needHelp =>
      _localizedValues[locale.languageCode]?['needHelp'] ?? 'Need Help?';
  String get premiumSubscriptionHelp =>
      _localizedValues[locale.languageCode]?['premiumSubscriptionHelp'] ??
      'Our premium subscription gives you unlimited access to all features. You can cancel anytime during your free trial without being charged.';
  String get gotIt =>
      _localizedValues[locale.languageCode]?['gotIt'] ?? 'Got it';

  String get subscriptionDetails =>
      _localizedValues[locale.languageCode]?['subscriptionDetails'] ??
      'Subscription Details';
  String get youHaveActivePremium =>
      _localizedValues[locale.languageCode]?['youHaveActivePremium'] ??
      'You have an active Premium subscription.';
  String get withPremiumYouCan =>
      _localizedValues[locale.languageCode]?['withPremiumYouCan'] ??
      'With Premium you can:';
  String get createUnlimitedPlaces =>
      _localizedValues[locale.languageCode]?['createUnlimitedPlaces'] ??
      'Create unlimited places';
  String get accessAdvancedFeatures =>
      _localizedValues[locale.languageCode]?['accessAdvancedFeatures'] ??
      'Access advanced features';
  String get getPrioritySupport =>
      _localizedValues[locale.languageCode]?['getPrioritySupport'] ??
      'Get priority support';
  String get close =>
      _localizedValues[locale.languageCode]?['close'] ?? 'Close';

  // Creators
  String get creatorNotfound =>
      _localizedValues[locale.languageCode]?['creatorNotfound'] ??
      'Creator not found';
  String get unableToLoadCreatorInfo =>
      _localizedValues[locale.languageCode]?['unableToLoadCreatorInfo'] ??
      'Unable to load creator information';
  String get failedToLoadCreatorDetails =>
      _localizedValues[locale.languageCode]?['failedToLoadCreatorDetails'] ??
      'Failed to load creator details';

  // Comments & Reviews
  String get hide => _localizedValues[locale.languageCode]?['hide'] ?? 'Hide';
  String get show => _localizedValues[locale.languageCode]?['show'] ?? 'Show';
  String get reply =>
      _localizedValues[locale.languageCode]!['reply'] ?? 'reply';
  String get replyToReview =>
      _localizedValues[locale.languageCode]!['replyToReview'] ??
      'Reply to Review';
  String get replyAddedSuccess =>
      _localizedValues[locale.languageCode]!['replyAddedSuccess'] ??
      'Reply added successfully';
  String get failedToAddReply =>
      _localizedValues[locale.languageCode]!['failedToAddReply'] ??
      'Failed to add reply';
  String get send => _localizedValues[locale.languageCode]!['send'] ?? 'Send';
  String get replies =>
      _localizedValues[locale.languageCode]?['replies'] ?? 'replies';
  String get edit => _localizedValues[locale.languageCode]?['edit'] ?? 'Edit';
  String get delete =>
      _localizedValues[locale.languageCode]?['delete'] ?? 'Delete';
  String get editComment =>
      _localizedValues[locale.languageCode]?['editComment'] ?? 'Edit Comment';
  String get editYourComment =>
      _localizedValues[locale.languageCode]?['editYourComment'] ??
      'Edit your comment...';
  String get deleteComment =>
      _localizedValues[locale.languageCode]?['deleteComment'] ??
      'Delete Comment';
  String get deleteCommentConfirmation =>
      _localizedValues[locale.languageCode]?['deleteCommentConfirmation'] ??
      'Are you sure you want to delete this comment?';
  String get replyToComment =>
      _localizedValues[locale.languageCode]?['replyToComment'] ??
      'Reply to comment';
  String get writeYourReply =>
      _localizedValues[locale.languageCode]?['writeYourReply'] ??
      'Write your reply...';
  String get typeYourReply =>
      _localizedValues[locale.languageCode]?['typeYourReply'] ??
      'Type your reply...';
  String get addNewComment =>
      _localizedValues[locale.languageCode]?['addNewComment'] ??
      'Add a new comment...';
  String get replyingTo =>
      _localizedValues[locale.languageCode]?['replyingTo'] ?? 'Replying to';
  String get justNow =>
      _localizedValues[locale.languageCode]?['justNow'] ?? 'Just now';
  String get minutesAgo =>
      _localizedValues[locale.languageCode]?['minutesAgo'] ?? 'm ago';
  String get hoursAgo =>
      _localizedValues[locale.languageCode]?['hoursAgo'] ?? 'h ago';
  String get monthsAgo =>
      _localizedValues[locale.languageCode]?['monthsAgo'] ?? 'mo ago';

  String get shareFailed =>
      _localizedValues[locale.languageCode]?['shareFailed'] ?? 'Share Failed';
  String get saveFailed =>
      _localizedValues[locale.languageCode]?['saveFailed'] ?? 'Save Failed';
  String get permissionRequired =>
      _localizedValues[locale.languageCode]?['permissionRequired'] ??
      'Permission Required';
  String get storagePermissionRequired =>
      _localizedValues[locale.languageCode]?['storagePermissionRequired'] ??
      'Storage permission is required to save PDF files. Please enable it in app settings.';
  String get openSettings =>
      _localizedValues[locale.languageCode]?['openSettings'] ?? 'Open Settings';
  String get fileExists =>
      _localizedValues[locale.languageCode]?['fileExists'] ?? 'File Exists';
  String get fileExistsMessage =>
      _localizedValues[locale.languageCode]?['fileExistsMessage'] ??
      'A PDF with this name already exists. Would you like to overwrite it?';
  String get overwrite =>
      _localizedValues[locale.languageCode]?['overwrite'] ?? 'Overwrite';
  String get fileOverwritten =>
      _localizedValues[locale.languageCode]?['fileOverwritten'] ??
      'File overwritten successfully';

  // Gallery
  String get gallery =>
      _localizedValues[locale.languageCode]?['gallery'] ?? 'Gallery';
  String get searchPhotos =>
      _localizedValues[locale.languageCode]?['searchPhotos'] ?? 'Search photos';
  String get recentPlaces =>
      _localizedValues[locale.languageCode]?['recentPlaces'] ?? 'Recent Places';
  String get collections =>
      _localizedValues[locale.languageCode]?['collections'] ?? 'Collections';
  String get allPlacePhotos =>
      _localizedValues[locale.languageCode]?['allPlacePhotos'] ??
      'All Place Photos';
  String get photos =>
      _localizedValues[locale.languageCode]?['photos'] ?? 'photos';
  String get collectionPhotos =>
      _localizedValues[locale.languageCode]?['collectionPhotos'] ??
      'Collection Photos';
  String get noPhotosFound =>
      _localizedValues[locale.languageCode]?['noPhotosFound'] ??
      'No photos found in this collection.';
  String get uncategorized =>
      _localizedValues[locale.languageCode]?['uncategorized'] ??
      'Uncategorized';

  // Reviews & Questions
  String get additionalAnswers =>
      _localizedValues[locale.languageCode]?['additionalAnswers'] ??
      'Additional Answers:';
  String get notAnswered =>
      _localizedValues[locale.languageCode]?['notAnswered'] ?? 'Not answered';
  String get stars =>
      _localizedValues[locale.languageCode]?['stars'] ?? 'stars';
  String get star => _localizedValues[locale.languageCode]?['star'] ?? 'star';

  // Map & Location
  String get chooseLocation =>
      _localizedValues[locale.languageCode]?['chooseLocation'] ??
      'Choose Location';
  String get searchForAddress =>
      _localizedValues[locale.languageCode]?['searchForAddress'] ??
      'Search for an address...';
  String get searchForPlaces =>
      _localizedValues[locale.languageCode]?['searchForPlaces'] ??
      'Search for places, addresses...';
  String get currentLocation =>
      _localizedValues[locale.languageCode]?['currentLocation'] ??
      'Current Location';
  String get nearbyPlaces =>
      _localizedValues[locale.languageCode]?['nearbyPlaces'] ?? 'Nearby Places';
  String get searchResultsFor =>
      _localizedValues[locale.languageCode]?['searchResultsFor'] ??
      'Search results for';
  String get loadingPlaces =>
      _localizedValues[locale.languageCode]?['loadingPlaces'] ??
      'Loading Places...';
  String get findingBestPlaces =>
      _localizedValues[locale.languageCode]?['findingBestPlaces'] ??
      'Finding the best places around you';
  String get filterByCategory =>
      _localizedValues[locale.languageCode]?['filterByCategory'] ??
      'Filter by Category';
  // String get clear =>
  //     _localizedValues[locale.languageCode]?['clear'] ?? 'Clear';
  String get placesDisplayed =>
      _localizedValues[locale.languageCode]?['placesDisplayed'] ??
      'places displayed';
  String get noPlaces =>
      _localizedValues[locale.languageCode]?['noPlaces'] ?? 'No Places';
  String noPlacesFoundInCategory(String categoryName) {
    final template =
        _localizedValues[locale.languageCode]?['noPlacesFoundInCategory'] ??
        'No places found in {categoryName} category';
    return template.replaceAll('{categoryName}', categoryName);
  }

  String get selectedLocation =>
      _localizedValues[locale.languageCode]?['selectedLocation'] ??
      'Selected Location';
  String get tapToSelectLocation =>
      _localizedValues[locale.languageCode]?['tapToSelectLocation'] ??
      'Tap on the map to select a location';
  String get locationAddress =>
      _localizedValues[locale.languageCode]?['locationAddress'] ??
      'Location Address';
  String get confirmLocation =>
      _localizedValues[locale.languageCode]?['confirmLocation'] ??
      'Confirm Location';
  String get mapType =>
      _localizedValues[locale.languageCode]?['mapType'] ?? 'Map Type';
  String get defaultMap =>
      _localizedValues[locale.languageCode]?['default'] ?? 'Default';
  String get satellite =>
      _localizedValues[locale.languageCode]?['satellite'] ?? 'Satellite';
  String get terrain =>
      _localizedValues[locale.languageCode]?['terrain'] ?? 'Terrain';
  String get hybrid =>
      _localizedValues[locale.languageCode]?['hybrid'] ?? 'Hybrid';
  String get loadingMap =>
      _localizedValues[locale.languageCode]?['loadingMap'] ?? 'Loading Map...';
  String get loadingYourLocation =>
      _localizedValues[locale.languageCode]?['loadingYourLocation'] ??
      'Loading your location...';
  String get settingUpYourMap =>
      _localizedValues[locale.languageCode]?['settingUpYourMap'] ??
      'Please wait while we set up your map';

  String get stopListening =>
      _localizedValues[locale.languageCode]?['stopListening'] ??
      'Stop Listening';

  //---------new-------
  String get chooseLanguage =>
      _localizedValues[locale.languageCode]?['chooseLanguage'] ??
      'Choose Language';
  String get selectPreferredLanguage =>
      _localizedValues[locale.languageCode]?['selectPreferredLanguage'] ??
      'Select your preferred language';
  String get english =>
      _localizedValues[locale.languageCode]?['english'] ?? 'English';
  String get arabic =>
      _localizedValues[locale.languageCode]?['arabic'] ?? 'Arabic';
  String get pleaseSignIn =>
      _localizedValues[locale.languageCode]?['pleaseSignIn'] ??
      'Please Sign In';
  String get updateSuccess =>
      _localizedValues[locale.languageCode]?['updateSuccess'] ??
      'Update Success';
  String get updateFailed =>
      _localizedValues[locale.languageCode]?['updateFailed'] ?? 'Update Failed';
  String get nameUpdated =>
      _localizedValues[locale.languageCode]?['nameUpdated'] ?? 'Name Updated';
  String get phoneUpdated =>
      _localizedValues[locale.languageCode]?['phoneUpdated'] ?? 'Phone Updated';
  String get usernameUpdated =>
      _localizedValues[locale.languageCode]?['usernameUpdated'] ??
      'Username Updated';
  String get genderUpdated =>
      _localizedValues[locale.languageCode]?['genderUpdated'] ??
      'Gender Updated';
  String get birthDateUpdated =>
      _localizedValues[locale.languageCode]?['birthDateUpdated'] ??
      'Birth Date Updated';
  String get addressSelected =>
      _localizedValues[locale.languageCode]?['addressSelected'] ??
      'Address Selected';
  String get addressSaved =>
      _localizedValues[locale.languageCode]?['addressSaved'] ?? 'Address Saved';
  String get locationSelected =>
      _localizedValues[locale.languageCode]?['locationSelected'] ??
      'Location Selected';
  String get placeCreated =>
      _localizedValues[locale.languageCode]?['placeCreated'] ?? 'Place Created';
  String get placeUpdated =>
      _localizedValues[locale.languageCode]?['placeUpdated'] ?? 'Place Updated';
  String get placeDeleted =>
      _localizedValues[locale.languageCode]?['placeDeleted'] ?? 'Place Deleted';
  String get reviewSubmitted =>
      _localizedValues[locale.languageCode]?['reviewSubmitted'] ??
      'Review Submitted';
  String get reviewUpdated =>
      _localizedValues[locale.languageCode]?['reviewUpdated'] ??
      'Review Updated';
  String get reviewDeleted =>
      _localizedValues[locale.languageCode]?['reviewDeleted'] ??
      'Review Deleted';
  String get favoriteAdded =>
      _localizedValues[locale.languageCode]?['favoriteAdded'] ??
      'Favorite Added';
  String get favoriteRemoved =>
      _localizedValues[locale.languageCode]?['favoriteRemoved'] ??
      'Favorite Removed';
  String get noInternet =>
      _localizedValues[locale.languageCode]?['noInternet'] ?? 'No Internet';
  String get weAreUpdatingYourInformation =>
      _localizedValues[locale.languageCode]?['weAreUpdatingYourInformation'] ??
      'We are updating your information...';
  String get yourNameHasBeenUpdated =>
      _localizedValues[locale.languageCode]?['yourNameHasBeenUpdated'] ??
      'Your name has been updated';
  String get weAreUpdatingYourPhoneNumber =>
      _localizedValues[locale.languageCode]?['weAreUpdatingYourPhoneNumber'] ??
      'We are updating your phone number...';
  String get yourPhoneNumberHasBeenUpdated =>
      _localizedValues[locale.languageCode]?['yourPhoneNumberHasBeenUpdated'] ??
      'Your phone number has been updated';
  String get weAreUpdatingYourUsername =>
      _localizedValues[locale.languageCode]?['weAreUpdatingYourUsername'] ??
      'We are updating your username...';
  String get yourUsernameHasBeenUpdated =>
      _localizedValues[locale.languageCode]?['yourUsernameHasBeenUpdated'] ??
      'Your username has been updated';
  String get weAreUpdatingYourGender =>
      _localizedValues[locale.languageCode]?['weAreUpdatingYourGender'] ??
      'We are updating your gender...';

  String get weAreUpdatingYourBio =>
      _localizedValues[locale.languageCode]?['weAreUpdatingYourBio'] ??
      'We are updating your Bio...';

  String get uploading =>
      _localizedValues[locale.languageCode]?['uploading'] ?? 'Uploading';
  String get editPhoto =>
      _localizedValues[locale.languageCode]?['editPhoto'] ?? 'Edit Photo';

  // New Post Localization
  String get shareExperienceWorld =>
      _localizedValues[locale.languageCode]?['shareExperienceWorld'] ??
      'Share your detailed experience with the world';
  String get postTitle =>
      _localizedValues[locale.languageCode]?['postTitle'] ?? 'Post Title';
  String get postTitleHint =>
      _localizedValues[locale.languageCode]?['postTitleHint'] ??
      'Give your post a catchy title...';
  String get mentionPlaceOptional =>
      _localizedValues[locale.languageCode]?['mentionPlaceOptional'] ??
      'Mention a Place (Optional)';
  String get selectAPlace =>
      _localizedValues[locale.languageCode]?['selectAPlace'] ??
      'Select a place';
  String get yourExperience =>
      _localizedValues[locale.languageCode]?['yourExperience'] ??
      'Your Experience';
  String get experienceHint =>
      _localizedValues[locale.languageCode]?['experienceHint'] ??
      'Describe your experience in detail...';
  String get reviewOptions =>
      _localizedValues[locale.languageCode]?['reviewOptions'] ??
      'Review Options';
  String get postAnonymously =>
      _localizedValues[locale.languageCode]?['postAnonymously'] ??
      'Post Anonymously';
  String get postAnonymouslyDesc =>
      _localizedValues[locale.languageCode]?['postAnonymouslyDesc'] ??
      'Hide your name and profile picture';
  String get recommendToFriends =>
      _localizedValues[locale.languageCode]?['recommendToFriends'] ??
      'Recommend to Friends';
  String get recommendToFriendsDesc =>
      _localizedValues[locale.languageCode]?['recommendToFriendsDesc'] ??
      'Visible to your followers specifically';
  String get publishPost =>
      _localizedValues[locale.languageCode]?['publishPost'] ?? 'Publish Post';
  String get addPhotosVideo =>
      _localizedValues[locale.languageCode]?['addPhotosVideo'] ??
      'Add Photos & Video';
  String get shareWhatYouSaw =>
      _localizedValues[locale.languageCode]?['shareWhatYouSaw'] ??
      'Share what you saw';
  String get selectLocation =>
      _localizedValues[locale.languageCode]?['selectLocation'] ??
      'Select Location';
  String get searchForPlace =>
      _localizedValues[locale.languageCode]?['searchForPlace'] ??
      'Search for a place...';
  String get searchInstruction =>
      _localizedValues[locale.languageCode]?['searchInstruction'] ??
      'Search for a restaurant, hotel, or attraction to review';
  String get scanToViewPlace =>
      _localizedValues[locale.languageCode]?['scanToViewPlace'] ??
      'Scan to view place details in Reviews App';
  String get video =>
      _localizedValues[locale.languageCode]?['video'] ?? 'Video';
  String get noMediaAvailable =>
      _localizedValues[locale.languageCode]?['noMediaAvailable'] ??
      'No media available';
  String get yourGenderHasBeenUpdated =>
      _localizedValues[locale.languageCode]?['yourGenderHasBeenUpdated'] ??
      'Your gender has been updated';
  String get weAreUpdatingYourBirthDate =>
      _localizedValues[locale.languageCode]?['weAreUpdatingYourBirthDate'] ??
      'We are updating your birth date...';
  String get yourBirthDateHasBeenUpdated =>
      _localizedValues[locale.languageCode]?['yourBirthDateHasBeenUpdated'] ??
      'Your birth date has been updated';
  String get pleaseSelectYourBirthDate =>
      _localizedValues[locale.languageCode]?['pleaseSelectYourBirthDate'] ??
      'Please select your birth date';
  String get addressNotFound =>
      _localizedValues[locale.languageCode]?['addressNotFound'] ??
      'Address Not Found';
  String get storingAddress =>
      _localizedValues[locale.languageCode]?['storingAddress'] ??
      'Storing Address...';
  String get yourAddressHasBeenSaved =>
      _localizedValues[locale.languageCode]?['yourAddressHasBeenSaved'] ??
      'Your address has been saved';
  String get mapLocationSelected =>
      _localizedValues[locale.languageCode]?['mapLocationSelected'] ??
      'Map Location Selected';
  String get failedToLoadFavorites =>
      _localizedValues[locale.languageCode]?['failedToLoadFavorites'] ??
      'Failed to load favorites';
  String get placeHasBeenAddedToWishlist =>
      _localizedValues[locale.languageCode]?['placeHasBeenAddedToWishlist'] ??
      'Added to wishlist';
  String get placeHasBeenRemovedFromWishlist =>
      _localizedValues[locale
          .languageCode]?['placeHasBeenRemovedFromWishlist'] ??
      'Removed from wishlist';
  String get creatingNewPlace =>
      _localizedValues[locale.languageCode]?['creatingNewPlace'] ??
      'Creating new place...';
  String get uploadingPhotos =>
      _localizedValues[locale.languageCode]?['uploadingPhotos'] ??
      'Uploading photos...';
  String get yourNewPlaceHasBeenCreated =>
      _localizedValues[locale.languageCode]?['yourNewPlaceHasBeenCreated'] ??
      'Your new place has been created';
  String get updatingPlace =>
      _localizedValues[locale.languageCode]?['updatingPlace'] ??
      'Updating place...';
  String get placeHasBeenUpdated =>
      _localizedValues[locale.languageCode]?['placeHasBeenUpdated'] ??
      'Place has been updated';
  String get deletingPlace =>
      _localizedValues[locale.languageCode]?['deletingPlace'] ??
      'Deleting place...';
  String get placeHasBeenDeleted =>
      _localizedValues[locale.languageCode]?['placeHasBeenDeleted'] ??
      'Place has been deleted';
  String get locationMissing =>
      _localizedValues[locale.languageCode]?['locationMissing'] ??
      'Location Missing';
  String get pleaseUseMapPicker =>
      _localizedValues[locale.languageCode]?['pleaseUseMapPicker'] ??
      'Please use map picker';
  String get noImages =>
      _localizedValues[locale.languageCode]?['noImages'] ?? 'No Images';
  String get pleaseSelectAtLeastOneImage =>
      _localizedValues[locale.languageCode]?['pleaseSelectAtLeastOneImage'] ??
      'Please select at least one image';
  String get categoryMissing =>
      _localizedValues[locale.languageCode]?['categoryMissing'] ??
      'Category Missing';
  String get pleaseSelectValidCategory =>
      _localizedValues[locale.languageCode]?['pleaseSelectValidCategory'] ??
      'Please select a valid category';
  String get limitReached =>
      _localizedValues[locale.languageCode]?['limitReached'] ?? 'Limit Reached';
  String get youCanOnlyAddUpTo4Questions =>
      _localizedValues[locale.languageCode]?['youCanOnlyAddUpTo4Questions'] ??
      'You can only add up to 4 questions';
  String get creatingNewCategory =>
      _localizedValues[locale.languageCode]?['creatingNewCategory'] ??
      'Creating new category...';
  String get categoryNameRequired =>
      _localizedValues[locale.languageCode]?['categoryNameRequired'] ??
      'Category Name Required';
  String get pleaseEnterCategoryName =>
      _localizedValues[locale.languageCode]?['pleaseEnterCategoryName'] ??
      'Please enter category name';
  String get duplicateCategory =>
      _localizedValues[locale.languageCode]?['duplicateCategory'] ??
      'Duplicate Category';
  String get categoryAlreadyExists =>
      _localizedValues[locale.languageCode]?['categoryAlreadyExists'] ??
      'Category already exists';
  String get categoryCreated =>
      _localizedValues[locale.languageCode]?['categoryCreated'] ??
      'Category Created';
  String get dataNotSaved =>
      _localizedValues[locale.languageCode]?['dataNotSaved'] ??
      'Data not saved';
  String get couldNotSaveInformation =>
      _localizedValues[locale.languageCode]?['couldNotSaveInformation'] ??
      'Could not save information';
  String get deleteAccount =>
      _localizedValues[locale.languageCode]?['deleteAccount'] ??
      'Delete Account';
  String get deleteAccountConfirmation =>
      _localizedValues[locale.languageCode]?['deleteAccountConfirmation'] ??
      'Are you sure you want to delete your account?';
  String get processing =>
      _localizedValues[locale.languageCode]?['processing'] ?? 'Processing...';
  String get accountDeleted =>
      _localizedValues[locale.languageCode]?['accountDeleted'] ??
      'Account Deleted';
  String get permissionDenied =>
      _localizedValues[locale.languageCode]?['permissionDenied'] ??
      'Permission Denied';
  String get pleaseAllowAccessToPhotos =>
      _localizedValues[locale.languageCode]?['pleaseAllowAccessToPhotos'] ??
      'Please allow access to photos';
  String get profileImageUpdated =>
      _localizedValues[locale.languageCode]?['profileImageUpdated'] ??
      'Profile image updated';
  String get requiresLogin =>
      _localizedValues[locale.languageCode]?['requiresLogin'] ??
      'Login Required';
  String get pleaseLogInToUseFeature =>
      _localizedValues[locale.languageCode]?['pleaseLogInToUseFeature'] ??
      'Please login to use this feature';

  // Method for parameterized strings
  String failedToLoadFavoritesWithError(String error) {
    return (_localizedValues[locale.languageCode]?['failedToLoadFavorites'] ??
            'Failed to load favorites: {error}')
        .replaceAll('{error}', error);
  }

  String uploadingPhotosWithParams(int count, String placeId) {
    return (_localizedValues[locale.languageCode]?['uploadingPhotos'] ??
            'Uploading photos...')
        .replaceAll('{count}', count.toString())
        .replaceAll('{placeId}', placeId);
  }

  String yourNewPlaceHasBeenCreatedWithTitle(String title) {
    return (_localizedValues[locale
                .languageCode]?['yourNewPlaceHasBeenCreated'] ??
            'Your new place {title} has been created!')
        .replaceAll('{title}', title);
  }

  String placeHasBeenUpdatedWithTitle(String title) {
    return (_localizedValues[locale.languageCode]?['placeHasBeenUpdated'] ??
            'Place {title} has been updated!')
        .replaceAll('{title}', title);
  }

  String placeHasBeenUpdatedWithCount(int count) {
    return (_localizedValues[locale.languageCode]?['placeHasBeenUpdated'] ??
            'Place updated!')
        .replaceAll('{count}', count.toString());
  }

  String placeHasBeenDeletedWithTitle(String title) {
    return (_localizedValues[locale.languageCode]?['placeHasBeenDeleted'] ??
            'Place {title} has been deleted')
        .replaceAll('{title}', title);
  }

  String categoryCreatedWithName(String name) {
    return (_localizedValues[locale.languageCode]?['categoryCreatedWithName'] ??
            'Created new category: {name}')
        .replaceAll('{name}', name);
  }

  String categoryUpdatedWithName(String name) {
    return (_localizedValues[locale.languageCode]?['categoryUpdatedWithName'] ??
            'Updated category: {name}')
        .replaceAll('{name}', name);
  }

  String get imageDeleted =>
      _localizedValues[locale.languageCode]?['imageDeleted'] ?? 'Image Deleted';

  String get imageDeletedFromStorage =>
      _localizedValues[locale.languageCode]?['imageDeletedFromStorage'] ??
      'Image successfully deleted from your cloud storage';

  String get deletePlace =>
      _localizedValues[locale.languageCode]?['deletePlace'] ?? 'Delete Place?';

  String deletePlaceMessage(String placeTitle) {
    final template =
        _localizedValues[locale.languageCode]?['deletePlaceMessage'] ??
        'Are you sure you want to delete "{placeTitle}"? This action cannot be undone.';
    return template.replaceAll('{placeTitle}', placeTitle);
  }

  // Add these to AppLocalizations class
  String get imageDeletedMessage =>
      _localizedValues[locale.languageCode]?['imageDeletedMessage'] ??
      'Image URL removed from list.';
  String get signInRequiredMessage =>
      _localizedValues[locale.languageCode]?['signInRequiredMessage'] ??
      'Please sign in to like this place.';
  String get failedToToggleLike =>
      _localizedValues[locale.languageCode]?['failedToToggleLike'] ??
      'Failed to Toggle Like';

  String get streamError =>
      _localizedValues[locale.languageCode]?['streamError'] ?? 'Stream Error';
  String get uploadFailed =>
      _localizedValues[locale.languageCode]?['uploadFailed'] ??
      'Upload Failed!';

  String couldNotUploadPlaceImages(String error) {
    final template =
        _localizedValues[locale.languageCode]?['couldNotUploadPlaceImages'] ??
        'Could not upload place images: {error}';
    return template.replaceAll('{error}', error);
  }

  String get imageLimitReached =>
      _localizedValues[locale.languageCode]?['imageLimitReached'] ??
      'Image Limit Reached';

  String imageLimitMessage(int maxImages) {
    final template =
        _localizedValues[locale.languageCode]?['imageLimitMessage'] ??
        'You can only upload a maximum of {maxImages} images.';
    return template.replaceAll('{maxImages}', maxImages.toString());
  }

  String get imageSelectionFailed =>
      _localizedValues[locale.languageCode]?['imageSelectionFailed'] ??
      'Image Selection Failed';

  String couldNotSelectImages(String error) {
    final template =
        _localizedValues[locale.languageCode]?['couldNotSelectImages'] ??
        'Could not select images: {error}';
    return template.replaceAll('{error}', error);
  }

  String uploadingPhotosWithCount(int count, String placeId) {
    final template =
        _localizedValues[locale.languageCode]?['uploadingPhotos'] ??
        'Uploading {count} photos for Place ID: {placeId}...';
    return template
        .replaceAll('{count}', count.toString())
        .replaceAll('{placeId}', placeId);
  }

  String get pleaseSelectLocation =>
      _localizedValues[locale.languageCode]?['pleaseSelectLocation'] ??
      'Please select a location for the place.';

  String get deleteFailed =>
      _localizedValues[locale.languageCode]?['deleteFailed'] ?? 'Delete Failed';

  String get formValidationFailed =>
      _localizedValues[locale.languageCode]?['formValidationFailed'] ??
      'Form validation failed';

  String get noImagesSelected =>
      _localizedValues[locale.languageCode]?['noImagesSelected'] ?? 'No Images';

  String get pleaseSignInToSavePlaces =>
      _localizedValues[locale.languageCode]?['pleaseSignInToSavePlaces'] ??
      'Please sign in or create an account to save your favorite places.';

  // LoginController strings
  String get loggingYouIn =>
      _localizedValues[locale.languageCode]?['loggingYouIn'] ??
      'Logging you in...';

  String get enteringAsGuest =>
      _localizedValues[locale.languageCode]?['enteringAsGuest'] ??
      'Entering as guest...';

  String couldNotSkipLogin(String error) {
    final template =
        _localizedValues[locale.languageCode]?['couldNotSkipLogin'] ??
        'Could not skip login. Please check your connection or try again: {error}';
    return template.replaceAll('{error}', error);
  }

  // ForgetPasswordController strings
  String get processingYourRequest =>
      _localizedValues[locale.languageCode]?['processingYourRequest'] ??
      'Processing your request...';

  String get emailSent =>
      _localizedValues[locale.languageCode]?['emailSent'] ?? 'Email Sent';

  String get emailLinkSentResetPassword =>
      _localizedValues[locale.languageCode]?['emailLinkSentResetPassword'] ??
      'Email Link Sent to Reset your Password';

  // SignupController strings
  String get weAreProcessingYourInformation =>
      _localizedValues[locale
          .languageCode]!['weAreProcessingYourInformation'] ??
      'We are processing your information...';

  String get acceptPrivacyPolicy =>
      _localizedValues[locale.languageCode]?['acceptPrivacyPolicy'] ??
      'Accept Privacy Policy';

  String get privacyPolicyMessage =>
      _localizedValues[locale.languageCode]?['privacyPolicyMessage'] ??
      'In order to create account, you must have to read and accept the Privacy Policy & Terms of Use.';

  String get congratulations =>
      _localizedValues[locale.languageCode]?['congratulations'] ??
      'Congratulations';

  String get accountCreatedVerifyEmail =>
      _localizedValues[locale.languageCode]?['accountCreatedVerifyEmail'] ??
      'Your account has been created! Verify email to continue.';

  // VerifyEmailController strings
  String get pleaseCheckInboxVerifyEmail =>
      _localizedValues[locale.languageCode]?['pleaseCheckInboxVerifyEmail'] ??
      'Please Check your inbox and verify your email.';

  String get yourAccountCreated =>
      _localizedValues[locale.languageCode]?['yourAccountCreated'] ??
      'Your account has been created';

  // ReviewController strings
  String get submittingReview =>
      _localizedValues[locale.languageCode]?['submittingReview'] ??
      'Submitting Review...';

  String get pleaseSignInToAddReview =>
      _localizedValues[locale.languageCode]?['pleaseSignInToAddReview'] ??
      'Please sign in or create an account to add your review.';

  String get ratingRequired =>
      _localizedValues[locale.languageCode]?['ratingRequired'] ??
      'Rating Required';

  String get pleaseSelectStarRating =>
      _localizedValues[locale.languageCode]?['pleaseSelectStarRating'] ??
      'Please select a star rating for your experience.';

  String get submissionSuccess =>
      _localizedValues[locale.languageCode]?['submissionSuccess'] ??
      'Submission Success!';

  String get reviewUpdatedSuccess =>
      _localizedValues[locale.languageCode]?['reviewUpdatedSuccess'] ??
      'Your review has been successfully updated.';

  String get reviewSubmittedSuccess =>
      _localizedValues[locale.languageCode]?['reviewSubmittedSuccess'] ??
      'Your review has been submitted.';

  String get submissionFailed =>
      _localizedValues[locale.languageCode]?['submissionFailed'] ??
      'Submission Failed';

  String get reviewRequired =>
      _localizedValues[locale.languageCode]?['reviewRequired'] ??
      'Review Required';

  String get pleaseWriteReviewText =>
      _localizedValues[locale.languageCode]?['pleaseWriteReviewText'] ??
      'Please write your review text.';

  String get answerRequired =>
      _localizedValues[locale.languageCode]?['answerRequired'] ??
      'Answer Required';

  String pleaseAnswerRequiredQuestion(String question) {
    final template =
        _localizedValues[locale
            .languageCode]!['pleaseAnswerRequiredQuestion'] ??
        'Please answer the required question: {question}';
    return template.replaceAll('{question}', question);
  }

  String get deletingReview =>
      _localizedValues[locale.languageCode]?['deletingReview'] ??
      'Deleting Review...';

  String get reviewDeletedSuccess =>
      _localizedValues[locale.languageCode]?['reviewDeletedSuccess'] ??
      'Review deleted successfully.';

  // SearchController strings
  String get microphonePermissionRequired =>
      _localizedValues[locale.languageCode]?['microphonePermissionRequired'] ??
      'Microphone Permission Required';

  String get pleaseEnableMicrophone =>
      _localizedValues[locale.languageCode]?['pleaseEnableMicrophone'] ??
      'Please enable microphone permission to use voice search.';

  String get voiceSearchUnavailable =>
      _localizedValues[locale.languageCode]?['voiceSearchUnavailable'] ??
      'Voice Search Unavailable';

  String get speechRecognitionNotAvailable =>
      _localizedValues[locale.languageCode]?['speechRecognitionNotAvailable'] ??
      'Speech recognition is not available on this device.';

  String get speechError =>
      _localizedValues[locale.languageCode]?['speechError'] ?? 'Speech Error';

  String get couldNotStartVoiceRecognition =>
      _localizedValues[locale.languageCode]?['couldNotStartVoiceRecognition'] ??
      'Could not start voice recognition. Please try again.';
  String get tryAdjustingFilters =>
      _localizedValues[locale.languageCode]?['tryAdjustingFilters'] ??
      'Try adjusting your filters to see more results.';

  String get searchError =>
      _localizedValues[locale.languageCode]?['searchError'] ?? 'Search Error';

  String get creatingNewPlacesPremium =>
      _localizedValues[locale.languageCode]?['creatingNewPlacesPremium'] ??
      'Creating new places is a premium feature.';

  String get upgradeToPremiumToUnlock =>
      _localizedValues[locale.languageCode]?['upgradeToPremiumToUnlock'] ??
      'Upgrade to Premium to unlock:';

  String get unlimitedPlaceCreation =>
      _localizedValues[locale.languageCode]?['unlimitedPlaceCreation'] ??
      'Unlimited place creation';

  String get advancedReviewFeatures =>
      _localizedValues[locale.languageCode]?['advancedReviewFeatures'] ??
      'Advanced review features';

  String get prioritySupport =>
      _localizedValues[locale.languageCode]?['prioritySupport'] ??
      'Priority support';

  String get maybeLater =>
      _localizedValues[locale.languageCode]?['maybeLater'] ?? 'Maybe Later';

  String get upgradeNow =>
      _localizedValues[locale.languageCode]?['upgradeNow'] ?? 'Upgrade Now';
  String get placeNotFound =>
      _localizedValues[locale.languageCode]?['placeNotFound'] ??
      'Place Not Found';

  // General strings
  String failedToLoadRecentFeaturedImages(String error) {
    final template =
        _localizedValues[locale
            .languageCode]!['failedToLoadRecentFeaturedImages'] ??
        'Failed to load recent featured images: {error}';
    return template.replaceAll('{error}', error);
  }

  String get featuredPlaces =>
      _localizedValues[locale.languageCode]?['featuredPlaces'] ??
      'Featured Places';

  String get unknownCategory =>
      _localizedValues[locale.languageCode]?['unknownCategory'] ??
      'Unknown Category';
  String get commentAddedSuccessfully =>
      _localizedValues[locale.languageCode]?['commentAddedSuccessfully'] ??
      'Comment added successfully';
  String get failedToAddComment =>
      _localizedValues[locale.languageCode]?['failedToAddComment'] ??
      'Failed To Add Comment';
  // Add these getters to AppLocalizations class:

  // Comment update success
  String get commentUpdatedSuccess =>
      _localizedValues[locale.languageCode]?['commentUpdatedSuccess'] ??
      'Comment updated successfully';

  // Comment delete success
  String get commentDeletedSuccess =>
      _localizedValues[locale.languageCode]?['commentDeletedSuccess'] ??
      'Comment deleted successfully';

  // Comment update error
  String get commentUpdateError =>
      _localizedValues[locale.languageCode]?['commentUpdateError'] ??
      'Oh Snap!';

  String failedToUpdateComment(String error) {
    final template =
        _localizedValues[locale.languageCode]?['failedToUpdateComment'] ??
        'Failed to update comment: {error}';
    return template.replaceAll('{error}', error);
  }

  // Comment delete error
  String get commentDeleteError =>
      _localizedValues[locale.languageCode]?['commentDeleteError'] ??
      'Oh Snap!';

  String failedToDeleteComment(String error) {
    final template =
        _localizedValues[locale.languageCode]?['failedToDeleteComment'] ??
        'Failed to delete comment: {error}';
    return template.replaceAll('{error}', error);
  }

  // Comment react error
  String get commentReactError =>
      _localizedValues[locale.languageCode]?['commentReactError'] ?? 'Oh Snap!';

  String failedToReact(String error) {
    final template =
        _localizedValues[locale.languageCode]?['failedToReact'] ??
        'Failed to react to comment: {error}';
    return template.replaceAll('{error}', error);
  }

  String get youMustBeLoggedIn =>
      _localizedValues[locale.languageCode]?['youMustBeLoggedIn'] ??
      'You must be logged in to react';

  String failedToReactToReply(String error) {
    final template =
        _localizedValues[locale.languageCode]?['failedToReactToReply'] ??
        'Failed to react to reply: {error}';
    return template.replaceAll('{error}', error);
  }

  // Map Controller Texts
  String get loadingError =>
      _localizedValues[locale.languageCode]?['loadingError'] ?? 'Loading Error';

  String get filterError =>
      _localizedValues[locale.languageCode]?['filterError'] ?? 'Filter Error';

  String get couldNotFilterPlaces =>
      _localizedValues[locale.languageCode]?['couldNotFilterPlaces'] ??
      'Could not filter places by category';

  String get noPlacesFoundForCategory =>
      _localizedValues[locale.languageCode]?['noPlacesFoundForCategory'] ??
      'No places found for the selected category';

  String get locationRequired =>
      _localizedValues[locale.languageCode]?['locationRequired'] ??
      'Location Required';

  String get pleaseWaitForLocation =>
      _localizedValues[locale.languageCode]?['pleaseWaitForLocation'] ??
      'Please wait for your location to load';

  String get errorLoadingNearbyPlaces =>
      _localizedValues[locale.languageCode]?['errorLoadingNearbyPlaces'] ??
      'Could not load nearby places';

  String foundPlacesNearby(int count) {
    final template =
        _localizedValues[locale.languageCode]?['foundPlacesNearby'] ??
        'Found {count} places nearby';
    return template.replaceAll('{count}', count.toString());
  }

  String noPlacesFoundWithinDistance(double distance) {
    final template =
        _localizedValues[locale.languageCode]?['noPlacesFoundWithinDistance'] ??
        'No places found within {distance}km';
    return template.replaceAll('{distance}', distance.toStringAsFixed(1));
  }

  String get errorLoadingLocationDetails =>
      _localizedValues[locale.languageCode]?['errorLoadingLocationDetails'] ??
      'Could not load location details';

  String get gettingLocation =>
      _localizedValues[locale.languageCode]?['gettingLocation'] ??
      'Getting location...';

  String get locationNameNotFound =>
      _localizedValues[locale.languageCode]?['locationNameNotFound'] ??
      'Location name not found';

  String get unknownLocation =>
      _localizedValues[locale.languageCode]?['unknownLocation'] ??
      'Unknown Location';

  String get searchResult =>
      _localizedValues[locale.languageCode]?['searchResult'] ?? 'Search Result';

  String get locationFromSearch =>
      _localizedValues[locale.languageCode]?['locationFromSearch'] ??
      'Location from search';

  String get googlePlacesLocation =>
      _localizedValues[locale.languageCode]?['googlePlacesLocation'] ??
      'Google Places location';

  String get googlePlaces =>
      _localizedValues[locale.languageCode]?['googlePlaces'] ?? 'Google Places';

  String get searchSystem =>
      _localizedValues[locale.languageCode]?['searchSystem'] ?? 'Search System';

  String get appInitializationError =>
      _localizedValues[locale.languageCode]?['appInitializationError'] ??
      'App initialization error';

  String get speechInitializationError =>
      _localizedValues[locale.languageCode]?['speechInitializationError'] ??
      'Speech initialization error';

  String get enhancedSearchError =>
      _localizedValues[locale.languageCode]?['enhancedSearchError'] ??
      'Enhanced search error';

  String get suggestionSelectionError =>
      _localizedValues[locale.languageCode]?['suggestionSelectionError'] ??
      'Suggestion selection error';

  String get initialLocationFetchError =>
      _localizedValues[locale.languageCode]?['initialLocationFetchError'] ??
      'Initial Location Fetch Error';

  String get liveLocationStreamError =>
      _localizedValues[locale.languageCode]?['liveLocationStreamError'] ??
      'Live Location Stream Error';

  String get reverseGeocodingError =>
      _localizedValues[locale.languageCode]?['reverseGeocodingError'] ??
      'Reverse Geocoding Error';

  String get googlePlacesSearchError =>
      _localizedValues[locale.languageCode]?['googlePlacesSearchError'] ??
      'Google Places search error';

  String get nearbyPlacesError =>
      _localizedValues[locale.languageCode]?['nearbyPlacesError'] ??
      'Error loading nearby places';

  // Image Viewer Texts
  String get imageViewer =>
      _localizedValues[locale.languageCode]?['imageViewer'] ?? 'Image Viewer';
  String get downloadImage =>
      _localizedValues[locale.languageCode]?['downloadImage'] ??
      'Download Image';
  String get imageDownloaded =>
      _localizedValues[locale.languageCode]?['imageDownloaded'] ??
      'Image downloaded successfully';
  String get failedToDownload =>
      _localizedValues[locale.languageCode]?['failedToDownload'] ??
      'Failed to download image';
  String get shareImage =>
      _localizedValues[locale.languageCode]?['shareImage'] ?? 'Share Image';
  String get saveToGallery =>
      _localizedValues[locale.languageCode]?['saveToGallery'] ??
      'Save to Gallery';
  String get zoomed =>
      _localizedValues[locale.languageCode]?['zoomed'] ?? 'Zoomed';
  String get imageShared =>
      _localizedValues[locale.languageCode]?['imageShared'] ??
      'Image shared successfully';
  String get failedToShare =>
      _localizedValues[locale.languageCode]?['failedToShare'] ??
      'Failed to share image';
  String get allowPermission =>
      _localizedValues[locale.languageCode]?['allowPermission'] ??
      'Allow Permission';
  String get doubleTapToZoom =>
      _localizedValues[locale.languageCode]?['doubleTapToZoom'] ??
      'Double tap to zoom';
  String get pinchToZoom =>
      _localizedValues[locale.languageCode]?['pinchToZoom'] ?? 'Pinch to zoom';
  String get tapToClose =>
      _localizedValues[locale.languageCode]?['tapToClose'] ?? 'Tap to close';
  String get viewOriginal =>
      _localizedValues[locale.languageCode]?['viewOriginal'] ?? 'View Original';

  String get failedToLoadImage =>
      _localizedValues[locale.languageCode]?['failedToLoadImage'] ??
      'Failed to load image';

  String get swipeLeftOrRightToViewImages =>
      _localizedValues[locale.languageCode]?['swipeLeftOrRightToViewImages'] ??
      'Swipe left or right to view other images';

  String get youSelected =>
      _localizedValues[locale.languageCode]?['youSelected'] ?? 'You Selected';

  String get allLanguages =>
      _localizedValues[locale.languageCode]?['allLanguages'] ?? 'All Languages';

  String get search =>
      _localizedValues[locale.languageCode]?['search'] ?? 'Search';

  // Directions and Map Features
  String get directions =>
      _localizedValues[locale.languageCode]?['directions'] ?? 'Directions';

  String get directionsFound =>
      _localizedValues[locale.languageCode]?['directionsFound'] ??
      'Directions Found';

  String routeReady(String placeName) =>
      (_localizedValues[locale.languageCode]?['routeReady'] ??
              'Route to {placeName} is ready')
          .replaceAll('{placeName}', placeName);

  String get noRouteFound =>
      _localizedValues[locale.languageCode]?['noRouteFound'] ??
      'No Route Found';

  String get couldNotFindRoute =>
      _localizedValues[locale.languageCode]?['couldNotFindRoute'] ??
      'Could not find a route to this location';

  String get couldNotFetchDirections =>
      _localizedValues[locale.languageCode]?['couldNotFetchDirections'] ??
      'Could not fetch directions';

  // Distance and Map Features
  String get away => _localizedValues[locale.languageCode]?['away'] ?? 'away';

  String get meters => _localizedValues[locale.languageCode]?['meters'] ?? 'm';

  String get kilometers =>
      _localizedValues[locale.languageCode]?['kilometers'] ?? 'km';

  String get distance =>
      _localizedValues[locale.languageCode]?['distance'] ?? 'Distance';

  // Search Filters
  String get searchFilters =>
      _localizedValues[locale.languageCode]?['searchFilters'] ??
      'Search Filters';

  // String get searchInThisArea =>
  //     _localizedValues[locale.languageCode]?['searchInThisArea'] ??
  //     'Search in this area';

  String get redoSearchInArea =>
      _localizedValues[locale.languageCode]?['redoSearchInArea'] ??
      'Redo search in this area';

  String get distanceRadius =>
      _localizedValues[locale.languageCode]?['distanceRadius'] ??
      'Distance Radius';

  String get selectArea =>
      _localizedValues[locale.languageCode]?['selectArea'] ?? 'Select Area';

  String get selectCity =>
      _localizedValues[locale.languageCode]?['selectCity'] ?? 'Select City';

  String get selectCountry =>
      _localizedValues[locale.languageCode]?['selectCountry'] ??
      'Select Country';

  // String get filterByArea =>
  //     _localizedValues[locale.languageCode]?['filterByArea'] ??
  //     'Filter by Area';

  String get clearFilters =>
      _localizedValues[locale.languageCode]?['clearFilters'] ?? 'Clear Filters';

  String get activeFilters =>
      _localizedValues[locale.languageCode]?['activeFilters'] ??
      'Active Filters';

  String get noFiltersActive =>
      _localizedValues[locale.languageCode]?['noFiltersActive'] ??
      'No filters active';

  String get resultsFound =>
      _localizedValues[locale.languageCode]?['resultsFound'] ??
      '{count} results found';

  // Distance Ranges
  String get within1km =>
      _localizedValues[locale.languageCode]?['within1km'] ?? 'Within 1 km';

  String get within5km =>
      _localizedValues[locale.languageCode]?['within5km'] ?? 'Within 5 km';

  String get within10km =>
      _localizedValues[locale.languageCode]?['within10km'] ?? 'Within 10 km';

  String get within25km =>
      _localizedValues[locale.languageCode]?['within25km'] ?? 'Within 25 km';

  String get within50km =>
      _localizedValues[locale.languageCode]?['within50km'] ?? 'Within 50 km';

  String get customRadius =>
      _localizedValues[locale.languageCode]?['customRadius'] ?? 'Custom Radius';

  String get anyDistance =>
      _localizedValues[locale.languageCode]?['anyDistance'] ?? 'Any Distance';

  // Area Selection
  String get allAreas =>
      _localizedValues[locale.languageCode]?['allAreas'] ?? 'All Areas';

  String get popularAreas =>
      _localizedValues[locale.languageCode]?['popularAreas'] ?? 'Popular Areas';

  String get recentAreas =>
      _localizedValues[locale.languageCode]?['recentAreas'] ?? 'Recent Areas';

  String get searchCity =>
      _localizedValues[locale.languageCode]?['searchCity'] ?? 'Search city...';

  // Quick Filters
  String get quickFilters =>
      _localizedValues[locale.languageCode]?['quickFilters'] ?? 'Quick Filters';

  String get nearbyOnly =>
      _localizedValues[locale.languageCode]?['nearbyOnly'] ?? 'Nearby Only';

  String get mostPopular =>
      _localizedValues[locale.languageCode]?['mostPopular'] ?? 'Most Popular';

  String get recentlyAdded =>
      _localizedValues[locale.languageCode]?['recentlyAdded'] ??
      'Recently Added';

  // Map Controls and Premium Features
  String get mapControls =>
      _localizedValues[locale.languageCode]?['mapControls'] ?? 'Map Controls';

  // String get searchHistory =>
  //     _localizedValues[locale.languageCode]?['searchHistory'] ??
  //     'Search History';

  String get savedLocations =>
      _localizedValues[locale.languageCode]?['savedLocations'] ??
      'Saved Locations';

  String get clusterView =>
      _localizedValues[locale.languageCode]?['clusterView'] ?? 'Cluster View';

  String get listView =>
      _localizedValues[locale.languageCode]?['listView'] ?? 'List View';

  String get exploreThisArea =>
      _localizedValues[locale.languageCode]?['exploreThisArea'] ??
      'Explore This Area';

  String get showingResults =>
      _localizedValues[locale.languageCode]?['showingResults'] ??
      'Showing {count} results';

  String get filterPresets =>
      _localizedValues[locale.languageCode]?['filterPresets'] ??
      'Filter Presets';

  String get startExploring =>
      _localizedValues[locale.languageCode]?["startExploring"] ??
      'Start Exploring';

  String get cityWide =>
      _localizedValues[locale.languageCode]?['cityWide'] ?? 'City-wide';

  String get searchRadius =>
      _localizedValues[locale.languageCode]?['searchRadius'] ?? 'Search Radius';

  String get kmAway =>
      _localizedValues[locale.languageCode]?['kmAway'] ?? 'km away';
  String get mAway =>
      _localizedValues[locale.languageCode]?['mAway'] ?? 'M away';

  String sharedGlobally({required String count, required String category}) {
    final pattern =
        _localizedValues[locale.languageCode]?['sharedGlobally'] ??
        '{count} {category} Shared Globally';

    // Replace placeholders
    return pattern
        .replaceFirst('{count}', count)
        .replaceFirst('{category}', category);
  }

  String get openEmailApp =>
      _localizedValues[locale.languageCode]?['openEmailApp'] ??
      'Open Email App';
  String get checkSpamFolder =>
      _localizedValues[locale.languageCode]?['checkSpamFolder'] ??
      'If not received, please check your Spam/Junk folder.';
  String get couldNotOpenEmailApp =>
      _localizedValues[locale.languageCode]?['couldNotOpenEmailApp'] ??
      'Could not open email app';

  // Creators Screen & Controller
  String get creators =>
      _localizedValues[locale.languageCode]?['creators'] ?? 'Creators';
  String get topCreators =>
      _localizedValues[locale.languageCode]?['topCreators'] ?? 'Top Creators';
  String get popularCreators =>
      _localizedValues[locale.languageCode]?['popularCreators'] ??
      'Popular Creators';
  String get mostPlaces =>
      _localizedValues[locale.languageCode]?['mostPlaces'] ?? 'Most Places';
  String get followers =>
      _localizedValues[locale.languageCode]?['followers'] ?? 'Followers';
  String get following =>
      _localizedValues[locale.languageCode]?['following'] ?? 'Following';
  String get noCreatorsFound =>
      _localizedValues[locale.languageCode]?['noCreatorsFound'] ??
      'No creators found';

  // Creator Details
  String get creatorPlaces =>
      _localizedValues[locale.languageCode]?['creatorPlaces'] ??
      'Creator Places';
  String get noPlacesCreatedYet =>
      _localizedValues[locale.languageCode]?['noPlacesCreatedYet'] ??
      'No places created yet';
  String get creator =>
      _localizedValues[locale.languageCode]?['creator'] ?? 'Creator';

  // Follow/Unfollow
  String get follow =>
      _localizedValues[locale.languageCode]?['follow'] ?? 'Follow';
  String get unfollow =>
      _localizedValues[locale.languageCode]?['unfollow'] ?? 'Unfollow';
  String get you => _localizedValues[locale.languageCode]?['you'] ?? 'You';

  // People
  String get people =>
      _localizedValues[locale.languageCode]?['people'] ?? 'people';
  String get person =>
      _localizedValues[locale.languageCode]?['person'] ?? 'person';

  // Place Users Controller
  String get usersWhoLiked =>
      _localizedValues[locale.languageCode]?['usersWhoLiked'] ??
      'Users who liked';
  String get usersWhoViewed =>
      _localizedValues[locale.languageCode]?['usersWhoViewed'] ??
      'Users who viewed';
  String get errorLoadingUsers =>
      _localizedValues[locale.languageCode]?['errorLoadingUsers'] ??
      'Error loading users';
  String get noLikesYet =>
      _localizedValues[locale.languageCode]?['noLikesYet'] ?? 'No likes yet';
  String get beTheFirstToLike =>
      _localizedValues[locale.languageCode]?['beTheFirstToLike'] ??
      'Be the first to like';
  String get noViewsYet =>
      _localizedValues[locale.languageCode]?['noViewsYet'] ?? 'No views yet';
  String get beTheFirstToView =>
      _localizedValues[locale.languageCode]?['beTheFirstToView'] ??
      'Be the first to view';
  // Place Metadata
  String get places =>
      _localizedValues[locale.languageCode]?['places'] ?? 'Places';
  // Sorting options
  String get topRated =>
      _localizedValues[locale.languageCode]?['topRated'] ?? 'Top Rated';
  String get mostFollowers =>
      _localizedValues[locale.languageCode]?['mostFollowers'] ??
      'Most Followers';
  // String get all => _localizedValues[locale.languageCode]?['all'] ?? 'All';
  // Follow quick access
  String get followersTitle =>
      _localizedValues[locale.languageCode]?['followersTitle'] ?? 'Followers';
  String get followingTitle =>
      _localizedValues[locale.languageCode]?['followingTitle'] ?? 'Following';

  String get views =>
      _localizedValues[locale.languageCode]?['views'] ?? 'Views';
  String get view => _localizedValues[locale.languageCode]?['view'] ?? 'View';
  String get place =>
      _localizedValues[locale.languageCode]?['place'] ?? 'Place';
  String get discoverFollowCreators =>
      _localizedValues[locale.languageCode]?['discoverFollowCreators'] ??
      'Discover and follow interesting creators';
  String get exploreCreators =>
      _localizedValues[locale.languageCode]?['exploreCreators'] ??
      'Explore Creators';
  String get noFollowingYet =>
      _localizedValues[locale.languageCode]?['noFollowingYet'] ??
      'Not following anyone yet';

  String get noFollowersYet =>
      _localizedValues[locale.languageCode]?['noFollowersYet'] ??
      'No followers yet';
  String get errorLoadingFollowers =>
      _localizedValues[locale.languageCode]?['errorLoadingFollowers'] ??
      'Error loading followers';

  // Video & Media Localizations
  String get pickPhotos =>
      _localizedValues[locale.languageCode]?['pickPhotos'] ?? 'Pick Photos';
  String get pickVideo =>
      _localizedValues[locale.languageCode]?['pickVideo'] ?? 'Pick Video';
  String get uploadMediaGuideline =>
      _localizedValues[locale.languageCode]?['uploadMediaGuideline'] ??
      'Upload photos and up to 5 videos';
  String get videoLabel =>
      _localizedValues[locale.languageCode]?['videoLabel'] ?? 'Video';
  String get videoSaved =>
      _localizedValues[locale.languageCode]?['videoSaved'] ??
      'Video saved to gallery';
  String get failedToSaveVideo =>
      _localizedValues[locale.languageCode]?['failedToSaveVideo'] ??
      'Failed to save video';
  String get errorPlayingVideo =>
      _localizedValues[locale.languageCode]?['errorPlayingVideo'] ??
      'Error playing video';

  // New Getters for Creators & Video
  String get uploadingVideosCount =>
      _localizedValues[locale.languageCode]?['uploadingVideosCount'] ??
      'Uploading videos...';
  String get max5VideosAllowed =>
      _localizedValues[locale.languageCode]?['max5VideosAllowed'] ??
      'You can only upload up to 5 videos';
  String get videoUploadFailed =>
      _localizedValues[locale.languageCode]?['videoUploadFailed'] ??
      'Video upload failed';
  String get selectLocationOnMapHint =>
      _localizedValues[locale.languageCode]?['selectLocationOnMapHint'] ??
      'Please select place location on the map';
  String get selectOneImageHint =>
      _localizedValues[locale.languageCode]?['selectOneImageHint'] ??
      'Please select at least one image';
  String get selectCategoryHint =>
      _localizedValues[locale.languageCode]?['selectCategoryHint'] ??
      'Please select a category';

  String get myChats =>
      _localizedValues[locale.languageCode]?['myChats'] ?? 'My Chats';
  String get noConversationsYet =>
      _localizedValues[locale.languageCode]?['noConversationsYet'] ??
      'No conversations yet';
  String get startChatting =>
      _localizedValues[locale.languageCode]?['startChatting'] ??
      'Start chatting with creators and friends!';
  String get searchChats =>
      _localizedValues[locale.languageCode]?['searchChats'] ??
      'Search chats...';
  String get online =>
      _localizedValues[locale.languageCode]?['online'] ?? 'Online';
  String get offline =>
      _localizedValues[locale.languageCode]?['offline'] ?? 'Offline';
  String get typeAMessage =>
      _localizedValues[locale.languageCode]?['typeAMessage'] ??
      'Type a message...';

  // QR Code
  String get pleaseSignInToFollow =>
      _localizedValues[locale.languageCode]?['pleaseSignInToFollow'] ??
      'Please sign in to follow creators';
  String get cannotFollowSelf =>
      _localizedValues[locale.languageCode]?['cannotFollowSelf'] ??
      'You cannot follow yourself';
  String get unfollowed =>
      _localizedValues[locale.languageCode]?['unfollowed'] ?? 'Unfollowed';
  String get followingSuccess =>
      _localizedValues[locale.languageCode]?['followingSuccess'] ?? 'Following';

  String youUnfollowedCreator(String name) {
    final template =
        _localizedValues[locale.languageCode]?['youUnfollowedCreator'] ??
        'You unfollowed {name}';
    return template.replaceAll('{name}', name);
  }

  String get startedFollowingYou =>
      _localizedValues[locale.languageCode]?['startedFollowingYou'] ??
      'Started following you';

  String youAreNowFollowingCreator(String name) {
    final template =
        _localizedValues[locale.languageCode]?['youAreNowFollowingCreator'] ??
        'You are now following {name}';
    return template.replaceAll('{name}', name);
  }

  // Video Validation
  String get permissionsRequired =>
      _localizedValues[locale.languageCode]?['permissionsRequired'] ??
      'Permissions Required';
  String get enableVideoAccess =>
      _localizedValues[locale.languageCode]?['enableVideoAccess'] ??
      'Please enable video/storage access in settings';
  String get videoTooLarge =>
      _localizedValues[locale.languageCode]?['videoTooLarge'] ??
      'Video too large';
  String get selectSmallerVideo =>
      _localizedValues[locale.languageCode]?['selectSmallerVideo'] ??
      'Please select a video smaller than 100MB';
  String get errorPickingVideo =>
      _localizedValues[locale.languageCode]?['errorPickingVideo'] ??
      'Error Picking Video';
  String get compressionError =>
      _localizedValues[locale.languageCode]?['compressionError'] ??
      'Compression Error';
  String get uploadError =>
      _localizedValues[locale.languageCode]?['uploadError'] ?? 'Upload Error';

  String get latestPosts =>
      _localizedValues[locale.languageCode]?['latestPosts'] ??
      'Latest Community Posts';
  String get guestEmail =>
      _localizedValues[locale.languageCode]?['guestEmail'] ?? 'guest@gmail.com';
  String get tContinue =>
      _localizedValues[locale.languageCode]?['tContinue'] ?? 'Continue';
  String get top => _localizedValues[locale.languageCode]?['top'] ?? 'TOP';

  // Photo & Video Picking
  String get uploadPhotosAndVideos =>
      _localizedValues[locale.languageCode]?['uploadPhotosAndVideos'] ??
      'Upload photos and up to 5 videos';
  String get addPhoto =>
      _localizedValues[locale.languageCode]?['addPhoto'] ?? 'Add Photo';
  String get addVideo =>
      _localizedValues[locale.languageCode]?['addVideo'] ?? 'Add Video';

  // QR Code & PDF
  String failedToShareQRCode(String error) =>
      (_localizedValues[locale.languageCode]?['failedToShareQRCode'] ??
              'Failed to share QR code: {error}')
          .replaceAll('{error}', error);
  String get grantStoragePermission =>
      _localizedValues[locale.languageCode]?['grantStoragePermission'] ??
      'Please grant storage permission to save PDF files';
  String get fileExistsOverwrite =>
      _localizedValues[locale.languageCode]?['fileExistsOverwrite'] ??
      'A PDF with this name already exists. Would you like to overwrite it?';
  String get qrCodeSavedSuccess =>
      _localizedValues[locale.languageCode]?['qrCodeSavedSuccess'] ??
      'QR Code PDF saved successfully';
  String failedToSaveQRCode(String error) =>
      (_localizedValues[locale.languageCode]?['failedToSaveQRCode'] ??
              'Failed to save QR code: {error}')
          .replaceAll('{error}', error);
  String qrCodeShareMessage(String placeTitle) =>
      (_localizedValues[locale.languageCode]?['qrCodeShareMessage'] ??
              'Check out {placeTitle} QR Code!\n\nScan this QR code to view the place details in the Reviews App.')
          .replaceAll('{placeTitle}', placeTitle);
  String qrCodeShareSubject(String placeTitle) =>
      (_localizedValues[locale.languageCode]?['qrCodeShareSubject'] ??
              '{placeTitle} - QR Code')
          .replaceAll('{placeTitle}', placeTitle);

  String get sentAMessage =>
      _localizedValues[locale.languageCode]?['sentAMessage'] ??
      'Sent a message';

  // Add these getters to your AppLocalizations class:

  // Video Player Widget
  String get failedToLoadVideo =>
      _localizedValues[locale.languageCode]?['failedToLoadVideo'] ??
      'Failed to load video';
  String get connectionTimeout =>
      _localizedValues[locale.languageCode]?['connectionTimeout'] ??
      'Connection Timeout: Video is taking too long to respond. Please check your internet.';
  String get permissionDeniedAccess =>
      _localizedValues[locale.languageCode]?['permissionDeniedAccess'] ??
      'Permission denied to access the video.';
  String get invalidVideoSource =>
      _localizedValues[locale.languageCode]?['invalidVideoSource'] ??
      'Invalid video source or unsupported format.';
  String get retryLoading =>
      _localizedValues[locale.languageCode]?['retryLoading'] ?? 'Retry Loading';
  String get decreaseVolume =>
      _localizedValues[locale.languageCode]?['decreaseVolume'] ??
      'Decrease Volume';
  String get muteUnmute =>
      _localizedValues[locale.languageCode]?['muteUnmute'] ?? 'Mute/Unmute';
  String get increaseVolume =>
      _localizedValues[locale.languageCode]?['increaseVolume'] ??
      'Increase Volume';
  String get play => _localizedValues[locale.languageCode]?['play'] ?? 'Play';
  String get pause =>
      _localizedValues[locale.languageCode]?['pause'] ?? 'Pause';

  // Chat Screens
  String get chat => _localizedValues[locale.languageCode]?['chat'] ?? 'Chat';
  String get attachFile =>
      _localizedValues[locale.languageCode]?['attachFile'] ?? 'Attach File';
  String get takePhoto =>
      _localizedValues[locale.languageCode]?['takePhoto'] ?? 'Take Photo';

  String get shareProfile =>
      _localizedValues[locale.languageCode]?['shareProfile'] ??
      'Share your profile to get followers';

  // Notification Controller
  String get notification =>
      _localizedValues[locale.languageCode]?['notification'] ?? 'Notification';
  String get loadingNotification =>
      _localizedValues[locale.languageCode]?['loadingNotification'] ??
      'Loading Notification';
  String get redirectingToContent =>
      _localizedValues[locale.languageCode]?['redirectingToContent'] ??
      'Redirecting to content';

  String get notificationSettings =>
      _localizedValues[locale.languageCode]?['notificationSettings'] ??
      'Notification Settings';
  String get newPlace =>
      _localizedValues[locale.languageCode]?['newPlace'] ?? 'New Place';
  String get newPlaceFromCreator =>
      _localizedValues[locale.languageCode]?['newPlaceFromCreator'] ??
      'New Place from {creatorName}';
  String newPlaceFromCreatorMessage(String creatorName, String placeName) =>
      (_localizedValues[locale.languageCode]?['newPlaceFromCreatorMessage'] ??
              '{creatorName} just added a new place: {placeName}')
          .replaceAll('{creatorName}', creatorName)
          .replaceAll('{placeName}', placeName);

  String get newMessage =>
      _localizedValues[locale.languageCode]?['newMessage'] ?? 'New Message';

  // Place Controller

  // // Date Formatting Helper (update existing formatRelativeDate to use localized strings)
  //   if (date == null) return unknownDate;

  //   final now = DateTime.now();
  //   final difference = now.difference(date);

  //   if (difference.inDays == 0) {
  //     return today;
  //   } else if (difference.inDays == 1) {
  //     return yesterday;
  //   } else if (difference.inDays < 7) {
  //     return '${difference.inDays} $daysAgo';
  //   } else if (difference.inDays < 30) {
  //     final weeks = (difference.inDays / 7).floor();
  //     final weekText = weeks == 1 ? weekAgo : weeksAgo;
  //     return '$weeks $weekText';
  //   } else {
  //     final day = date.day.toString().padLeft(2, '0');
  //     final month = date.month.toString().padLeft(2, '0');
  //     final year = date.year.toString();
  //     return '$day/$month/$year';
  //   }
  // }

  // Add these to your existing date formatting getters

  // Update the uploadPhotos method to include videos parameter
  String uploadPhotos(int maxImages, [int maxVideos = 5]) =>
      (_localizedValues[locale.languageCode]?['uploadPhotos'] ??
              'Upload up to {maxImages} photos and {maxVideos} videos of this place')
          .replaceAll('{maxImages}', maxImages.toString())
          .replaceAll('{maxVideos}', maxVideos.toString());

  // Add video specific getters
  String get addPhotosAndVideos =>
      _localizedValues[locale.languageCode]?['addPhotosAndVideos'] ??
      'Add Photos and Videos';

  String get existingVideos =>
      _localizedValues[locale.languageCode]?['existingVideos'] ??
      'Existing Videos';

  String get newVideos =>
      _localizedValues[locale.languageCode]?['newVideos'] ?? 'New Videos';

  // Top text (for the "TOP" label in UI)

  // Success messages
  String get videoSavedToGallery =>
      _localizedValues[locale.languageCode]?['videoSavedToGallery'] ??
      'Video saved to gallery';

  // Places word (singular and plural forms)
  String get placeSingular =>
      _localizedValues[locale.languageCode]?['place'] ?? 'Place';
  String get placesPlural =>
      _localizedValues[locale.languageCode]?['places'] ?? 'Places';

  // Helper method for pluralization of places
  String placesText(int count) {
    if (locale.languageCode == 'ar') {
      // Arabic pluralization rules
      if (count == 1) {
        return placeSingular;
      } else if (count == 2) {
        return 'مكانين'; // Two places in Arabic
      } else if (count > 2 && count < 11) {
        return '$count أماكن';
      } else {
        return '$count مكاناً';
      }
    } else {
      // English and other languages
      return count == 1 ? '$count $placeSingular' : '$count $placesPlural';
    }
  }

  // Error and success messages for creators
  String get errorLoadingCreators =>
      _localizedValues[locale.languageCode]?['errorLoadingCreators'] ??
      'Error loading creators';
  // Timestamp formatting helper method
  String formatChatTimestamp(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inSeconds < 60) {
      return justNowShort;
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}$minutesAgoShort';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}$hoursAgoShort';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}$daysAgoShort';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  // New getters for the missing texts
  String get any => _localizedValues[locale.languageCode]?['any'] ?? 'Any';
  String get nowShort =>
      _localizedValues[locale.languageCode]?['nowShort'] ?? 'Now';
  String get minutesAgoShort =>
      _localizedValues[locale.languageCode]?['minutesAgoShort'] ?? 'm';
  String get hoursAgoShort =>
      _localizedValues[locale.languageCode]?['hoursAgoShort'] ?? 'h';
  String get daysAgoShort =>
      _localizedValues[locale.languageCode]?['daysAgoShort'] ?? 'd';
  String get weeksAgoShort =>
      _localizedValues[locale.languageCode]?['weeksAgoShort'] ?? 'w';
  String get monthsAgoShort =>
      _localizedValues[locale.languageCode]?['monthsAgoShort'] ?? 'mo';
  String get yearsAgoShort =>
      _localizedValues[locale.languageCode]?['yearsAgoShort'] ?? 'y';
  String get justNowShort =>
      _localizedValues[locale.languageCode]?['justNowShort'] ?? 'Just now';
  String get authenticationRequired =>
      _localizedValues[locale.languageCode]?['authenticationRequired'] ??
      'Authentication Required';
  // String get pleaseLogInToUseFeature => _localizedValues[locale.languageCode]?['pleaseLogInToUseFeature'] ?? 'Please log in to use this feature';

  // Updated formatTimestamp method
  String formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final diff = now.difference(timestamp);

    if (diff.inSeconds < 60) return nowShort;
    if (diff.inMinutes < 60) {
      return '${diff.inMinutes}$minutesAgoShort';
    }
    if (diff.inHours < 24) {
      return '${diff.inHours}$hoursAgoShort';
    }
    if (diff.inDays < 7) {
      return '${diff.inDays}$daysAgoShort';
    }
    if (diff.inDays < 30) {
      final weeks = (diff.inDays / 7).floor();
      return '$weeks$weeksAgoShort';
    }
    if (diff.inDays < 365) {
      final months = (diff.inDays / 30).floor();
      return '$months$monthsAgoShort';
    }
    final years = (diff.inDays / 365).floor();
    return '$years$yearsAgoShort';
  }

  // --- Filters & Sorting ---
  String get filters =>
      _localizedValues[locale.languageCode]?['filters'] ?? 'Filters';
  String get highestRating =>
      _localizedValues[locale.languageCode]?['highestRating'] ??
      'Highest Rating';
  String get mostReviews =>
      _localizedValues[locale.languageCode]?['mostReviews'] ?? 'Most Reviews';
  String get mostViewed =>
      _localizedValues[locale.languageCode]?['mostViewed'] ?? 'Most Viewed';
  String get minRating =>
      _localizedValues[locale.languageCode]?['minRating'] ?? 'Min Rating';
  String get onlyWithPhotos =>
      _localizedValues[locale.languageCode]?['onlyWithPhotos'] ??
      'Only with Photos';
  String get onlyWithVideos =>
      _localizedValues[locale.languageCode]?['onlyWithVideos'] ??
      'Only with Videos';
  String get reset =>
      _localizedValues[locale.languageCode]?['reset'] ?? 'Reset';
  String get apply =>
      _localizedValues[locale.languageCode]?['apply'] ?? 'Apply';
  String get layout =>
      _localizedValues[locale.languageCode]?['layout'] ?? 'Layout';

  String get suggestedCreators =>
      _localizedValues[locale.languageCode]?['suggestedCreators'] ??
      'Suggested Creators';

  // --- Wallet ---
  String get feedYourAccount =>
      _localizedValues[locale.languageCode]?['feedYourAccount'] ??
      'Feed Your Account';
  String get identificationCode =>
      _localizedValues[locale.languageCode]?['identificationCode'] ??
      'Identification Code';
  String get amount =>
      _localizedValues[locale.languageCode]?['amount'] ?? 'Amount';
  String get addAmountToAccount =>
      _localizedValues[locale.languageCode]?['addAmountToAccount'] ??
      'Add amount to my account';
  String get ready =>
      _localizedValues[locale.languageCode]?['ready'] ?? 'Ready';
  String get balance =>
      _localizedValues[locale.languageCode]?['balance'] ?? 'Balance';
  String get rechargeInstructions =>
      _localizedValues[locale.languageCode]?['rechargeInstructions'] ??
      'Recharge Instructions';
  String get kuraimi =>
      _localizedValues[locale.languageCode]?['kuraimi'] ?? 'Kuraimi';
  String get jawal =>
      _localizedValues[locale.languageCode]?['jawal'] ?? 'Jawal';

  // === POST REPOSITORY EXCEPTIONS ===
  String get failedToCreatePost =>
      _localizedValues[locale.languageCode]?['failedToCreatePost'] ??
      'Failed to create post';
  String get failedToToggleSave =>
      _localizedValues[locale.languageCode]?['failedToToggleSave'] ??
      'Failed to toggle save';
  String get failedToIncrementShareCount =>
      _localizedValues[locale.languageCode]?['failedToIncrementShareCount'] ??
      'Failed to increment share count';
  String get failedToUpdatePost =>
      _localizedValues[locale.languageCode]?['failedToUpdatePost'] ??
      'Failed to update post';
  String get failedToToggleCommentLike =>
      _localizedValues[locale.languageCode]?['failedToToggleCommentLike'] ??
      'Failed to toggle comment like';
  String get failedToToggleCommentDislike =>
      _localizedValues[locale.languageCode]?['failedToToggleCommentDislike'] ??
      'Failed to toggle comment dislike';

  // === AUTHENTICATION EXCEPTIONS ===
  String get unexpectedError =>
      _localizedValues[locale.languageCode]?['unexpectedError'] ??
      'An unexpected error occurred. Please try again.';
  String get emailAlreadyInUse =>
      _localizedValues[locale.languageCode]?['emailAlreadyInUse'] ??
      'The email address is already registered. Please use a different email.';
  String get invalidEmail =>
      _localizedValues[locale.languageCode]?['invalidEmail'] ??
      'The email address provided is invalid. Please enter a valid email.';
  String get weakPassword =>
      _localizedValues[locale.languageCode]?['weakPassword'] ??
      'The password is too weak. Please choose a stronger password.';
  String get userDisabled =>
      _localizedValues[locale.languageCode]?['userDisabled'] ??
      'This user account has been disabled. Please contact support for assistance.';
  String get userNotFound =>
      _localizedValues[locale.languageCode]?['userNotFound'] ??
      'Invalid login details. User not found.';
  String get wrongPassword =>
      _localizedValues[locale.languageCode]?['wrongPassword'] ??
      'Incorrect password. Please check your password and try again.';
  String get invalidLoginCredentials =>
      _localizedValues[locale.languageCode]?['invalidLoginCredentials'] ??
      'Invalid login credentials. Please double-check your information.';
  String get tooManyRequests =>
      _localizedValues[locale.languageCode]?['tooManyRequests'] ??
      'Too many requests. Please try again later.';
  String get invalidArgument =>
      _localizedValues[locale.languageCode]?['invalidArgument'] ??
      'Invalid argument provided to the authentication method.';
  String get incorrectPassword =>
      _localizedValues[locale.languageCode]?['incorrectPassword'] ??
      'Incorrect password. Please try again.';
  String get invalidPhoneNumber =>
      _localizedValues[locale.languageCode]?['invalidPhoneNumber'] ??
      'The provided phone number is invalid.';
  String get signInProviderDisabled =>
      _localizedValues[locale.languageCode]?['signInProviderDisabled'] ??
      'The sign-in provider is disabled for your Firebase project.';
  String get sessionCookieExpired =>
      _localizedValues[locale.languageCode]?['sessionCookieExpired'] ??
      'The Firebase session cookie has expired. Please sign in again.';
  String get uidAlreadyExists =>
      _localizedValues[locale.languageCode]?['uidAlreadyExists'] ??
      'The provided user ID is already in use by another user.';
  String get signInFailed =>
      _localizedValues[locale.languageCode]?['signInFailed'] ??
      'Sign-in failed. Please try again.';
  String get networkRequestFailed =>
      _localizedValues[locale.languageCode]?['networkRequestFailed'] ??
      'Network request failed. Please check your internet connection.';
  String get internalError =>
      _localizedValues[locale.languageCode]?['internalError'] ??
      'Internal error. Please try again later.';
  String get invalidVerificationCode =>
      _localizedValues[locale.languageCode]?['invalidVerificationCode'] ??
      'Invalid verification code. Please enter a valid code.';
  String get invalidVerificationId =>
      _localizedValues[locale.languageCode]?['invalidVerificationId'] ??
      'Invalid verification ID. Please request a new verification code.';
  String get quotaExceeded =>
      _localizedValues[locale.languageCode]?['quotaExceeded'] ??
      'Quota exceeded. Please try again later.';

  // === NOTIFICATIONS ===
  String get reviewsNotifications =>
      _localizedValues[locale.languageCode]?['reviewsNotifications'] ??
      'Reviews Notifications';
  String get notificationsDescription =>
      _localizedValues[locale.languageCode]?['notificationsDescription'] ??
      'Notifications for reviews, comments, and follows';
  String get newNotification =>
      _localizedValues[locale.languageCode]?['newNotification'] ??
      'New Notification';

  // === SAVED POSTS ===
  String get savedPosts =>
      _localizedValues[locale.languageCode]?['savedPosts'] ?? 'Saved Posts';
  String get yourCollection =>
      _localizedValues[locale.languageCode]?['yourCollection'] ??
      'Your Collection';
  String get savedPost =>
      _localizedValues[locale.languageCode]?['savedPost'] ?? 'saved post';
  String get savedPostsPlural =>
      _localizedValues[locale.languageCode]?['savedPostsPlural'] ??
      'saved posts';
  String get noSavedPosts =>
      _localizedValues[locale.languageCode]?['noSavedPosts'] ??
      'No Saved Posts';
  String get savedPostsEmptyMessage =>
      _localizedValues[locale.languageCode]?['savedPostsEmptyMessage'] ??
      'Posts you save will appear here.\nStart exploring and bookmark your favorites!';
  String get explorePosts =>
      _localizedValues[locale.languageCode]?['explorePosts'] ?? 'Explore Posts';

  // === COMMENTS ===
  String get errorLoadingReaction =>
      _localizedValues[locale.languageCode]?['errorLoadingReaction'] ??
      'Error loading user reaction';
  String get commentDeleted =>
      _localizedValues[locale.languageCode]?['commentDeleted'] ??
      'Comment deleted';
  String get commentUpdated =>
      _localizedValues[locale.languageCode]?['commentUpdated'] ??
      'Comment updated';
  String get replyDeleted =>
      _localizedValues[locale.languageCode]?['replyDeleted'] ?? 'Reply deleted';
  String get replyUpdated =>
      _localizedValues[locale.languageCode]?['replyUpdated'] ?? 'Reply updated';
  String get noCommentsYetBeTheFirst =>
      _localizedValues[locale.languageCode]?['noCommentsYetBeTheFirst'] ??
      'No comments yet. Be the first!';

  // === POSTS ===
  String get contentRequired =>
      _localizedValues[locale.languageCode]?['contentRequired'] ??
      'Content Required';
  String get pleaseWriteSomethingAboutYourExperience =>
      _localizedValues[locale
          .languageCode]?['pleaseWriteSomethingAboutYourExperience'] ??
      'Please write something about your experience';
  String get publishingYourReview =>
      _localizedValues[locale.languageCode]?['publishingYourReview'] ??
      'Publishing your review...';
  String get untitledPost =>
      _localizedValues[locale.languageCode]?['untitledPost'] ?? 'Untitled Post';
  String get yourPostHasBeenPublished =>
      _localizedValues[locale.languageCode]?['yourPostHasBeenPublished'] ??
      'Your Post has been published';
  String get pleaseSignInToComment =>
      _localizedValues[locale.languageCode]?['pleaseSignInToComment'] ??
      'Please sign in to comment';
  String get pleaseSignInToLikePosts =>
      _localizedValues[locale.languageCode]?['pleaseSignInToLikePosts'] ??
      'Please sign in to like posts';
  String get pleaseSignInToSavePosts =>
      _localizedValues[locale.languageCode]?['pleaseSignInToSavePosts'] ??
      'Please sign in to save posts';
  String get noPostsFromCreator =>
      _localizedValues[locale.languageCode]?['noPostsFromCreator'] ??
      'No posts from this creator yet.';
  String get clearFilter =>
      _localizedValues[locale.languageCode]?['clearFilter'] ?? 'Clear Filter';
  String get noPostsYet =>
      _localizedValues[locale.languageCode]?['noPostsYet'] ?? 'No Posts yet';
  String get beTheFirstToPost =>
      _localizedValues[locale.languageCode]?['beTheFirstToPost'] ??
      'Be the first to post';
  String get createFirstPost =>
      _localizedValues[locale.languageCode]?['createFirstPost'] ??
      'Create First Post';

  String get communityFeed =>
      _localizedValues[locale.languageCode]?['communityFeed'] ??
      'Community Feed';
  String get switchTo =>
      _localizedValues[locale.languageCode]?['switchTo'] ?? 'Switch to';
  String get searchForCreator =>
      _localizedValues[locale.languageCode]?['searchForCreator'] ??
      'Search for creator';
  String get allCreators =>
      _localizedValues[locale.languageCode]?['allCreators'] ?? 'All Creators';
  String get community =>
      _localizedValues[locale.languageCode]?['community'] ?? 'Community';
  String get communityPosts =>
      _localizedValues[locale.languageCode]?['communityPosts'] ??
      'Community Posts';
  String get noPostsYetDesc =>
      _localizedValues[locale.languageCode]?['noPostsYetDesc'] ??
      'Be the first to share your experience with the community!';

  String get switchToArabic =>
      _localizedValues[locale.languageCode]?['switchToArabic'] ??
      'Switch to Arabic';
  String get switchToEnglish =>
      _localizedValues[locale.languageCode]?['switchToEnglish'] ??
      'Switch to English';
  // String get starsAndAbove =>
  //     _localizedValues[locale.languageCode]?['starsAndAbove'] ??
  //     'stars and above';

  // // === NOTIFICATIONS ===
  // String get viewReview =>
  //     _localizedValues[locale.languageCode]?['viewReview'] ?? 'View Review';
  // String get followBack =>
  //     _localizedValues[locale.languageCode]?['followBack'] ?? 'Follow Back';
  // String get noNotifications =>
  //     _localizedValues[locale.languageCode]?['noNotifications'] ??
  //     'No Notifications';
  // String get noNotificationsMessage =>
  //     _localizedValues[locale.languageCode]?['noNotificationsMessage'] ??
  //     "You don't have any notifications yet.";

  // String get yearsAgoShort =>
  //     _localizedValues[locale.languageCode]?['yearsAgoShort'] ?? 'y';

  String formatTimeAgo(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inSeconds < 60) return nowShort;
    if (difference.inMinutes < 60) {
      return '${difference.inMinutes}$minutesAgoShort';
    }
    if (difference.inHours < 24) {
      return '${difference.inHours}$hoursAgoShort';
    }
    if (difference.inDays < 7) {
      return '${difference.inDays}$daysAgoShort';
    }
    if (difference.inDays < 30) {
      return '${(difference.inDays / 7).floor()}$weeksAgoShort';
    }
    if (difference.inDays < 365) {
      return '${(difference.inDays / 30).floor()}$monthsAgoShort';
    }
    return '${(difference.inDays / 365).floor()}$yearsAgoShort';
  }

  String formatDate(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
  }

  String errorLoadingMessages(String error) =>
      _localizedValues[locale.languageCode]?['errorLoadingMessages']
          ?.replaceAll('{error}', error) ??
      'Error: $error';

  // === CATEGORIES ===
  String get cleaned =>
      _localizedValues[locale.languageCode]?['cleaned'] ?? 'Cleaned';
  String get unwantedCategoriesRemoved =>
      _localizedValues[locale.languageCode]?['unwantedCategoriesRemoved'] ??
      'Unwanted categories removed from database.';

  // === COMMUNITY GUIDELINES ===
  String get beRespectful =>
      _localizedValues[locale.languageCode]?['beRespectful'] ?? 'Be Respectful';
  String get beRespectfulDesc =>
      _localizedValues[locale.languageCode]?['beRespectfulDesc'] ??
      'Treat all places and users with respect. No hate speech or discrimination.';
  String get appropriateContent =>
      _localizedValues[locale.languageCode]?['appropriateContent'] ??
      'Appropriate Content';
  String get appropriateContentDesc =>
      _localizedValues[locale.languageCode]?['appropriateContentDesc'] ??
      'Only upload appropriate images and videos. No explicit or offensive content.';
  String get accurateInformation =>
      _localizedValues[locale.languageCode]?['accurateInformation'] ??
      'Accurate Information';
  String get accurateInformationDesc =>
      _localizedValues[locale.languageCode]?['accurateInformationDesc'] ??
      'Provide truthful and accurate details about places. No misleading information.';
  String get respectCopyright =>
      _localizedValues[locale.languageCode]?['respectCopyright'] ??
      'Respect Copyright';
  String get respectCopyrightDesc =>
      _localizedValues[locale.languageCode]?['respectCopyrightDesc'] ??
      'Only upload content you own or have permission to use.';
  String get noSpam =>
      _localizedValues[locale.languageCode]?['noSpam'] ?? 'No Spam';
  String get noSpamDesc =>
      _localizedValues[locale.languageCode]?['noSpamDesc'] ??
      'Avoid duplicate places, spam, or promotional content.';
  String get reportIssues =>
      _localizedValues[locale.languageCode]?['reportIssues'] ?? 'Report Issues';
  String get reportIssuesDesc =>
      _localizedValues[locale.languageCode]?['reportIssuesDesc'] ??
      'Report any inappropriate content or violations you encounter.';
  String get iUnderstand =>
      _localizedValues[locale.languageCode]?['iUnderstand'] ?? 'I Understand';

  // String get savedPosts =>
  //     _localizedValues[locale.languageCode]?['savedPosts'] ?? 'Saved Posts';
  // String get yourCollection =>
  //     _localizedValues[locale.languageCode]?['yourCollection'] ??
  //     'Your Collection';
  // String get savedPost =>
  //     _localizedValues[locale.languageCode]?['savedPost'] ?? 'saved post';
  String get savedPostsCount =>
      _localizedValues[locale.languageCode]?['savedPostsCount'] ??
      'saved posts';
  // String get noSavedPosts =>
  //     _localizedValues[locale.languageCode]?['noSavedPosts'] ??
  // 'No Saved Posts';
  String get noSavedPostsDesc =>
      _localizedValues[locale.languageCode]?['noSavedPostsDesc'] ??
      'Posts you save will appear here.\nStart exploring and bookmark your favorites!';
  // String get explorePosts =>
  //     _localizedValues[locale.languageCode]?['explorePosts'] ?? 'Explore Posts';
  // String get noPostsFromCreator =>
  //     _localizedValues[locale.languageCode]?['noPostsFromCreator'] ??
  //     'No posts from this creator yet.';
  // String get clearFilter =>
  //     _localizedValues[locale.languageCode]?['clearFilter'] ?? 'Clear Filter';
  // String get noPostsYet =>
  //     _localizedValues[locale.languageCode]?['noPostsYet'] ?? 'No Posts yet';
  // String get beTheFirstToPost =>
  //     _localizedValues[locale.languageCode]?['beTheFirstToPost'] ??
  //     'Be the first to post';
  // String get createFirstPost =>
  //     _localizedValues[locale.languageCode]?['createFirstPost'] ??
  //     'Create First Post';
  // String get noCommentsYet =>
  //     _localizedValues[locale.languageCode]?['noCommentsYet'] ??
  //     'No comments yet. Be the first!';
  String get viewPlace =>
      _localizedValues[locale.languageCode]?['viewPlace'] ?? 'View Place';
  // String replyingTo(String userName) =>
  //     (_localizedValues[locale.languageCode]?['replyingTo'] ??
  //             'Replying to {userName}')
  //         .replaceAll('{userName}', userName);
  String get addAComment =>
      _localizedValues[locale.languageCode]?['addAComment'] ??
      'Add a comment...';
  String get now => _localizedValues[locale.languageCode]?['now'] ?? 'now';
  String get likes =>
      _localizedValues[locale.languageCode]?['likes'] ?? 'Likes';

  // String get topCreators =>
  // _localizedValues[locale.languageCode]?['topCreators'] ?? 'Top Creators';
  String get filterByCreator =>
      _localizedValues[locale.languageCode]?['filterByCreator'] ??
      'Filter by Creator';
  String get searchCreatorsHint =>
      _localizedValues[locale.languageCode]?['searchCreatorsHint'] ??
      'Search creators...';
  // String get noCreatorsFound =>
  //     _localizedValues[locale.languageCode]?['noCreatorsFound'] ??
  //     'No creators found';
  // String get all => _localizedValues[locale.languageCode]?['all'] ?? 'All';

  // String get following =>
  //     _localizedValues[locale.languageCode]?['following'] ?? 'Following';
  // String get follow =>
  //     _localizedValues[locale.languageCode]?['follow'] ?? 'Follow';
  // String get edit => _localizedValues[locale.languageCode]?['edit'] ?? 'Edit';
  // String get delete =>
  //     _localizedValues[locale.languageCode]?['delete'] ?? 'Delete';
  String get likedBy =>
      _localizedValues[locale.languageCode]?['likedBy'] ?? 'Liked by';
  String get editPost =>
      _localizedValues[locale.languageCode]?['editPost'] ?? 'Edit Post';
  String get title =>
      _localizedValues[locale.languageCode]?['title'] ?? 'Title';
  String get content =>
      _localizedValues[locale.languageCode]?['content'] ?? 'Content';
  String get deletePost =>
      _localizedValues[locale.languageCode]?['deletePost'] ?? 'Delete Post';
  String get deletePostConfirmation =>
      _localizedValues[locale.languageCode]?['deletePostConfirmation'] ??
      'Are you sure you want to delete this post?';
  // String get reply =>
  //     _localizedValues[locale.languageCode]?['reply'] ?? 'Reply';
  String viewCountReplies(int count) =>
      (_localizedValues[locale.languageCode]?['viewCountReplies'] ??
              'View {count} replies')
          .replaceAll('{count}', count.toString());

  // String get notifications =>
  //     _localizedValues[locale.languageCode]?['notifications'] ??
  //     'Notifications';
  // String get markAllAsRead =>
  //     _localizedValues[locale.languageCode]?['markAllAsRead'] ??
  //     'Mark all as read';

  // --- NEW KEYS ---

  // About Us
  String get appIdentity =>
      _localizedValues[locale.languageCode]?['appIdentity'] ?? 'App Identity';
  String get discoverShareRate =>
      _localizedValues[locale.languageCode]?['discoverShareRate'] ??
      'Discover, Share, and Rate';
  String get ourMission =>
      _localizedValues[locale.languageCode]?['ourMission'] ?? 'Our Mission';
  String get ourMissionDescription =>
      _localizedValues[locale.languageCode]?['ourMissionDescription'] ??
      'Our mission is to empower users to find the best places and services through authentic reviews and trusted community recommendations.';
  String get whyUseOurApp =>
      _localizedValues[locale.languageCode]?['whyUseOurApp'] ??
      'Why use our app?';
  String get smartRecommendations =>
      _localizedValues[locale.languageCode]?['smartRecommendations'] ??
      'Smart Recommendations';
  String get smartRecommendationsDescription =>
      _localizedValues[locale
          .languageCode]?['smartRecommendationsDescription'] ??
      'Intelligent system suggests places based on your interests.';
  String get trustedCommunityDescription =>
      _localizedValues[locale.languageCode]?['trustedCommunityDescription'] ??
      'Connect with real creators and follow their reviews.';
  String get smartWishlist =>
      _localizedValues[locale.languageCode]?['smartWishlist'] ??
      'Smart Wishlist';
  String get smartWishlistDescription =>
      _localizedValues[locale.languageCode]?['smartWishlistDescription'] ??
      'Save places you love to easily return to them later.';
  String get whatCanYouDo =>
      _localizedValues[locale.languageCode]?['whatCanYouDo'] ??
      'What can you do?';
  String get whatCanYouDoDescription =>
      _localizedValues[locale.languageCode]?['whatCanYouDoDescription'] ??
      'You can add new places, write reviews, post photos and videos, and build your reputation as a trusted creator in your area.';
  String appVersion(String version) =>
      (_localizedValues[locale.languageCode]?['appVersion'] ??
              'Version {version}')
          .replaceAll('{version}', version);

  // Payment Methods
  String get selectPaymentMethod =>
      _localizedValues[locale.languageCode]?['selectPaymentMethod'] ??
      'Select Payment Method';
  String get kuraimiBank =>
      _localizedValues[locale.languageCode]?['kuraimiBank'] ?? 'Kuraimi Bank';
  String get paypal =>
      _localizedValues[locale.languageCode]?['paypal'] ?? 'Paypal';
  String get googlePay =>
      _localizedValues[locale.languageCode]?['googlePay'] ?? 'Google Pay';
  String get applePay =>
      _localizedValues[locale.languageCode]?['applePay'] ?? 'Apple Pay';
  String get visa => _localizedValues[locale.languageCode]?['visa'] ?? 'VISA';
  String get masterCard =>
      _localizedValues[locale.languageCode]?['masterCard'] ?? 'Master Card';
  String get paytm =>
      _localizedValues[locale.languageCode]?['paytm'] ?? 'Paytm';
  String get paystack =>
      _localizedValues[locale.languageCode]?['paystack'] ?? 'Paystack';
  String get creditCard =>
      _localizedValues[locale.languageCode]?['creditCard'] ?? 'Credit Card';

  // --- ADDITIONAL KEYS ---
  String get price =>
      _localizedValues[locale.languageCode]?['price'] ?? 'Price';
  String get rating =>
      _localizedValues[locale.languageCode]?['rating'] ?? 'Rating';
  String get french =>
      _localizedValues[locale.languageCode]?['french'] ?? 'French';
  String get german =>
      _localizedValues[locale.languageCode]?['german'] ?? 'German';
  String get spanish =>
      _localizedValues[locale.languageCode]?['spanish'] ?? 'Spanish';
  String get italian =>
      _localizedValues[locale.languageCode]?['italian'] ?? 'Italian';
  String get portuguese =>
      _localizedValues[locale.languageCode]?['portuguese'] ?? 'Portuguese';
  String get russian =>
      _localizedValues[locale.languageCode]?['russian'] ?? 'Russian';
  String get japanese =>
      _localizedValues[locale.languageCode]?['japanese'] ?? 'Japanese';
  String get korean =>
      _localizedValues[locale.languageCode]?['korean'] ?? 'Korean';
  String get hindi =>
      _localizedValues[locale.languageCode]?['hindi'] ?? 'Hindi';
  String get chinese =>
      _localizedValues[locale.languageCode]?['chinese'] ?? 'Chinese';
  String get trimVideo =>
      _localizedValues[locale.languageCode]?['trimVideo'] ?? 'Trim Video';
  String get exportingVideo =>
      _localizedValues[locale.languageCode]?['exportingVideo'] ??
      'Exporting video...';
  String get openInPlacesApp =>
      _localizedValues[locale.languageCode]?['openInPlacesApp'] ??
      'Open in Places App:';
  String get viewOnline =>
      _localizedValues[locale.languageCode]?['viewOnline'] ?? 'Or view online:';

  String sharePlaceSubject(String title) =>
      (_localizedValues[locale.languageCode]?['sharePlaceSubject'] ??
              '{title} - Reviews App')
          .replaceAll('{title}', title);

  String get qrCodePdfSavedSuccessfully =>
      _localizedValues[locale.languageCode]?['qrCodePdfSavedSuccessfully'] ??
      'QR Code PDF saved successfully';
  String get fileOverwrittenSuccessfully =>
      _localizedValues[locale.languageCode]?['fileOverwrittenSuccessfully'] ??
      'File overwritten successfully';
  String get failedToOverwriteFile =>
      _localizedValues[locale.languageCode]?['failedToOverwriteFile'] ??
      'Failed to overwrite file';
  String get pleaseGrantStoragePermission =>
      _localizedValues[locale.languageCode]?['pleaseGrantStoragePermission'] ??
      'Please grant storage permission';
  String get auto => _localizedValues[locale.languageCode]?['auto'] ?? 'Auto';
  String get muted =>
      _localizedValues[locale.languageCode]?['muted'] ?? 'Muted';
  String get playbackSpeed =>
      _localizedValues[locale.languageCode]?['playbackSpeed'] ??
      'Playback Speed';
  String get quality =>
      _localizedValues[locale.languageCode]?['quality'] ?? 'Quality';
  String get settings =>
      _localizedValues[locale.languageCode]?['settings'] ?? 'Settings';
  String get unknownVideoError =>
      _localizedValues[locale.languageCode]?['unknownVideoError'] ??
      'Unknown video error';
  String get playbackSpeedTitle =>
      _localizedValues[locale.languageCode]?['playbackSpeedTitle'] ??
      'Playback Speed';
  String get qualityTitle =>
      _localizedValues[locale.languageCode]?['qualityTitle'] ?? 'Quality';

  // Media Feedback
  String get mediaSavedToGallery =>
      _localizedValues[locale.languageCode]?['mediaSavedToGallery'] ??
      'Media saved to gallery';
  String get failedToSaveMedia =>
      _localizedValues[locale.languageCode]?['failedToSaveMedia'] ??
      'Failed to save media';
  String get downloadingMedia =>
      _localizedValues[locale.languageCode]?['downloadingMedia'] ??
      'Downloading...';

  // Notification Titles
  // String get notificationTitlePlaceFeatured =>
  //     _localizedValues[locale
  //         .languageCode]?['notificationTitlePlaceFeatured'] ??
  //     'Your Place is Featured!';
  // String get notificationTitlePlaceLiked =>
  //     _localizedValues[locale.languageCode]?['notificationTitlePlaceLiked'] ??
  //     'New Like on Your Place';
  // String get notificationTitleNewComment =>
  //     _localizedValues[locale.languageCode]?['notificationTitleNewComment'] ??
  //     'New Comment on Your Place';
  // String get notificationTitleReply =>
  //     _localizedValues[locale.languageCode]?['notificationTitleReply'] ??
  //     'New Reply to Your Comment';
  // String get notificationTitleCommentLiked =>
  //     _localizedValues[locale.languageCode]?['notificationTitleCommentLiked'] ??
  //     'Your Comment Got Liked';
  // String get notificationTitleNewReview =>
  //     _localizedValues[locale.languageCode]?['notificationTitleNewReview'] ??
  //     'New Review on Your Place';
  // String get notificationTitleReviewLiked =>
  //     _localizedValues[locale.languageCode]?['notificationTitleReviewLiked'] ??
  //     'Your Review Got Liked';
  // String get notificationTitleNewFollower =>
  //     _localizedValues[locale.languageCode]?['notificationTitleNewFollower'] ??
  //     'New Follower';
  // String get notificationTitleNewCommentOnReview =>
  //     _localizedValues[locale
  //         .languageCode]?['notificationTitleNewCommentOnReview'] ??
  //     'New Comment on Your Review';

  String get truncatedText =>
      _localizedValues[locale.languageCode]?['truncatedText'] ?? '...';

  // Helper method to truncate long text
  String _truncateText(String text, {int maxLength = 100}) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength)}$truncatedText';
  }

  // Notification Body Methods
  String notificationBodyPlaceFeatured(String placeName) {
    final template =
        _localizedValues[locale
            .languageCode]?['notificationBodyPlaceFeatured'] ??
        '{placeName} is now featured on the homepage';
    return template.replaceAll('{placeName}', placeName);
  }

  String notificationBodyPlaceLiked(String likerName, String placeTitle) {
    final template =
        _localizedValues[locale.languageCode]?['notificationBodyPlaceLiked'] ??
        '{likerName} liked your place "{placeTitle}"';
    return template
        .replaceAll('{likerName}', likerName)
        .replaceAll('{placeTitle}', placeTitle);
  }

  String notificationBodyNewComment(
    String userName,
    String placeTitle,
    String commentText,
  ) {
    final template =
        _localizedValues[locale.languageCode]?['notificationBodyNewComment'] ??
        '{userName} commented on your place "{placeTitle}": "{commentText}"';
    final truncatedComment = _truncateText(commentText);
    return template
        .replaceAll('{userName}', userName)
        .replaceAll('{placeTitle}', placeTitle)
        .replaceAll('{commentText}', truncatedComment);
  }

  String notificationBodyReply(String replierName, String replyText) {
    final template =
        _localizedValues[locale.languageCode]?['notificationBodyReply'] ??
        '{replierName} replied to your comment: "{replyText}"';
    final truncatedReply = _truncateText(replyText);
    return template
        .replaceAll('{replierName}', replierName)
        .replaceAll('{replyText}', truncatedReply);
  }

  String notificationBodyCommentLiked(String userName, String commentText) {
    final template =
        _localizedValues[locale
            .languageCode]?['notificationBodyCommentLiked'] ??
        '{userName} liked your comment: "{commentText}"';
    final truncatedComment = _truncateText(commentText);
    return template
        .replaceAll('{userName}', userName)
        .replaceAll('{commentText}', truncatedComment);
  }

  String notificationBodyNewReview(
    String reviewerName,
    String placeTitle,
    String reviewText, {
    int? rating,
  }) {
    String actionText = (rating != null && rating > 0)
        ? "أعطى ${rating.toInt()}★"
        : "قيم";
    if (rating != null) {
      final template =
          _localizedValues[locale
              // .languageCode]?['notificationBodyWithRating'] ??
              .languageCode]?['notificationBodyWithRating'] ??
          '{reviewerName} {actionText} "{placeTitle}": "{reviewText}"';
      final truncatedReview = _truncateText(reviewText);
      return template
          .replaceAll('{reviewerName}', reviewerName)
          .replaceAll('{actionText}', actionText)
          .replaceAll('{placeTitle}', placeTitle)
          .replaceAll('{reviewText}', truncatedReview);
    } else {
      final template =
          _localizedValues[locale.languageCode]?['notificationBodyNewReview'] ??
          '{reviewerName} {actionText} "{placeTitle}": "{reviewText}"';
      final truncatedReview = _truncateText(reviewText);
      return template
          .replaceAll('{reviewerName}', reviewerName)
          .replaceAll('{actionText}', actionText)
          .replaceAll('{placeTitle}', placeTitle)
          .replaceAll('{reviewText}', truncatedReview);
    }
  }

  String notificationBodyReviewLiked(String userName, String reviewText) {
    final template =
        _localizedValues[locale.languageCode]?['notificationBodyReviewLiked'] ??
        '{userName} liked your review: "{reviewText}"';
    final truncatedReview = _truncateText(reviewText);
    return template
        .replaceAll('{userName}', userName)
        .replaceAll('{reviewText}', truncatedReview);
  }

  String notificationBodyNewFollower(String followerName) {
    final template =
        _localizedValues[locale.languageCode]?['notificationBodyNewFollower'] ??
        '{followerName} started following you';
    return template.replaceAll('{followerName}', followerName);
  }

  String notificationBodyNewCommentOnReview(
    String commenterName,
    String commentText,
  ) {
    final template =
        _localizedValues[locale
            .languageCode]?['notificationBodyNewCommentOnReview'] ??
        '{commenterName} commented on your review: "{commentText}"';
    final truncatedComment = _truncateText(commentText);
    return template
        .replaceAll('{commenterName}', commenterName)
        .replaceAll('{commentText}', truncatedComment);
  }

  String notificationBodyNewPostComment(
    String userName,
    String postTitle,
    String commentText,
  ) {
    final template =
        _localizedValues[locale
            .languageCode]?['notificationBodyNewPostComment'] ??
        '{userName} commented on your post "{postTitle}": "{commentText}"';
    final truncatedComment = _truncateText(commentText);
    return template
        .replaceAll('{userName}', userName)
        .replaceAll('{postTitle}', postTitle)
        .replaceAll('{commentText}', truncatedComment);
  }

  String notificationBodyPostReply(
    String replierName,
    String postTitle,
    String replyText,
  ) {
    final template =
        _localizedValues[locale.languageCode]?['notificationBodyPostReply'] ??
        '{replierName} replied to your comment on post "{postTitle}": "{replyText}"';
    final truncatedReply = _truncateText(replyText);
    return template
        .replaceAll('{replierName}', replierName)
        .replaceAll('{postTitle}', postTitle)
        .replaceAll('{replyText}', truncatedReply);
  }

  // Truncate text for notifications
  // String _truncateText(String text, {int maxLength = 100}) {
  //   if (text.length <= maxLength) return text;
  //   return '${text.substring(0, maxLength)}...';
  // }

  // Helper method for template replacement
  String _formatTemplate(String key, Map<String, String> params) {
    final template = _localizedValues[locale.languageCode]?[key] ?? key;
    String result = template;
    params.forEach((paramKey, paramValue) {
      result = result.replaceAll('{$paramKey}', paramValue);
    });
    return result;
  }

  // ==================== NOTIFICATION TITLES ====================

  String get notificationTitleNewPlace =>
      _localizedValues[locale.languageCode]?['notificationTitleNewPlace'] ??
      'New Place';

  // String get notificationTitleNewFollower =>
  //     _localizedValues[locale.languageCode]?['notificationTitleNewFollower'] ??
  //     'New Follower';

  String get notificationTitleNewMessage =>
      _localizedValues[locale.languageCode]?['notificationTitleNewMessage'] ??
      'New Message';

  String get notificationTitleNewPost =>
      _localizedValues[locale.languageCode]?['notificationTitleNewPost'] ??
      'New Post';

  String get notificationTitlePostNewComment =>
      _localizedValues[locale.languageCode]?['notificationTitleNewComment'] ??
      'New Comment';

  String get notificationTitlePostLiked =>
      _localizedValues[locale.languageCode]?['notificationTitlePostLiked'] ??
      'New Like';

  // String get notificationTitleCommentLiked =>
  //     _localizedValues[locale.languageCode]?['notificationTitleCommentLiked'] ??
  //     'New Like on your comment';

  // String get notificationTitleReply =>
  //     _localizedValues[locale.languageCode]?['notificationTitleReply'] ??
  //     'New Reply';

  String get notificationTitleReplyLiked =>
      _localizedValues[locale.languageCode]?['notificationTitleReplyLiked'] ??
      'New Like on your reply';

  // ==================== NOTIFICATION BODIES ====================

  String notificationBodyNewPlace(String creatorName, String placeName) {
    final truncatedPlaceName = _truncateText(placeName);
    return _formatTemplate('notificationBodyNewPlace', {
      'creatorName': creatorName,
      'placeName': truncatedPlaceName,
    });
  }

  // String notificationBodyNewFollower(String followerName) {
  //   return _formatTemplate(
  //     'notificationBodyNewFollower',
  //     {'followerName': followerName},
  //   );
  // }

  String notificationBodyNewPost(String creatorName, String postTitle) {
    final truncatedPostTitle = _truncateText(postTitle);
    return _formatTemplate('notificationBodyNewPost', {
      'creatorName': creatorName,
      'postTitle': truncatedPostTitle,
    });
  }

  String notificationBodyPostLiked(String userName, {String? postTitle}) {
    final formattedPostTitle = postTitle?.isNotEmpty == true
        ? ': "$postTitle"'
        : '';
    return _formatTemplate('notificationBodyPostLiked', {
      'userName': userName,
      'postTitle': formattedPostTitle,
    });
  }

  // String notificationBodyNewPostComment(
  //   String userName,
  //   String commentText,
  // ) {
  //   final truncatedComment = _truncateText(commentText);
  //   return _formatTemplate(
  //     'notificationBodyNewPostComment',
  //     {'userName': userName, 'commentText': truncatedComment},
  //   );
  // }

  String notificationBodyPostCommentLiked(
    String likerName,
    String commentText,
  ) {
    final truncatedComment = _truncateText(commentText);
    return _formatTemplate('notificationBodyCommentLiked', {
      'likerName': likerName,
      'commentText': truncatedComment,
    });
  }

  String notificationBodyPostCommentReply(
    String replierName,
    String replyText,
  ) {
    final truncatedReply = _truncateText(replyText);
    return _formatTemplate('notificationBodyReply', {
      'replierName': replierName,
      'replyText': truncatedReply,
    });
  }

  String notificationBodyReplyLiked(String likerName, String replyText) {
    final truncatedReply = _truncateText(replyText);
    return _formatTemplate('notificationBodyReplyLiked', {
      'likerName': likerName,
      'replyText': truncatedReply,
    });
  }

  String get viewConversations =>
      _localizedValues[locale.languageCode]?['viewConversations'] ??
      'View Conversations';
  String get yourBioHasBeenUpdated =>
      _localizedValues[locale.languageCode]?['yourBioHasBeenUpdated'] ??
      'Your Bio has been updated.';

  String processingVideoWithCount(int current, int total) {
    final template =
        _localizedValues[locale.languageCode]?['processingVideoWithCount'] ??
        'Processing video ({current}/{total})';

    return template
        .replaceAll('{current}', current.toString())
        .replaceAll('{total}', total.toString());
  }

  // For RTL languages like Arabic, you might want to handle number formatting:
  String processingVideoWithCountLocalized(int current, int total) {
    final template =
        _localizedValues[locale.languageCode]?['processingVideoWithCount'] ??
        'Processing video ({current}/{total})';

    // Format numbers based on locale
    final formattedCurrent = _formatNumber(current);
    final formattedTotal = _formatNumber(total);

    return template
        .replaceAll('{current}', formattedCurrent)
        .replaceAll('{total}', formattedTotal);
  }

  String _formatNumber(int number) {
    if (locale.languageCode == 'ar') {
      // Convert Western Arabic numerals to Eastern Arabic numerals
      const arabicNumerals = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
      return number.toString().split('').map((digit) {
        final index = int.tryParse(digit);
        return index != null && index >= 0 && index <= 9
            ? arabicNumerals[index]
            : digit;
      }).join();
    }
    return number.toString();
  }

  // Authentication
  // String get authenticationRequired =>
  //     _localizedValues[locale.languageCode]?['authenticationRequired'] ??
  //     'Authentication Required';

  // String get pleaseSignInToSavePlaces =>
  //     _localizedValues[locale.languageCode]?['pleaseSignInToSavePlaces'] ??
  //     'Please sign in to save places';

  // String get signInRequired =>
  //     _localizedValues[locale.languageCode]?['signInRequired'] ??
  //     'Sign In Required';

  // String get pleaseSignInToComment =>
  //     _localizedValues[locale.languageCode]?['pleaseSignInToComment'] ??
  //     'Please sign in to comment';

  // String get pleaseSignInToLikePosts =>
  //     _localizedValues[locale.languageCode]?['pleaseSignInToLikePosts'] ??
  //     'Please sign in to like posts';

  // String get pleaseSignInToSavePosts =>
  //     _localizedValues[locale.languageCode]?['pleaseSignInToSavePosts'] ??
  //     'Please sign in to save posts';

  String get userSessionNotFound =>
      _localizedValues[locale.languageCode]?['userSessionNotFound'] ??
      'User session not found. Please log in again.';

  // Content & Validation
  // String get contentRequired =>
  //     _localizedValues[locale.languageCode]?['contentRequired'] ??
  //     'Content Required';

  String get pleaseWriteSomethingAboutYourPost =>
      _localizedValues[locale
          .languageCode]?['pleaseWriteSomethingAboutYourPost'] ??
      'Please write something about your Post';

  // String get untitledPost =>
  //     _localizedValues[locale.languageCode]?['untitledPost'] ??
  //     'Untitled Post';

  // Posts
  String get post => _localizedValues[locale.languageCode]?['post'] ?? 'Post';
  // String get posts => _localizedValues[locale.languageCode]?['posts'] ?? 'Posts';
  String get postUpdated =>
      _localizedValues[locale.languageCode]?['postUpdated'] ?? 'Post updated';
  String get postDeleted =>
      _localizedValues[locale.languageCode]?['postDeleted'] ?? 'Post deleted';

  String failedToUpdate(Object error) =>
      '${_localizedValues[locale.languageCode]?['failedToUpdate'] ?? 'Failed to update'}: $error';

  String failedToDelete(Object error) =>
      '${_localizedValues[locale.languageCode]?['failedToDelete'] ?? 'Failed to delete'}: $error';

  String get publishingYourPost =>
      _localizedValues[locale.languageCode]?['publishingYourPost'] ??
      'Publishing your Post...';

  // String get yourPostHasBeenPublished =>
  //     _localizedValues[locale.languageCode]?['yourPostHasBeenPublished'] ??
  //     'Your Post has been published';

  // String failedToCreatePost(Object error) =>
  //     '${_localizedValues[locale.languageCode]?['failedToCreatePost'] ?? 'Failed to create post'}: $error';

  String get postNotFound =>
      _localizedValues[locale.languageCode]?['postNotFound'] ??
      'Post not found';

  // Comments
  String get comment =>
      _localizedValues[locale.languageCode]?['comment'] ?? 'Comment';
  // String get comments => _localizedValues[locale.languageCode]?['comments'] ?? 'Comments';
  // String get commentUpdated =>
  //     _localizedValues[locale.languageCode]?['commentUpdated'] ?? 'Comment updated';
  // String get commentDeleted =>
  //     _localizedValues[locale.languageCode]?['commentDeleted'] ?? 'Comment deleted';

  // String failedToDeleteComment(Object error) =>
  //     '${_localizedValues[locale.languageCode]?['failedToDeleteComment'] ?? 'Failed to delete comment'}: $error';

  // String failedToAddComment(Object error) =>
  //     '${_localizedValues[locale.languageCode]?['failedToAddComment'] ?? 'Failed to add comment'}: $error';

  // String get noCommentsYet =>
  //     _localizedValues[locale.languageCode]?['noCommentsYet'] ?? 'No comments yet';

  // // Replies
  // String get reply => _localizedValues[locale.languageCode]?['reply'] ?? 'Reply';
  // String get replies => _localizedValues[locale.languageCode]?['replies'] ?? 'Replies';
  // String get replyUpdated =>
  //     _localizedValues[locale.languageCode]?['replyUpdated'] ?? 'Reply updated';
  // String get replyDeleted =>
  //     _localizedValues[locale.languageCode]?['replyDeleted'] ?? 'Reply deleted';

  String get failedToDeleteReply =>
      _localizedValues[locale.languageCode]?['failedToDeleteReply'] ??
      'Failed to delete reply';

  String failedToReply(Object error) =>
      '${_localizedValues[locale.languageCode]?['failedToReply'] ?? 'Failed to reply'}: $error';

  // String replyingTo(String username) =>
  //     '${_localizedValues[locale.languageCode]?['replyingTo'] ?? 'Replying to'} $username';

  // // Likes & Saves
  // String get likedBy =>
  //     _localizedValues[locale.languageCode]?['likedBy'] ?? 'Liked by';
  // String get noLikesYet =>
  //     _localizedValues[locale.languageCode]?['noLikesYet'] ?? 'No likes yet';

  // String failedToToggleLike(Object error) =>
  //     '${_localizedValues[locale.languageCode]?['failedToToggleLike'] ?? 'Failed to toggle like'}: $error';

  // String failedToToggleSave(Object error) =>
  //     '${_localizedValues[locale.languageCode]?['failedToToggleSave'] ?? 'Failed to toggle save'}: $error';

  // // Sharing
  // String failedToShare(Object error) =>
  //     '${_localizedValues[locale.languageCode]?['failedToShare'] ?? 'Failed to share'}: $error';

  String failedToShareMedia(Object error) =>
      '${_localizedValues[locale.languageCode]?['failedToShareMedia'] ?? 'Failed to share media'}: $error';

  String get checkOutThisPost =>
      _localizedValues[locale.languageCode]?['checkOutThisPost'] ??
      'Check out this Post!';

  String get location =>
      _localizedValues[locale.languageCode]?['location'] ?? 'Location';

  // Media & Uploads
  // String get processing =>
  //     _localizedValues[locale.languageCode]?['processing'] ?? 'Processing';
  // String get uploading =>
  //     _localizedValues[locale.languageCode]?['uploading'] ?? 'Uploading';
  // String get done => _localizedValues[locale.languageCode]?['done'] ?? 'Done';

  String get processingVideo =>
      _localizedValues[locale.languageCode]?['processingVideo'] ??
      'Processing video';

  // String processingVideoWithCount(int current, int total) {
  //   final template = _localizedValues[locale.languageCode]?['processingVideoWithCount'] ??
  //       'Processing video ({current}/{total})';
  //   return template
  //       .replaceAll('{current}', current.toString())
  //       .replaceAll('{total}', total.toString());
  // }

  // String get mediaSavedToGallery =>
  //     _localizedValues[locale.languageCode]?['mediaSavedToGallery'] ??
  //     'Media saved to gallery';

  // String failedToSaveMedia(Object error) =>
  //     '${_localizedValues[locale.languageCode]?['failedToSaveMedia'] ?? 'Failed to save media'}: $error';

  // String get permissionDenied =>
  //     _localizedValues[locale.languageCode]?['permissionDenied'] ??
  //     'Permission Denied';

  // String get pleaseGrantStoragePermission =>
  //     _localizedValues[locale.languageCode]?['pleaseGrantStoragePermission'] ??
  //     'Please grant storage permission to save media';

  // Image/Video Picking
  String get errorPickingImages =>
      _localizedValues[locale.languageCode]?['errorPickingImages'] ??
      'Error picking images';

  // String get errorPickingVideo =>
  //     _localizedValues[locale.languageCode]?['errorPickingVideo'] ??
  //     'Error picking video';

  // String get imageLimitReached =>
  //     _localizedValues[locale.languageCode]?['imageLimitReached'] ??
  //     'Image Limit';

  // String imageLimitMessage(int remainingSlots) {
  //   final template = _localizedValues[locale.languageCode]?['imageLimitMessage'] ??
  //       'Maximum 10 images allowed. Only the first {remainingSlots} were added.';
  //   return template.replaceAll('{remainingSlots}', remainingSlots.toString());
  // }

  // String get limitReached =>
  //     _localizedValues[locale.languageCode]?['limitReached'] ??
  //     'Limit Reached';

  String get youCanOnlyUploadUpTo5VideosPerPost =>
      _localizedValues[locale
          .languageCode]?['youCanOnlyUploadUpTo5VideosPerPost'] ??
      'You can only upload up to 5 videos per post';

  // Photo/Video Management
  // String get addPhotos =>
  //     _localizedValues[locale.languageCode]?['addPhotos'] ?? 'Add Photos';

  // String uploadPhotos(int maxImages, int maxVideos) {
  //   final template = _localizedValues[locale.languageCode]?['uploadPhotos'] ??
  //       'Upload up to {maxImages} photos and {maxVideos} videos';
  //   return template
  //       .replaceAll('{maxImages}', maxImages.toString())
  //       .replaceAll('{maxVideos}', maxVideos.toString());
  // }

  // String get existingPhotos =>
  //     _localizedValues[locale.languageCode]?['existingPhotos'] ?? 'Existing Photos';

  // String get newPhotos =>
  //     _localizedValues[locale.languageCode]?['newPhotos'] ?? 'New Photos';

  String maxVideosAllowed(int maxVideos) {
    final template =
        _localizedValues[locale.languageCode]?['maxVideosAllowed'] ??
        'Videos (Max {maxVideos}, <= 5m)';
    return template.replaceAll('{maxVideos}', maxVideos.toString());
  }

  // Place Sharing
  // String get rating =>
  //     _localizedValues[locale.languageCode]?['rating'] ?? 'Rating';

  // String get views =>
  //     _localizedValues[locale.languageCode]?['views'] ?? 'views';

  // String get likes =>
  //     _localizedValues[locale.languageCode]?['likes'] ?? 'likes';

  // String get openInPlacesApp =>
  //     _localizedValues[locale.languageCode]?['openInPlacesApp'] ??
  //     'Open in Places App';

  String get orViewOnline =>
      _localizedValues[locale.languageCode]?['orViewOnline'] ??
      'Or view online';

  String get failedToSharePlace =>
      _localizedValues[locale.languageCode]?['failedToSharePlace'] ??
      'Failed to share place';

  // Time Formatting
  // String minutesAgo(int minutes) {
  //   final template = _localizedValues[locale.languageCode]?['minutesAgo'] ?? '{minutes}m ago';
  //   return template.replaceAll('{minutes}', minutes.toString());
  // }

  // String hoursAgo(int hours) {
  //   final template = _localizedValues[locale.languageCode]?['hoursAgo'] ?? '{hours}h ago';
  //   return template.replaceAll('{hours}', hours.toString());
  // }

  // String daysAgo(int days) {
  //   final template = _localizedValues[locale.languageCode]?['daysAgo'] ?? '{days}d ago';
  //   return template.replaceAll('{days}', days.toString());
  // }

  String dateFormat(int day, int month, int year) {
    final template =
        _localizedValues[locale.languageCode]?['dateFormat'] ??
        '{day}/{month}/{year}';
    return template
        .replaceAll('{day}', day.toString())
        .replaceAll('{month}', month.toString())
        .replaceAll('{year}', year.toString());
  }

  // Empty States
  String get noSavedPostsYet =>
      _localizedValues[locale.languageCode]?['noSavedPostsYet'] ??
      'No saved posts yet';

  // String get explorePosts =>
  // _localizedValues[locale.languageCode]?['explorePosts'] ??
  // 'Explore Posts';

  // Categories
  String get food => _localizedValues[locale.languageCode]?['food'] ?? 'Food';
  String get service =>
      _localizedValues[locale.languageCode]?['service'] ?? 'Service';
  String get ambiance =>
      _localizedValues[locale.languageCode]?['ambiance'] ?? 'Ambiance';
  String get value =>
      _localizedValues[locale.languageCode]?['value'] ?? 'Value';
  String get cleanliness =>
      _localizedValues[locale.languageCode]?['cleanliness'] ?? 'Cleanliness';
  String get locationCategory =>
      _localizedValues[locale.languageCode]?['locationCategory'] ?? 'Location';

  // Loading errors
  String failedToLoad(Object error) =>
      '${_localizedValues[locale.languageCode]?['failedToLoad'] ?? 'Failed to load'}: $error';

  // String get placeNotFound =>
  //     _localizedValues[locale.languageCode]?['placeNotFound'] ?? 'Place not found';

  String failedToLoadPlace(Object error) =>
      '${_localizedValues[locale.languageCode]?['failedToLoadPlace'] ?? 'Failed to load place'}: $error';

  // Post sharing
  String get sharePost =>
      _localizedValues[locale.languageCode]?['sharePost'] ?? 'Share Post';

  // String get checkOutThisPost =>
  //     _localizedValues[locale.languageCode]?['checkOutThisPost'] ?? 'Check out this Post!';

  String postLocation(String placeName) {
    final template =
        _localizedValues[locale.languageCode]?['postLocation'] ??
        'Location: {placeName}';
    return template.replaceAll('{placeName}', placeName);
  }

  String postContentAndLocation(String content, String? location) {
    final template =
        _localizedValues[locale.languageCode]?['postContentAndLocation'] ??
        '{content}{location}';
    return template
        .replaceAll('{content}', content)
        .replaceAll('{location}', location ?? '');
  }

  String get recordingPostShare =>
      _localizedValues[locale.languageCode]?['recordingPostShare'] ??
      'Recording post share';

  String get postSharedSuccessfully =>
      _localizedValues[locale.languageCode]?['postSharedSuccessfully'] ??
      'Post shared successfully';

  String get failedToRecordShare =>
      _localizedValues[locale.languageCode]?['failedToRecordShare'] ??
      'Failed to record share';

  // Place sharing
  String get placeSharedSuccessfully =>
      _localizedValues[locale.languageCode]?['placeSharedSuccessfully'] ??
      'Place shared successfully';

  String get failedToRecordPlaceShare =>
      _localizedValues[locale.languageCode]?['failedToRecordPlaceShare'] ??
      'Failed to record place share';

  String videoLimitMessage(int maxVideos) {
    final template =
        _localizedValues[locale.languageCode]?['videoLimitMessage'] ??
        'You can only upload up to {maxVideos} videos per post.';

    // Format number for locale (Arabic numerals for Arabic)
    final formattedMaxVideos = _formatNumber(maxVideos);

    return template.replaceAll('{maxVideos}', formattedMaxVideos);
  }

  // Search & Navigation
  // String get all => _localizedValues[locale.languageCode]?['all'] ?? 'All';
  // String get places =>
  //     _localizedValues[locale.languageCode]?['places'] ?? 'Places';
  // String get creators =>
  //     _localizedValues[locale.languageCode]?['creators'] ?? 'Creators';
  String get speakNow =>
      _localizedValues[locale.languageCode]?['speakNow'] ?? 'Speak now...';
  // String get voiceSearchUnavailable =>
  //     _localizedValues[locale.languageCode]?['voiceSearchUnavailable'] ??
  //     'Voice search unavailable';
  // String get speechError =>
  //     _localizedValues[locale.languageCode]?['speechError'] ?? 'Speech Error';
  // String get couldNotStartVoiceRecognition =>
  //     _localizedValues[locale.languageCode]?['couldNotStartVoiceRecognition'] ??
  //     'Could not start voice recognition';

  // String _formatNumber(int number) {
  //   if (locale.languageCode == 'ar') {
  //     const arabicNumerals = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  //     return number.toString().split('').map((digit) {
  //       final index = int.tryParse(digit);
  //       return index != null && index >= 0 && index <= 9
  //           ? arabicNumerals[index]
  //           : digit;
  //     }).join();
  //   }
  //   return number.toString();
  // }
  // Tag Getters
  String get welcomeDailyTitle =>
      _localizedValues[locale.languageCode]?['welcomeDailyTitle'] ??
      'Welcome Back!';
  String get welcomeDailyMessage =>
      _localizedValues[locale.languageCode]?['welcomeDailyMessage'] ??
      'Explore the best places around you and share your experiences with the world.';

  String get tagFood =>
      _localizedValues[locale.languageCode]?['tagFood'] ?? 'Food';
  String get tagService =>
      _localizedValues[locale.languageCode]?['tagService'] ?? 'Service';
  String get tagAmbiance =>
      _localizedValues[locale.languageCode]?['tagAmbiance'] ?? 'Ambiance';
  String get tagValue =>
      _localizedValues[locale.languageCode]?['tagValue'] ?? 'Value';
  String get tagCleanliness =>
      _localizedValues[locale.languageCode]?['tagCleanliness'] ?? 'Cleanliness';
  String get tagLocation =>
      _localizedValues[locale.languageCode]?['tagLocation'] ?? 'Location';
  String get tagStaff =>
      _localizedValues[locale.languageCode]?['tagStaff'] ?? 'Staff';
  String get tagPrice =>
      _localizedValues[locale.languageCode]?['tagPrice'] ?? 'Price';
  String get tagWaitingTime =>
      _localizedValues[locale.languageCode]?['tagWaitingTime'] ??
      'Waiting Time';
  String get tagParking =>
      _localizedValues[locale.languageCode]?['tagParking'] ?? 'Parking';
  String get tagAtmosphere =>
      _localizedValues[locale.languageCode]?['tagAtmosphere'] ?? 'Atmosphere';
  String get tagFamilyFriendly =>
      _localizedValues[locale.languageCode]?['tagFamilyFriendly'] ??
      'Family Friendly';
  String get tagKidsFriendly =>
      _localizedValues[locale.languageCode]?['tagKidsFriendly'] ??
      'Kids Friendly';
  String get tagAccessibility =>
      _localizedValues[locale.languageCode]?['tagAccessibility'] ??
      'Accessibility';
  String get tagWifi =>
      _localizedValues[locale.languageCode]?['tagWifi'] ?? 'Wifi';
  String get tagSeating =>
      _localizedValues[locale.languageCode]?['tagSeating'] ?? 'Seating';
  String get tagQuality =>
      _localizedValues[locale.languageCode]?['tagQuality'] ?? 'Quality';
  String get tagSustainability =>
      _localizedValues[locale.languageCode]?['tagSustainability'] ??
      'Sustainability';
  String get tagDecor =>
      _localizedValues[locale.languageCode]?['tagDecor'] ?? 'Decor';
  String get tagHygiene =>
      _localizedValues[locale.languageCode]?['tagHygiene'] ?? 'Hygiene';
  String get tagSecurity =>
      _localizedValues[locale.languageCode]?['tagSecurity'] ?? 'Security';
  String get tagSpeed =>
      _localizedValues[locale.languageCode]?['tagSpeed'] ?? 'Speed';
  String get tagUntitled =>
      _localizedValues[locale.languageCode]?['tagUntitled'] ?? 'Untitled';

  // Block & Report
  // String get blockUser =>
  //     _localizedValues[locale.languageCode]?['blockUser'] ?? 'Block User';
  String get userBlocked =>
      _localizedValues[locale.languageCode]?['userBlocked'] ??
      'User blocked successfully';
  String get unblock =>
      _localizedValues[locale.languageCode]?['unblock'] ?? 'Unblock';
  String get reportContent =>
      _localizedValues[locale.languageCode]?['reportContent'] ??
      'Report Content';
  String get reportSubmitted =>
      _localizedValues[locale.languageCode]?['reportSubmitted'] ??
      'Report Submitted';
  String get reportSubmittedMessage =>
      _localizedValues[locale.languageCode]?['reportSubmittedMessage'] ??
      'Thank you for keeping our community safe. We will review this content shortly.';
  String get youAreBlocked =>
      _localizedValues[locale.languageCode]?['youAreBlocked'] ??
      'You have blocked this user';
  String get contentHidden =>
      _localizedValues[locale.languageCode]?['contentHidden'] ??
      'Content hidden';
  // String get reportPlace =>
  //     _localizedValues[locale.languageCode]?['reportPlace'] ?? 'Report Place';
  String get reportPost =>
      _localizedValues[locale.languageCode]?['reportPost'] ?? 'Report Post';
  String get reportReview =>
      _localizedValues[locale.languageCode]?['reportReview'] ?? 'Report Review';
  String get reportUser =>
      _localizedValues[locale.languageCode]?['reportUser'] ?? 'Report User';

  // Settings & Notifications
  String get hapticFeedback =>
      _localizedValues[locale.languageCode]?['hapticFeedback'] ??
      'Haptic Feedback';
  String get hapticFeedbackSubtitle =>
      _localizedValues[locale.languageCode]?['hapticFeedbackSubtitle'] ??
      'Vibration when interacting';
  String get notificationPreferences =>
      _localizedValues[locale.languageCode]?['notificationPreferences'] ??
      'Notification Preferences';
  String get allowNotifications =>
      _localizedValues[locale.languageCode]?['allowNotifications'] ??
      'Allow Notifications';
  String get pauseAllNotifications =>
      _localizedValues[locale.languageCode]?['pauseAllNotifications'] ??
      'Pause all notifications from this app';
  String get communication =>
      _localizedValues[locale.languageCode]?['communication'] ??
      'Communication';
  String get directMessages =>
      _localizedValues[locale.languageCode]?['directMessages'] ??
      'Direct Messages';
  String get chatNotificationsSubtitle =>
      _localizedValues[locale.languageCode]?['chatNotificationsSubtitle'] ??
      'Receive notifications for new chats';
  String get socialActivity =>
      _localizedValues[locale.languageCode]?['socialActivity'] ??
      'Social Activity';
  // String get likes =>
  //     _localizedValues[locale.languageCode]?['likes'] ?? 'Likes';
  String get likesSubtitle =>
      _localizedValues[locale.languageCode]?['likesSubtitle'] ??
      'When someone likes your content';
  // String get comments =>
  //     _localizedValues[locale.languageCode]?['comments'] ?? 'Comments';
  String get commentsSubtitle =>
      _localizedValues[locale.languageCode]?['commentsSubtitle'] ??
      'When someone comments on your posts';
  String get newFollowers =>
      _localizedValues[locale.languageCode]?['newFollowers'] ?? 'New Followers';
  String get followersSubtitle =>
      _localizedValues[locale.languageCode]?['followersSubtitle'] ??
      'When you get a new follower';
  // String get reviews =>
  //     _localizedValues[locale.languageCode]?['reviews'] ?? 'Reviews';
  String get reviewsSubtitle =>
      _localizedValues[locale.languageCode]?['reviewsSubtitle'] ??
      'New reviews on your places';
  String get appUpdates =>
      _localizedValues[locale.languageCode]?['appUpdates'] ?? 'App Updates';
  String get placeUpdates =>
      _localizedValues[locale.languageCode]?['placeUpdates'] ?? 'Place Updates';
  String get placeUpdatesSubtitle =>
      _localizedValues[locale.languageCode]?['placeUpdatesSubtitle'] ??
      'Approvals and featured status';
  String get systemSecurity =>
      _localizedValues[locale.languageCode]?['systemSecurity'] ??
      'System & Security';
  String get systemSubtitle =>
      _localizedValues[locale.languageCode]?['systemSubtitle'] ??
      'Important announcements and alerts';

  // Notification Settings Specifics
  String get notificationLikes =>
      _localizedValues[locale.languageCode]?['notificationLikes'] ?? 'Likes';
  String get notificationComments =>
      _localizedValues[locale.languageCode]?['notificationComments'] ??
      'Comments';
  String get notificationNewFollowers =>
      _localizedValues[locale.languageCode]?['notificationNewFollowers'] ??
      'New Followers';
  String get notificationReviews =>
      _localizedValues[locale.languageCode]?['notificationReviews'] ??
      'Reviews';

  String get whyReport =>
      _localizedValues[locale.languageCode]?['whyReport'] ??
      'Why are you reporting this content?';
  String get inappropriateContent =>
      _localizedValues[locale.languageCode]?['inappropriateContent'] ??
      'Inappropriate Content';
  String get spamOrScam =>
      _localizedValues[locale.languageCode]?['spamOrScam'] ?? 'Spam or Scam';
  String get harassmentOrBullying =>
      _localizedValues[locale.languageCode]?['harassmentOrBullying'] ??
      'Harassment or Bullying';
  String get misinformation =>
      _localizedValues[locale.languageCode]?['misinformation'] ??
      'Misinformation';
  String get offensiveLanguage =>
      _localizedValues[locale.languageCode]?['offensiveLanguage'] ??
      'Offensive Language';
  // String get offensiveLanguage =>
  //     _localizedValues[locale.languageCode]?['offensiveLanguage'] ??
  // 'Offensive Language';
  String get describeIssue =>
      _localizedValues[locale.languageCode]?['describeIssue'] ??
      'Please describe the issue...';

  // Blocked Users
  String get blockedUsers =>
      _localizedValues[locale.languageCode]?['blockedUsers'] ?? 'Blocked Users';
  String get noBlockedUsers =>
      _localizedValues[locale.languageCode]?['noBlockedUsers'] ??
      'No blocked users yet';
  String get unblockConfirm =>
      _localizedValues[locale.languageCode]?['unblockConfirm'] ??
      'Unblock this user?';

  // Existing keys 'other', 'submit', 'error' are already defined elsewhere in this file.
  String get reviewsExploreHint =>
      _localizedValues[locale.languageCode]?['reviewsExploreHint'] ??
      'Tap to see what people are saying about this place...';
  String get discussionsExploreHint =>
      _localizedValues[locale.languageCode]?['discussionsExploreHint'] ??
      'Explore the latest discussions and insights...';

  // Admin Panel
  String get adminPanel =>
      _localizedValues[locale.languageCode]?['adminPanel'] ?? 'Admin Panel';
  String get role_admin =>
      _localizedValues[locale.languageCode]?['role_admin'] ?? 'Administrator';
  String get role_superAdmin =>
      _localizedValues[locale.languageCode]?['role_superAdmin'] ??
      'Super Administrator';
  String get role_user =>
      _localizedValues[locale.languageCode]?['role_user'] ?? 'User';
  String get adminPanelSub =>
      _localizedValues[locale.languageCode]?['adminPanelSub'] ??
      'Full System Control';
  String get liveStatus =>
      _localizedValues[locale.languageCode]?['liveStatus'] ?? 'LIVE STATUS';
  String get dashboard =>
      _localizedValues[locale.languageCode]?['dashboard'] ?? 'Dashboard';

  // Activity Log Types
  String get logTypeSystem =>
      _localizedValues[locale.languageCode]?['logTypeSystem'] ?? 'System';
  String get logTypeUser =>
      _localizedValues[locale.languageCode]?['logTypeUser'] ?? 'User';
  String get logTypeContent =>
      _localizedValues[locale.languageCode]?['logTypeContent'] ?? 'Content';
  String get logTypeAdmin =>
      _localizedValues[locale.languageCode]?['logTypeAdmin'] ?? 'Admin';
  String get logTypeEngagement =>
      _localizedValues[locale.languageCode]?['logTypeEngagement'] ??
      'Engagement';
  String get logTypeCategory =>
      _localizedValues[locale.languageCode]?['logTypeCategory'] ?? 'Category';

  // Activity Log Targets
  String get targetPost =>
      _localizedValues[locale.languageCode]?['targetPost'] ?? 'Post';
  String get targetPlace =>
      _localizedValues[locale.languageCode]?['targetPlace'] ?? 'Place';
  String get targetUser =>
      _localizedValues[locale.languageCode]?['targetUser'] ?? 'User';
  String get targetComment =>
      _localizedValues[locale.languageCode]?['targetComment'] ?? 'Comment';
  String get targetCategory =>
      _localizedValues[locale.languageCode]?['targetCategory'] ?? 'Category';

  // Log Descriptions
  String get logAnonymousLogin =>
      _localizedValues[locale.languageCode]?['logAnonymousLogin'] ??
      'Anonymous login';
  String get logLoggedInWithEmail =>
      _localizedValues[locale.languageCode]?['logLoggedInWithEmail'] ??
      'Logged in with email';
  String get logRegisteredNewAccount =>
      _localizedValues[locale.languageCode]?['logRegisteredNewAccount'] ??
      'Registered new account';
  String get logLoggedInWithGoogle =>
      _localizedValues[locale.languageCode]?['logLoggedInWithGoogle'] ??
      'Logged in with Google';
  String get logUserDeletedAccount =>
      _localizedValues[locale.languageCode]?['logUserDeletedAccount'] ??
      'User deleted their own account permanently';
  String get logLoggedOut =>
      _localizedValues[locale.languageCode]?['logLoggedOut'] ?? 'Logged out';
  // String get targetUser =>
  //     _localizedValues[locale.languageCode]?['targetUser'] ?? 'User';
  // String get targetComment =>
  //     _localizedValues[locale.languageCode]?['targetComment'] ?? 'Comment';
  // String get targetCategory =>
  //     _localizedValues[locale.languageCode]?['targetCategory'] ?? 'Category';
  String get reportedContent =>
      _localizedValues[locale.languageCode]?['reportedContent'] ??
      'Reported Content';
  String get userManagement =>
      _localizedValues[locale.languageCode]?['userManagement'] ??
      'User Management';
  String get reports =>
      _localizedValues[locale.languageCode]?['reports'] ?? 'Reports';
  String get totalUsers =>
      _localizedValues[locale.languageCode]?['totalUsers'] ?? 'Total Users';
  String get activeReports =>
      _localizedValues[locale.languageCode]?['activeReports'] ??
      'Active Reports';
  String get banUser =>
      _localizedValues[locale.languageCode]?['banUser'] ?? 'Ban User';
  String get unbanUser =>
      _localizedValues[locale.languageCode]?['unbanUser'] ?? 'Unban User';
  String get deletePermanently =>
      _localizedValues[locale.languageCode]?['deletePermanently'] ??
      'Delete Permanently';
  String get unhideContent =>
      _localizedValues[locale.languageCode]?['unhideContent'] ??
      'Unhide (Forgive)';
  String get reallyBanUser =>
      _localizedValues[locale.languageCode]?['reallyBanUser'] ??
      'Are you sure you want to ban this user?';
  String get reallyDeleteContent =>
      _localizedValues[locale.languageCode]?['reallyDeleteContent'] ??
      'Are you sure you want to delete this content permanently?';
  String get noReportedContent =>
      _localizedValues[locale.languageCode]?['noReportedContent'] ??
      'No reported content.';
  String get adminStats =>
      _localizedValues[locale.languageCode]?['adminStats'] ??
      'Admin Statistics';

  String get resetCompass =>
      _localizedValues[locale.languageCode]?['resetCompass'] ?? 'Reset Compass';
  String get toggle3DView =>
      _localizedValues[locale.languageCode]?['toggle3DView'] ?? '3D View';
  String get clusterMarkers =>
      _localizedValues[locale.languageCode]?['clusterMarkers'] ??
      'Cluster Markers';
  String get category =>
      _localizedValues[locale.languageCode]?['category'] ?? 'Category';

  String get notificationDialogTitle =>
      _localizedValues[locale.languageCode]?['notificationDialogTitle'] ??
      'Notice';
  String get viewContent =>
      _localizedValues[locale.languageCode]?['viewContent'] ?? 'View Content';
  String get systemUpdate =>
      _localizedValues[locale.languageCode]?['systemUpdate'] ?? 'System Update';
  String get adminWarning =>
      _localizedValues[locale.languageCode]?['adminWarning'] ?? 'Admin Warning';
  String get accountUpdate =>
      _localizedValues[locale.languageCode]?['accountUpdate'] ??
      'Account Update';
  String get dismiss =>
      _localizedValues[locale.languageCode]?['dismiss'] ?? 'Dismiss';

  // Account Restriction & Maintenance
  // String get accountRestricted =>
  //     _localizedValues[locale.languageCode]?['accountRestricted'] ??
  //     'Access Restricted';
  // String get accountBannedMessage =>
  //     _localizedValues[locale.languageCode]?['accountBannedMessage'] ??
  // 'Your account has been restricted by the administrator. Please contact support for more details.';
  // String get understand =>
  //     _localizedValues[locale.languageCode]?['understand'] ?? 'Understand';
  String get underMaintenance =>
      _localizedValues[locale.languageCode]?['underMaintenance'] ??
      'Under Maintenance';
  String get maintenanceDescription =>
      _localizedValues[locale.languageCode]?['maintenanceDescription'] ??
      'We are currently performing scheduled maintenance to improve our services.';
  String get checkBackLater =>
      _localizedValues[locale.languageCode]?['checkBackLater'] ??
      'Please check back later';
  String get adminLogin =>
      _localizedValues[locale.languageCode]?['adminLogin'] ?? 'Admin Login';

  String get maintenanceModeError =>
      _localizedValues[locale.languageCode]?['maintenanceModeError'] ??
      'App is under maintenance. Please try again later.';

  String get actionNotAllowedForRole =>
      _localizedValues[locale.languageCode]?['actionNotAllowedForRole'] ??
      'Action not allowed for your role';
  // String get somethingWentWrong =>
  //     _localizedValues[locale.languageCode]?['somethingWentWrong'] ??
  //     'Something went wrong. Please try again.';

  String get searchHint =>
      _localizedValues[locale.languageCode]?['searchHint'] ??
      'Search anything...';
  String get searchResults =>
      _localizedValues[locale.languageCode]?['searchResults'] ??
      'Search Results';
  String get recentlyActiveUsers =>
      _localizedValues[locale.languageCode]?['recentlyActiveUsers'] ??
      'Recently Active Users';
  String get enterWarningMessage =>
      _localizedValues[locale.languageCode]?['enterWarningMessage'] ??
      'Enter warning message...';
  String get enterMessage =>
      _localizedValues[locale.languageCode]?['enterMessage'] ??
      'Please enter a message.';
  String get noUserId =>
      _localizedValues[locale.languageCode]?['noUserId'] ?? 'No User ID';
  String get cannotSendWarning =>
      _localizedValues[locale.languageCode]?['cannotSendWarning'] ??
      'Cannot send warning to unknown user.';
  String get unnamedPlace =>
      _localizedValues[locale.languageCode]?['unnamedPlace'] ?? 'Unnamed Place';
  String get hiddenStatus =>
      _localizedValues[locale.languageCode]?['hiddenStatus'] ?? 'HIDDEN';
  String reportsCount(int count) =>
      (_localizedValues[locale.languageCode]?['reportsCount'] ??
              '{count} Reports')
          .replaceAll('{count}', count.toString());
  String byAuthor(String author) =>
      (_localizedValues[locale.languageCode]?['byAuthor'] ?? 'By {author}')
          .replaceAll('{author}', author);
  String get reject =>
      _localizedValues[locale.languageCode]?['reject'] ?? 'Reject';
  String get unhide =>
      _localizedValues[locale.languageCode]?['unhide'] ?? 'Unhide';
  String get recentPosts =>
      _localizedValues[locale.languageCode]?['recentPosts'] ?? 'Recent Posts';

  String get noPostsFound =>
      _localizedValues[locale.languageCode]?['noPostsFound'] ??
      'No posts found';
  String get noUsersFound =>
      _localizedValues[locale.languageCode]?['noUsersFound'] ??
      'No users found';
  String get users =>
      _localizedValues[locale.languageCode]?['users'] ?? 'Users';
  String get userSearchHint =>
      _localizedValues[locale.languageCode]?['userSearchHint'] ??
      'Try searching for a name or email';

  // Admin & System Localization
  // String get success =>
  //     _localizedValues[locale.languageCode]?['success'] ?? 'Success';
  // String get categoryCreated =>
  //     _localizedValues[locale.languageCode]?['categoryCreated'] ??
  // 'Category created';
  String get categoryUpdated =>
      _localizedValues[locale.languageCode]?['categoryUpdated'] ??
      'Category updated';
  String get categoryDeleted =>
      _localizedValues[locale.languageCode]?['categoryDeleted'] ??
      'Category deleted';
  String get userDeleted =>
      _localizedValues[locale.languageCode]?['userDeleted'] ?? 'User deleted';
  String get userBanned =>
      _localizedValues[locale.languageCode]?['userBanned'] ?? 'User Banned';
  String get userUnbanned =>
      _localizedValues[locale.languageCode]?['userUnbanned'] ?? 'User Unbanned';
  String get userUpdated =>
      _localizedValues[locale.languageCode]?['userUpdated'] ?? 'User updated';
  String get roleUpdated =>
      _localizedValues[locale.languageCode]?['roleUpdated'] ?? 'Role updated';
  String get permissionsUpdated =>
      _localizedValues[locale.languageCode]?['permissionsUpdated'] ??
      'Permissions updated';
  // String get contentHidden =>
  //     _localizedValues[locale.languageCode]?['contentHidden'] ??
  //     'Content hidden';
  String get contentUnhidden =>
      _localizedValues[locale.languageCode]?['contentUnhidden'] ??
      'Content unhidden';
  String get contentDeleted =>
      _localizedValues[locale.languageCode]?['contentDeleted'] ??
      'Content deleted';
  String get contentRejected =>
      _localizedValues[locale.languageCode]?['contentRejected'] ??
      'Content rejected';
  String get warningSent =>
      _localizedValues[locale.languageCode]?['warningSent'] ?? 'Warning sent';
  String get settingsUpdated =>
      _localizedValues[locale.languageCode]?['settingsUpdated'] ??
      'Settings updated';
  String get settingsSaved =>
      _localizedValues[locale.languageCode]?['settingsSaved'] ??
      'Settings saved';
  String get notificationSent =>
      _localizedValues[locale.languageCode]?['notificationSent'] ??
      'Notification sent';

  String get selectUsers =>
      _localizedValues[locale.languageCode]?['selectUsers'] ?? 'Select Users';
  String get selectRecipients =>
      _localizedValues[locale.languageCode]?['selectRecipients'] ??
      'Select Recipients';
  String get messageRequired =>
      _localizedValues[locale.languageCode]?['messageRequired'] ??
      'Message Required';
  String get pleaseEnterMessage =>
      _localizedValues[locale.languageCode]?['pleaseEnterMessage'] ??
      'Please enter a message';
  String get migrationComplete =>
      _localizedValues[locale.languageCode]?['migrationComplete'] ??
      'Migration Complete';
  String get migrationFailed =>
      _localizedValues[locale.languageCode]?['migrationFailed'] ??
      'Migration Failed';
  String get dataUpdated =>
      _localizedValues[locale.languageCode]?['dataUpdated'] ?? 'Data updated';
  String get actionCompleted =>
      _localizedValues[locale.languageCode]?['actionCompleted'] ??
      'Action completed';
  String get operationFailed =>
      _localizedValues[locale.languageCode]?['operationFailed'] ??
      'Operation failed';
  String get invalidInput =>
      _localizedValues[locale.languageCode]?['invalidInput'] ?? 'Invalid Input';
  String get pleaseCheckInput =>
      _localizedValues[locale.languageCode]?['pleaseCheckInput'] ??
      'Please check your input';

  // Review & Place Operations
  // String get searchError =>
  //     _localizedValues[locale.languageCode]?['searchError'] ?? 'Search Error';
  // String get placeCreated =>
  //     _localizedValues[locale.languageCode]?['placeCreated'] ??
  //     'Place created successfully';
  // String get placeUpdated =>
  //     _localizedValues[locale.languageCode]?['placeUpdated'] ??
  //     'Place updated successfully';
  // String get placeDeleted =>
  //     _localizedValues[locale.languageCode]?['placeDeleted'] ??
  //     'Place deleted successfully';
  // String get reviewSubmitted =>
  //     _localizedValues[locale.languageCode]?['reviewSubmitted'] ??
  //     'Review submitted successfully';
  // String get reviewUpdated =>
  //     _localizedValues[locale.languageCode]?['reviewUpdated'] ??
  //     'Review updated successfully';
  // String get reviewDeleted =>
  //     _localizedValues[locale.languageCode]?['reviewDeleted'] ??
  //     'Review deleted successfully';
  String get commentAdded =>
      _localizedValues[locale.languageCode]?['commentAdded'] ??
      'Comment added successfully';
  // String get commentUpdated =>
  //     _localizedValues[locale.languageCode]?['commentUpdated'] ??
  //     'Comment updated successfully';
  // String get commentDeleted =>
  //     _localizedValues[locale.languageCode]?['commentDeleted'] ??
  //     'Comment deleted successfully';
  String get replyAdded =>
      _localizedValues[locale.languageCode]?['replyAdded'] ??
      'Reply added successfully';
  String get postCreated =>
      _localizedValues[locale.languageCode]?['postCreated'] ??
      'Post created successfully';

  // Validation Messages
  String get pleaseSelectPlace =>
      _localizedValues[locale.languageCode]?['pleaseSelectPlace'] ??
      'Please select a place';
  String get pleaseAddRating =>
      _localizedValues[locale.languageCode]?['pleaseAddRating'] ??
      'Please add a rating';
  String get pleaseAddReview =>
      _localizedValues[locale.languageCode]?['pleaseAddReview'] ??
      'Please add a review';
  String get pleaseAddTitle =>
      _localizedValues[locale.languageCode]?['pleaseAddTitle'] ??
      'Please add a title';
  String get pleaseAddDescription =>
      _localizedValues[locale.languageCode]?['pleaseAddDescription'] ??
      'Please add a description';
  String get pleaseAddImages =>
      _localizedValues[locale.languageCode]?['pleaseAddImages'] ??
      'Please add at least one image';
  String get maxImagesReached =>
      _localizedValues[locale.languageCode]?['maxImagesReached'] ??
      'Maximum images reached';
  String get maxVideosReached =>
      _localizedValues[locale.languageCode]?['maxVideosReached'] ??
      'Maximum videos reached';
  String get fileTooLarge =>
      _localizedValues[locale.languageCode]?['fileTooLarge'] ??
      'File too large';
  String get invalidFileType =>
      _localizedValues[locale.languageCode]?['invalidFileType'] ??
      'Invalid file type';

  // Error Messages
  String get failedToSave =>
      _localizedValues[locale.languageCode]?['failedToSave'] ??
      'Failed to save';
  // String get failedToDelete =>
  //     _localizedValues[locale.languageCode]?['failedToDelete'] ??
  //     'Failed to delete';
  // String get failedToUpdate =>
  //     _localizedValues[locale.languageCode]?['failedToUpdate'] ??
  //     'Failed to update';
  // String get postNotFound =>
  //     _localizedValues[locale.languageCode]?['postNotFound'] ??
  //     'Post not found';
  String get commentNotFound =>
      _localizedValues[locale.languageCode]?['commentNotFound'] ??
      'Comment not found';

  // Media Operations
  // String get imageDeleted =>
  //     _localizedValues[locale.languageCode]?['imageDeleted'] ?? 'Image deleted';
  String get videoDeleted =>
      _localizedValues[locale.languageCode]?['videoDeleted'] ?? 'Video deleted';
  String get mediaUpdated =>
      _localizedValues[locale.languageCode]?['mediaUpdated'] ?? 'Media updated';

  // Subscription & Favourites
  String get subscribed =>
      _localizedValues[locale.languageCode]?['subscribed'] ??
      'Subscribed successfully';
  String get unsubscribed =>
      _localizedValues[locale.languageCode]?['unsubscribed'] ??
      'Unsubscribed successfully';
  String get favouriteAdded =>
      _localizedValues[locale.languageCode]?['favouriteAdded'] ??
      'Added to favourites';
  String get favouriteRemoved =>
      _localizedValues[locale.languageCode]?['favouriteRemoved'] ??
      'Removed from favourites';
  String get likeAdded =>
      _localizedValues[locale.languageCode]?['likeAdded'] ?? 'Like added';
  String get likeRemoved =>
      _localizedValues[locale.languageCode]?['likeRemoved'] ?? 'Like removed';

  // General Messages
  String get pleaseLogin =>
      _localizedValues[locale.languageCode]?['pleaseLogin'] ??
      'Please login to continue';
  String get featureNotAvailable =>
      _localizedValues[locale.languageCode]?['featureNotAvailable'] ??
      'Feature not available';
  String get comingSoon =>
      _localizedValues[locale.languageCode]?['comingSoon'] ?? 'Coming soon';
  // String get noInternetConnection =>
  //     _localizedValues[locale.languageCode]?['noInternetConnection'] ??
  //     'No internet connection';
  // String get tryAgain =>
  //     _localizedValues[locale.languageCode]?['tryAgain'] ?? 'Try again';
  // String get loading =>
  //     _localizedValues[locale.languageCode]?['loading'] ?? 'Loading...';
  // String get noDataFound =>
  //     _localizedValues[locale.languageCode]?['noDataFound'] ?? 'No data found';
  // String get somethingWentWrong =>
  //     _localizedValues[locale.languageCode]?['somethingWentWrong'] ??
  //     'Something went wrong';

  // Admin UI - Broadcast Notifications
  String get potentialRecipients =>
      _localizedValues[locale.languageCode]?['potentialRecipients'] ??
      'Potential Recipients';
  String get verifiedActiveUsersOnly =>
      _localizedValues[locale.languageCode]?['verifiedActiveUsersOnly'] ??
      'Verified & Active Users only';
  String get notificationTitle =>
      _localizedValues[locale.languageCode]?['notificationTitle'] ??
      'Notification Title';
  String get systemUpdateExample =>
      _localizedValues[locale.languageCode]?['systemUpdateExample'] ??
      'e.g. System Update';
  String get pleaseFillAllFields =>
      _localizedValues[locale.languageCode]?['pleaseFillAllFields'] ??
      'Please fill all fields';
  String get noRecipients =>
      _localizedValues[locale.languageCode]?['noRecipients'] ?? 'No Recipients';
  String get noActiveUsersFound =>
      _localizedValues[locale.languageCode]?['noActiveUsersFound'] ??
      'No active users found to send broadcast';
  String get broadcastSentTo =>
      _localizedValues[locale.languageCode]?['broadcastSentTo'] ??
      'Broadcast sent to';
  // String get users =>
  //     _localizedValues[locale.languageCode]?['users'] ?? 'users';

  // Admin UI - Selective Notifications
  String get selectiveNotifications =>
      _localizedValues[locale.languageCode]?['selectiveNotifications'] ??
      'Selective Notifications';
  String get clearAll =>
      _localizedValues[locale.languageCode]?['clearAll'] ?? 'Clear All';
  String get searchUsers =>
      _localizedValues[locale.languageCode]?['searchUsers'] ??
      'Search users...';
  // String get selected =>
  //     _localizedValues[locale.languageCode]?['selected'] ?? 'Selected';
  String get deselectAll =>
      _localizedValues[locale.languageCode]?['deselectAll'] ?? 'Deselect All';
  String get selectAll =>
      _localizedValues[locale.languageCode]?['selectAll'] ?? 'Select All';
  // String get noUsersFound =>
  //     _localizedValues[locale.languageCode]?['noUsersFound'] ??
  //     'No users found';
  String get noUsersSelected =>
      _localizedValues[locale.languageCode]?['noUsersSelected'] ??
      'No Users Selected';
  String get pleaseSelectAtLeastOneUser =>
      _localizedValues[locale.languageCode]?['pleaseSelectAtLeastOneUser'] ??
      'Please select at least one user';
  String get missingInformation =>
      _localizedValues[locale.languageCode]?['missingInformation'] ??
      'Missing Information';
  String get pleaseEnterTitleAndMessage =>
      _localizedValues[locale.languageCode]?['pleaseEnterTitleAndMessage'] ??
      'Please enter both title and message';
  String get composeNotification =>
      _localizedValues[locale.languageCode]?['composeNotification'] ??
      'Compose Notification';
  // String get title =>
  //     _localizedValues[locale.languageCode]?['title'] ?? 'Title';
  // String get message =>
  //     _localizedValues[locale.languageCode]?['message'] ?? 'Message';
  String get sending =>
      _localizedValues[locale.languageCode]?['sending'] ?? 'Sending...';

  // Admin UI - Migration
  String get databaseMigration =>
      _localizedValues[locale.languageCode]?['databaseMigration'] ??
      'Database Migration';
  String get confirmMigration =>
      _localizedValues[locale.languageCode]?['confirmMigration'] ??
      'Confirm Migration';
  String get migrationConfirmMessage =>
      _localizedValues[locale.languageCode]?['migrationConfirmMessage'] ??
      'This will update all existing users with new fields. Continue?';
  String get yesMigrate =>
      _localizedValues[locale.languageCode]?['yesMigrate'] ?? 'Yes, Migrate';
  String get migrationCompletedSuccessfully =>
      _localizedValues[locale
          .languageCode]?['migrationCompletedSuccessfully'] ??
      'Migration completed successfully!';
  // String get migrationFailed =>
  //     _localizedValues[locale.languageCode]?['migrationFailed'] ??
  //     'Migration Failed';
  String get migrationStatus =>
      _localizedValues[locale.languageCode]?['migrationStatus'] ??
      'Migration Status';
  // String get totalUsers =>
  //     _localizedValues[locale.languageCode]?['totalUsers'] ?? 'Total Users';
  String get fullyMigrated =>
      _localizedValues[locale.languageCode]?['fullyMigrated'] ??
      'Fully Migrated';
  String get needIsAdmin =>
      _localizedValues[locale.languageCode]?['needIsAdmin'] ?? 'Need IsAdmin';
  String get needIsBanned =>
      _localizedValues[locale.languageCode]?['needIsBanned'] ?? 'Need IsBanned';
  String get needRole =>
      _localizedValues[locale.languageCode]?['needRole'] ?? 'Need Role';
  String get refreshStatus =>
      _localizedValues[locale.languageCode]?['refreshStatus'] ??
      'Refresh Status';
  String get runMigration =>
      _localizedValues[locale.languageCode]?['runMigration'] ?? 'Run Migration';
  String get migrating =>
      _localizedValues[locale.languageCode]?['migrating'] ?? 'Migrating...';

  // Admin UI - Category Management
  String get categoryManagement =>
      _localizedValues[locale.languageCode]?['categoryManagement'] ??
      'Category Management';
  String get toggleReorderMode =>
      _localizedValues[locale.languageCode]?['toggleReorderMode'] ??
      'Toggle Reorder Mode';
  String get createCategory =>
      _localizedValues[locale.languageCode]?['createCategory'] ??
      'Create Category';
  String get searchCategories =>
      _localizedValues[locale.languageCode]?['searchCategories'] ??
      'Search categories...';
  // String get categories =>
  //     _localizedValues[locale.languageCode]?['categories'] ?? 'Categories';
  String get totalPlaces =>
      _localizedValues[locale.languageCode]?['totalPlaces'] ?? 'Total Places';
  String get superAdminAccessRequired =>
      _localizedValues[locale.languageCode]?['superAdminAccessRequired'] ??
      'Super Admin Access Required';

  // Admin UI - System Settings
  String get anonymousLoginEnabled =>
      _localizedValues[locale.languageCode]?['anonymousLoginEnabled'] ??
      'Anonymous login enabled';
  String get anonymousLoginDisabled =>
      _localizedValues[locale.languageCode]?['anonymousLoginDisabled'] ??
      'Anonymous login disabled';
  String get maintenanceModeEnabled =>
      _localizedValues[locale.languageCode]?['maintenanceModeEnabled'] ??
      'Maintenance mode enabled';
  String get maintenanceModeDisabled =>
      _localizedValues[locale.languageCode]?['maintenanceModeDisabled'] ??
      'Maintenance mode disabled';
  String get failedToUpdateVersion =>
      _localizedValues[locale.languageCode]?['failedToUpdateVersion'] ??
      'Failed to update version';
  String get globalContentCreationEnabled =>
      _localizedValues[locale.languageCode]?['globalContentCreationEnabled'] ??
      'Global content creation enabled';
  String get globalContentCreationDisabled =>
      _localizedValues[locale.languageCode]?['globalContentCreationDisabled'] ??
      'Global content creation disabled';
  String get settingUpdatedSuccessfully =>
      _localizedValues[locale.languageCode]?['settingUpdatedSuccessfully'] ??
      'Setting updated successfully';
  String get failedToUpdateSetting =>
      _localizedValues[locale.languageCode]?['failedToUpdateSetting'] ??
      'Failed to update setting';

  String get failedToSendNotifications =>
      _localizedValues[locale.languageCode]?['failedToSendNotifications'] ??
      'Failed to send notifications through the server';
  String get notificationsSentToUsers =>
      _localizedValues[locale.languageCode]?['notificationsSentToUsers'] ??
      'Notifications sent to {count} users';
  String get minimumVersionUpdated =>
      _localizedValues[locale.languageCode]?['minimumVersionUpdated'] ??
      'Minimum version updated to {version}';

  // Controller Localization - Authentication & Permissions
  String get creationPaused =>
      _localizedValues[locale.languageCode]?['creationPaused'] ??
      'Creation Paused';
  String get newPlaceCreationPaused =>
      _localizedValues[locale.languageCode]?['newPlaceCreationPaused'] ??
      'New place creation is temporarily paused by administration. Please try again later.';
  String get newPostCreationPaused =>
      _localizedValues[locale.languageCode]?['newPostCreationPaused'] ??
      'New post creation is temporarily paused by administration. Please try again later.';
  String get restricted =>
      _localizedValues[locale.languageCode]?['restricted'] ?? 'Restricted';
  String get accountRestrictedFromCreating =>
      _localizedValues[locale.languageCode]?['accountRestrictedFromCreating'] ??
      'Your account is restricted from creating new places. Please contact support.';
  String get accountRestrictedFromPosts =>
      _localizedValues[locale.languageCode]?['accountRestrictedFromPosts'] ??
      'Your account is restricted from creating new posts. Please contact support.';
  String get signInToComment =>
      _localizedValues[locale.languageCode]?['signInToComment'] ??
      'Please sign in to comment';
  String get signInToLikePosts =>
      _localizedValues[locale.languageCode]?['signInToLikePosts'] ??
      'Please sign in to like posts';
  String get signInToSavePosts =>
      _localizedValues[locale.languageCode]?['signInToSavePosts'] ??
      'Please sign in to save posts';
  String get signInToLikePlace =>
      _localizedValues[locale.languageCode]?['signInToLikePlace'] ??
      'Please sign in to like this place';

  // Admin Dashboard & Management
  String get adminDashboard =>
      _localizedValues[locale.languageCode]?['adminDashboard'] ??
      'Admin Dashboard';
  String get activityLogs =>
      _localizedValues[locale.languageCode]?['activityLogs'] ?? 'Activity Logs';
  // String get reportedContent =>
  //     _localizedValues[locale.languageCode]?['reportedContent'] ??
  //     'Reported Content';
  String get anonymousUsers =>
      _localizedValues[locale.languageCode]?['anonymousUsers'] ??
      'Anonymous Users';
  String get systemMigration =>
      _localizedValues[locale.languageCode]?['systemMigration'] ??
      'System Migration';
  String get categoriesManagement =>
      _localizedValues[locale.languageCode]?['categoriesManagement'] ??
      'Categories Management';
  String get systemSettings =>
      _localizedValues[locale.languageCode]?['systemSettings'] ??
      'System Settings';
  // String get userManagement =>
  //     _localizedValues[locale.languageCode]?['userManagement'] ??
  //     'User Management';
  // String get broadcastNotification =>
  //     _localizedValues[locale.languageCode]?['broadcastNotification'] ??
  //     'Broadcast Notification';
  String get selectiveNotification =>
      _localizedValues[locale.languageCode]?['selectiveNotification'] ??
      'Selective Notification';

  // User Management Actions
  String get changeRole =>
      _localizedValues[locale.languageCode]?['changeRole'] ?? 'Change Role';
  String get promoteToCreator =>
      _localizedValues[locale.languageCode]?['promoteToCreator'] ??
      'Promote to Creator';
  String get revokeCreatorStatus =>
      _localizedValues[locale.languageCode]?['revokeCreatorStatus'] ??
      'Revoke Creator Status';
  String get promoteToTopCreator =>
      _localizedValues[locale.languageCode]?['promoteToTopCreator'] ??
      'Promote to Top Creator';
  String get demoteTopCreator =>
      _localizedValues[locale.languageCode]?['demoteTopCreator'] ??
      'Demote Top Creator';
  // String get banUser =>
  //     _localizedValues[locale.languageCode]?['banUser'] ?? 'Ban User';
  // String get unbanUser =>
  //     _localizedValues[locale.languageCode]?['unbanUser'] ?? 'Unban User';
  // String get userDeleted =>
  //     _localizedValues[locale.languageCode]?['userDeleted'] ??
  //     'User deleted successfully';
  // String get roleUpdated =>
  //     _localizedValues[locale.languageCode]?['roleUpdated'] ??
  //     'User role updated successfully';
  // String get userBanned =>
  //     _localizedValues[locale.languageCode]?['userBanned'] ??
  //     'User has been banned';
  // String get userUnbanned =>
  //     _localizedValues[locale.languageCode]?['userUnbanned'] ??
  //     'User has been unbanned';
  String get creatorProfilePromoted =>
      _localizedValues[locale.languageCode]?['creatorProfilePromoted'] ??
      'User promoted to verified Creator profile';
  String get creatorProfileDemoted =>
      _localizedValues[locale.languageCode]?['creatorProfileDemoted'] ??
      'Creator status revoked for this user';
  String get topCreatorPromoted =>
      _localizedValues[locale.languageCode]?['topCreatorPromoted'] ??
      'User promoted to Top Creator status';
  String get topCreatorDemoted =>
      _localizedValues[locale.languageCode]?['topCreatorDemoted'] ??
      'Top Creator status demoted for this user';
  String get contentCreationRestricted =>
      _localizedValues[locale.languageCode]?['contentCreationRestricted'] ??
      'Content creation ability restricted for this user';
  String get contentCreationAllowed =>
      _localizedValues[locale.languageCode]?['contentCreationAllowed'] ??
      'User can now create content normally';
  String get userRoleUser =>
      _localizedValues[locale.languageCode]?['userRoleUser'] ?? 'User';
  String get userRoleAdmin =>
      _localizedValues[locale.languageCode]?['userRoleAdmin'] ?? 'Admin';
  String get userRoleSuperAdmin =>
      _localizedValues[locale.languageCode]?['userRoleSuperAdmin'] ??
      'Super Admin';
  String get editUserRole =>
      _localizedValues[locale.languageCode]?['editUserRole'] ??
      'Edit User Role';

  // Specialized User Management Getters
  String get messageFromAdmin =>
      _localizedValues[locale.languageCode]?['messageFromAdmin'] ??
      'Message from Admin';
  String notificationSentToName(String name) =>
      (_localizedValues[locale.languageCode]?['notificationSentToName'] ??
              'Notification sent to {name}')
          .replaceAll('{name}', name);
  String sentCustomNotificationToName(String name) =>
      (_localizedValues[locale.languageCode]?['sentCustomNotificationToName'] ??
              'Sent custom notification to {name}')
          .replaceAll('{name}', name);

  String get accountBannedTitle =>
      _localizedValues[locale.languageCode]?['accountBannedTitle'] ??
      'Account Banned';
  String get accountUnbannedTitle =>
      _localizedValues[locale.languageCode]?['accountUnbannedTitle'] ??
      'Account Unbanned';
  String get accountBannedBody =>
      _localizedValues[locale.languageCode]?['accountBannedBody'] ??
      'Your account has been restricted by an administrator.';
  String get accountUnbannedBody =>
      _localizedValues[locale.languageCode]?['accountUnbannedBody'] ??
      'Your account has been reinstated. You can now use the app normally.';

  String banActionDescription(String name, bool isBan) =>
      (_localizedValues[locale.languageCode]?['banActionDescription'] ??
              '{action} user: {name}')
          .replaceAll('{action}', isBan ? banned : unbanned)
          .replaceAll('{name}', name);

  String get roleUpdatedTitle =>
      _localizedValues[locale.languageCode]?['roleUpdatedTitle'] ??
      'Role Updated';
  String roleUpdatedBody(String role) =>
      (_localizedValues[locale.languageCode]?['roleUpdatedBody'] ??
              'Your administrative role has been updated to: {role}')
          .replaceAll('{role}', role);
  String roleChangeDescription(String name, String role) =>
      (_localizedValues[locale.languageCode]?['roleChangeDescription'] ??
              'Changed user role to {role} for {name}')
          .replaceAll('{role}', role)
          .replaceAll('{name}', name);

  String get userSetAsCreator =>
      _localizedValues[locale.languageCode]?['userSetAsCreator'] ??
      'User set as Creator';
  String creatorStatusDescription(String name, bool isPromote) =>
      (_localizedValues[locale.languageCode]?['creatorStatusDescription'] ??
              '{action} creator status for {name}')
          .replaceAll(
            '{action}',
            isPromote ? promoteToCreator : revokeCreatorStatus,
          )
          .replaceAll('{name}', name);

  String get creatorPromotionBody =>
      _localizedValues[locale.languageCode]?['creatorPromotionBody'] ??
      'You have been promoted to a verified Creator profile.';

  String bulkDeletedAnonymous(int count) =>
      (_localizedValues[locale.languageCode]?['bulkDeletedAnonymous'] ??
              'Bulk deleted {count} anonymous users')
          .replaceAll('{count}', count.toString());

  String get userPromotedToTopCreator =>
      _localizedValues[locale.languageCode]?['userPromotedToTopCreator'] ??
      'User promoted to Top Creator';
  String get topCreatorDemotedMessage =>
      _localizedValues[locale.languageCode]?['topCreatorDemotedMessage'] ??
      'Top Creator demoted';
  String topCreatorStatusDescription(String name, bool isPromote) =>
      (_localizedValues[locale.languageCode]?['topCreatorStatusDescription'] ??
              '{action} {name} to Top Creator')
          .replaceAll(
            '{action}',
            isPromote ? promoteToTopCreator : demoteTopCreator,
          )
          .replaceAll('{name}', name);

  String get legendaryStatus =>
      _localizedValues[locale.languageCode]?['legendaryStatus'] ??
      'Legendary Status!';
  String get topCreatorPromotionBody =>
      _localizedValues[locale.languageCode]?['topCreatorPromotionBody'] ??
      'You are now a Top Creator on the platform. Keep it up!';

  String get userCanCreateContentMessage =>
      _localizedValues[locale.languageCode]?['userCanCreateContentMessage'] ??
      'User can now create content';
  String get creationAbilityRestrictedMessage =>
      _localizedValues[locale
          .languageCode]?['creationAbilityRestrictedMessage'] ??
      'Creation ability restricted';
  String contentCreationStatusDescription(String name, bool isAllowed) =>
      (_localizedValues[locale
                  .languageCode]?['contentCreationStatusDescription'] ??
              '{action} content creation for {name}')
          .replaceAll('{action}', isAllowed ? enableCreation : disableCreation)
          .replaceAll('{name}', name);
  String get noAnonymousUsersFound =>
      _localizedValues[locale.languageCode]?['noAnonymousUsersFound'] ??
      'No anonymous users found to delete';

  String anonymousLoginStatusLog(bool isEnable) =>
      (_localizedValues[locale.languageCode]?['anonymousLoginStatusLog'] ??
              '{action} anonymous login')
          .replaceAll('{action}', isEnable ? 'Enabled' : 'Disabled');

  String maintenanceModeStatusLog(bool isEnable) =>
      (_localizedValues[locale.languageCode]?['maintenanceModeStatusLog'] ??
              '{action} maintenance mode')
          .replaceAll('{action}', isEnable ? 'Enabled' : 'Disabled');

  String minAppVersionUpdatedLog(String version) =>
      (_localizedValues[locale.languageCode]?['minAppVersionUpdatedLog'] ??
              'Updated minimum app version to {version}')
          .replaceAll('{version}', version);

  String globalContentStatusLog(bool isEnable) =>
      (_localizedValues[locale.languageCode]?['globalContentStatusLog'] ??
              '{action} global content creation')
          .replaceAll('{action}', isEnable ? 'Enabled' : 'Disabled');

  String numericSettingUpdatedLog(String field, int value) =>
      (_localizedValues[locale.languageCode]?['numericSettingUpdatedLog'] ??
              'Updated {field} to {value}')
          .replaceAll('{field}', field)
          .replaceAll('{value}', value.toString());

  // Content Management Actions
  String get hideContent =>
      _localizedValues[locale.languageCode]?['hideContent'] ?? 'Hide Content';
  // String get unhideContent =>
  //     _localizedValues[locale.languageCode]?['unhideContent'] ??
  //     'Unhide Content';
  String get rejectReports =>
      _localizedValues[locale.languageCode]?['rejectReports'] ??
      'Reject Reports';
  String get postHidden =>
      _localizedValues[locale.languageCode]?['postHidden'] ??
      'Post is now hidden from users';
  String get postRestored =>
      _localizedValues[locale.languageCode]?['postRestored'] ??
      'Post is now visible to all users';
  String get placeHidden =>
      _localizedValues[locale.languageCode]?['placeHidden'] ??
      'Place is now hidden from users';
  String get placeRestored =>
      _localizedValues[locale.languageCode]?['placeRestored'] ??
      'Place is now visible to all users';
  String get contentRemovedViolation =>
      _localizedValues[locale.languageCode]?['contentRemovedViolation'] ??
      'Your content was removed for violating community guidelines';
  String get postRemoved =>
      _localizedValues[locale.languageCode]?['postRemoved'] ??
      'Post removed permanently';
  String get placeRemoved =>
      _localizedValues[locale.languageCode]?['placeRemoved'] ??
      'Place removed permanently';
  String get reportsRejected =>
      _localizedValues[locale.languageCode]?['reportsRejected'] ??
      'Reports have been rejected';
  String get contentApproved =>
      _localizedValues[locale.languageCode]?['contentApproved'] ??
      'Content has been approved';
  String get sentManualWarning =>
      _localizedValues[locale.languageCode]?['sentManualWarning'] ??
      'Sent manual warning to user';
  String get contentWarning =>
      _localizedValues[locale.languageCode]?['contentWarning'] ??
      'Content Warning';

  // Notifications
  String get notificationPostHidden =>
      _localizedValues[locale.languageCode]?['notificationPostHidden'] ??
      'Your post has been hidden by an administrator';
  String get notificationPostRestored =>
      _localizedValues[locale.languageCode]?['notificationPostRestored'] ??
      'Your post has been restored and is now visible';
  String get notificationPlaceHidden =>
      _localizedValues[locale.languageCode]?['notificationPlaceHidden'] ??
      'Your place has been hidden by an administrator';
  String get notificationPlaceRestored =>
      _localizedValues[locale.languageCode]?['notificationPlaceRestored'] ??
      'Your place has been restored and is now visible';

  // Specialized Content Visibility Getters
  String get postRestoredTitle =>
      _localizedValues[locale.languageCode]?['postRestoredTitle'] ??
      'Post Restored';
  String get postHiddenTitle =>
      _localizedValues[locale.languageCode]?['postHiddenTitle'] ??
      'Post Hidden';
  String get placeRestoredTitle =>
      _localizedValues[locale.languageCode]?['placeRestoredTitle'] ??
      'Place Restored';
  String get placeHiddenTitle =>
      _localizedValues[locale.languageCode]?['placeHiddenTitle'] ??
      'Place Hidden';

  String get postRestoredBody =>
      _localizedValues[locale.languageCode]?['postRestoredBody'] ??
      'Your post is now visible to other users.';
  String get postHiddenBody =>
      _localizedValues[locale.languageCode]?['postHiddenBody'] ??
      'Your post has been hidden by an administrator.';
  String get placeRestoredBody =>
      _localizedValues[locale.languageCode]?['placeRestoredBody'] ??
      'Your place is now visible to other users.';
  String get placeHiddenBody =>
      _localizedValues[locale.languageCode]?['placeHiddenBody'] ??
      'Your place has been hidden by an administrator.';

  String get postRemovedTitle =>
      _localizedValues[locale.languageCode]?['postRemovedTitle'] ??
      'Post Removed';
  String get placeRemovedTitle =>
      _localizedValues[locale.languageCode]?['placeRemovedTitle'] ??
      'Place Removed';
  String get postRemovedBody =>
      _localizedValues[locale.languageCode]?['postRemovedBody'] ??
      'Your post has been removed for violating our community guidelines.';
  String get placeRemovedBody =>
      _localizedValues[locale.languageCode]?['placeRemovedBody'] ??
      'Your place has been removed for violating our community guidelines.';

  // System Settings Details
  String get maintenanceModeSubtitle =>
      _localizedValues[locale.languageCode]?['maintenanceModeSubtitle'] ??
      'Disable app access for all users during maintenance';
  String get anonymousLoginSubtitle =>
      _localizedValues[locale.languageCode]?['anonymousLoginSubtitle'] ??
      'Allow users to browse the app without signing in';
  String get masterContentSwitch =>
      _localizedValues[locale.languageCode]?['masterContentSwitch'] ??
      'Global Content Creation';
  String get masterContentSwitchSubtitle =>
      _localizedValues[locale.languageCode]?['masterContentSwitchSubtitle'] ??
      'Pause or allow ALL new posts and places globally';
  String get maxImagesPerPlace =>
      _localizedValues[locale.languageCode]?['maxImagesPerPlace'] ??
      'Max Images per Place';
  String get maxVideosPerPlace =>
      _localizedValues[locale.languageCode]?['maxVideosPerPlace'] ??
      'Max Videos per Place';
  String get maxImagesPerPost =>
      _localizedValues[locale.languageCode]?['maxImagesPerPost'] ??
      'Max Images per Post';
  String get maxVideosPerPost =>
      _localizedValues[locale.languageCode]?['maxVideosPerPost'] ??
      'Max Videos per Post';
  String get updateMinAppVersion =>
      _localizedValues[locale.languageCode]?['updateMinAppVersion'] ??
      'Update Minimum App Version';
  String get minAppVersionHint =>
      _localizedValues[locale.languageCode]?['minAppVersionHint'] ??
      'e.g. 1.0.0';

  // Category Management Details
  String get editCategory =>
      _localizedValues[locale.languageCode]?['editCategory'] ?? 'Edit Category';
  // String get noCategoriesFound =>
  //     _localizedValues[locale.languageCode]?['noCategoriesFound'] ??
  //     'No Categories Found';
  // String get clearSearch =>
  //     _localizedValues[locale.languageCode]?['clearSearch'] ?? 'Clear Search';
  String get categoryNameEnHint =>
      _localizedValues[locale.languageCode]?['categoryNameEnHint'] ??
      'e.g. Restaurants';
  String get categoryNameArHint =>
      _localizedValues[locale.languageCode]?['categoryNameArHint'] ??
      'مثال: مطاعم';
  String get categorySingularEnHint =>
      _localizedValues[locale.languageCode]?['categorySingularEnHint'] ??
      'e.g. Restaurant';
  String get categorySingularArHint =>
      _localizedValues[locale.languageCode]?['categorySingularArHint'] ??
      'مثال: مطعم';

  // Misc Admin
  String get adminTeam =>
      _localizedValues[locale.languageCode]?['adminTeam'] ?? 'Admin Team';
  String broadcastSent(int count) =>
      (_localizedValues[locale.languageCode]?['broadcastSent'] ??
              'Broadcast sent to {count} users')
          .replaceAll('{count}', count.toString());
  String get userNotified =>
      _localizedValues[locale.languageCode]?['userNotified'] ??
      'User has been notified successfully';
  String get failedToBroadcast =>
      _localizedValues[locale.languageCode]?['failedToBroadcast'] ??
      'Failed to send broadcast notification';

  // Admin Screen Getters
  String lastSync(String time) =>
      (_localizedValues[locale.languageCode]?['lastSync'] ??
              'Last Sync: {time}')
          .replaceAll('{time}', time);
  String get searchAdminHint =>
      _localizedValues[locale.languageCode]?['searchAdminHint'] ??
      'Search posts, places, or users...';
  String get authUsers =>
      _localizedValues[locale.languageCode]?['authUsers'] ?? 'Auth Users';
  String get guests =>
      _localizedValues[locale.languageCode]?['guests'] ?? 'Guests';
  String get activityMonitor =>
      _localizedValues[locale.languageCode]?['activityMonitor'] ??
      'Activity Monitor';
  String get realTimeLogs =>
      _localizedValues[locale.languageCode]?['realTimeLogs'] ??
      'Real-time platform logs';
  String get sendToSelectedUsers =>
      _localizedValues[locale.languageCode]?['sendToSelectedUsers'] ??
      'Send to selected users';
  String get sendToAllUsers =>
      _localizedValues[locale.languageCode]?['sendToAllUsers'] ??
      'Send to all users';
  String get manageGuestAccounts =>
      _localizedValues[locale.languageCode]?['manageGuestAccounts'] ??
      'Manage guest accounts';
  String get appConfiguration =>
      _localizedValues[locale.languageCode]?['appConfiguration'] ??
      'App configuration';
  String get updateExistingUsersFields =>
      _localizedValues[locale.languageCode]?['updateExistingUsersFields'] ??
      'Update existing users with new fields';
  String get syncContentVisibility =>
      _localizedValues[locale.languageCode]?['syncContentVisibility'] ??
      'Sync Content Visibility';
  String get updateAllVisibility =>
      _localizedValues[locale.languageCode]?['updateAllVisibility'] ??
      'Update all posts & places visibility';
  String get syncConfirmTitle =>
      _localizedValues[locale.languageCode]?['syncConfirmTitle'] ??
      'Sync Content Visibility';
  String get syncConfirmMessage =>
      _localizedValues[locale.languageCode]?['syncConfirmMessage'] ??
      'This will set all existing posts and places to visible. This is safe and recommended for first-time setup.\n\nContinue?';
  String get syncNow =>
      _localizedValues[locale.languageCode]?['syncNow'] ?? 'Sync Now';
  String get syncSuccess =>
      _localizedValues[locale.languageCode]?['syncSuccess'] ??
      'Content visibility synced successfully!';
  String categoryOrderAndId(String order, String id) =>
      (_localizedValues[locale.languageCode]?['categoryOrderAndId'] ??
              'Order: {order} • ID: {id}')
          .replaceAll('{order}', order)
          .replaceAll('{id}', id);
  String get categoryNameEn =>
      _localizedValues[locale.languageCode]?['categoryNameEn'] ??
      'Category Name (English)';
  String get categoryNameAr =>
      _localizedValues[locale.languageCode]?['categoryNameAr'] ??
      'Category Name (Arabic)';
  String get singularNameEn =>
      _localizedValues[locale.languageCode]?['singularNameEn'] ??
      'Singular Name (English)';
  String get singularNameAr =>
      _localizedValues[locale.languageCode]?['singularNameAr'] ??
      'Singular Name (Arabic)';
  String get selectIcon =>
      _localizedValues[locale.languageCode]?['selectIcon'] ?? 'Select Icon';
  String get requiredFields =>
      _localizedValues[locale.languageCode]?['requiredFields'] ??
      'Required Fields';
  String get enterEnglishAndArabicNames =>
      _localizedValues[locale.languageCode]?['enterEnglishAndArabicNames'] ??
      'Please enter both English and Arabic names';
  String get deleteCategory =>
      _localizedValues[locale.languageCode]?['deleteCategory'] ??
      'Delete Category';
  String deleteCategoryConfirm(String name) =>
      (_localizedValues[locale.languageCode]?['deleteCategoryConfirm'] ??
              'Are you sure you want to delete "{name}"?')
          .replaceAll('{name}', name);
  String deleteTypeConfirmTitle(String type) =>
      (_localizedValues[locale.languageCode]?['deleteTypeConfirmTitle'] ??
              'Delete {type}')
          .replaceAll('{type}', type);
  String deleteTypeConfirmMessage(String type) =>
      (_localizedValues[locale.languageCode]?['deleteTypeConfirmMessage'] ??
              'Are you sure you want to delete this {type}? This action cannot be undone.')
          .replaceAll('{type}', type);
  String get searchUserHint =>
      _localizedValues[locale.languageCode]?['searchUserHint'] ??
      'Search by username or email...';
  String get systemConfiguration =>
      _localizedValues[locale.languageCode]?['systemConfiguration'] ??
      'System Configuration';
  String get manageAppWideSettings =>
      _localizedValues[locale.languageCode]?['manageAppWideSettings'] ??
      'Manage app-wide settings';
  String get contentCreationControl =>
      _localizedValues[locale.languageCode]?['contentCreationControl'] ??
      'Content Creation Control';
  String get lastUpdated =>
      _localizedValues[locale.languageCode]?['lastUpdated'] ?? 'Last Updated';
  String lastUpdatedBy(String name) =>
      (_localizedValues[locale.languageCode]?['lastUpdatedBy'] ?? 'By: {name}')
          .replaceAll('{name}', name);
  String get reportsCleared =>
      _localizedValues[locale.languageCode]?['reportsCleared'] ??
      'Reports Cleared';
  String get reportsClearedMessage =>
      _localizedValues[locale.languageCode]?['reportsClearedMessage'] ??
      'All reports for this content have been cleared.';
  String get contentRestored =>
      _localizedValues[locale.languageCode]?['contentRestored'] ??
      'Content restored.';

  // Admin Specific Titles & Actions
  String get contentManagement =>
      _localizedValues[locale.languageCode]?['contentManagement'] ??
      'Content Management';
  String get visibilityAll =>
      _localizedValues[locale.languageCode]?['visibilityAll'] ?? 'All';
  String get visibilityHidden =>
      _localizedValues[locale.languageCode]?['visibilityHidden'] ?? 'Hidden';
  String get visibilityVisible =>
      _localizedValues[locale.languageCode]?['visibilityVisible'] ?? 'Visible';

  // String get noPostsFound =>
  //     _localizedValues[locale.languageCode]?['noPostsFound'] ??
  //     'No posts found';
  // String get noPlacesFound =>
  //     _localizedValues[locale.languageCode]?['noPlacesFound'] ??
  //     'No places found';
  String get searchByTitle =>
      _localizedValues[locale.languageCode]?['searchByTitle'] ??
      'Search by title...';

  // Missing Admin Getters
  String byUserName(String name) =>
      (_localizedValues[locale.languageCode]?['byUserName'] ?? 'By {name}')
          .replaceAll('{name}', name);
  String get warn => _localizedValues[locale.languageCode]?['warn'] ?? 'Warn';
  String get warningTitle =>
      _localizedValues[locale.languageCode]?['warningTitle'] ?? 'Warning Title';
  String get warningTitleHint =>
      _localizedValues[locale.languageCode]?['warningTitleHint'] ??
      'e.g., Content Policy Violation';
  String get warningMessageHint =>
      _localizedValues[locale.languageCode]?['warningMessageHint'] ??
      'Explain the violation...';
  // String get requiredFields =>
  //     _localizedValues[locale.languageCode]?['requiredFields'] ??
  //     'Required Fields';

  // Audit Log Messages
  String get resortedCategoriesOrder =>
      _localizedValues[locale.languageCode]?['resortedCategoriesOrder'] ??
      'Resorted categories order';
  String failedToSaveOrder(Object error) =>
      '${_localizedValues[locale.languageCode]?['failedToSaveOrder'] ?? 'Failed to save order'}: $error';

  // System Settings & Admin Dashboard
  String get onlySuperAdminsSettingsAccess =>
      _localizedValues[locale.languageCode]?['onlySuperAdminsSettingsAccess'] ??
      'Only Super Admins can access system settings';
  String get allowAnonymousLoginSubtitle =>
      _localizedValues[locale.languageCode]?['allowAnonymousLoginSubtitle'] ??
      'Allow users to skip login and use app as guest';
  String get maintenanceMode =>
      _localizedValues[locale.languageCode]?['maintenanceMode'] ??
      'Maintenance Mode';
  // String get maintenanceModeSubtitle =>
  //     _localizedValues[locale.languageCode]?['maintenanceModeSubtitle'] ??
  //     'Disable app access for maintenance';
  String get minimumAppVersion =>
      _localizedValues[locale.languageCode]?['minimumAppVersion'] ??
      'Minimum App Version';
  String get minAppVersionSubtitle =>
      _localizedValues[locale.languageCode]?['minAppVersionSubtitle'] ??
      'Users below this version must update';
  String currentVersion(String version) =>
      (_localizedValues[locale.languageCode]?['currentVersion'] ??
              'Current: {version}')
          .replaceAll('{version}', version);
  String get updateMinVersionTitle =>
      _localizedValues[locale.languageCode]?['updateMinVersionTitle'] ??
      'Update Minimum Version';
  // String get masterContentSwitch =>
  //     _localizedValues[locale.languageCode]?['masterContentSwitch'] ??
  //     'Master Content Switch';
  // String get masterContentSwitchSubtitle =>
  //     _localizedValues[locale.languageCode]?['masterContentSwitchSubtitle'] ??
  //     'Allow or pause ALL new posts and places globally';
  String get dynamicMediaLimits =>
      _localizedValues[locale.languageCode]?['dynamicMediaLimits'] ??
      'Dynamic Media Limits';
  // String get maxImagesPerPlace =>
  //     _localizedValues[locale.languageCode]?['maxImagesPerPlace'] ??
  //     'Max Images per Place';
  // String get maxVideosPerPlace =>
  //     _localizedValues[locale.languageCode]?['maxVideosPerPlace'] ??
  //     'Max Videos per Place';
  // String get maxImagesPerPost =>
  //     _localizedValues[locale.languageCode]?['maxImagesPerPost'] ??
  //     'Max Images per Post';
  // String get maxVideosPerPost =>
  //     _localizedValues[locale.languageCode]?['maxVideosPerPost'] ??
  //     'Max Videos per Post';
  // String lastSync(String time) =>
  //     (_localizedValues[locale.languageCode]?['lastSync'] ??
  //             'Last Sync: {time}')
  //         .replaceAll('{time}', time);
  String get globalAdminSearchHint =>
      _localizedValues[locale.languageCode]?['globalAdminSearchHint'] ??
      'Search posts, places, or users...';
  // String get realTimeLogs =>
  //     _localizedValues[locale.languageCode]?['realTimeLogs'] ??
  //     'Real-Time Logs';
  // String get manageGuestAccounts =>
  //     _localizedValues[locale.languageCode]?['manageGuestAccounts'] ??
  // 'Manage Guest Accounts';
  String get manageAppCategories =>
      _localizedValues[locale.languageCode]?['manageAppCategories'] ??
      'Manage app categories';
  String get managePostsAndPlaces =>
      _localizedValues[locale.languageCode]?['managePostsAndPlaces'] ??
      'Manage posts and places';
  // String get databaseMigration =>
  //     _localizedValues[locale.languageCode]?['databaseMigration'] ??
  // 'Database Migration';
  String get updateUsersNewFields =>
      _localizedValues[locale.languageCode]?['updateUsersNewFields'] ??
      'Update existing users with new fields';
  // String get syncContentVisibility =>
  //     _localizedValues[locale.languageCode]?['syncContentVisibility'] ??
  //     'Sync Content Visibility';
  String get updateAllContentVisibility =>
      _localizedValues[locale.languageCode]?['updateAllContentVisibility'] ??
      'Update all posts & places visibility';
  String get syncContentVisibilityConfirm =>
      _localizedValues[locale.languageCode]?['syncContentVisibilityConfirm'] ??
      'This will set all existing posts and places to visible. This is safe and recommended for first-time setup.\n\nContinue?';
  // String get syncNow =>
  //     _localizedValues[locale.languageCode]?['syncNow'] ?? 'Sync Now';
  String get contentVisibilitySynced =>
      _localizedValues[locale.languageCode]?['contentVisibilitySynced'] ??
      'Content visibility synced successfully!';
  // String get noUsersFound =>
  //     _localizedValues[locale.languageCode]?['noUsersFound'] ??
  //     'No users found.';
  String orderLabel(String order) =>
      (_localizedValues[locale.languageCode]?['orderLabel'] ?? 'Order: {order}')
          .replaceAll('{order}', order);
  String idLabel(String id) =>
      (_localizedValues[locale.languageCode]?['idLabel'] ?? 'ID: {id}')
          .replaceAll('{id}', id);
  String get update =>
      _localizedValues[locale.languageCode]?['update'] ?? 'Update';
  String get version =>
      _localizedValues[locale.languageCode]?['version'] ?? 'Version';
  String get viewAppActivityLogs =>
      _localizedValues[locale.languageCode]?['viewAppActivityLogs'] ??
      'View App Activity Logs';
  String get manageUserAccountsAndRoles =>
      _localizedValues[locale.languageCode]?['manageUserAccountsAndRoles'] ??
      'Manage user accounts and roles';

  // Activity Logs
  String get deleteLog =>
      _localizedValues[locale.languageCode]?['deleteLog'] ?? 'Delete Log';
  String get deleteLogConfirm =>
      _localizedValues[locale.languageCode]?['deleteLogConfirm'] ??
      'Are you sure you want to delete this activity log? This action cannot be undone.';
  String get clearAllLogs =>
      _localizedValues[locale.languageCode]?['clearAllLogs'] ??
      'Clear All Logs';
  String get clearAllLogsConfirm =>
      _localizedValues[locale.languageCode]?['clearAllLogsConfirm'] ??
      'This will permanently delete ALL activity logs. Are you absolutely sure?';
  // String get clearAll =>
  //     _localizedValues[locale.languageCode]?['clearAll'] ?? 'Clear All';
  // String get all => _localizedValues[locale.languageCode]?['all'] ?? 'All';
  String get system =>
      _localizedValues[locale.languageCode]?['system'] ?? 'System';
  String get engagement =>
      _localizedValues[locale.languageCode]?['engagement'] ?? 'Engagement';
  // String get categoryUpdated =>
  //     _localizedValues[locale.languageCode]?['categoryUpdated'] ??
  //     'Category updated successfully';
  // String get categoryDeleted =>
  //     _localizedValues[locale.languageCode]?['categoryDeleted'] ??
  //     'Category deleted successfully';
  // String get categoryManagement =>
  //     _localizedValues[locale.languageCode]?['categoryManagement'] ??
  //     'Category Management';
  // String get createCategory =>
  //     _localizedValues[locale.languageCode]?['createCategory'] ??
  //     'Create Category';
  // String get searchCategories =>
  //     _localizedValues[locale.languageCode]?['searchCategories'] ??
  //     'Search categories...';
  // String get totalPlaces =>
  //     _localizedValues[locale.languageCode]?['totalPlaces'] ?? 'Total Places';
  String get updateCategory =>
      _localizedValues[locale.languageCode]?['updateCategory'] ??
      'Update Category';
  // String categoryCreatedWithName(String name) =>
  //     (_localizedValues[locale.languageCode]?['categoryCreatedWithName'] ??
  //             "Category '{name}' created")
  //         .replaceAll('{name}', name);
  // String categoryUpdatedWithName(String name) =>
  //     (_localizedValues[locale.languageCode]?['categoryUpdatedWithName'] ??
  //             "Category '{name}' updated")
  //         .replaceAll('{name}', name);
  String get noActivitiesFound =>
      _localizedValues[locale.languageCode]?['noActivitiesFound'] ??
      'No activities found';
  String get searchActivityHint =>
      _localizedValues[locale.languageCode]?['searchActivityHint'] ??
      'Search by user, action, or ID...';
  String get filterByType =>
      _localizedValues[locale.languageCode]?['filterByType'] ??
      'Filter by Type:';
  String get logDeleted =>
      _localizedValues[locale.languageCode]?['logDeleted'] ??
      'Log entry deleted successfully';
  String get logsCleared =>
      _localizedValues[locale.languageCode]?['logsCleared'] ??
      'All logs have been cleared';

  String notificationsSent(int count) =>
      (_localizedValues[locale.languageCode]?['notificationsSent'] ??
              '{count} notifications sent')
          .replaceAll('{count}', count.toString());
  // String get adminTeam =>
  //     _localizedValues[locale.languageCode]?['adminTeam'] ?? 'Admin Team';
  String get migrationDescription =>
      _localizedValues[locale.languageCode]?['migrationDescription'] ??
      'This migration adds IsAdmin, IsBanned, and Role fields to existing users.';
  // String get reportsCleared =>
  // _localizedValues[locale.languageCode]?['reportsCleared'] ??
  // 'Reports Cleared';
  // String get contentHidden =>
  //     _localizedValues[locale.languageCode]?['contentHidden'] ??
  //     'Content hidden.';
  // String get contentDeleted =>
  //     _localizedValues[locale.languageCode]?['contentDeleted'] ??
  //     'Content permanently deleted.';
  // String get unnamedPlace =>
  //     _localizedValues[locale.languageCode]?['unnamedPlace'] ?? 'Unnamed Place';
  // String get untitledPost =>
  //     _localizedValues[locale.languageCode]?['untitledPost'] ?? 'Untitled Post';
  String get unknown =>
      _localizedValues[locale.languageCode]?['unknown'] ?? 'Unknown';
  // String reportsCount(int count) =>
  //     (_localizedValues[locale.languageCode]?['reportsCount'] ??
  //             '{count} Reports')
  //         .replaceAll('{count}', count.toString());
  // String byAuthor(String author) =>
  //     (_localizedValues[locale.languageCode]?['byAuthor'] ?? 'By {author}')
  //         .replaceAll('{author}', author);
  // String get reject =>
  //     _localizedValues[locale.languageCode]?['reject'] ?? 'Reject';
  // String get unhide =>
  //     _localizedValues[locale.languageCode]?['unhide'] ?? 'Unhide';
  String get reportWarning =>
      _localizedValues[locale.languageCode]?['reportWarning'] ?? 'Warning';
  // String get sendWarning =>
  //     _localizedValues[locale.languageCode]?['sendWarning'] ?? 'Send Warning';
  // String get warningSent =>
  //     _localizedValues[locale.languageCode]?['warningSent'] ??
  //     'Warning sent to creator.';
  String selectedCount(int count) =>
      (_localizedValues[locale.languageCode]?['selectedCount'] ??
              'Selected: {count}')
          .replaceAll('{count}', count.toString());

  String get banned =>
      _localizedValues[locale.languageCode]?['banned'] ?? 'BANNED';

  String get unbanned =>
      _localizedValues[locale.languageCode]?['unbanned'] ?? 'UNBANNED';
  String get creationDisabled =>
      _localizedValues[locale.languageCode]?['creationDisabled'] ??
      'CREATION DISABLED';
  // String get changeRole =>
  //     _localizedValues[locale.languageCode]?['changeRole'] ?? 'Change Role';
  String get revokeCreator =>
      _localizedValues[locale.languageCode]?['revokeCreator'] ??
      'Revoke Creator';
  String get makeCreator =>
      _localizedValues[locale.languageCode]?['makeCreator'] ?? 'Make Creator';
  String get demoteFromTop =>
      _localizedValues[locale.languageCode]?['demoteFromTop'] ??
      'Demote from Top';
  String get promoteToTop =>
      _localizedValues[locale.languageCode]?['promoteToTop'] ??
      'Promote to Top';
  String get disableCreation =>
      _localizedValues[locale.languageCode]?['disableCreation'] ??
      'Disable Creation';
  String get enableCreation =>
      _localizedValues[locale.languageCode]?['enableCreation'] ??
      'Enable Creation';
  String get updateUserRole =>
      _localizedValues[locale.languageCode]?['updateUserRole'] ??
      'Update User Role';
  // String get top => _localizedValues[locale.languageCode]?['top'] ?? 'TOP';
  String get superAdminRoleChangeOnly =>
      _localizedValues[locale.languageCode]?['superAdminRoleChangeOnly'] ??
      'Only Super Admin can change roles.';
  // String get enterMessage =>
  //     _localizedValues[locale.languageCode]?['enterMessage'] ??
  //     'Please enter a message';
  String get refresh =>
      _localizedValues[locale.languageCode]?['refresh'] ?? 'Refresh';
  String get noPlaceFound =>
      _localizedValues[locale.languageCode]?['noPlaceFound'] ??
      'Place not found';
  String get noPostFound =>
      _localizedValues[locale.languageCode]?['noPostFound'] ?? 'Post not found';
  String get anonymousLogin =>
      _localizedValues[locale.languageCode]?['anonymousLogin'] ??
      'Anonymous Login';
  // String get allowAnonymousLoginSubtitle =>
  //     _localizedValues[locale.languageCode]?['allowAnonymousLoginSubtitle'] ??
  //     'Allow guests to access app features';
  String get sent => _localizedValues[locale.languageCode]?['sent'] ?? 'Sent';
  String get deleted =>
      _localizedValues[locale.languageCode]?['deleted'] ?? 'Deleted';

  // Activity Logs & Analytics (Restored/Added)
  String get platformStatistics =>
      _localizedValues[locale.languageCode]?['platformStatistics'] ??
      'Platform Statistics';
  // users exists (4813)
  // content exists (3573)
  // reports exists (4714)

  // String get chartReg =>
  //     _localizedValues[locale.languageCode]?['chartReg'] ?? 'Reg';
  // String get chartGst =>
  //     _localizedValues[locale.languageCode]?['chartGst'] ?? 'Gst';
  // String get chartPlc =>
  //     _localizedValues[locale.languageCode]?['chartPlc'] ?? 'Plc';
  // String get chartPst =>
  //     _localizedValues[locale.languageCode]?['chartPst'] ?? 'Pst';
  // String get chartPnd =>
  //     _localizedValues[locale.languageCode]?['chartPnd'] ?? 'Pnd';
  // String get chartRes =>
  //     _localizedValues[locale.languageCode]?['chartRes'] ?? 'Res';

  // String get anonymousUsers =>
  //     _localizedValues[locale.languageCode]?['anonymousUsers'] ??
  //     'Anonymous Users';
  String get noAnonymousUsers =>
      _localizedValues[locale.languageCode]?['noAnonymousUsers'] ??
      'No Anonymous Users';
  String get allUsersAuthenticated =>
      _localizedValues[locale.languageCode]?['allUsersAuthenticated'] ??
      'All users are authenticated';
  String get anonymousUsersSubtitle =>
      _localizedValues[locale.languageCode]?['anonymousUsersSubtitle'] ??
      'Guest accounts without authentication';
  String anonymousUsersCount(int count) =>
      (_localizedValues[locale.languageCode]?['anonymousUsersCount'] ??
              '{count} Anonymous Users')
          .replaceAll('{count}', count.toString());
  // String get guestUser =>
  //     _localizedValues[locale.languageCode]?['guestUser'] ?? 'Guest User';
  String created(String date) =>
      (_localizedValues[locale.languageCode]?['created'] ?? 'Created: {date}')
          .replaceAll('{date}', date);
  String lastSeen(String date) =>
      (_localizedValues[locale.languageCode]?['lastSeen'] ??
              'Last Seen: {date}')
          .replaceAll('{date}', date);
  String get never =>
      _localizedValues[locale.languageCode]?['never'] ?? 'Never';
  String get deleteAllAnonymousUsers =>
      _localizedValues[locale.languageCode]?['deleteAllAnonymousUsers'] ??
      'Delete ALL Anonymous Users';
  String get deleteAllAnonymousUsersConfirm =>
      _localizedValues[locale
          .languageCode]?['deleteAllAnonymousUsersConfirm'] ??
      'Are you sure you want to delete ALL anonymous users? This action cannot be undone.';
  String get deleteAll =>
      _localizedValues[locale.languageCode]?['deleteAll'] ?? 'Delete ALL';

  String failedToDeleteLog(Object e) =>
      (_localizedValues[locale.languageCode]?['failedToDeleteLog'] ??
              'Failed to delete log: {error}')
          .replaceAll('{error}', e.toString());
  String failedToClearLogs(Object e) =>
      (_localizedValues[locale.languageCode]?['failedToClearLogs'] ??
              'Failed to clear logs: {error}')
          .replaceAll('{error}', e.toString());
  String failedToFetchLogs(Object e) =>
      (_localizedValues[locale.languageCode]?['failedToFetchLogs'] ??
              'Failed to fetch logs: {error}')
          .replaceAll('{error}', e.toString());

  // Newly Added Getters for Review, Post, Comment, Category, Report, Creators, and Media Controllers
  // String get active =>
  //     _localizedValues[locale.languageCode]?['active'] ?? 'Active';
  String get alreadyReported =>
      _localizedValues[locale.languageCode]?['alreadyReported'] ??
      'You have already reported this content.';
  // String get answerRequired =>
  //     _localizedValues[locale.languageCode]?['answerRequired'] ??
  //     'Answer Required';
  // String get categoryAlreadyExists =>
  //     _localizedValues[locale.languageCode]?['categoryAlreadyExists'] ??
  //     'A category with this name already exists.';
  String get categoryCreatedSuccess =>
      _localizedValues[locale.languageCode]?['categoryCreatedSuccess'] ??
      'The new category has been created.';
  // String get categoryMissing =>
  //     _localizedValues[locale.languageCode]?['categoryMissing'] ??
  //     'Category Missing';
  // String get categoryNameRequired =>
  //     _localizedValues[locale.languageCode]?['categoryNameRequired'] ??
  //     'Category Name Required';
  // String get commentAddedSuccessfully =>
  //     _localizedValues[locale.languageCode]?['commentAddedSuccessfully'] ??
  //     'Comment added successfully';
  // String get commentDeleteError =>
  //     _localizedValues[locale.languageCode]?['commentDeleteError'] ??
  //     'Comment Delete Error';
  // String get commentDeletedSuccess =>
  //     _localizedValues[locale.languageCode]?['commentDeletedSuccess'] ??
  //     'Comment deleted successfully';
  // String get commentReactError =>
  //     _localizedValues[locale.languageCode]?['commentReactError'] ??
  //     'Reaction Error';
  // String get commentUpdateError =>
  //     _localizedValues[locale.languageCode]?['commentUpdateError'] ??
  //     'Comment Update Error';
  // String get commentUpdatedSuccess =>
  //     _localizedValues[locale.languageCode]?['commentUpdatedSuccess'] ??
  //     'Comment updated successfully';
  String get confirmUploadImages =>
      _localizedValues[locale.languageCode]?['confirmUploadImages'] ??
      'Are you sure you want to upload all the Images?';
  // String get contentRequired =>
  //     _localizedValues[locale.languageCode]?['contentRequired'] ??
  //     'Content Required';
  String get createCategoryError =>
      _localizedValues[locale.languageCode]?['createCategoryError'] ??
      'Could not create category';
  String get creatingCategory =>
      _localizedValues[locale.languageCode]?['creatingCategory'] ??
      'Creating new category...';
  // String get creatingNewPlace =>
  //     _localizedValues[locale.languageCode]?['creatingNewPlace'] ??
  //     'Creating new place...';
  // String get creationPaused =>
  //     _localizedValues[locale.languageCode]?['creationPaused'] ??
  //     'Creation Paused';
  // String get deleteFailed =>
  //     _localizedValues[locale.languageCode]?['deleteFailed'] ?? 'Delete Failed';
  // String get deletingReview =>
  //     _localizedValues[locale.languageCode]?['deletingReview'] ??
  //     'Deleting Review...';
  // String get duplicateCategory =>
  //     _localizedValues[locale.languageCode]?['duplicateCategory'] ??
  //     'Duplicate Category';
  // String get error =>
  //     _localizedValues[locale.languageCode]?['error'] ?? 'Error';
  // String get errorLoading =>
  //     _localizedValues[locale.languageCode]?['errorLoading'] ??
  //     'Error loading data.';
  // String errorLoadingReviews(Object error) =>
  //     (_localizedValues[locale.languageCode]?['errorLoadingReviews'] ??
  //             'Error fetching existing review: {error}')
  //         .replaceAll('{error}', error.toString());
  String get errorUploadingImages =>
      _localizedValues[locale.languageCode]?['errorUploadingImages'] ??
      'Error Uploading Images';
  // String get failedToAddComment =>
  //     _localizedValues[locale.languageCode]?['failedToAddComment'] ??
  //     'Failed to add comment';
  // String get failedToCreatePost =>
  //     _localizedValues[locale.languageCode]?['failedToCreatePost'] ??
  //     'Failed to create post';
  // String failedToDeleteComment(Object error) =>
  //     (_localizedValues[locale.languageCode]?['failedToDeleteComment'] ??
  //             'Failed to delete comment: {error}')
  //         .replaceAll('{error}', error.toString());
  // String failedToReact(Object error) =>
  //     (_localizedValues[locale.languageCode]?['failedToReact'] ??
  //             'Failed to react to comment: {error}')
  //         .replaceAll('{error}', error.toString());
  // String failedToReactToReply(Object error) =>
  //     (_localizedValues[locale.languageCode]?['failedToReactToReply'] ??
  //             'Failed to react to reply: {error}')
  //         .replaceAll('{error}', error.toString());
  // String get failedToToggleLike =>
  //     _localizedValues[locale.languageCode]?['failedToToggleLike'] ??
  //     'Failed to Toggle Like';
  // String get failedToToggleSave =>
  //     _localizedValues[locale.languageCode]?['failedToToggleSave'] ??
  //     'Failed to toggle save';
  // String failedToUpdateComment(Object error) =>
  //     (_localizedValues[locale.languageCode]?['failedToUpdateComment'] ??
  //             'Failed to update comment: {error}')
  //         .replaceAll('{error}', error.toString());
  // String get imageDeleted =>
  //     _localizedValues[locale.languageCode]?['imageDeleted'] ?? 'Image Deleted';
  // String get imageDeletedFromStorage =>
  //     _localizedValues[locale.languageCode]?['imageDeletedFromStorage'] ??
  //     'Image successfully deleted from your cloud storage';
  String get inactive =>
      _localizedValues[locale.languageCode]?['inactive'] ?? 'Inactive';
  // String get locationMissing =>
  //     _localizedValues[locale.languageCode]?['locationMissing'] ??
  //     'Location Missing';
  String get logAddedComment =>
      _localizedValues[locale.languageCode]?['logAddedComment'] ??
      'Added a comment to a post';
  String get logAddedCommentToPlace =>
      _localizedValues[locale.languageCode]?['logAddedCommentToPlace'] ??
      'Added a comment';
  String get logCreatedPost =>
      _localizedValues[locale.languageCode]?['logCreatedPost'] ??
      'Created a new post';
  String get logDeletedComment =>
      _localizedValues[locale.languageCode]?['logDeletedComment'] ??
      'Deleted a comment';
  String get logDeletedReview =>
      _localizedValues[locale.languageCode]?['logDeletedReview'] ??
      'Deleted a review';
  String get logDislikedComment =>
      _localizedValues[locale.languageCode]?['logDislikedComment'] ??
      'Disliked a comment';
  String get logLikedComment =>
      _localizedValues[locale.languageCode]?['logLikedComment'] ??
      'Liked a comment';
  String get logLikedPost =>
      _localizedValues[locale.languageCode]?['logLikedPost'] ?? 'Liked a post';
  String get logLikedReview =>
      _localizedValues[locale.languageCode]?['logLikedReview'] ??
      'Liked a review';
  String get logPromotedToTopCreator =>
      _localizedValues[locale.languageCode]?['logPromotedToTopCreator'] ??
      'System automatically promoted user to Top Creator';
  String get logRemovedPostSave =>
      _localizedValues[locale.languageCode]?['logRemovedPostSave'] ??
      'Removed post from saves';
  String get logRepliedReview =>
      _localizedValues[locale.languageCode]?['logRepliedReview'] ??
      'Replied to a review';
  String get logRepliedToComment =>
      _localizedValues[locale.languageCode]?['logRepliedToComment'] ??
      'Replied to a comment';
  String logReportedContent(Object contentType, Object reason) =>
      (_localizedValues[locale.languageCode]?['logReportedContent'] ??
              'Reported {contentType}: {reason}')
          .replaceAll('{contentType}', contentType.toString())
          .replaceAll('{reason}', reason.toString());
  String get logSavedPost =>
      _localizedValues[locale.languageCode]?['logSavedPost'] ?? 'Saved a post';
  String get logSharedPlace =>
      _localizedValues[locale.languageCode]?['logSharedPlace'] ??
      'Shared a place';
  String get logSubmittedReview =>
      _localizedValues[locale.languageCode]?['logSubmittedReview'] ??
      'Submitted a new review';
  String get logUnlikedPost =>
      _localizedValues[locale.languageCode]?['logUnlikedPost'] ??
      'Unliked a post';
  String get logUpdatedComment =>
      _localizedValues[locale.languageCode]?['logUpdatedComment'] ??
      'Updated a comment';
  String get logUpdatedReview =>
      _localizedValues[locale.languageCode]?['logUpdatedReview'] ??
      'Updated place review';
  String get mustBeLoggedInToReport =>
      _localizedValues[locale.languageCode]?['mustBeLoggedInToReport'] ??
      'You must be logged in to report content.';
  // String notificationBodyPlaceLiked(Object likerName, Object placeName) =>
  //     (_localizedValues[locale.languageCode]?['notificationBodyPlaceLiked'] ??
  //             '{likerName} liked your place "{placeName}"')
  //         .replaceAll('{likerName}', likerName.toString())
  //         .replaceAll('{placeName}', placeName.toString());
  // String get notificationTitlePlaceLiked =>
  //     _localizedValues[locale.languageCode]?['notificationTitlePlaceLiked'] ??
  //     'Your Place Got Liked';
  String get notificationTopCreatorBody =>
      _localizedValues[locale.languageCode]?['notificationTopCreatorBody'] ??
      'You are now a Top Creator on the platform!';
  String get notificationTopCreatorTitle =>
      _localizedValues[locale.languageCode]?['notificationTopCreatorTitle'] ??
      'Congratulations!';
  // String get ohSnap =>
  //     _localizedValues[locale.languageCode]?['ohSnap'] ?? 'Oh Snap!';
  // String pleaseAnswerRequiredQuestion(Object question) =>
  //     (_localizedValues[locale.languageCode]?['pleaseAnswerRequiredQuestion'] ??
  //             'Please answer the required question: {question}')
  //         .replaceAll('{question}', question.toString());
  // String get pleaseEnterCategoryName =>
  //     _localizedValues[locale.languageCode]?['pleaseEnterCategoryName'] ??
  //     'Please enter a name for the new category.';
  // String get pleaseLogInToUseFeature =>
  //     _localizedValues[locale.languageCode]?['pleaseLogInToUseFeature'] ??
  //     'Please sign in or create an account to use this feature.';
  String get pleaseSelectFolder =>
      _localizedValues[locale.languageCode]?['pleaseSelectFolder'] ??
      'Please select the Folder in Order to upload the Images.';
  // String get pleaseSelectStarRating =>
  //     _localizedValues[locale.languageCode]?['pleaseSelectStarRating'] ??
  //     'Please select a star rating for your experience.';
  // String get pleaseSignInToComment =>
  //     _localizedValues[locale.languageCode]?['pleaseSignInToComment'] ??
  //     'Please sign in to comment';
  // String get pleaseSignInToLikePosts =>
  //     _localizedValues[locale.languageCode]?['pleaseSignInToLikePosts'] ??
  //     'Please sign in to like posts';
  // String get pleaseSignInToSavePosts =>
  //     _localizedValues[locale.languageCode]?['pleaseSignInToSavePosts'] ??
  //     'Please sign in to save posts';
  // String get pleaseSignInToAddReview =>
  //     _localizedValues[locale.languageCode]?['pleaseSignInToAddReview'] ??
  //     'Please sign in or create an account to add your review.';
  // String get pleaseWriteSomethingAboutYourPost =>
  //     _localizedValues[locale
  //         .languageCode]?['pleaseWriteSomethingAboutYourPost'] ??
  //     'Please write something about your Post';
  // String get publishingYourPost =>
  //     _localizedValues[locale.languageCode]?['publishingYourPost'] ??
  //     'Publishing your Post...';
  // String get ratingRequired =>
  //     _localizedValues[locale.languageCode]?['ratingRequired'] ??
  //     'Rating Required';
  // String get restricted =>
  //     _localizedValues[locale.languageCode]?['restricted'] ?? 'Restricted';
  // String get reviewDeletedSuccess =>
  //     _localizedValues[locale.languageCode]?['reviewDeletedSuccess'] ??
  //     'Review deleted successfully.';
  // String get reviewSubmittedSuccess =>
  //     _localizedValues[locale.languageCode]?['reviewSubmittedSuccess'] ??
  //     'Your review has been submitted.';
  // String get reviewUpdatedSuccess =>
  //     _localizedValues[locale.languageCode]?['reviewUpdatedSuccess'] ??
  //     'Your review has been successfully updated.';
  String get selectFolder =>
      _localizedValues[locale.languageCode]?['selectFolder'] ?? 'Select Folder';
  // String get submissionSuccess =>
  //     _localizedValues[locale.languageCode]?['submissionSuccess'] ??
  //     'Submission Success!';
  String get unableToFetchImages =>
      _localizedValues[locale.languageCode]?['unableToFetchImages'] ??
      'Unable to fetch Images, Something went wrong. Try again';
  String get uploadImages =>
      _localizedValues[locale.languageCode]?['uploadImages'] ?? 'Upload Images';
  String get uploadingImagesMessage =>
      _localizedValues[locale.languageCode]?['uploadingImagesMessage'] ??
      'Sit Tight, Your images are uploading...';
  // String get youMustBeLoggedIn =>
  //     _localizedValues[locale.languageCode]?['youMustBeLoggedIn'] ??
  //     'You must be logged in.';
  String get logLikedPlace =>
      _localizedValues[locale.languageCode]?['logLikedPlace'] ??
      'Liked a place';
  String get logUnlikedPlace =>
      _localizedValues[locale.languageCode]?['logUnlikedPlace'] ??
      'Unliked a place';
  String get logUpdatedPlace =>
      _localizedValues[locale.languageCode]?['logUpdatedPlace'] ??
      'Updated place details';
  String get logDeletedPlace =>
      _localizedValues[locale.languageCode]?['logDeletedPlace'] ??
      'Deleted a place';
  // String get noImages =>
  //     _localizedValues[locale.languageCode]?['noImages'] ?? 'No Images';
  // String get pleaseSelectAtLeastOneImage =>
  //     _localizedValues[locale.languageCode]?['pleaseSelectAtLeastOneImage'] ??
  //     'Please select at least one image.';
  // String get pleaseSelectValidCategory =>
  //     _localizedValues[locale.languageCode]?['pleaseSelectValidCategory'] ??
  //     'Please select a valid category.';
  // String get pleaseUseMapPicker =>
  //     _localizedValues[locale.languageCode]?['pleaseUseMapPicker'] ??
  //     'Please use the map picker to select a valid location with coordinates.';
  // String get creationPaused =>
  //     _localizedValues[locale.languageCode]?['creationPaused'] ??
  //     'Creation Paused';
  String get creationPausedMessage =>
      _localizedValues[locale.languageCode]?['creationPausedMessage'] ??
      'New place creation is temporarily paused by administration. Please try again later.';
  // String get restricted =>
  //     _localizedValues[locale.languageCode]?['restricted'] ?? 'Restricted';
  String get restrictedFromCreatingPlaces =>
      _localizedValues[locale.languageCode]?['restrictedFromCreatingPlaces'] ??
      'Your account is restricted from creating new places. Please contact support.';
  String get logDeletedReply =>
      _localizedValues[locale.languageCode]?['logDeletedReply'] ??
      'Deleted a reply';
  String get logLikedReply =>
      _localizedValues[locale.languageCode]?['logLikedReply'] ??
      'Liked a reply';
  String get logDislikedReply =>
      _localizedValues[locale.languageCode]?['logDislikedReply'] ??
      'Disliked a reply';
  // String get logUpdatedComment =>
  //     _localizedValues[locale.languageCode]?['logUpdatedComment'] ??
  //     'Updated a comment';
  String get logUpdatedReply =>
      _localizedValues[locale.languageCode]?['logUpdatedReply'] ??
      'Updated a reply';
  String get logUpdatedPost =>
      _localizedValues[locale.languageCode]?['logUpdatedPost'] ??
      'Updated a post';
  String get logDeletedPost =>
      _localizedValues[locale.languageCode]?['logDeletedPost'] ??
      'Deleted a post';
  String get logSharedPost =>
      _localizedValues[locale.languageCode]?['logSharedPost'] ??
      'Shared a post';
  String get logRepliedToReview =>
      _localizedValues[locale.languageCode]?['logRepliedToReview'] ??
      'Replied to a review';
  // String get creatingNewCategory =>
  //     _localizedValues[locale.languageCode]?['creatingNewCategory'] ??
  //     'Creating new category...';
  // String get categoryNameRequired =>
  //     _localizedValues[locale.languageCode]?['categoryNameRequired'] ??
  //     'Category Name Required';
  // String get pleaseEnterCategoryName =>
  //     _localizedValues[locale.languageCode]?['pleaseEnterCategoryName'] ??
  //     'Please enter a name for the new category.';
  // String get duplicateCategory =>
  //     _localizedValues[locale.languageCode]?['duplicateCategory'] ??
  //     'Duplicate Category';
  String get duplicateCategoryMessage =>
      _localizedValues[locale.languageCode]?['duplicateCategoryMessage'] ??
      'A category with this name already exists.';

  // String categoryCreatedSuccess(String name) {
  //   String message =
  //       _localizedValues[locale.languageCode]?['categoryCreatedSuccess'] ??
  //       'The new category "{name}" has been created.';
  //   return message.replaceAll('{name}', name);
  // }

  String couldNotCreateCategory(String error) {
    String message =
        _localizedValues[locale.languageCode]?['couldNotCreateCategory'] ??
        'Could not create category: {error}';
    return message.replaceAll('{error}', error);
  }

  String get youMustBeLoggedInToReport =>
      _localizedValues[locale.languageCode]?['youMustBeLoggedInToReport'] ??
      'You must be logged in to report content.';

  String get topCreatorNotificationBody =>
      _localizedValues[locale.languageCode]?['topCreatorNotificationBody'] ??
      'You are now a Top Creator! Your contributions are outstanding.';

  String get logSystemPromotedUserToTopCreator =>
      _localizedValues[locale
          .languageCode]?['logSystemPromotedUserToTopCreator'] ??
      'System automatically promoted user to Top Creator';

  String get annualPlan =>
      _localizedValues[locale.languageCode]?['annualPlan'] ?? 'Annual Plan';

  String get monthlyPlan =>
      _localizedValues[locale.languageCode]?['monthlyPlan'] ?? 'Monthly Plan';

  String get bestValue =>
      _localizedValues[locale.languageCode]?['bestValue'] ??
      'Best value for serious reviewers';

  String get perfectForTrying =>
      _localizedValues[locale.languageCode]?['perfectForTrying'] ??
      'Perfect for trying premium features';

  String get allPremiumFeatures =>
      _localizedValues[locale.languageCode]?['allPremiumFeatures'] ??
      'All premium features included';

  String get save40Percent =>
      _localizedValues[locale.languageCode]?['save40Percent'] ??
      'Save 40% compared to monthly';

  String get billedAnnually =>
      _localizedValues[locale.languageCode]?['billedAnnually'] ??
      'Billed annually';

  String get flexibleMonthlyBilling =>
      _localizedValues[locale.languageCode]?['flexibleMonthlyBilling'] ??
      'Flexible monthly billing';

  String get cancelAnytime =>
      _localizedValues[locale.languageCode]?['cancelAnytime'] ??
      'Cancel anytime';

  String get sevenDayFreeTrial =>
      _localizedValues[locale.languageCode]?['sevenDayFreeTrial'] ??
      '7-day free trial';

  String subscriptionFailed(String error) {
    String message =
        _localizedValues[locale.languageCode]?['subscriptionFailed'] ??
        'Subscription failed: {error}';
    return message.replaceAll('{error}', error);
  }

  //   String get upgradeToPremiumToUnlock =>
  //       _localizedValues[locale.languageCode]?['upgradeToPremiumToUnlock'] ??
  //       'Upgrade to Premium to unlock:';

  //   String get upgradeNow =>
  //       _localizedValues[locale.languageCode]?['upgradeNow'] ?? 'Upgrade Now';

  //   String get maybeLater =>
  //       _localizedValues[locale.languageCode]?['maybeLater'] ?? 'Maybe Later';

  //   String get premiumFeature =>
  //       _localizedValues[locale.languageCode]?['premiumFeature'] ??
  //       'Premium Feature';

  //   String get unlimitedPlaceCreation =>
  //       _localizedValues[locale.languageCode]?['unlimitedPlaceCreation'] ??
  //       'Unlimited place creation';

  //   String get advancedReviewFeatures =>
  //       _localizedValues[locale.languageCode]?['advancedReviewFeatures'] ??
  //       'Advanced review features';

  //   String get prioritySupport =>
  //       _localizedValues[locale.languageCode]?['prioritySupport'] ??
  //       'Priority support';

  //   String get adFreeExperience =>
  //       _localizedValues[locale.languageCode]?['adFreeExperience'] ??
  //       'Ad-free experience';

  //   String get relevance =>
  //       _localizedValues[locale.languageCode]?['relevance'] ?? 'Relevance';

  //   String get highestRated =>
  //       _localizedValues[locale.languageCode]?['highestRated'] ?? 'Highest Rated';

  //   String get mostReviewed =>
  //       _localizedValues[locale.languageCode]?['mostReviewed'] ?? 'Most Reviewed';

  //   String get mostLiked =>
  //       _localizedValues[locale.languageCode]?['mostLiked'] ?? 'Most Liked';

  //   String get newest =>
  //       _localizedValues[locale.languageCode]?['newest'] ?? 'Newest';

  //   String get nameAZ =>
  //       _localizedValues[locale.languageCode]?['nameAZ'] ?? 'Name (A-Z)';

  //   String get nameZA =>
  //       _localizedValues[locale.languageCode]?['nameZA'] ?? 'Name (Z-A)';

  String get followedAUser =>
      _localizedValues[locale.languageCode]?['followedAUser'] ??
      'Followed a user';

  String get unfollowedAUser =>
      _localizedValues[locale.languageCode]?['unfollowedAUser'] ??
      'Unfollowed a user';
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return [
      'en',
      'ar',
      'de',
      'es',
      'fr',
      'hi',
      'it',
      'ja',
      'ko',
      'pt',
      'ru',
      'zh',
    ].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    AppLocalizations localizations = AppLocalizations(locale);
    await localizations.load();
    return localizations;
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
