import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_my.dart';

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
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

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
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('my'),
  ];

  /// No description provided for @googleSignInDidNotFinish.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in did not finish. Please try again.'**
  String get googleSignInDidNotFinish;

  /// No description provided for @linkGoogleAccount.
  ///
  /// In en, this message translates to:
  /// **'Link Google account'**
  String get linkGoogleAccount;

  /// No description provided for @enterAccountPasswordToLinkGoogle.
  ///
  /// In en, this message translates to:
  /// **'Enter your existing account password to link Google.'**
  String get enterAccountPasswordToLinkGoogle;

  /// No description provided for @resetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get resetPassword;

  /// No description provided for @sendResetCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get sendResetCode;

  /// No description provided for @resetCode.
  ///
  /// In en, this message translates to:
  /// **'Reset code'**
  String get resetCode;

  /// No description provided for @resetCodeInstructions.
  ///
  /// In en, this message translates to:
  /// **'If an account exists, a code will be sent to this email.'**
  String get resetCodeInstructions;

  /// No description provided for @resendResetCode.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get resendResetCode;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPassword;

  /// No description provided for @confirmNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get confirmNewPassword;

  /// No description provided for @invalidResetCode.
  ///
  /// In en, this message translates to:
  /// **'The code is invalid or expired.'**
  String get invalidResetCode;

  /// No description provided for @passwordResetComplete.
  ///
  /// In en, this message translates to:
  /// **'Your password has been reset.'**
  String get passwordResetComplete;

  /// No description provided for @resetCodeSixDigits.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code.'**
  String get resetCodeSixDigits;

  /// No description provided for @useAShorterPassword.
  ///
  /// In en, this message translates to:
  /// **'Use a shorter password.'**
  String get useAShorterPassword;

  /// No description provided for @changeResetEmail.
  ///
  /// In en, this message translates to:
  /// **'Change email'**
  String get changeResetEmail;

  /// No description provided for @resetEmailPrompt.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address to receive a reset code.'**
  String get resetEmailPrompt;

  /// No description provided for @checkYourEmail.
  ///
  /// In en, this message translates to:
  /// **'Check your email'**
  String get checkYourEmail;

  /// No description provided for @setNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Set new password'**
  String get setNewPassword;

  /// No description provided for @backToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get backToSignIn;

  /// No description provided for @aboutDsf.
  ///
  /// In en, this message translates to:
  /// **'ABOUT DSF'**
  String get aboutDsf;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'ACCOUNT'**
  String get account;

  /// No description provided for @academicYear.
  ///
  /// In en, this message translates to:
  /// **'Academic year'**
  String get academicYear;

  /// No description provided for @alreadyAMember.
  ///
  /// In en, this message translates to:
  /// **'Already a member?'**
  String get alreadyAMember;

  /// No description provided for @accountEmail.
  ///
  /// In en, this message translates to:
  /// **'Account email'**
  String get accountEmail;

  /// No description provided for @accountInformationIsIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Account information is incomplete.'**
  String get accountInformationIsIncomplete;

  /// No description provided for @activeActivitiesWillAppearHere.
  ///
  /// In en, this message translates to:
  /// **'Active activities will appear here.'**
  String get activeActivitiesWillAppearHere;

  /// No description provided for @activities.
  ///
  /// In en, this message translates to:
  /// **'Activities'**
  String get activities;

  /// No description provided for @activity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get activity;

  /// No description provided for @activityNotFound.
  ///
  /// In en, this message translates to:
  /// **'Activity not found'**
  String get activityNotFound;

  /// No description provided for @addAnother.
  ///
  /// In en, this message translates to:
  /// **'Add another'**
  String get addAnother;

  /// No description provided for @addAvailableItemsBeforeCheckout.
  ///
  /// In en, this message translates to:
  /// **'Add available items before checkout.'**
  String get addAvailableItemsBeforeCheckout;

  /// No description provided for @addToCart.
  ///
  /// In en, this message translates to:
  /// **'Add to Cart'**
  String get addToCart;

  /// No description provided for @addedToYourCart.
  ///
  /// In en, this message translates to:
  /// **'Added to your cart.'**
  String get addedToYourCart;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @all6fa41.
  ///
  /// In en, this message translates to:
  /// **'All ›'**
  String get all6fa41;

  /// No description provided for @alreadyHaveAnAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get alreadyHaveAnAccount;

  /// No description provided for @announcement.
  ///
  /// In en, this message translates to:
  /// **'Announcement'**
  String get announcement;

  /// No description provided for @announcementNotFound.
  ///
  /// In en, this message translates to:
  /// **'Announcement not found'**
  String get announcementNotFound;

  /// No description provided for @announcements.
  ///
  /// In en, this message translates to:
  /// **'Announcements'**
  String get announcements;

  /// No description provided for @audioUnavailablePleaseTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Audio unavailable. Please try again.'**
  String get audioUnavailablePleaseTryAgain;

  /// No description provided for @availabilityChangedReduceQuantityOrRemove.
  ///
  /// In en, this message translates to:
  /// **'Availability changed. Reduce quantity or remove item.'**
  String get availabilityChangedReduceQuantityOrRemove;

  /// No description provided for @availableItemsWillAppearHere.
  ///
  /// In en, this message translates to:
  /// **'Available items will appear here.'**
  String get availableItemsWillAppearHere;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @backToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to Home'**
  String get backToHome;

  /// No description provided for @book.
  ///
  /// In en, this message translates to:
  /// **'Book'**
  String get book;

  /// No description provided for @browseShop.
  ///
  /// In en, this message translates to:
  /// **'Browse Shop'**
  String get browseShop;

  /// No description provided for @browseTheShopAndAddAvailable.
  ///
  /// In en, this message translates to:
  /// **'Browse the shop and add available items to your cart.'**
  String get browseTheShopAndAddAvailable;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @cancelOrder.
  ///
  /// In en, this message translates to:
  /// **'Cancel Order'**
  String get cancelOrder;

  /// No description provided for @cancelOrder325be.
  ///
  /// In en, this message translates to:
  /// **'Cancel order?'**
  String get cancelOrder325be;

  /// No description provided for @cart.
  ///
  /// In en, this message translates to:
  /// **'Cart'**
  String get cart;

  /// No description provided for @certificateLinkUnavailableRefreshIt.
  ///
  /// In en, this message translates to:
  /// **'Certificate link unavailable. Refresh it.'**
  String get certificateLinkUnavailableRefreshIt;

  /// No description provided for @certificateSavedToPhotos.
  ///
  /// In en, this message translates to:
  /// **'Certificate saved to photos.'**
  String get certificateSavedToPhotos;

  /// No description provided for @changeImage.
  ///
  /// In en, this message translates to:
  /// **'Change image'**
  String get changeImage;

  /// No description provided for @changeSlipImage.
  ///
  /// In en, this message translates to:
  /// **'Change slip image'**
  String get changeSlipImage;

  /// No description provided for @characterLimitExceeded.
  ///
  /// In en, this message translates to:
  /// **'Character limit exceeded.'**
  String get characterLimitExceeded;

  /// No description provided for @checkTheHighlightedInformation.
  ///
  /// In en, this message translates to:
  /// **'Check the highlighted information.'**
  String get checkTheHighlightedInformation;

  /// No description provided for @checkTheInformation.
  ///
  /// In en, this message translates to:
  /// **'Check the information.'**
  String get checkTheInformation;

  /// No description provided for @checkThisInformation.
  ///
  /// In en, this message translates to:
  /// **'Check this information.'**
  String get checkThisInformation;

  /// No description provided for @checkYourInternetConnectionAndTry.
  ///
  /// In en, this message translates to:
  /// **'Check your internet connection and try again.'**
  String get checkYourInternetConnectionAndTry;

  /// No description provided for @checkout.
  ///
  /// In en, this message translates to:
  /// **'Checkout'**
  String get checkout;

  /// No description provided for @chooseAJpgOrPngImage.
  ///
  /// In en, this message translates to:
  /// **'Choose a JPG or PNG image under 5 MB.'**
  String get chooseAJpgOrPngImage;

  /// No description provided for @chooseAJpgPngOrWebp.
  ///
  /// In en, this message translates to:
  /// **'Choose a JPG, PNG or WebP image.'**
  String get chooseAJpgPngOrWebp;

  /// No description provided for @chooseAPaymentSlipImageFirst.
  ///
  /// In en, this message translates to:
  /// **'Choose a payment slip image first.'**
  String get chooseAPaymentSlipImageFirst;

  /// No description provided for @chooseASignatureImage.
  ///
  /// In en, this message translates to:
  /// **'Choose a signature image.'**
  String get chooseASignatureImage;

  /// No description provided for @chooseAnotherImage.
  ///
  /// In en, this message translates to:
  /// **'Choose another image'**
  String get chooseAnotherImage;

  /// No description provided for @chooseImage.
  ///
  /// In en, this message translates to:
  /// **'Choose image'**
  String get chooseImage;

  /// No description provided for @chooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose language'**
  String get chooseLanguage;

  /// No description provided for @choosePaymentSlip.
  ///
  /// In en, this message translates to:
  /// **'Choose payment slip'**
  String get choosePaymentSlip;

  /// No description provided for @classCount.
  ///
  /// In en, this message translates to:
  /// **'Class count'**
  String get classCount;

  /// No description provided for @classList.
  ///
  /// In en, this message translates to:
  /// **'Class list'**
  String get classList;

  /// No description provided for @className.
  ///
  /// In en, this message translates to:
  /// **'Class name'**
  String get className;

  /// No description provided for @clearCart.
  ///
  /// In en, this message translates to:
  /// **'Clear Cart'**
  String get clearCart;

  /// No description provided for @clearCartd1eb8.
  ///
  /// In en, this message translates to:
  /// **'Clear cart?'**
  String get clearCartd1eb8;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilters;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPassword;

  /// No description provided for @connectionExpiredPleaseTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Connection expired. Please try again.'**
  String get connectionExpiredPleaseTryAgain;

  /// No description provided for @contactAndLocation.
  ///
  /// In en, this message translates to:
  /// **'Contact and location'**
  String get contactAndLocation;

  /// No description provided for @contentIsUnavailableRightNowPlease.
  ///
  /// In en, this message translates to:
  /// **'Content is unavailable right now. Please try again.'**
  String get contentIsUnavailableRightNowPlease;

  /// No description provided for @continueShopping.
  ///
  /// In en, this message translates to:
  /// **'Continue Shopping'**
  String get continueShopping;

  /// No description provided for @continueFilling.
  ///
  /// In en, this message translates to:
  /// **'Continue filling'**
  String get continueFilling;

  /// No description provided for @continueToCheckout.
  ///
  /// In en, this message translates to:
  /// **'Continue to Checkout'**
  String get continueToCheckout;

  /// No description provided for @continueWithApple.
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get continueWithApple;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @copyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get copyLink;

  /// No description provided for @copyNumber.
  ///
  /// In en, this message translates to:
  /// **'Copy number'**
  String get copyNumber;

  /// No description provided for @couldNotConfirmDonation.
  ///
  /// In en, this message translates to:
  /// **'Could not confirm donation.'**
  String get couldNotConfirmDonation;

  /// No description provided for @couldNotConfirmTheSavePlease.
  ///
  /// In en, this message translates to:
  /// **'Could not confirm the save. Please try again.'**
  String get couldNotConfirmTheSavePlease;

  /// No description provided for @couldNotConfirmTheSaveRetry.
  ///
  /// In en, this message translates to:
  /// **'Could not confirm the save. Retry and check the result.'**
  String get couldNotConfirmTheSaveRetry;

  /// No description provided for @couldNotCopyLink.
  ///
  /// In en, this message translates to:
  /// **'Could not copy link.'**
  String get couldNotCopyLink;

  /// No description provided for @couldNotCopy.
  ///
  /// In en, this message translates to:
  /// **'Could not copy.'**
  String get couldNotCopy;

  /// No description provided for @couldNotLoadNotifications.
  ///
  /// In en, this message translates to:
  /// **'Could not load notifications.'**
  String get couldNotLoadNotifications;

  /// No description provided for @couldNotMarkAsRead.
  ///
  /// In en, this message translates to:
  /// **'Could not mark as read.'**
  String get couldNotMarkAsRead;

  /// No description provided for @contactUs.
  ///
  /// In en, this message translates to:
  /// **'Contact Us'**
  String get contactUs;

  /// No description provided for @contactCallUs.
  ///
  /// In en, this message translates to:
  /// **'Call us'**
  String get contactCallUs;

  /// No description provided for @contactEmailUs.
  ///
  /// In en, this message translates to:
  /// **'Email us'**
  String get contactEmailUs;

  /// No description provided for @contactVisitOffice.
  ///
  /// In en, this message translates to:
  /// **'Visit our head office'**
  String get contactVisitOffice;

  /// No description provided for @contactCopyPhone.
  ///
  /// In en, this message translates to:
  /// **'Copy phone number'**
  String get contactCopyPhone;

  /// No description provided for @contactCopyEmail.
  ///
  /// In en, this message translates to:
  /// **'Copy email address'**
  String get contactCopyEmail;

  /// No description provided for @contactCopyAddress.
  ///
  /// In en, this message translates to:
  /// **'Copy address'**
  String get contactCopyAddress;

  /// No description provided for @contactDirections.
  ///
  /// In en, this message translates to:
  /// **'Get directions'**
  String get contactDirections;

  /// No description provided for @contactMap.
  ///
  /// In en, this message translates to:
  /// **'Find our office'**
  String get contactMap;

  /// No description provided for @contactFollow.
  ///
  /// In en, this message translates to:
  /// **'Follow us'**
  String get contactFollow;

  /// No description provided for @contactCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get contactCopied;

  /// No description provided for @officeMonastery.
  ///
  /// In en, this message translates to:
  /// **'Sassana Marn Aung Monastery'**
  String get officeMonastery;

  /// No description provided for @officeCompound.
  ///
  /// In en, this message translates to:
  /// **'Eain Taw Yar Pagoda Compound'**
  String get officeCompound;

  /// No description provided for @officeStreet.
  ///
  /// In en, this message translates to:
  /// **'Myo Ma Kyaung Street, Dagon Township'**
  String get officeStreet;

  /// No description provided for @officeCity.
  ///
  /// In en, this message translates to:
  /// **'Yangon, Myanmar'**
  String get officeCity;

  /// No description provided for @couldNotOpenLink.
  ///
  /// In en, this message translates to:
  /// **'Could not open link.'**
  String get couldNotOpenLink;

  /// No description provided for @couldNotSaveTheCertificatePlease.
  ///
  /// In en, this message translates to:
  /// **'Could not save the certificate. Please try again.'**
  String get couldNotSaveTheCertificatePlease;

  /// No description provided for @couldNotSelectImagePleaseTry.
  ///
  /// In en, this message translates to:
  /// **'Could not select image. Please try again.'**
  String get couldNotSelectImagePleaseTry;

  /// No description provided for @couldNotSubmitPleaseTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Could not submit. Please try again.'**
  String get couldNotSubmitPleaseTryAgain;

  /// No description provided for @course.
  ///
  /// In en, this message translates to:
  /// **'Course'**
  String get course;

  /// No description provided for @courseNotFound.
  ///
  /// In en, this message translates to:
  /// **'Course not found'**
  String get courseNotFound;

  /// No description provided for @coursesUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Courses unavailable'**
  String get coursesUnavailable;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccount;

  /// No description provided for @createAPassword.
  ///
  /// In en, this message translates to:
  /// **'Create a password'**
  String get createAPassword;

  /// No description provided for @currentlyUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Currently unavailable'**
  String get currentlyUnavailable;

  /// No description provided for @deliveryDetails.
  ///
  /// In en, this message translates to:
  /// **'DELIVERY DETAILS'**
  String get deliveryDetails;

  /// No description provided for @dsfHomeHeroImage.
  ///
  /// In en, this message translates to:
  /// **'DSF Home hero image'**
  String get dsfHomeHeroImage;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @decreaseQuantity.
  ///
  /// In en, this message translates to:
  /// **'Decrease quantity'**
  String get decreaseQuantity;

  /// No description provided for @deliveryAddress.
  ///
  /// In en, this message translates to:
  /// **'Delivery Address'**
  String get deliveryAddress;

  /// No description provided for @deliveryName.
  ///
  /// In en, this message translates to:
  /// **'Delivery Name'**
  String get deliveryName;

  /// No description provided for @dhammaSchool.
  ///
  /// In en, this message translates to:
  /// **'Dhamma School'**
  String get dhammaSchool;

  /// No description provided for @dhammaSchoolFoundation.
  ///
  /// In en, this message translates to:
  /// **'Dhamma School Foundation'**
  String get dhammaSchoolFoundation;

  /// No description provided for @dhammaSchoolFoundationLogo.
  ///
  /// In en, this message translates to:
  /// **'Dhamma School Foundation logo'**
  String get dhammaSchoolFoundationLogo;

  /// No description provided for @dhammaSchoolSongs.
  ///
  /// In en, this message translates to:
  /// **'Dhamma School Songs'**
  String get dhammaSchoolSongs;

  /// No description provided for @dhammaKnowledge.
  ///
  /// In en, this message translates to:
  /// **'Dhamma knowledge'**
  String get dhammaKnowledge;

  /// No description provided for @donTHaveAnAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get donTHaveAnAccount;

  /// No description provided for @donate.
  ///
  /// In en, this message translates to:
  /// **'Donate'**
  String get donate;

  /// No description provided for @donationAmountMmk.
  ///
  /// In en, this message translates to:
  /// **'Donation amount (MMK)'**
  String get donationAmountMmk;

  /// No description provided for @donationApproved.
  ///
  /// In en, this message translates to:
  /// **'Donation approved'**
  String get donationApproved;

  /// No description provided for @donationCertificate.
  ///
  /// In en, this message translates to:
  /// **'Donation certificate'**
  String get donationCertificate;

  /// No description provided for @donationDetails.
  ///
  /// In en, this message translates to:
  /// **'Donation details'**
  String get donationDetails;

  /// No description provided for @donationReference.
  ///
  /// In en, this message translates to:
  /// **'Donation reference'**
  String get donationReference;

  /// No description provided for @donationRejected.
  ///
  /// In en, this message translates to:
  /// **'Donation rejected'**
  String get donationRejected;

  /// No description provided for @donationSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Donation submitted'**
  String get donationSubmitted;

  /// No description provided for @donationSubmittedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Donation submitted successfully.'**
  String get donationSubmittedSuccessfully;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @donorName.
  ///
  /// In en, this message translates to:
  /// **'Donor name'**
  String get donorName;

  /// No description provided for @download.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get download;

  /// No description provided for @downloadPdf.
  ///
  /// In en, this message translates to:
  /// **'Download PDF'**
  String get downloadPdf;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @emailAddress.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get emailAddress;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @enterAValidEmailAddress.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get enterAValidEmailAddress;

  /// No description provided for @enterAValidQuantity.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid quantity.'**
  String get enterAValidQuantity;

  /// No description provided for @enterYourEmailAddress.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address'**
  String get enterYourEmailAddress;

  /// No description provided for @enterYourFullName.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name'**
  String get enterYourFullName;

  /// No description provided for @enterYourPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get enterYourPassword;

  /// No description provided for @enterZeroOrAPositiveNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter zero or a positive number.'**
  String get enterZeroOrAPositiveNumber;

  /// No description provided for @expectedJpeg.
  ///
  /// In en, this message translates to:
  /// **'Expected JPEG'**
  String get expectedJpeg;

  /// No description provided for @expectedAnSvgDocument.
  ///
  /// In en, this message translates to:
  /// **'Expected an SVG document'**
  String get expectedAnSvgDocument;

  /// No description provided for @femaleCount.
  ///
  /// In en, this message translates to:
  /// **'Female count'**
  String get femaleCount;

  /// No description provided for @footerhead1.
  ///
  /// In en, this message translates to:
  /// **'FooterHead1'**
  String get footerhead1;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPassword;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get getStarted;

  /// No description provided for @landingOrganizationName.
  ///
  /// In en, this message translates to:
  /// **'Dhamma School Foundation (Baho)'**
  String get landingOrganizationName;

  /// No description provided for @goToShop.
  ///
  /// In en, this message translates to:
  /// **'Go to Shop'**
  String get goToShop;

  /// No description provided for @grade1BuddhistStudies.
  ///
  /// In en, this message translates to:
  /// **'Grade 1 Buddhist Studies'**
  String get grade1BuddhistStudies;

  /// No description provided for @grade2BuddhistStudies.
  ///
  /// In en, this message translates to:
  /// **'Grade 2 Buddhist Studies'**
  String get grade2BuddhistStudies;

  /// No description provided for @guestAccount.
  ///
  /// In en, this message translates to:
  /// **'Guest account'**
  String get guestAccount;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @high.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get high;

  /// No description provided for @highSchool.
  ///
  /// In en, this message translates to:
  /// **'High School'**
  String get highSchool;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @info.
  ///
  /// In en, this message translates to:
  /// **'INFO'**
  String get info;

  /// No description provided for @items.
  ///
  /// In en, this message translates to:
  /// **'ITEMS'**
  String get items;

  /// No description provided for @image.
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get image;

  /// No description provided for @zoomImage.
  ///
  /// In en, this message translates to:
  /// **'Zoom image'**
  String get zoomImage;

  /// No description provided for @imageMustNotExceed5Mb.
  ///
  /// In en, this message translates to:
  /// **'Image must not exceed 5 MB.'**
  String get imageMustNotExceed5Mb;

  /// No description provided for @imageUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Image unavailable'**
  String get imageUnavailable;

  /// No description provided for @increaseQuantity.
  ///
  /// In en, this message translates to:
  /// **'Increase quantity'**
  String get increaseQuantity;

  /// No description provided for @introduction.
  ///
  /// In en, this message translates to:
  /// **'Introduction'**
  String get introduction;

  /// No description provided for @invalidJpeg.
  ///
  /// In en, this message translates to:
  /// **'Invalid JPEG'**
  String get invalidJpeg;

  /// No description provided for @invalidLinkRefreshTheNotification.
  ///
  /// In en, this message translates to:
  /// **'Invalid link. Refresh the notification.'**
  String get invalidLinkRefreshTheNotification;

  /// No description provided for @itemDetail.
  ///
  /// In en, this message translates to:
  /// **'Item Detail'**
  String get itemDetail;

  /// No description provided for @joinDhammaSchoolFoundation.
  ///
  /// In en, this message translates to:
  /// **'Join Dhamma School Foundation'**
  String get joinDhammaSchoolFoundation;

  /// No description provided for @keepCart.
  ///
  /// In en, this message translates to:
  /// **'Keep Cart'**
  String get keepCart;

  /// No description provided for @keepOrder.
  ///
  /// In en, this message translates to:
  /// **'Keep Order'**
  String get keepOrder;

  /// No description provided for @learn.
  ///
  /// In en, this message translates to:
  /// **'LEARN'**
  String get learn;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @discardAndLeave.
  ///
  /// In en, this message translates to:
  /// **'Discard and leave'**
  String get discardAndLeave;

  /// No description provided for @enterValidPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid phone number.'**
  String get enterValidPhoneNumber;

  /// No description provided for @enterPositiveWholeAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter a positive whole amount.'**
  String get enterPositiveWholeAmount;

  /// No description provided for @selectPaymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Select a payment method.'**
  String get selectPaymentMethod;

  /// No description provided for @uploadPaymentSlip.
  ///
  /// In en, this message translates to:
  /// **'UPLOAD PAYMENT SLIP'**
  String get uploadPaymentSlip;

  /// No description provided for @emailAlreadyRegistered.
  ///
  /// In en, this message translates to:
  /// **'This email is already registered.'**
  String get emailAlreadyRegistered;

  /// No description provided for @checkOrdersBeforeSubmittingAgain.
  ///
  /// In en, this message translates to:
  /// **'Check Orders before submitting again.'**
  String get checkOrdersBeforeSubmittingAgain;

  /// No description provided for @leaveRegistration.
  ///
  /// In en, this message translates to:
  /// **'Leave registration?'**
  String get leaveRegistration;

  /// No description provided for @lesson.
  ///
  /// In en, this message translates to:
  /// **'Lesson'**
  String get lesson;

  /// No description provided for @lessonNotFound.
  ///
  /// In en, this message translates to:
  /// **'Lesson not found'**
  String get lessonNotFound;

  /// No description provided for @lessons.
  ///
  /// In en, this message translates to:
  /// **'Lessons'**
  String get lessons;

  /// No description provided for @listenToGradeRecordings.
  ///
  /// In en, this message translates to:
  /// **'Listen to grade recordings'**
  String get listenToGradeRecordings;

  /// No description provided for @loadMore.
  ///
  /// In en, this message translates to:
  /// **'Load More'**
  String get loadMore;

  /// No description provided for @loadMoree7101.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get loadMoree7101;

  /// No description provided for @loadOlderNotifications.
  ///
  /// In en, this message translates to:
  /// **'Load older notifications'**
  String get loadOlderNotifications;

  /// No description provided for @logOut.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logOut;

  /// No description provided for @magazinesJournals.
  ///
  /// In en, this message translates to:
  /// **'Magazines & Journals'**
  String get magazinesJournals;

  /// No description provided for @maleCount.
  ///
  /// In en, this message translates to:
  /// **'Male count'**
  String get maleCount;

  /// No description provided for @media.
  ///
  /// In en, this message translates to:
  /// **'Media'**
  String get media;

  /// No description provided for @mediaUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Media unavailable'**
  String get mediaUnavailable;

  /// No description provided for @middle.
  ///
  /// In en, this message translates to:
  /// **'Middle'**
  String get middle;

  /// No description provided for @middleSchool.
  ///
  /// In en, this message translates to:
  /// **'Middle School'**
  String get middleSchool;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @myanmar.
  ///
  /// In en, this message translates to:
  /// **'Myanmar'**
  String get myanmar;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @news.
  ///
  /// In en, this message translates to:
  /// **'News'**
  String get news;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @nextMedia.
  ///
  /// In en, this message translates to:
  /// **'Next media'**
  String get nextMedia;

  /// No description provided for @nextStep.
  ///
  /// In en, this message translates to:
  /// **'Next step'**
  String get nextStep;

  /// No description provided for @noDhammaSchoolSongsYet.
  ///
  /// In en, this message translates to:
  /// **'No Dhamma School songs yet.'**
  String get noDhammaSchoolSongsYet;

  /// No description provided for @noActivities.
  ///
  /// In en, this message translates to:
  /// **'No activities'**
  String get noActivities;

  /// No description provided for @noActivitiesAreAvailable.
  ///
  /// In en, this message translates to:
  /// **'No activities are available.'**
  String get noActivitiesAreAvailable;

  /// No description provided for @noAnnouncements.
  ///
  /// In en, this message translates to:
  /// **'No announcements'**
  String get noAnnouncements;

  /// No description provided for @noAnnouncementsAreAvailable.
  ///
  /// In en, this message translates to:
  /// **'No announcements are available.'**
  String get noAnnouncementsAreAvailable;

  /// No description provided for @noContentYet.
  ///
  /// In en, this message translates to:
  /// **'No content yet'**
  String get noContentYet;

  /// No description provided for @noCoursesYet.
  ///
  /// In en, this message translates to:
  /// **'No courses yet'**
  String get noCoursesYet;

  /// No description provided for @noEntriesInThisSectionSo.
  ///
  /// In en, this message translates to:
  /// **'No entries in this section so far.'**
  String get noEntriesInThisSectionSo;

  /// No description provided for @noGradesYet.
  ///
  /// In en, this message translates to:
  /// **'No grades yet.'**
  String get noGradesYet;

  /// No description provided for @noLessonsYet.
  ///
  /// In en, this message translates to:
  /// **'No lessons yet'**
  String get noLessonsYet;

  /// No description provided for @noNotificationsYet.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet.'**
  String get noNotificationsYet;

  /// No description provided for @noOrdersYet.
  ///
  /// In en, this message translates to:
  /// **'No orders yet'**
  String get noOrdersYet;

  /// No description provided for @newOrderIndicator.
  ///
  /// In en, this message translates to:
  /// **'+1 order'**
  String get newOrderIndicator;

  /// No description provided for @noPaymentMethods.
  ///
  /// In en, this message translates to:
  /// **'No payment methods'**
  String get noPaymentMethods;

  /// No description provided for @noPaymentMethodsYet.
  ///
  /// In en, this message translates to:
  /// **'No payment methods yet.'**
  String get noPaymentMethodsYet;

  /// No description provided for @noPlayableVideosFound.
  ///
  /// In en, this message translates to:
  /// **'No playable videos found.'**
  String get noPlayableVideosFound;

  /// No description provided for @noProductsFound.
  ///
  /// In en, this message translates to:
  /// **'No products found'**
  String get noProductsFound;

  /// No description provided for @noPublicationsYet.
  ///
  /// In en, this message translates to:
  /// **'No publications yet.'**
  String get noPublicationsYet;

  /// No description provided for @noSongsYet.
  ///
  /// In en, this message translates to:
  /// **'No songs yet.'**
  String get noSongsYet;

  /// No description provided for @note.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get note;

  /// No description provided for @noteOptional.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get noteOptional;

  /// No description provided for @notificationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Notification unavailable.'**
  String get notificationUnavailable;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @numberCopied.
  ///
  /// In en, this message translates to:
  /// **'Number copied.'**
  String get numberCopied;

  /// No description provided for @orderSummary.
  ///
  /// In en, this message translates to:
  /// **'ORDER SUMMARY'**
  String get orderSummary;

  /// No description provided for @openCart.
  ///
  /// In en, this message translates to:
  /// **'Open Cart'**
  String get openCart;

  /// No description provided for @openMorePage.
  ///
  /// In en, this message translates to:
  /// **'Open More page'**
  String get openMorePage;

  /// No description provided for @openOrder.
  ///
  /// In en, this message translates to:
  /// **'Open Order'**
  String get openOrder;

  /// No description provided for @optional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optional;

  /// No description provided for @orderDetail.
  ///
  /// In en, this message translates to:
  /// **'Order Detail'**
  String get orderDetail;

  /// No description provided for @orderStatus.
  ///
  /// In en, this message translates to:
  /// **'Order Status'**
  String get orderStatus;

  /// No description provided for @orderCancelled.
  ///
  /// In en, this message translates to:
  /// **'Order cancelled.'**
  String get orderCancelled;

  /// No description provided for @orders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get orders;

  /// No description provided for @other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get other;

  /// No description provided for @paymentInstructions.
  ///
  /// In en, this message translates to:
  /// **'PAYMENT INSTRUCTIONS'**
  String get paymentInstructions;

  /// No description provided for @pdfReader.
  ///
  /// In en, this message translates to:
  /// **'PDF reader'**
  String get pdfReader;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDoNotMatch;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @paymentApproved.
  ///
  /// In en, this message translates to:
  /// **'Payment Approved'**
  String get paymentApproved;

  /// No description provided for @paymentRejected.
  ///
  /// In en, this message translates to:
  /// **'Payment Rejected'**
  String get paymentRejected;

  /// No description provided for @paymentSlip.
  ///
  /// In en, this message translates to:
  /// **'Payment Slip'**
  String get paymentSlip;

  /// No description provided for @paymentSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Payment Submitted'**
  String get paymentSubmitted;

  /// No description provided for @paymentAccountsAreNotAvailableRight.
  ///
  /// In en, this message translates to:
  /// **'Payment accounts are not available right now.'**
  String get paymentAccountsAreNotAvailableRight;

  /// No description provided for @paymentApprovedReference.
  ///
  /// In en, this message translates to:
  /// **'Payment approved. Reference #'**
  String get paymentApprovedReference;

  /// No description provided for @paymentIsBeingReviewed.
  ///
  /// In en, this message translates to:
  /// **'Payment is being reviewed.'**
  String get paymentIsBeingReviewed;

  /// No description provided for @paymentMethodUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Payment method unavailable.'**
  String get paymentMethodUnavailable;

  /// No description provided for @paymentMethods.
  ///
  /// In en, this message translates to:
  /// **'Payment methods'**
  String get paymentMethods;

  /// No description provided for @paymentRejectedea110.
  ///
  /// In en, this message translates to:
  /// **'Payment rejected'**
  String get paymentRejectedea110;

  /// No description provided for @paymentRejectedReference.
  ///
  /// In en, this message translates to:
  /// **'Payment rejected. Reference #'**
  String get paymentRejectedReference;

  /// No description provided for @paymentSlipJpgOrPngUp.
  ///
  /// In en, this message translates to:
  /// **'Payment slip · JPG or PNG, up to 5 MB'**
  String get paymentSlipJpgOrPngUp;

  /// No description provided for @paymentUnderReviewReference.
  ///
  /// In en, this message translates to:
  /// **'Payment under review. Reference #'**
  String get paymentUnderReviewReference;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phoneNumber;

  /// No description provided for @phoneNumberbb619.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get phoneNumberbb619;

  /// No description provided for @phoneNumberOptional.
  ///
  /// In en, this message translates to:
  /// **'Phone number (optional)'**
  String get phoneNumberOptional;

  /// No description provided for @photoPermissionIsRequiredToSave.
  ///
  /// In en, this message translates to:
  /// **'Photo permission is required to save.'**
  String get photoPermissionIsRequiredToSave;

  /// No description provided for @pleaseReviewYourPaymentSlipAnd.
  ///
  /// In en, this message translates to:
  /// **'Please review your payment slip and submit a replacement.'**
  String get pleaseReviewYourPaymentSlipAnd;

  /// No description provided for @pleaseSignInAgainToContinue.
  ///
  /// In en, this message translates to:
  /// **'Please sign in again to continue.'**
  String get pleaseSignInAgainToContinue;

  /// No description provided for @position.
  ///
  /// In en, this message translates to:
  /// **'Position'**
  String get position;

  /// No description provided for @previous.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previous;

  /// No description provided for @previousMedia.
  ///
  /// In en, this message translates to:
  /// **'Previous media'**
  String get previousMedia;

  /// No description provided for @primary.
  ///
  /// In en, this message translates to:
  /// **'Primary'**
  String get primary;

  /// No description provided for @primarySchool.
  ///
  /// In en, this message translates to:
  /// **'Primary School'**
  String get primarySchool;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @publishedAnnouncementsWillAppearHere.
  ///
  /// In en, this message translates to:
  /// **'Published announcements will appear here.'**
  String get publishedAnnouncementsWillAppearHere;

  /// No description provided for @publishedJournals.
  ///
  /// In en, this message translates to:
  /// **'Published journals'**
  String get publishedJournals;

  /// No description provided for @publishedMagazines.
  ///
  /// In en, this message translates to:
  /// **'Published magazines'**
  String get publishedMagazines;

  /// No description provided for @quantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantity;

  /// No description provided for @reEnterYourPassword.
  ///
  /// In en, this message translates to:
  /// **'Re-enter your password'**
  String get reEnterYourPassword;

  /// No description provided for @read.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get read;

  /// No description provided for @readPublishedIssues.
  ///
  /// In en, this message translates to:
  /// **'Read published issues'**
  String get readPublishedIssues;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @refreshCertificateLink.
  ///
  /// In en, this message translates to:
  /// **'Refresh certificate link'**
  String get refreshCertificateLink;

  /// No description provided for @refreshTheCertificateLink.
  ///
  /// In en, this message translates to:
  /// **'Refresh the certificate link.'**
  String get refreshTheCertificateLink;

  /// No description provided for @register.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get register;

  /// No description provided for @registerNow.
  ///
  /// In en, this message translates to:
  /// **'Register now'**
  String get registerNow;

  /// No description provided for @accountReadyAndSignedIn.
  ///
  /// In en, this message translates to:
  /// **'Your account is ready and you’re signed in.'**
  String get accountReadyAndSignedIn;

  /// No description provided for @youAreSignedIn.
  ///
  /// In en, this message translates to:
  /// **'You’re signed in.'**
  String get youAreSignedIn;

  /// No description provided for @youAreSignedOut.
  ///
  /// In en, this message translates to:
  /// **'You’re signed out.'**
  String get youAreSignedOut;

  /// No description provided for @orderPlacedSubmitPaymentSlip.
  ///
  /// In en, this message translates to:
  /// **'Order placed. Submit your payment slip to continue.'**
  String get orderPlacedSubmitPaymentSlip;

  /// No description provided for @registrationSuccessful.
  ///
  /// In en, this message translates to:
  /// **'Registration successful.'**
  String get registrationSuccessful;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @removeClass.
  ///
  /// In en, this message translates to:
  /// **'Remove class {p0}'**
  String removeClass(String p0);

  /// No description provided for @remove2f1cc.
  ///
  /// In en, this message translates to:
  /// **'Remove {p0}'**
  String remove2f1cc(String p0);

  /// No description provided for @representativeInformation.
  ///
  /// In en, this message translates to:
  /// **'Representative information'**
  String get representativeInformation;

  /// No description provided for @requestConflictCheckNotifications.
  ///
  /// In en, this message translates to:
  /// **'Request conflict. Check notifications.'**
  String get requestConflictCheckNotifications;

  /// No description provided for @msgRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get msgRequired;

  /// No description provided for @resubmitPaymentSlip.
  ///
  /// In en, this message translates to:
  /// **'Resubmit Payment Slip'**
  String get resubmitPaymentSlip;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @retryLoadingProfile.
  ///
  /// In en, this message translates to:
  /// **'Retry loading profile'**
  String get retryLoadingProfile;

  /// No description provided for @retryOriginalRequest.
  ///
  /// In en, this message translates to:
  /// **'Retry original request'**
  String get retryOriginalRequest;

  /// No description provided for @returnToOrders.
  ///
  /// In en, this message translates to:
  /// **'Return to Orders'**
  String get returnToOrders;

  /// No description provided for @returnToList.
  ///
  /// In en, this message translates to:
  /// **'Return to list'**
  String get returnToList;

  /// No description provided for @reviewAgain.
  ///
  /// In en, this message translates to:
  /// **'Review again'**
  String get reviewAgain;

  /// No description provided for @selectPaymentAccount.
  ///
  /// In en, this message translates to:
  /// **'SELECT PAYMENT ACCOUNT'**
  String get selectPaymentAccount;

  /// No description provided for @shop.
  ///
  /// In en, this message translates to:
  /// **'SHOP'**
  String get shop;

  /// No description provided for @saveNotConfirmedRetryAndCheck.
  ///
  /// In en, this message translates to:
  /// **'Save not confirmed. Retry and check the result.'**
  String get saveNotConfirmedRetryAndCheck;

  /// No description provided for @schoolRegister.
  ///
  /// In en, this message translates to:
  /// **'School Register'**
  String get schoolRegister;

  /// No description provided for @schoolAddress.
  ///
  /// In en, this message translates to:
  /// **'School address'**
  String get schoolAddress;

  /// No description provided for @schoolInformation.
  ///
  /// In en, this message translates to:
  /// **'School information'**
  String get schoolInformation;

  /// No description provided for @schoolName.
  ///
  /// In en, this message translates to:
  /// **'School name'**
  String get schoolName;

  /// No description provided for @schoolRepresentativeName.
  ///
  /// In en, this message translates to:
  /// **'School representative name'**
  String get schoolRepresentativeName;

  /// No description provided for @searchProducts.
  ///
  /// In en, this message translates to:
  /// **'Search products...'**
  String get searchProducts;

  /// No description provided for @shareTheDhammaHeritageForKnowledgeable.
  ///
  /// In en, this message translates to:
  /// **'Share the Dhamma heritage for knowledgeable minds and kind hearts'**
  String get shareTheDhammaHeritageForKnowledgeable;

  /// No description provided for @shop455d8.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get shop455d8;

  /// No description provided for @shopIsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Shop is empty'**
  String get shopIsEmpty;

  /// No description provided for @shopItemsAreUnavailableRightNow.
  ///
  /// In en, this message translates to:
  /// **'Shop items are unavailable right now.'**
  String get shopItemsAreUnavailableRightNow;

  /// No description provided for @shopNow.
  ///
  /// In en, this message translates to:
  /// **'Shop now'**
  String get shopNow;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;

  /// No description provided for @signIn1381e.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn1381e;

  /// No description provided for @signInAgainToContinue.
  ///
  /// In en, this message translates to:
  /// **'Sign in again to continue.'**
  String get signInAgainToContinue;

  /// No description provided for @signInAsAMember.
  ///
  /// In en, this message translates to:
  /// **'Sign in as a member'**
  String get signInAsAMember;

  /// No description provided for @signInToContinue.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue'**
  String get signInToContinue;

  /// No description provided for @signInToUseEmail.
  ///
  /// In en, this message translates to:
  /// **'Sign in to use email.'**
  String get signInToUseEmail;

  /// No description provided for @signInToViewNotifications.
  ///
  /// In en, this message translates to:
  /// **'Sign in to view notifications'**
  String get signInToViewNotifications;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @signInExpired.
  ///
  /// In en, this message translates to:
  /// **'Sign-in expired.'**
  String get signInExpired;

  /// No description provided for @signatureImage.
  ///
  /// In en, this message translates to:
  /// **'Signature image'**
  String get signatureImage;

  /// No description provided for @somethingWentWrongPleaseTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get somethingWentWrongPleaseTryAgain;

  /// No description provided for @songsByGrade.
  ///
  /// In en, this message translates to:
  /// **'Songs by Grade'**
  String get songsByGrade;

  /// No description provided for @startOver.
  ///
  /// In en, this message translates to:
  /// **'Start over'**
  String get startOver;

  /// No description provided for @stateRegion.
  ///
  /// In en, this message translates to:
  /// **'State / Region'**
  String get stateRegion;

  /// No description provided for @studentTeachingVideos.
  ///
  /// In en, this message translates to:
  /// **'Student Teaching Videos'**
  String get studentTeachingVideos;

  /// No description provided for @studentTeachingVideos17ca9.
  ///
  /// In en, this message translates to:
  /// **'Student teaching videos'**
  String get studentTeachingVideos17ca9;

  /// No description provided for @submitPaymentSlip.
  ///
  /// In en, this message translates to:
  /// **'Submit Payment Slip'**
  String get submitPaymentSlip;

  /// No description provided for @submitDonation.
  ///
  /// In en, this message translates to:
  /// **'Submit donation'**
  String get submitDonation;

  /// No description provided for @subtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get subtotal;

  /// No description provided for @supportDhammaEducation.
  ///
  /// In en, this message translates to:
  /// **'Support Dhamma education'**
  String get supportDhammaEducation;

  /// No description provided for @training.
  ///
  /// In en, this message translates to:
  /// **'TRAINING'**
  String get training;

  /// No description provided for @teacherTrainingVideos.
  ///
  /// In en, this message translates to:
  /// **'Teacher Training Videos'**
  String get teacherTrainingVideos;

  /// No description provided for @teacherName.
  ///
  /// In en, this message translates to:
  /// **'Teacher name'**
  String get teacherName;

  /// No description provided for @termsOfUse.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get termsOfUse;

  /// No description provided for @thankYouYourDonationHasBeen.
  ///
  /// In en, this message translates to:
  /// **'Thank you. Your donation has been approved.'**
  String get thankYouYourDonationHasBeen;

  /// No description provided for @theApiAuthenticationResponseIsInvalid.
  ///
  /// In en, this message translates to:
  /// **'The API authentication response is invalid.'**
  String get theApiAuthenticationResponseIsInvalid;

  /// No description provided for @theApiUserResponseIsIncomplete.
  ///
  /// In en, this message translates to:
  /// **'The API user response is incomplete.'**
  String get theApiUserResponseIsIncomplete;

  /// No description provided for @theApiUserResponseIsInvalid.
  ///
  /// In en, this message translates to:
  /// **'The API user response is invalid.'**
  String get theApiUserResponseIsInvalid;

  /// No description provided for @thePdfDownloadedButSharingCould.
  ///
  /// In en, this message translates to:
  /// **'The PDF downloaded, but sharing could not be opened.'**
  String get thePdfDownloadedButSharingCould;

  /// No description provided for @theActivityListIsInvalid.
  ///
  /// In en, this message translates to:
  /// **'The activity list is invalid.'**
  String get theActivityListIsInvalid;

  /// No description provided for @theAnnouncementListIsInvalid.
  ///
  /// In en, this message translates to:
  /// **'The announcement list is invalid.'**
  String get theAnnouncementListIsInvalid;

  /// No description provided for @theCartItemsAreInvalid.
  ///
  /// In en, this message translates to:
  /// **'The cart items are invalid.'**
  String get theCartItemsAreInvalid;

  /// No description provided for @theImageMustBeSmallerThan.
  ///
  /// In en, this message translates to:
  /// **'The image must be smaller than 5 MB.'**
  String get theImageMustBeSmallerThan;

  /// No description provided for @theItemListIsInvalid.
  ///
  /// In en, this message translates to:
  /// **'The item list is invalid.'**
  String get theItemListIsInvalid;

  /// No description provided for @theOrderDetailsAreInvalid.
  ///
  /// In en, this message translates to:
  /// **'The order details are invalid.'**
  String get theOrderDetailsAreInvalid;

  /// No description provided for @theOrderListIsInvalid.
  ///
  /// In en, this message translates to:
  /// **'The order list is invalid.'**
  String get theOrderListIsInvalid;

  /// No description provided for @thePaymentMethodListIsInvalid.
  ///
  /// In en, this message translates to:
  /// **'The payment method list is invalid.'**
  String get thePaymentMethodListIsInvalid;

  /// No description provided for @thePaymentSlipIsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The payment slip is unavailable.'**
  String get thePaymentSlipIsUnavailable;

  /// No description provided for @theRequestCouldNotBeCompleted.
  ///
  /// In en, this message translates to:
  /// **'The request could not be completed. Please try again.'**
  String get theRequestCouldNotBeCompleted;

  /// No description provided for @theRequestTimedOutCheckYour.
  ///
  /// In en, this message translates to:
  /// **'The request timed out. Check your connection and retry.'**
  String get theRequestTimedOutCheckYour;

  /// No description provided for @theProvidedCredentialsAreIncorrect.
  ///
  /// In en, this message translates to:
  /// **'The provided credentials are incorrect.'**
  String get theProvidedCredentialsAreIncorrect;

  /// No description provided for @theRequestedContentWasNotFound.
  ///
  /// In en, this message translates to:
  /// **'The requested content was not found.'**
  String get theRequestedContentWasNotFound;

  /// No description provided for @theSecureSessionCouldNotBe.
  ///
  /// In en, this message translates to:
  /// **'The secure session could not be initialized. Please try again.'**
  String get theSecureSessionCouldNotBe;

  /// No description provided for @theServerReturnedAnInvalidCurrent.
  ///
  /// In en, this message translates to:
  /// **'The server returned an invalid current-user response.'**
  String get theServerReturnedAnInvalidCurrent;

  /// No description provided for @theServerReturnedAnInvalidLogin.
  ///
  /// In en, this message translates to:
  /// **'The server returned an invalid login response.'**
  String get theServerReturnedAnInvalidLogin;

  /// No description provided for @theServerReturnedAnInvalidRegistration.
  ///
  /// In en, this message translates to:
  /// **'The server returned an invalid registration response.'**
  String get theServerReturnedAnInvalidRegistration;

  /// No description provided for @theServerReturnedAnInvalidResponse.
  ///
  /// In en, this message translates to:
  /// **'The server returned an invalid response. Please try again.'**
  String get theServerReturnedAnInvalidResponse;

  /// No description provided for @theTrainingCourseListIsInvalid.
  ///
  /// In en, this message translates to:
  /// **'The training course list is invalid.'**
  String get theTrainingCourseListIsInvalid;

  /// No description provided for @theTrainingLessonListIsInvalid.
  ///
  /// In en, this message translates to:
  /// **'The training lesson list is invalid.'**
  String get theTrainingLessonListIsInvalid;

  /// No description provided for @thereAreNoCoursesInThis.
  ///
  /// In en, this message translates to:
  /// **'There are no courses in this category.'**
  String get thereAreNoCoursesInThis;

  /// No description provided for @thisPdfIsNoLongerAvailable.
  ///
  /// In en, this message translates to:
  /// **'This PDF is no longer available.'**
  String get thisPdfIsNoLongerAvailable;

  /// No description provided for @thisPdfIsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This PDF is unavailable.'**
  String get thisPdfIsUnavailable;

  /// No description provided for @thisActivityIsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This activity is unavailable.'**
  String get thisActivityIsUnavailable;

  /// No description provided for @thisAnnouncementIsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This announcement is unavailable.'**
  String get thisAnnouncementIsUnavailable;

  /// No description provided for @thisCollectionIsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This collection is unavailable.'**
  String get thisCollectionIsUnavailable;

  /// No description provided for @thisCourseHasNoPublishedLessons.
  ///
  /// In en, this message translates to:
  /// **'This course has no published lessons.'**
  String get thisCourseHasNoPublishedLessons;

  /// No description provided for @thisCourseIsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This course is unavailable.'**
  String get thisCourseIsUnavailable;

  /// No description provided for @thisFieldIsRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required.'**
  String get thisFieldIsRequired;

  /// No description provided for @thisItemOrOrderIsNo.
  ///
  /// In en, this message translates to:
  /// **'This item or order is no longer available.'**
  String get thisItemOrOrderIsNo;

  /// No description provided for @thisLessonIsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This lesson is unavailable.'**
  String get thisLessonIsUnavailable;

  /// No description provided for @thisOptionIsNotConnectedIn.
  ///
  /// In en, this message translates to:
  /// **'This option is not connected in the local demo.'**
  String get thisOptionIsNotConnectedIn;

  /// No description provided for @thisRemovesAllItemsFromYour.
  ///
  /// In en, this message translates to:
  /// **'This removes all items from your cart.'**
  String get thisRemovesAllItemsFromYour;

  /// No description provided for @thisRequestKeyHasAlreadyBeen.
  ///
  /// In en, this message translates to:
  /// **'This request key has already been used.'**
  String get thisRequestKeyHasAlreadyBeen;

  /// No description provided for @thisVideoCouldNotBeLoaded.
  ///
  /// In en, this message translates to:
  /// **'This video could not be loaded. Please try again.'**
  String get thisVideoCouldNotBeLoaded;

  /// No description provided for @thisVideoIsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This video is unavailable.'**
  String get thisVideoIsUnavailable;

  /// No description provided for @tot.
  ///
  /// In en, this message translates to:
  /// **'ToT'**
  String get tot;

  /// No description provided for @tooManyRequestsPleaseWaitAnd.
  ///
  /// In en, this message translates to:
  /// **'Too many requests. Please wait and try again.'**
  String get tooManyRequestsPleaseWaitAnd;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @totalCount.
  ///
  /// In en, this message translates to:
  /// **'Total count'**
  String get totalCount;

  /// No description provided for @totalStudents.
  ///
  /// In en, this message translates to:
  /// **'Total students'**
  String get totalStudents;

  /// No description provided for @township.
  ///
  /// In en, this message translates to:
  /// **'Township'**
  String get township;

  /// No description provided for @trainedTeacherStatus.
  ///
  /// In en, this message translates to:
  /// **'Trained teacher status'**
  String get trainedTeacherStatus;

  /// No description provided for @trainingf5161.
  ///
  /// In en, this message translates to:
  /// **'Training'**
  String get trainingf5161;

  /// No description provided for @trainingCollections.
  ///
  /// In en, this message translates to:
  /// **'Training collections'**
  String get trainingCollections;

  /// No description provided for @trainingLesson.
  ///
  /// In en, this message translates to:
  /// **'Training lesson'**
  String get trainingLesson;

  /// No description provided for @transferToAnAvailableAccountAnd.
  ///
  /// In en, this message translates to:
  /// **'Transfer to an available account and upload the payment slip for review.'**
  String get transferToAnAvailableAccountAnd;

  /// No description provided for @tryADifferentSearchOrCategory.
  ///
  /// In en, this message translates to:
  /// **'Try a different search or category.'**
  String get tryADifferentSearchOrCategory;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @unableToConfirmTheResultRetry.
  ///
  /// In en, this message translates to:
  /// **'Unable to confirm the result. Retry the original request or check notifications.'**
  String get unableToConfirmTheResultRetry;

  /// No description provided for @unableToDownloadThePdfCheck.
  ///
  /// In en, this message translates to:
  /// **'Unable to download the PDF. Check your connection and try again.'**
  String get unableToDownloadThePdfCheck;

  /// No description provided for @unableToLoadMediaPleaseTry.
  ///
  /// In en, this message translates to:
  /// **'Unable to load media. Please try again.'**
  String get unableToLoadMediaPleaseTry;

  /// No description provided for @unableToOpenTheImagePicker.
  ///
  /// In en, this message translates to:
  /// **'Unable to open the image picker.'**
  String get unableToOpenTheImagePicker;

  /// No description provided for @unableToOpenThisPdf.
  ///
  /// In en, this message translates to:
  /// **'Unable to open this PDF.'**
  String get unableToOpenThisPdf;

  /// No description provided for @unableToReachTheAuthenticationService.
  ///
  /// In en, this message translates to:
  /// **'Unable to reach the authentication service. Check your connection and try again.'**
  String get unableToReachTheAuthenticationService;

  /// No description provided for @unableToReachTheServiceCheck.
  ///
  /// In en, this message translates to:
  /// **'Unable to reach the service. Check your connection and retry.'**
  String get unableToReachTheServiceCheck;

  /// No description provided for @unavailablePleaseTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Unavailable. Please try again.'**
  String get unavailablePleaseTryAgain;

  /// No description provided for @untrustedDocumentUrl.
  ///
  /// In en, this message translates to:
  /// **'Untrusted document URL'**
  String get untrustedDocumentUrl;

  /// No description provided for @useAtLeast8Characters.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters'**
  String get useAtLeast8Characters;

  /// No description provided for @video.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get video;

  /// No description provided for @videoUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Video unavailable'**
  String get videoUnavailable;

  /// No description provided for @viewCart.
  ///
  /// In en, this message translates to:
  /// **'View Cart'**
  String get viewCart;

  /// No description provided for @viewPaymentSlip.
  ///
  /// In en, this message translates to:
  /// **'View Payment Slip'**
  String get viewPaymentSlip;

  /// No description provided for @viewSubmittedSlip.
  ///
  /// In en, this message translates to:
  /// **'View submitted slip'**
  String get viewSubmittedSlip;

  /// No description provided for @village.
  ///
  /// In en, this message translates to:
  /// **'Village'**
  String get village;

  /// No description provided for @watchSchoolSongVideos.
  ///
  /// In en, this message translates to:
  /// **'Watch school song videos'**
  String get watchSchoolSongVideos;

  /// No description provided for @yearEstablished.
  ///
  /// In en, this message translates to:
  /// **'Year established'**
  String get yearEstablished;

  /// No description provided for @yourCartIsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your cart is empty'**
  String get yourCartIsEmpty;

  /// No description provided for @yourCartIsEmpty506c0.
  ///
  /// In en, this message translates to:
  /// **'Your cart is empty.'**
  String get yourCartIsEmpty506c0;

  /// No description provided for @yourEnteredInformationWillBeLost.
  ///
  /// In en, this message translates to:
  /// **'Your entered information will be lost.'**
  String get yourEnteredInformationWillBeLost;

  /// No description provided for @yourOrdersWillAppearHereAfter.
  ///
  /// In en, this message translates to:
  /// **'Your orders will appear here after checkout.'**
  String get yourOrdersWillAppearHereAfter;

  /// No description provided for @yourPaymentIsSubmittedAndPending.
  ///
  /// In en, this message translates to:
  /// **'Your payment is submitted and pending review.'**
  String get yourPaymentIsSubmittedAndPending;

  /// No description provided for @lesson0de98.
  ///
  /// In en, this message translates to:
  /// **'lesson'**
  String get lesson0de98;

  /// No description provided for @lessonsb5f81.
  ///
  /// In en, this message translates to:
  /// **'lessons'**
  String get lessonsb5f81;

  /// No description provided for @cancelf8ad7.
  ///
  /// In en, this message translates to:
  /// **'Cancel {p0}?'**
  String cancelf8ad7(String p0);

  /// No description provided for @chooseSlipImageJpgPngUp.
  ///
  /// In en, this message translates to:
  /// **'Choose Slip Image (JPG, PNG, up to 5 MB)'**
  String get chooseSlipImageJpgPngUp;

  /// No description provided for @inCartItems.
  ///
  /// In en, this message translates to:
  /// **'In Cart\n{p0} items • {p1}'**
  String inCartItems(String p0, String p1);

  /// No description provided for @includeOrderNumberInTheTransfer.
  ///
  /// In en, this message translates to:
  /// **'Include order number {p0} in the transfer note.'**
  String includeOrderNumberInTheTransfer(String p0);

  /// No description provided for @orderNumber.
  ///
  /// In en, this message translates to:
  /// **'Order Number'**
  String get orderNumber;

  /// No description provided for @orderNumber5c0b6.
  ///
  /// In en, this message translates to:
  /// **'Order Number\n{p0}'**
  String orderNumber5c0b6(String p0);

  /// No description provided for @paymentRejectionReason.
  ///
  /// In en, this message translates to:
  /// **'Payment Rejection Reason'**
  String get paymentRejectionReason;

  /// No description provided for @paymentRejectionReasonbcc86.
  ///
  /// In en, this message translates to:
  /// **'Payment Rejection Reason\n{p0}'**
  String paymentRejectionReasonbcc86(String p0);

  /// No description provided for @paymentStatus.
  ///
  /// In en, this message translates to:
  /// **'Payment Status: {p0}'**
  String paymentStatus(String p0);

  /// No description provided for @submitOrder.
  ///
  /// In en, this message translates to:
  /// **'Submit Order • {p0}'**
  String submitOrder(String p0);

  /// No description provided for @transferToTheSelectedAccount.
  ///
  /// In en, this message translates to:
  /// **'Transfer {p0} to the selected account.'**
  String transferToTheSelectedAccount(String p0);

  /// No description provided for @available.
  ///
  /// In en, this message translates to:
  /// **'{p0} available'**
  String available(String p0);

  /// No description provided for @products.
  ///
  /// In en, this message translates to:
  /// **'{p0} products'**
  String products(String p0);

  /// No description provided for @date6cd92.
  ///
  /// In en, this message translates to:
  /// **'Date  {p0}'**
  String date6cd92(String p0);

  /// No description provided for @step4.
  ///
  /// In en, this message translates to:
  /// **'Step {p0} / 4'**
  String step4(String p0);

  /// No description provided for @msgClass.
  ///
  /// In en, this message translates to:
  /// **'Class {p0}{p1}'**
  String msgClass(String p0, String p1);

  /// No description provided for @addClass100.
  ///
  /// In en, this message translates to:
  /// **'Add class ({p0}/100)'**
  String addClass100(String p0);

  /// No description provided for @reference.
  ///
  /// In en, this message translates to:
  /// **'Reference {p0}'**
  String reference(String p0);

  /// No description provided for @download458f6.
  ///
  /// In en, this message translates to:
  /// **'{p0} · Download'**
  String download458f6(String p0);

  /// No description provided for @dhammaSchoolf20c4.
  ///
  /// In en, this message translates to:
  /// **'Dhamma School'**
  String get dhammaSchoolf20c4;

  /// No description provided for @foundationHeadOffice.
  ///
  /// In en, this message translates to:
  /// **'Foundation (Head Office)'**
  String get foundationHeadOffice;

  /// No description provided for @or.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get or;

  /// No description provided for @dhammaSchoolFoundationHeadOffice.
  ///
  /// In en, this message translates to:
  /// **'Dhamma School\nFoundation (Head Office)'**
  String get dhammaSchoolFoundationHeadOffice;

  /// No description provided for @dhammaSchoolFoundationHeadOffice5de43.
  ///
  /// In en, this message translates to:
  /// **'Dhamma School Foundation (Head Office)'**
  String get dhammaSchoolFoundationHeadOffice5de43;

  /// No description provided for @requiredField.
  ///
  /// In en, this message translates to:
  /// **'Required field'**
  String get requiredField;

  /// No description provided for @isRequired.
  ///
  /// In en, this message translates to:
  /// **'{p0} is required.'**
  String isRequired(String p0);

  /// No description provided for @mustBeCharactersOrFewer.
  ///
  /// In en, this message translates to:
  /// **'{p0} must be {p1} characters or fewer.'**
  String mustBeCharactersOrFewer(String p0, String p1);

  /// No description provided for @lesson937b9.
  ///
  /// In en, this message translates to:
  /// **'{p0} lesson'**
  String lesson937b9(String p0);

  /// No description provided for @lessons18d71.
  ///
  /// In en, this message translates to:
  /// **'{p0} lessons'**
  String lessons18d71(String p0);

  /// No description provided for @msgOf.
  ///
  /// In en, this message translates to:
  /// **'{p0} of {p1}'**
  String msgOf(String p0, String p1);

  /// No description provided for @academicYearHeading.
  ///
  /// In en, this message translates to:
  /// **'Academic year 2026 – 2027'**
  String get academicYearHeading;

  /// No description provided for @classNumber.
  ///
  /// In en, this message translates to:
  /// **'Class {p0}'**
  String classNumber(String p0);

  /// No description provided for @role.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get role;

  /// No description provided for @song.
  ///
  /// In en, this message translates to:
  /// **'song'**
  String get song;

  /// No description provided for @songs.
  ///
  /// In en, this message translates to:
  /// **'songs'**
  String get songs;

  /// No description provided for @play.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get play;

  /// No description provided for @ordered.
  ///
  /// In en, this message translates to:
  /// **'Ordered'**
  String get ordered;

  /// No description provided for @processing.
  ///
  /// In en, this message translates to:
  /// **'Processing'**
  String get processing;

  /// No description provided for @delivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get delivered;

  /// No description provided for @cancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get cancelled;

  /// No description provided for @approved.
  ///
  /// In en, this message translates to:
  /// **'approved'**
  String get approved;

  /// No description provided for @rejected.
  ///
  /// In en, this message translates to:
  /// **'rejected'**
  String get rejected;

  /// No description provided for @pending.
  ///
  /// In en, this message translates to:
  /// **'pending'**
  String get pending;

  /// No description provided for @shopNavigation.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get shopNavigation;

  /// No description provided for @singleProductCount.
  ///
  /// In en, this message translates to:
  /// **'{p0} product'**
  String singleProductCount(String p0);

  /// No description provided for @singleCartItem.
  ///
  /// In en, this message translates to:
  /// **'In Cart\n{p0} item • {p1}'**
  String singleCartItem(String p0, String p1);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'my'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'my':
      return AppLocalizationsMy();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
