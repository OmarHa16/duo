import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('hi'),
    Locale('zh'),
  ];

  /// The app's display name shown on the splash screen and OS launcher.
  ///
  /// In en, this message translates to:
  /// **'Duo'**
  String get appName;

  /// Short tagline shown under the logo on the splash screen.
  ///
  /// In en, this message translates to:
  /// **'Closer, even apart.'**
  String get splashTagline;

  /// No description provided for @signInTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Duo'**
  String get signInTitle;

  /// No description provided for @signInBody.
  ///
  /// In en, this message translates to:
  /// **'Sign in to start pairing with your partner.'**
  String get signInBody;

  /// No description provided for @signInGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get signInGoogle;

  /// No description provided for @signInFailed.
  ///
  /// In en, this message translates to:
  /// **'Sign-in didn\'t work. Please try again.'**
  String get signInFailed;

  /// No description provided for @onboardingNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onboardingNext;

  /// No description provided for @onboardingBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get onboardingBack;

  /// No description provided for @onboardingFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get onboardingFinish;

  /// No description provided for @onboardingNameTitle.
  ///
  /// In en, this message translates to:
  /// **'What should we call you?'**
  String get onboardingNameTitle;

  /// No description provided for @onboardingNameHint.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get onboardingNameHint;

  /// No description provided for @onboardingNameError.
  ///
  /// In en, this message translates to:
  /// **'Enter a name up to 30 characters.'**
  String get onboardingNameError;

  /// No description provided for @onboardingBirthTitle.
  ///
  /// In en, this message translates to:
  /// **'When were you born?'**
  String get onboardingBirthTitle;

  /// No description provided for @onboardingBirthPick.
  ///
  /// In en, this message translates to:
  /// **'Pick your birthday'**
  String get onboardingBirthPick;

  /// No description provided for @onboardingBirthAdultOnly.
  ///
  /// In en, this message translates to:
  /// **'You must be 18 or older to use Duo.'**
  String get onboardingBirthAdultOnly;

  /// No description provided for @onboardingPhotoTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a photo'**
  String get onboardingPhotoTitle;

  /// No description provided for @onboardingPhotoBody.
  ///
  /// In en, this message translates to:
  /// **'Your partner will see it on the home screen.'**
  String get onboardingPhotoBody;

  /// No description provided for @onboardingPhotoAdd.
  ///
  /// In en, this message translates to:
  /// **'Choose photo'**
  String get onboardingPhotoAdd;

  /// No description provided for @onboardingPhotoSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get onboardingPhotoSkip;

  /// No description provided for @onboardingLanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get onboardingLanguageTitle;

  /// No description provided for @onboardingConsentTitle.
  ///
  /// In en, this message translates to:
  /// **'Before you start'**
  String get onboardingConsentTitle;

  /// No description provided for @onboardingConsentTerms.
  ///
  /// In en, this message translates to:
  /// **'I agree to the Terms of Service'**
  String get onboardingConsentTerms;

  /// No description provided for @onboardingConsentPrivacy.
  ///
  /// In en, this message translates to:
  /// **'I agree to the Privacy Policy'**
  String get onboardingConsentPrivacy;

  /// No description provided for @onboardingConsentRequired.
  ///
  /// In en, this message translates to:
  /// **'Both agreements are required to continue.'**
  String get onboardingConsentRequired;

  /// No description provided for @pairingTitle.
  ///
  /// In en, this message translates to:
  /// **'Pair with your partner'**
  String get pairingTitle;

  /// No description provided for @pairingYourCode.
  ///
  /// In en, this message translates to:
  /// **'Your code'**
  String get pairingYourCode;

  /// No description provided for @pairingExpiresIn.
  ///
  /// In en, this message translates to:
  /// **'Expires in {time}'**
  String pairingExpiresIn(String time);

  /// No description provided for @pairingExpired.
  ///
  /// In en, this message translates to:
  /// **'This code has expired.'**
  String get pairingExpired;

  /// No description provided for @pairingNewCode.
  ///
  /// In en, this message translates to:
  /// **'Get a new code'**
  String get pairingNewCode;

  /// No description provided for @pairingEnterTitle.
  ///
  /// In en, this message translates to:
  /// **'Have a partner\'s code?'**
  String get pairingEnterTitle;

  /// No description provided for @pairingEnterHint.
  ///
  /// In en, this message translates to:
  /// **'Enter their code'**
  String get pairingEnterHint;

  /// No description provided for @pairingEnterButton.
  ///
  /// In en, this message translates to:
  /// **'Pair'**
  String get pairingEnterButton;

  /// No description provided for @pairingConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Pair with {name}?'**
  String pairingConfirmTitle(String name);

  /// No description provided for @pairingConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'You\'ll share moods, meetups and games. You can unpair later in Settings.'**
  String get pairingConfirmBody;

  /// No description provided for @pairingConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get pairingConfirm;

  /// No description provided for @pairingDecline.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get pairingDecline;

  /// No description provided for @pairingErrorNotFound.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find that code. Check it and try again.'**
  String get pairingErrorNotFound;

  /// No description provided for @pairingErrorExpired.
  ///
  /// In en, this message translates to:
  /// **'That code has expired. Ask your partner for a new one.'**
  String get pairingErrorExpired;

  /// No description provided for @pairingErrorOwnCode.
  ///
  /// In en, this message translates to:
  /// **'That\'s your own code. Share it with your partner instead.'**
  String get pairingErrorOwnCode;

  /// No description provided for @pairingErrorAlreadyPaired.
  ///
  /// In en, this message translates to:
  /// **'One of you is already paired with someone.'**
  String get pairingErrorAlreadyPaired;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homeTitle;

  /// No description provided for @homeComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Your home page arrives in the next section.'**
  String get homeComingSoon;

  /// No description provided for @homeOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get homeOpenSettings;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsLogout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get settingsLogout;

  /// No description provided for @settingsUnpair.
  ///
  /// In en, this message translates to:
  /// **'Unpair'**
  String get settingsUnpair;

  /// No description provided for @settingsLogoutBody.
  ///
  /// In en, this message translates to:
  /// **'You\'ll need to sign in again to use Duo.'**
  String get settingsLogoutBody;

  /// No description provided for @settingsDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get settingsDeleteAccount;

  /// No description provided for @settingsDeleteAccountBody.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your account, your couple and all shared data, for both of you. This can\'t be undone.'**
  String get settingsDeleteAccountBody;

  /// No description provided for @confirmDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get confirmDeleteAccount;

  /// No description provided for @settingsUnpairBody.
  ///
  /// In en, this message translates to:
  /// **'You and your partner will both be unpaired.'**
  String get settingsUnpairBody;

  /// No description provided for @confirmCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get confirmCancel;

  /// No description provided for @confirmLogout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get confirmLogout;

  /// No description provided for @confirmUnpair.
  ///
  /// In en, this message translates to:
  /// **'Unpair'**
  String get confirmUnpair;

  /// No description provided for @homeMeetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Next meetup'**
  String get homeMeetupTitle;

  /// No description provided for @homeMeetupEmpty.
  ///
  /// In en, this message translates to:
  /// **'No meetup planned yet.'**
  String get homeMeetupEmpty;

  /// No description provided for @homeMeetupSuggest.
  ///
  /// In en, this message translates to:
  /// **'Suggest a meetup'**
  String get homeMeetupSuggest;

  /// No description provided for @homeMeetupWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for {name} to agree.'**
  String homeMeetupWaiting(String name);

  /// No description provided for @homeMeetupIncoming.
  ///
  /// In en, this message translates to:
  /// **'{name} suggested a meetup.'**
  String homeMeetupIncoming(String name);

  /// No description provided for @homeMeetupAgree.
  ///
  /// In en, this message translates to:
  /// **'Agree'**
  String get homeMeetupAgree;

  /// No description provided for @homeMeetupSuggestAnother.
  ///
  /// In en, this message translates to:
  /// **'Suggest another'**
  String get homeMeetupSuggestAnother;

  /// No description provided for @homeMeetupChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get homeMeetupChange;

  /// No description provided for @homeMeetupNow.
  ///
  /// In en, this message translates to:
  /// **'It\'s time to meet up!'**
  String get homeMeetupNow;

  /// No description provided for @homeMeetupWhen.
  ///
  /// In en, this message translates to:
  /// **'{when} · {place}'**
  String homeMeetupWhen(String when, String place);

  /// No description provided for @countdownDays.
  ///
  /// In en, this message translates to:
  /// **'DAYS'**
  String get countdownDays;

  /// No description provided for @countdownHours.
  ///
  /// In en, this message translates to:
  /// **'HOURS'**
  String get countdownHours;

  /// No description provided for @countdownMinutes.
  ///
  /// In en, this message translates to:
  /// **'MINS'**
  String get countdownMinutes;

  /// No description provided for @countdownSeconds.
  ///
  /// In en, this message translates to:
  /// **'SECS'**
  String get countdownSeconds;

  /// No description provided for @meetupSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Plan a meetup'**
  String get meetupSheetTitle;

  /// No description provided for @meetupSheetDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get meetupSheetDate;

  /// No description provided for @meetupSheetTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get meetupSheetTime;

  /// No description provided for @meetupSheetPlace.
  ///
  /// In en, this message translates to:
  /// **'Where'**
  String get meetupSheetPlace;

  /// No description provided for @meetupSheetPlaceHint.
  ///
  /// In en, this message translates to:
  /// **'For example, our favourite café'**
  String get meetupSheetPlaceHint;

  /// No description provided for @meetupSheetPlaceError.
  ///
  /// In en, this message translates to:
  /// **'Add a place, up to 60 characters.'**
  String get meetupSheetPlaceError;

  /// No description provided for @meetupSheetSave.
  ///
  /// In en, this message translates to:
  /// **'Suggest'**
  String get meetupSheetSave;

  /// No description provided for @moodCardTitle.
  ///
  /// In en, this message translates to:
  /// **'{name}’s mood'**
  String moodCardTitle(String name);

  /// No description provided for @moodNotShared.
  ///
  /// In en, this message translates to:
  /// **'Not shared yet.'**
  String get moodNotShared;

  /// No description provided for @moodUpdateMine.
  ///
  /// In en, this message translates to:
  /// **'Update my mood'**
  String get moodUpdateMine;

  /// No description provided for @moodSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'How are you feeling?'**
  String get moodSheetTitle;

  /// No description provided for @moodEcstatic.
  ///
  /// In en, this message translates to:
  /// **'Ecstatic'**
  String get moodEcstatic;

  /// No description provided for @moodHappy.
  ///
  /// In en, this message translates to:
  /// **'Happy'**
  String get moodHappy;

  /// No description provided for @moodCalm.
  ///
  /// In en, this message translates to:
  /// **'Calm'**
  String get moodCalm;

  /// No description provided for @moodNeutral.
  ///
  /// In en, this message translates to:
  /// **'Neutral'**
  String get moodNeutral;

  /// No description provided for @moodTired.
  ///
  /// In en, this message translates to:
  /// **'Tired'**
  String get moodTired;

  /// No description provided for @moodStressed.
  ///
  /// In en, this message translates to:
  /// **'Stressed'**
  String get moodStressed;

  /// No description provided for @moodSad.
  ///
  /// In en, this message translates to:
  /// **'Sad'**
  String get moodSad;

  /// No description provided for @moodAnxious.
  ///
  /// In en, this message translates to:
  /// **'Anxious'**
  String get moodAnxious;

  /// No description provided for @moodAngry.
  ///
  /// In en, this message translates to:
  /// **'Angry'**
  String get moodAngry;

  /// No description provided for @moodLonely.
  ///
  /// In en, this message translates to:
  /// **'Lonely'**
  String get moodLonely;

  /// No description provided for @moodSick.
  ///
  /// In en, this message translates to:
  /// **'Sick'**
  String get moodSick;

  /// No description provided for @moodExcited.
  ///
  /// In en, this message translates to:
  /// **'Excited'**
  String get moodExcited;

  /// No description provided for @updatedJustNow.
  ///
  /// In en, this message translates to:
  /// **'Updated just now'**
  String get updatedJustNow;

  /// No description provided for @updatedMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'Updated {count, plural, =1{1 minute ago} other{{count} minutes ago}}'**
  String updatedMinutesAgo(int count);

  /// No description provided for @updatedHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'Updated {count, plural, =1{1 hour ago} other{{count} hours ago}}'**
  String updatedHoursAgo(int count);

  /// No description provided for @updatedDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'Updated {count, plural, =1{1 day ago} other{{count} days ago}}'**
  String updatedDaysAgo(int count);

  /// No description provided for @affectionCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Closeness needs'**
  String get affectionCardTitle;

  /// No description provided for @affectionCardPartner.
  ///
  /// In en, this message translates to:
  /// **'{name}’s needs'**
  String affectionCardPartner(String name);

  /// No description provided for @affectionLevel1.
  ///
  /// In en, this message translates to:
  /// **'Just want a hug'**
  String get affectionLevel1;

  /// No description provided for @affectionLevel2.
  ///
  /// In en, this message translates to:
  /// **'Craving closeness'**
  String get affectionLevel2;

  /// No description provided for @affectionLevel3.
  ///
  /// In en, this message translates to:
  /// **'Miss you deeply'**
  String get affectionLevel3;

  /// No description provided for @affectionLevel4.
  ///
  /// In en, this message translates to:
  /// **'Need quality time'**
  String get affectionLevel4;

  /// No description provided for @affectionLevel5.
  ///
  /// In en, this message translates to:
  /// **'Want you here now'**
  String get affectionLevel5;

  /// No description provided for @affectionUpdateMine.
  ///
  /// In en, this message translates to:
  /// **'Update my needs'**
  String get affectionUpdateMine;

  /// No description provided for @affectionSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'What do you need right now?'**
  String get affectionSheetTitle;

  /// No description provided for @affectionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get affectionSave;

  /// No description provided for @affectionHide.
  ///
  /// In en, this message translates to:
  /// **'Hide this card'**
  String get affectionHide;

  /// No description provided for @affectionShow.
  ///
  /// In en, this message translates to:
  /// **'Show this card'**
  String get affectionShow;

  /// No description provided for @affectionHiddenByMe.
  ///
  /// In en, this message translates to:
  /// **'You\'ve hidden this card. It stays hidden for your partner too.'**
  String get affectionHiddenByMe;

  /// No description provided for @affectionHiddenByPartner.
  ///
  /// In en, this message translates to:
  /// **'{name} has hidden this card, so it\'s hidden for you too.'**
  String affectionHiddenByPartner(String name);

  /// No description provided for @homePartnerFallback.
  ///
  /// In en, this message translates to:
  /// **'Your partner'**
  String get homePartnerFallback;

  /// No description provided for @homeSaveError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save. Please try again.'**
  String get homeSaveError;

  /// No description provided for @homeLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this. Pull down to try again.'**
  String get homeLoadError;

  /// No description provided for @gamesTitle.
  ///
  /// In en, this message translates to:
  /// **'Games'**
  String get gamesTitle;

  /// No description provided for @gamesGuessTitle.
  ///
  /// In en, this message translates to:
  /// **'Guess My Day'**
  String get gamesGuessTitle;

  /// No description provided for @gamesGuessBlurb.
  ///
  /// In en, this message translates to:
  /// **'One answers, the other guesses.'**
  String get gamesGuessBlurb;

  /// No description provided for @gamesWyrTitle.
  ///
  /// In en, this message translates to:
  /// **'Would You Rather'**
  String get gamesWyrTitle;

  /// No description provided for @wyrLdBlurb.
  ///
  /// In en, this message translates to:
  /// **'Invite your partner. Each of you picks on your own phone, then you see where you match.'**
  String get wyrLdBlurb;

  /// No description provided for @wyrLdInvite.
  ///
  /// In en, this message translates to:
  /// **'Invite your partner'**
  String get wyrLdInvite;

  /// No description provided for @wyrLdJoin.
  ///
  /// In en, this message translates to:
  /// **'Join now'**
  String get wyrLdJoin;

  /// No description provided for @wyrLdJoinInvite.
  ///
  /// In en, this message translates to:
  /// **'Your partner invited you to play.'**
  String get wyrLdJoinInvite;

  /// No description provided for @wyrLdWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for your partner to join…'**
  String get wyrLdWaiting;

  /// No description provided for @wyrLdWaitingAnswer.
  ///
  /// In en, this message translates to:
  /// **'Your picks are in. Waiting for your partner to finish…'**
  String get wyrLdWaitingAnswer;

  /// No description provided for @wyrLdExpired.
  ///
  /// In en, this message translates to:
  /// **'That invite has expired. Send a new one.'**
  String get wyrLdExpired;

  /// No description provided for @wyrLdRematch.
  ///
  /// In en, this message translates to:
  /// **'Play again'**
  String get wyrLdRematch;

  /// No description provided for @wyrLdErrorBusy.
  ///
  /// In en, this message translates to:
  /// **'A round is already open.'**
  String get wyrLdErrorBusy;

  /// No description provided for @wyrLdErrorExpired.
  ///
  /// In en, this message translates to:
  /// **'That invite has expired.'**
  String get wyrLdErrorExpired;

  /// No description provided for @wyrLdErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get wyrLdErrorGeneric;

  /// No description provided for @tnlLdSubmit.
  ///
  /// In en, this message translates to:
  /// **'Send to your partner'**
  String get tnlLdSubmit;

  /// No description provided for @tnlLdWaitingGuess.
  ///
  /// In en, this message translates to:
  /// **'Waiting for your partner to guess the lie...'**
  String get tnlLdWaitingGuess;

  /// No description provided for @tnlLdErrorBusy.
  ///
  /// In en, this message translates to:
  /// **'There is still a round waiting for its guess.'**
  String get tnlLdErrorBusy;

  /// No description provided for @tnlLdErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get tnlLdErrorGeneric;

  /// No description provided for @tnlLdWriterCaught.
  ///
  /// In en, this message translates to:
  /// **'Your partner caught the lie!'**
  String get tnlLdWriterCaught;

  /// No description provided for @tnlLdWriterMissed.
  ///
  /// In en, this message translates to:
  /// **'Your partner didn\'t catch the lie.'**
  String get tnlLdWriterMissed;

  /// No description provided for @gamesWyrBlurb.
  ///
  /// In en, this message translates to:
  /// **'Pick a side, then see where you match.'**
  String get gamesWyrBlurb;

  /// No description provided for @gamesComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get gamesComingSoon;

  /// No description provided for @gamesFreeRoundLeft.
  ///
  /// In en, this message translates to:
  /// **'Free round today'**
  String get gamesFreeRoundLeft;

  /// No description provided for @gamesLocked.
  ///
  /// In en, this message translates to:
  /// **'Unlock today to play'**
  String get gamesLocked;

  /// No description provided for @gamesPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get gamesPlay;

  /// No description provided for @gamesUnlockTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock today'**
  String get gamesUnlockTitle;

  /// No description provided for @gamesUnlockBody.
  ///
  /// In en, this message translates to:
  /// **'Watch 3 short ads to play every game today.'**
  String get gamesUnlockBody;

  /// No description provided for @gamesAdsProgress.
  ///
  /// In en, this message translates to:
  /// **'{done}/{total} ads watched'**
  String gamesAdsProgress(int done, int total);

  /// No description provided for @gamesWatchAd.
  ///
  /// In en, this message translates to:
  /// **'Watch an ad'**
  String get gamesWatchAd;

  /// No description provided for @gamesPassPhone.
  ///
  /// In en, this message translates to:
  /// **'Pass the phone to your partner. No peeking!'**
  String get gamesPassPhone;

  /// No description provided for @gamesReady.
  ///
  /// In en, this message translates to:
  /// **'I\'m ready'**
  String get gamesReady;

  /// No description provided for @gamesAnswerPrompt.
  ///
  /// In en, this message translates to:
  /// **'Answer for yourself'**
  String get gamesAnswerPrompt;

  /// No description provided for @gamesGuessPrompt.
  ///
  /// In en, this message translates to:
  /// **'Guess what they picked'**
  String get gamesGuessPrompt;

  /// No description provided for @gamesQuestionCount.
  ///
  /// In en, this message translates to:
  /// **'Question {current} of {total}'**
  String gamesQuestionCount(int current, int total);

  /// No description provided for @gamesNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get gamesNext;

  /// No description provided for @gamesFinish.
  ///
  /// In en, this message translates to:
  /// **'See result'**
  String get gamesFinish;

  /// No description provided for @gamesScore.
  ///
  /// In en, this message translates to:
  /// **'{score} of {total} right'**
  String gamesScore(int score, int total);

  /// No description provided for @gamesPlayAgain.
  ///
  /// In en, this message translates to:
  /// **'Play again'**
  String get gamesPlayAgain;

  /// No description provided for @gamesBackToHub.
  ///
  /// In en, this message translates to:
  /// **'Back to games'**
  String get gamesBackToHub;

  /// No description provided for @gamesWyrSame.
  ///
  /// In en, this message translates to:
  /// **'{count}/10 same brain'**
  String gamesWyrSame(int count);

  /// No description provided for @gamesOptionA.
  ///
  /// In en, this message translates to:
  /// **'Option A'**
  String get gamesOptionA;

  /// No description provided for @gamesOptionB.
  ///
  /// In en, this message translates to:
  /// **'Option B'**
  String get gamesOptionB;

  /// No description provided for @gamesMatch.
  ///
  /// In en, this message translates to:
  /// **'Match'**
  String get gamesMatch;

  /// No description provided for @gamesMismatch.
  ///
  /// In en, this message translates to:
  /// **'Different'**
  String get gamesMismatch;

  /// No description provided for @gamesWhyLabel.
  ///
  /// In en, this message translates to:
  /// **'Why? (optional)'**
  String get gamesWhyLabel;

  /// No description provided for @gamesWhyHint.
  ///
  /// In en, this message translates to:
  /// **'One line about your choice'**
  String get gamesWhyHint;

  /// No description provided for @gamesSwipeHint.
  ///
  /// In en, this message translates to:
  /// **'Swipe right for A, left for B, or tap a button.'**
  String get gamesSwipeHint;

  /// No description provided for @gamesSliderValue.
  ///
  /// In en, this message translates to:
  /// **'Your answer: {value} of 5'**
  String gamesSliderValue(int value);

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @twoTruthsTitle.
  ///
  /// In en, this message translates to:
  /// **'Two Truths & a Lie'**
  String get twoTruthsTitle;

  /// No description provided for @twoTruthsBlurb.
  ///
  /// In en, this message translates to:
  /// **'Three statements, one lie. Can your partner spot it?'**
  String get twoTruthsBlurb;

  /// No description provided for @twoTruthsWriteTitle.
  ///
  /// In en, this message translates to:
  /// **'Write three statements'**
  String get twoTruthsWriteTitle;

  /// No description provided for @twoTruthsStatementLabel.
  ///
  /// In en, this message translates to:
  /// **'Statement {number}'**
  String twoTruthsStatementLabel(int number);

  /// No description provided for @twoTruthsLieLabel.
  ///
  /// In en, this message translates to:
  /// **'This one is the lie'**
  String get twoTruthsLieLabel;

  /// No description provided for @twoTruthsSubmit.
  ///
  /// In en, this message translates to:
  /// **'Hide it and pass the phone'**
  String get twoTruthsSubmit;

  /// No description provided for @twoTruthsError.
  ///
  /// In en, this message translates to:
  /// **'Fill in all three and mark the lie.'**
  String get twoTruthsError;

  /// No description provided for @twoTruthsGuessTitle.
  ///
  /// In en, this message translates to:
  /// **'Which one is the lie?'**
  String get twoTruthsGuessTitle;

  /// No description provided for @twoTruthsGuessButton.
  ///
  /// In en, this message translates to:
  /// **'Guess this one'**
  String get twoTruthsGuessButton;

  /// No description provided for @twoTruthsRightGuess.
  ///
  /// In en, this message translates to:
  /// **'You caught it!'**
  String get twoTruthsRightGuess;

  /// No description provided for @twoTruthsWrongGuess.
  ///
  /// In en, this message translates to:
  /// **'Not this time.'**
  String get twoTruthsWrongGuess;

  /// No description provided for @twoTruthsRevealLie.
  ///
  /// In en, this message translates to:
  /// **'The lie was statement {number}.'**
  String twoTruthsRevealLie(int number);

  /// No description provided for @sbLdWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for your partner to write the next line...'**
  String get sbLdWaiting;

  /// No description provided for @sbLdStart.
  ///
  /// In en, this message translates to:
  /// **'Start a new story'**
  String get sbLdStart;

  /// No description provided for @sbLdErrorBusy.
  ///
  /// In en, this message translates to:
  /// **'Another story is still being written.'**
  String get sbLdErrorBusy;

  /// No description provided for @sbLdErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get sbLdErrorGeneric;

  /// No description provided for @sbLdYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get sbLdYou;

  /// No description provided for @sbLdPartner.
  ///
  /// In en, this message translates to:
  /// **'Partner'**
  String get sbLdPartner;

  /// No description provided for @storyBuilderTitle.
  ///
  /// In en, this message translates to:
  /// **'Story Builder'**
  String get storyBuilderTitle;

  /// No description provided for @storyBuilderBlurb.
  ///
  /// In en, this message translates to:
  /// **'Take turns writing a story, eight turns long.'**
  String get storyBuilderBlurb;

  /// No description provided for @storyBuilderTurnOf.
  ///
  /// In en, this message translates to:
  /// **'Turn {number} of {total}'**
  String storyBuilderTurnOf(int number, int total);

  /// No description provided for @storyBuilderSeedLabel.
  ///
  /// In en, this message translates to:
  /// **'Start with this'**
  String get storyBuilderSeedLabel;

  /// No description provided for @storyBuilderSentenceHint.
  ///
  /// In en, this message translates to:
  /// **'Write the next sentence'**
  String get storyBuilderSentenceHint;

  /// No description provided for @storyBuilderOrPick.
  ///
  /// In en, this message translates to:
  /// **'Or pick a branch'**
  String get storyBuilderOrPick;

  /// No description provided for @storyBuilderAdd.
  ///
  /// In en, this message translates to:
  /// **'Add to the story'**
  String get storyBuilderAdd;

  /// No description provided for @storyBuilderEmpty.
  ///
  /// In en, this message translates to:
  /// **'Write a sentence first.'**
  String get storyBuilderEmpty;

  /// No description provided for @storyBuilderPassTo.
  ///
  /// In en, this message translates to:
  /// **'Pass the phone to your partner.'**
  String get storyBuilderPassTo;

  /// No description provided for @storyBuilderEnd.
  ///
  /// In en, this message translates to:
  /// **'The End'**
  String get storyBuilderEnd;

  /// No description provided for @storyBuilderShare.
  ///
  /// In en, this message translates to:
  /// **'Share story card'**
  String get storyBuilderShare;

  /// No description provided for @storyBuilderCardCaption.
  ///
  /// In en, this message translates to:
  /// **'Our story, made in Duo'**
  String get storyBuilderCardCaption;

  /// No description provided for @storyBuilderShareFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not share the card. Try again.'**
  String get storyBuilderShareFailed;

  /// No description provided for @sameBrainTitle.
  ///
  /// In en, this message translates to:
  /// **'Same Brain'**
  String get sameBrainTitle;

  /// No description provided for @sameBrainBlurb.
  ///
  /// In en, this message translates to:
  /// **'Ten quick questions, ten seconds each. How alike do you think?'**
  String get sameBrainBlurb;

  /// No description provided for @sameBrainInvite.
  ///
  /// In en, this message translates to:
  /// **'Invite your partner'**
  String get sameBrainInvite;

  /// No description provided for @sameBrainWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for your partner to join…'**
  String get sameBrainWaiting;

  /// No description provided for @sameBrainJoin.
  ///
  /// In en, this message translates to:
  /// **'Join now'**
  String get sameBrainJoin;

  /// No description provided for @sameBrainJoinInvite.
  ///
  /// In en, this message translates to:
  /// **'Your partner invited you to play.'**
  String get sameBrainJoinInvite;

  /// No description provided for @sameBrainExpired.
  ///
  /// In en, this message translates to:
  /// **'This invite has expired. Send a new one.'**
  String get sameBrainExpired;

  /// No description provided for @sameBrainQuestionOf.
  ///
  /// In en, this message translates to:
  /// **'Question {number} of {total}'**
  String sameBrainQuestionOf(int number, int total);

  /// No description provided for @sameBrainSecondsLeft.
  ///
  /// In en, this message translates to:
  /// **'{seconds}s'**
  String sameBrainSecondsLeft(int seconds);

  /// No description provided for @sameBrainWaitingAnswer.
  ///
  /// In en, this message translates to:
  /// **'Waiting for your partner\'s answer…'**
  String get sameBrainWaitingAnswer;

  /// No description provided for @sameBrainMatch.
  ///
  /// In en, this message translates to:
  /// **'You matched!'**
  String get sameBrainMatch;

  /// No description provided for @sameBrainMismatch.
  ///
  /// In en, this message translates to:
  /// **'Different this time.'**
  String get sameBrainMismatch;

  /// No description provided for @sameBrainNext.
  ///
  /// In en, this message translates to:
  /// **'Next question'**
  String get sameBrainNext;

  /// No description provided for @sameBrainScoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Same Brain score'**
  String get sameBrainScoreTitle;

  /// No description provided for @sameBrainScorePercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}% Same Brain'**
  String sameBrainScorePercent(int percent);

  /// No description provided for @sameBrainShare.
  ///
  /// In en, this message translates to:
  /// **'Share score card'**
  String get sameBrainShare;

  /// No description provided for @sameBrainRematch.
  ///
  /// In en, this message translates to:
  /// **'Rematch'**
  String get sameBrainRematch;

  /// No description provided for @sameBrainCardCaption.
  ///
  /// In en, this message translates to:
  /// **'Same Brain, made in Duo'**
  String get sameBrainCardCaption;

  /// No description provided for @sameBrainErrorExpired.
  ///
  /// In en, this message translates to:
  /// **'The lobby closed after five minutes. Send a new invite.'**
  String get sameBrainErrorExpired;

  /// No description provided for @sameBrainErrorBusy.
  ///
  /// In en, this message translates to:
  /// **'A round is already in progress.'**
  String get sameBrainErrorBusy;

  /// No description provided for @sameBrainErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get sameBrainErrorGeneric;

  /// No description provided for @locationTitle.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get locationTitle;

  /// No description provided for @locationAddPlace.
  ///
  /// In en, this message translates to:
  /// **'Add place'**
  String get locationAddPlace;

  /// No description provided for @locationEditPlace.
  ///
  /// In en, this message translates to:
  /// **'Edit place'**
  String get locationEditPlace;

  /// No description provided for @locationPartnerLabel.
  ///
  /// In en, this message translates to:
  /// **'Your partner'**
  String get locationPartnerLabel;

  /// No description provided for @locationYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get locationYou;

  /// No description provided for @locationSharingTitle.
  ///
  /// In en, this message translates to:
  /// **'Share my location'**
  String get locationSharingTitle;

  /// No description provided for @locationSharingOn.
  ///
  /// In en, this message translates to:
  /// **'Your partner can see you live.'**
  String get locationSharingOn;

  /// No description provided for @locationSharingOff.
  ///
  /// In en, this message translates to:
  /// **'Your partner can\'t see you right now.'**
  String get locationSharingOff;

  /// No description provided for @locationPartnerPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused. Your partner has stopped sharing.'**
  String get locationPartnerPaused;

  /// No description provided for @locationPartnerWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for your partner\'s location'**
  String get locationPartnerWaiting;

  /// No description provided for @locationDistanceMeters.
  ///
  /// In en, this message translates to:
  /// **'{value} m away'**
  String locationDistanceMeters(String value);

  /// No description provided for @locationDistanceKilometers.
  ///
  /// In en, this message translates to:
  /// **'{value} km away'**
  String locationDistanceKilometers(String value);

  /// No description provided for @locationDistanceUnknown.
  ///
  /// In en, this message translates to:
  /// **'Turn on sharing to see the distance'**
  String get locationDistanceUnknown;

  /// No description provided for @locationPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission is off. Allow it to share your location.'**
  String get locationPermissionDenied;

  /// No description provided for @locationPermissionForever.
  ///
  /// In en, this message translates to:
  /// **'Location is blocked for Duo. Allow it in system settings.'**
  String get locationPermissionForever;

  /// No description provided for @locationServiceOff.
  ///
  /// In en, this message translates to:
  /// **'Turn on location services on this device to share.'**
  String get locationServiceOff;

  /// No description provided for @locationTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get locationTryAgain;

  /// No description provided for @locationOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get locationOpenSettings;

  /// No description provided for @locationPlacesTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved places'**
  String get locationPlacesTitle;

  /// No description provided for @locationNoPlaces.
  ///
  /// In en, this message translates to:
  /// **'No saved places yet. Add your first one.'**
  String get locationNoPlaces;

  /// No description provided for @locationPlaceName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get locationPlaceName;

  /// No description provided for @locationPlaceCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get locationPlaceCategory;

  /// No description provided for @locationCategoryFavorite.
  ///
  /// In en, this message translates to:
  /// **'Favorite'**
  String get locationCategoryFavorite;

  /// No description provided for @locationCategoryLove.
  ///
  /// In en, this message translates to:
  /// **'Love'**
  String get locationCategoryLove;

  /// No description provided for @locationCategoryHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get locationCategoryHome;

  /// No description provided for @locationCategoryWantToGo.
  ///
  /// In en, this message translates to:
  /// **'Want to go'**
  String get locationCategoryWantToGo;

  /// No description provided for @locationSavePlace.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get locationSavePlace;

  /// No description provided for @locationDeletePlace.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get locationDeletePlace;

  /// No description provided for @locationDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this place?'**
  String get locationDeleteTitle;

  /// No description provided for @locationDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'It will be removed for both of you.'**
  String get locationDeleteBody;

  /// No description provided for @locationCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get locationCancel;

  /// No description provided for @locationNameEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter a name for this place'**
  String get locationNameEmpty;

  /// No description provided for @locationNameTooLong.
  ///
  /// In en, this message translates to:
  /// **'Keep the name to {max} characters or fewer'**
  String locationNameTooLong(String max);

  /// No description provided for @locationNoCurrentFix.
  ///
  /// In en, this message translates to:
  /// **'Could not read your location. Try again when you have a signal.'**
  String get locationNoCurrentFix;

  /// No description provided for @locationSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save. Check your connection and try again.'**
  String get locationSaveFailed;

  /// No description provided for @aiTitle.
  ///
  /// In en, this message translates to:
  /// **'Problem fixer'**
  String get aiTitle;

  /// No description provided for @aiIntro.
  ///
  /// In en, this message translates to:
  /// **'Tell me what happened. I will help you both hear each other.'**
  String get aiIntro;

  /// No description provided for @aiInputHint.
  ///
  /// In en, this message translates to:
  /// **'Describe what happened'**
  String get aiInputHint;

  /// No description provided for @aiSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get aiSend;

  /// No description provided for @aiTyping.
  ///
  /// In en, this message translates to:
  /// **'Thinking…'**
  String get aiTyping;

  /// No description provided for @aiUpgradeTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'ve used your free session'**
  String get aiUpgradeTitle;

  /// No description provided for @aiUpgradeBody.
  ///
  /// In en, this message translates to:
  /// **'Go premium for unlimited sessions.'**
  String get aiUpgradeBody;

  /// No description provided for @aiUpgradeAction.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get aiUpgradeAction;

  /// No description provided for @aiCrisisBody.
  ///
  /// In en, this message translates to:
  /// **'It sounds like you may be going through something heavy. Please reach out to someone you trust or to local crisis services now.'**
  String get aiCrisisBody;

  /// No description provided for @aiSafetyBody.
  ///
  /// In en, this message translates to:
  /// **'I can\'t help mediate this one. If anyone feels unsafe, contact local emergency services or a support line.'**
  String get aiSafetyBody;

  /// No description provided for @aiFailed.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get aiFailed;

  /// No description provided for @aiWriteLetters.
  ///
  /// In en, this message translates to:
  /// **'Write apology letters'**
  String get aiWriteLetters;

  /// No description provided for @aiLetterIntro.
  ///
  /// In en, this message translates to:
  /// **'Write a short, honest apology in your own words. Your partner sees it once both letters are in.'**
  String get aiLetterIntro;

  /// No description provided for @aiLetterHint.
  ///
  /// In en, this message translates to:
  /// **'Your letter'**
  String get aiLetterHint;

  /// No description provided for @aiLetterMinimum.
  ///
  /// In en, this message translates to:
  /// **'At least 80 characters'**
  String get aiLetterMinimum;

  /// No description provided for @aiLetterSubmit.
  ///
  /// In en, this message translates to:
  /// **'Send my letter'**
  String get aiLetterSubmit;

  /// No description provided for @aiLetterWaiting.
  ///
  /// In en, this message translates to:
  /// **'Your letter is in. Waiting for your partner\'s letter.'**
  String get aiLetterWaiting;

  /// No description provided for @aiLetterTooShort.
  ///
  /// In en, this message translates to:
  /// **'Your letter needs at least 80 characters.'**
  String get aiLetterTooShort;

  /// No description provided for @aiPartnerLetterTitle.
  ///
  /// In en, this message translates to:
  /// **'Your partner\'s letter'**
  String get aiPartnerLetterTitle;

  /// No description provided for @aiAcceptApology.
  ///
  /// In en, this message translates to:
  /// **'Accept apology'**
  String get aiAcceptApology;

  /// No description provided for @aiAcceptWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'Accept this apology?'**
  String get aiAcceptWarningTitle;

  /// No description provided for @aiAcceptWarning.
  ///
  /// In en, this message translates to:
  /// **'Accepting closes this session and saves it to your history. You can always open a new session.'**
  String get aiAcceptWarning;

  /// No description provided for @aiAcceptConfirm.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get aiAcceptConfirm;

  /// No description provided for @aiCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get aiCancel;

  /// No description provided for @aiAcceptedWaiting.
  ///
  /// In en, this message translates to:
  /// **'You accepted. Waiting for your partner to accept.'**
  String get aiAcceptedWaiting;

  /// No description provided for @aiResolvedTitle.
  ///
  /// In en, this message translates to:
  /// **'Session resolved'**
  String get aiResolvedTitle;

  /// No description provided for @aiResolvedBody.
  ///
  /// In en, this message translates to:
  /// **'You both accepted. It is saved to your history.'**
  String get aiResolvedBody;

  /// No description provided for @aiHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Session history'**
  String get aiHistoryTitle;

  /// No description provided for @aiHistoryTooltip.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get aiHistoryTooltip;

  /// No description provided for @aiHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No sessions yet.'**
  String get aiHistoryEmpty;

  /// No description provided for @aiPhaseActive.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get aiPhaseActive;

  /// No description provided for @aiPhaseApology.
  ///
  /// In en, this message translates to:
  /// **'Apology letters'**
  String get aiPhaseApology;

  /// No description provided for @aiPhaseResolved.
  ///
  /// In en, this message translates to:
  /// **'Resolved'**
  String get aiPhaseResolved;

  /// No description provided for @aiNeedsReply.
  ///
  /// In en, this message translates to:
  /// **'Get an AI reply first, then write apology letters.'**
  String get aiNeedsReply;

  /// No description provided for @aiNewSession.
  ///
  /// In en, this message translates to:
  /// **'New session'**
  String get aiNewSession;

  /// No description provided for @adRewardMissed.
  ///
  /// In en, this message translates to:
  /// **'No ad to show right now. Watch a full ad to earn the unlock.'**
  String get adRewardMissed;

  /// No description provided for @adRewardPending.
  ///
  /// In en, this message translates to:
  /// **'Your reward is still being confirmed. Try again in a moment.'**
  String get adRewardPending;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navGames.
  ///
  /// In en, this message translates to:
  /// **'Games'**
  String get navGames;

  /// No description provided for @navMap.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get navMap;

  /// No description provided for @navAi.
  ///
  /// In en, this message translates to:
  /// **'AI'**
  String get navAi;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @pairHomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Pair with your partner'**
  String get pairHomeTitle;

  /// No description provided for @pairGateTitle.
  ///
  /// In en, this message translates to:
  /// **'Pair first to use this'**
  String get pairGateTitle;

  /// No description provided for @pairCardBody.
  ///
  /// In en, this message translates to:
  /// **'Link your accounts to share moods, meetups, games and the map.'**
  String get pairCardBody;

  /// No description provided for @pairCardAction.
  ///
  /// In en, this message translates to:
  /// **'Pair now'**
  String get pairCardAction;

  /// No description provided for @profileSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get profileSave;

  /// No description provided for @settingsName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get settingsName;

  /// No description provided for @settingsBirthday.
  ///
  /// In en, this message translates to:
  /// **'Birthday'**
  String get settingsBirthday;

  /// No description provided for @settingsChangePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get settingsChangePhoto;

  /// No description provided for @settingsRemovePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get settingsRemovePhoto;

  /// No description provided for @photoTooLarge.
  ///
  /// In en, this message translates to:
  /// **'That photo is too large. Try a smaller one.'**
  String get photoTooLarge;

  /// No description provided for @gamesHowTo.
  ///
  /// In en, this message translates to:
  /// **'How to play'**
  String get gamesHowTo;

  /// No description provided for @gamesModeTitle.
  ///
  /// In en, this message translates to:
  /// **'How will you play?'**
  String get gamesModeTitle;

  /// No description provided for @gamesModeTogether.
  ///
  /// In en, this message translates to:
  /// **'Together on this phone'**
  String get gamesModeTogether;

  /// No description provided for @gamesModeTogetherBody.
  ///
  /// In en, this message translates to:
  /// **'You\'re side by side and share one phone.'**
  String get gamesModeTogetherBody;

  /// No description provided for @gamesModeLongDistance.
  ///
  /// In en, this message translates to:
  /// **'Long distance'**
  String get gamesModeLongDistance;

  /// No description provided for @gamesModeLongBody.
  ///
  /// In en, this message translates to:
  /// **'Your partner joins from their own phone. The game waits until they do.'**
  String get gamesModeLongBody;

  /// No description provided for @gamesModeComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get gamesModeComingSoon;

  /// No description provided for @gamesLdInvite.
  ///
  /// In en, this message translates to:
  /// **'Invite your partner'**
  String get gamesLdInvite;

  /// No description provided for @gamesLdJoin.
  ///
  /// In en, this message translates to:
  /// **'Join the round'**
  String get gamesLdJoin;

  /// No description provided for @gamesLdJoinBody.
  ///
  /// In en, this message translates to:
  /// **'Your partner invited you to play. Join when you\'re ready.'**
  String get gamesLdJoinBody;

  /// No description provided for @gamesLdWaitJoin.
  ///
  /// In en, this message translates to:
  /// **'Waiting for your partner to join.'**
  String get gamesLdWaitJoin;

  /// No description provided for @gamesLdAnswerIntro.
  ///
  /// In en, this message translates to:
  /// **'Answer five questions about your day. Your partner will guess them.'**
  String get gamesLdAnswerIntro;

  /// No description provided for @gamesLdWaitAnswers.
  ///
  /// In en, this message translates to:
  /// **'Waiting for your partner to answer.'**
  String get gamesLdWaitAnswers;

  /// No description provided for @gamesLdGuessIntro.
  ///
  /// In en, this message translates to:
  /// **'Guess your partner\'s answers.'**
  String get gamesLdGuessIntro;

  /// No description provided for @gamesLdWaitGuess.
  ///
  /// In en, this message translates to:
  /// **'Your answers are sent. Waiting for your partner to guess.'**
  String get gamesLdWaitGuess;

  /// No description provided for @gamesLdPlayAgain.
  ///
  /// In en, this message translates to:
  /// **'Play again'**
  String get gamesLdPlayAgain;

  /// No description provided for @gamesLdBusy.
  ///
  /// In en, this message translates to:
  /// **'A round is already in progress.'**
  String get gamesLdBusy;

  /// No description provided for @gamesLdError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get gamesLdError;

  /// No description provided for @howToPlayTitle.
  ///
  /// In en, this message translates to:
  /// **'How to play'**
  String get howToPlayTitle;

  /// No description provided for @howToGuessGoal.
  ///
  /// In en, this message translates to:
  /// **'One of you answers five questions, the other guesses the answers.'**
  String get howToGuessGoal;

  /// No description provided for @howToGuessStep1.
  ///
  /// In en, this message translates to:
  /// **'Answer for yourself. Pick a choice, an emoji or a number on the slider.'**
  String get howToGuessStep1;

  /// No description provided for @howToGuessStep2.
  ///
  /// In en, this message translates to:
  /// **'Pass the phone. Your partner guesses what you picked.'**
  String get howToGuessStep2;

  /// No description provided for @howToGuessStep3.
  ///
  /// In en, this message translates to:
  /// **'At the end you see how many guesses were right.'**
  String get howToGuessStep3;

  /// No description provided for @howToWyrGoal.
  ///
  /// In en, this message translates to:
  /// **'You both pick between two options, then compare.'**
  String get howToWyrGoal;

  /// No description provided for @howToWyrStep1.
  ///
  /// In en, this message translates to:
  /// **'Read both options and pick the one you would choose.'**
  String get howToWyrStep1;

  /// No description provided for @howToWyrStep2.
  ///
  /// In en, this message translates to:
  /// **'Swipe right for option A, left for option B, or tap a button.'**
  String get howToWyrStep2;

  /// No description provided for @howToWyrStep3.
  ///
  /// In en, this message translates to:
  /// **'Add a short reason if you like, then see where you matched.'**
  String get howToWyrStep3;

  /// No description provided for @howToTwoTruthsGoal.
  ///
  /// In en, this message translates to:
  /// **'One of you hides the lie, the other finds it.'**
  String get howToTwoTruthsGoal;

  /// No description provided for @howToTwoTruthsStep1.
  ///
  /// In en, this message translates to:
  /// **'Write three statements about yourself. Mark the one that is a lie.'**
  String get howToTwoTruthsStep1;

  /// No description provided for @howToTwoTruthsStep2.
  ///
  /// In en, this message translates to:
  /// **'Hide it and pass the phone. Your partner guesses which one is the lie.'**
  String get howToTwoTruthsStep2;

  /// No description provided for @howToTwoTruthsStep3.
  ///
  /// In en, this message translates to:
  /// **'The lie is revealed after each guess.'**
  String get howToTwoTruthsStep3;

  /// No description provided for @howToStoryGoal.
  ///
  /// In en, this message translates to:
  /// **'Write one story together, taking turns, eight turns long.'**
  String get howToStoryGoal;

  /// No description provided for @howToStoryStep1.
  ///
  /// In en, this message translates to:
  /// **'Read the opening line and write the next sentence, or pick a branch.'**
  String get howToStoryStep1;

  /// No description provided for @howToStoryStep2.
  ///
  /// In en, this message translates to:
  /// **'Pass the phone after your turn so your partner can continue.'**
  String get howToStoryStep2;

  /// No description provided for @howToStoryStep3.
  ///
  /// In en, this message translates to:
  /// **'After eight turns the story ends. You can share it as a card.'**
  String get howToStoryStep3;

  /// No description provided for @howToSameGoal.
  ///
  /// In en, this message translates to:
  /// **'Answer ten questions and see how alike you think.'**
  String get howToSameGoal;

  /// No description provided for @howToSameStep1.
  ///
  /// In en, this message translates to:
  /// **'Invite your partner. Each of you joins the round on your own phone.'**
  String get howToSameStep1;

  /// No description provided for @howToSameStep2.
  ///
  /// In en, this message translates to:
  /// **'Answer each question within ten seconds. Your answer stays hidden until you both answer.'**
  String get howToSameStep2;

  /// No description provided for @howToSameStep3.
  ///
  /// In en, this message translates to:
  /// **'See how many matched, and share your score card.'**
  String get howToSameStep3;

  /// No description provided for @aiAdviceLabel.
  ///
  /// In en, this message translates to:
  /// **'A gentle note from the mediator for you'**
  String get aiAdviceLabel;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @paywallTitle.
  ///
  /// In en, this message translates to:
  /// **'Duo Premium'**
  String get paywallTitle;

  /// No description provided for @paywallBody.
  ///
  /// In en, this message translates to:
  /// **'Unlimited AI sessions and every game, every day. One purchase covers you both.'**
  String get paywallBody;

  /// No description provided for @paywallBenefitAi.
  ///
  /// In en, this message translates to:
  /// **'Unlimited AI Problem Fixer sessions'**
  String get paywallBenefitAi;

  /// No description provided for @paywallBenefitGames.
  ///
  /// In en, this message translates to:
  /// **'All five games, every day, without watching ads'**
  String get paywallBenefitGames;

  /// No description provided for @paywallBenefitBoth.
  ///
  /// In en, this message translates to:
  /// **'One purchase covers you and your partner'**
  String get paywallBenefitBoth;

  /// No description provided for @paywallMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get paywallMonthly;

  /// No description provided for @paywallYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get paywallYearly;

  /// No description provided for @paywallPriceMonth.
  ///
  /// In en, this message translates to:
  /// **'{price} / month'**
  String paywallPriceMonth(String price);

  /// No description provided for @paywallPriceYear.
  ///
  /// In en, this message translates to:
  /// **'{price} / year'**
  String paywallPriceYear(String price);

  /// No description provided for @paywallSave.
  ///
  /// In en, this message translates to:
  /// **'Save {percent}%'**
  String paywallSave(int percent);

  /// No description provided for @paywallPromoEnds.
  ///
  /// In en, this message translates to:
  /// **'Launch offer ends in {days}d {hours}h {minutes}m'**
  String paywallPromoEnds(int days, int hours, int minutes);

  /// No description provided for @paywallPurchase.
  ///
  /// In en, this message translates to:
  /// **'Go premium'**
  String get paywallPurchase;

  /// No description provided for @paywallRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get paywallRestore;

  /// No description provided for @paywallUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Purchases aren\'t available right now. Please try again later.'**
  String get paywallUnavailable;

  /// No description provided for @paywallPurchased.
  ///
  /// In en, this message translates to:
  /// **'You\'re premium. Enjoy every session.'**
  String get paywallPurchased;

  /// No description provided for @paywallRestored.
  ///
  /// In en, this message translates to:
  /// **'Purchases restored.'**
  String get paywallRestored;

  /// No description provided for @aiGoPremium.
  ///
  /// In en, this message translates to:
  /// **'Go premium'**
  String get aiGoPremium;

  /// No description provided for @gamesUpgrade.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to Premium'**
  String get gamesUpgrade;

  /// No description provided for @paywallLifetime.
  ///
  /// In en, this message translates to:
  /// **'Lifetime'**
  String get paywallLifetime;

  /// No description provided for @paywallPriceOnce.
  ///
  /// In en, this message translates to:
  /// **'{price} once, covers you both'**
  String paywallPriceOnce(String price);

  /// No description provided for @paywallOff.
  ///
  /// In en, this message translates to:
  /// **'{percent}% off'**
  String paywallOff(int percent);

  /// No description provided for @paywallNewYearBanner.
  ///
  /// In en, this message translates to:
  /// **'New Year offer: 50% off until January 31, 2027'**
  String get paywallNewYearBanner;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'ar',
    'en',
    'es',
    'fr',
    'hi',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'hi':
      return AppLocalizationsHi();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
