// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Duo';

  @override
  String get splashTagline => 'Closer, even apart.';

  @override
  String get signInTitle => 'Welcome to Duo';

  @override
  String get signInBody => 'Sign in to start pairing with your partner.';

  @override
  String get signInGoogle => 'Continue with Google';

  @override
  String get signInFailed => 'Sign-in didn\'t work. Please try again.';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingBack => 'Back';

  @override
  String get onboardingFinish => 'Finish';

  @override
  String get onboardingNameTitle => 'What should we call you?';

  @override
  String get onboardingNameHint => 'Your name';

  @override
  String get onboardingNameError => 'Enter a name up to 30 characters.';

  @override
  String get onboardingBirthTitle => 'When were you born?';

  @override
  String get onboardingBirthPick => 'Pick your birthday';

  @override
  String get onboardingBirthAdultOnly => 'You must be 18 or older to use Duo.';

  @override
  String get onboardingPhotoTitle => 'Add a photo';

  @override
  String get onboardingPhotoBody =>
      'Your partner will see it on the home screen.';

  @override
  String get onboardingPhotoAdd => 'Choose photo';

  @override
  String get onboardingPhotoSkip => 'Skip for now';

  @override
  String get onboardingLanguageTitle => 'Choose your language';

  @override
  String get onboardingConsentTitle => 'Before you start';

  @override
  String get onboardingConsentTerms => 'I agree to the Terms of Service';

  @override
  String get onboardingConsentPrivacy => 'I agree to the Privacy Policy';

  @override
  String get onboardingConsentRequired =>
      'Both agreements are required to continue.';

  @override
  String get pairingTitle => 'Pair with your partner';

  @override
  String get pairingYourCode => 'Your code';

  @override
  String pairingExpiresIn(String time) {
    return 'Expires in $time';
  }

  @override
  String get pairingExpired => 'This code has expired.';

  @override
  String get pairingNewCode => 'Get a new code';

  @override
  String get pairingEnterTitle => 'Have a partner\'s code?';

  @override
  String get pairingEnterHint => 'Enter their code';

  @override
  String get pairingEnterButton => 'Pair';

  @override
  String pairingConfirmTitle(String name) {
    return 'Pair with $name?';
  }

  @override
  String get pairingConfirmBody =>
      'You\'ll share moods, meetups and games. You can unpair later in Settings.';

  @override
  String get pairingConfirm => 'Confirm';

  @override
  String get pairingDecline => 'Not now';

  @override
  String get pairingErrorNotFound =>
      'We couldn\'t find that code. Check it and try again.';

  @override
  String get pairingErrorExpired =>
      'That code has expired. Ask your partner for a new one.';

  @override
  String get pairingErrorOwnCode =>
      'That\'s your own code. Share it with your partner instead.';

  @override
  String get pairingErrorAlreadyPaired =>
      'One of you is already paired with someone.';

  @override
  String get homeTitle => 'Home';

  @override
  String get homeComingSoon => 'Your home page arrives in the next section.';

  @override
  String get homeOpenSettings => 'Settings';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsLogout => 'Log out';

  @override
  String get settingsUnpair => 'Unpair';

  @override
  String get settingsLogoutBody => 'You\'ll need to sign in again to use Duo.';

  @override
  String get settingsDeleteAccount => 'Delete account';

  @override
  String get settingsDeleteAccountBody =>
      'This permanently deletes your account, your couple and all shared data, for both of you. This can\'t be undone.';

  @override
  String get confirmDeleteAccount => 'Delete';

  @override
  String get settingsUnpairBody =>
      'You and your partner will both be unpaired.';

  @override
  String get confirmCancel => 'Cancel';

  @override
  String get confirmLogout => 'Log out';

  @override
  String get confirmUnpair => 'Unpair';

  @override
  String get homeMeetupTitle => 'Next meetup';

  @override
  String get homeMeetupEmpty => 'No meetup planned yet.';

  @override
  String get homeMeetupSuggest => 'Suggest a meetup';

  @override
  String homeMeetupWaiting(String name) {
    return 'Waiting for $name to agree.';
  }

  @override
  String homeMeetupIncoming(String name) {
    return '$name suggested a meetup.';
  }

  @override
  String get homeMeetupAgree => 'Agree';

  @override
  String get homeMeetupSuggestAnother => 'Suggest another';

  @override
  String get homeMeetupChange => 'Change';

  @override
  String get homeMeetupNow => 'It\'s time to meet up!';

  @override
  String homeMeetupWhen(String when, String place) {
    return '$when · $place';
  }

  @override
  String get countdownDays => 'DAYS';

  @override
  String get countdownHours => 'HOURS';

  @override
  String get countdownMinutes => 'MINS';

  @override
  String get countdownSeconds => 'SECS';

  @override
  String get meetupSheetTitle => 'Plan a meetup';

  @override
  String get meetupSheetDate => 'Date';

  @override
  String get meetupSheetTime => 'Time';

  @override
  String get meetupSheetPlace => 'Where';

  @override
  String get meetupSheetPlaceHint => 'For example, our favourite café';

  @override
  String get meetupSheetPlaceError => 'Add a place, up to 60 characters.';

  @override
  String get meetupSheetSave => 'Suggest';

  @override
  String moodCardTitle(String name) {
    return '$name’s mood';
  }

  @override
  String get moodNotShared => 'Not shared yet.';

  @override
  String get moodUpdateMine => 'Update my mood';

  @override
  String get moodSheetTitle => 'How are you feeling?';

  @override
  String get moodEcstatic => 'Ecstatic';

  @override
  String get moodHappy => 'Happy';

  @override
  String get moodCalm => 'Calm';

  @override
  String get moodNeutral => 'Neutral';

  @override
  String get moodTired => 'Tired';

  @override
  String get moodStressed => 'Stressed';

  @override
  String get moodSad => 'Sad';

  @override
  String get moodAnxious => 'Anxious';

  @override
  String get moodAngry => 'Angry';

  @override
  String get moodLonely => 'Lonely';

  @override
  String get moodSick => 'Sick';

  @override
  String get moodExcited => 'Excited';

  @override
  String get updatedJustNow => 'Updated just now';

  @override
  String updatedMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes ago',
      one: '1 minute ago',
    );
    return 'Updated $_temp0';
  }

  @override
  String updatedHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: '1 hour ago',
    );
    return 'Updated $_temp0';
  }

  @override
  String updatedDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return 'Updated $_temp0';
  }

  @override
  String get affectionCardTitle => 'Closeness needs';

  @override
  String affectionCardPartner(String name) {
    return '$name’s needs';
  }

  @override
  String get affectionLevel1 => 'Just want a hug';

  @override
  String get affectionLevel2 => 'Craving closeness';

  @override
  String get affectionLevel3 => 'Miss you deeply';

  @override
  String get affectionLevel4 => 'Need quality time';

  @override
  String get affectionLevel5 => 'Want you here now';

  @override
  String get affectionUpdateMine => 'Update my needs';

  @override
  String get affectionSheetTitle => 'What do you need right now?';

  @override
  String get affectionSave => 'Save';

  @override
  String get affectionHide => 'Hide this card';

  @override
  String get affectionShow => 'Show this card';

  @override
  String get affectionHiddenByMe =>
      'You\'ve hidden this card. It stays hidden for your partner too.';

  @override
  String affectionHiddenByPartner(String name) {
    return '$name has hidden this card, so it\'s hidden for you too.';
  }

  @override
  String get homePartnerFallback => 'Your partner';

  @override
  String get homeSaveError => 'Couldn\'t save. Please try again.';

  @override
  String get homeLoadError => 'Couldn\'t load this. Pull down to try again.';

  @override
  String get gamesTitle => 'Games';

  @override
  String get gamesGuessTitle => 'Guess My Day';

  @override
  String get gamesGuessBlurb => 'One answers, the other guesses.';

  @override
  String get gamesWyrTitle => 'Would You Rather';

  @override
  String get wyrLdBlurb =>
      'Invite your partner. Each of you picks on your own phone, then you see where you match.';

  @override
  String get wyrLdInvite => 'Invite your partner';

  @override
  String get wyrLdJoin => 'Join now';

  @override
  String get wyrLdJoinInvite => 'Your partner invited you to play.';

  @override
  String get wyrLdWaiting => 'Waiting for your partner to join…';

  @override
  String get wyrLdWaitingAnswer =>
      'Your picks are in. Waiting for your partner to finish…';

  @override
  String get wyrLdExpired => 'That invite has expired. Send a new one.';

  @override
  String get wyrLdRematch => 'Play again';

  @override
  String get wyrLdErrorBusy => 'A round is already open.';

  @override
  String get wyrLdErrorExpired => 'That invite has expired.';

  @override
  String get wyrLdErrorGeneric => 'Something went wrong. Try again.';

  @override
  String get tnlLdSubmit => 'Send to your partner';

  @override
  String get tnlLdWaitingGuess =>
      'Waiting for your partner to guess the lie...';

  @override
  String get tnlLdErrorBusy => 'There is still a round waiting for its guess.';

  @override
  String get tnlLdErrorGeneric => 'Something went wrong. Try again.';

  @override
  String get tnlLdWriterCaught => 'Your partner caught the lie!';

  @override
  String get tnlLdWriterMissed => 'Your partner didn\'t catch the lie.';

  @override
  String get gamesWyrBlurb => 'Pick a side, then see where you match.';

  @override
  String get gamesComingSoon => 'Coming soon';

  @override
  String get gamesFreeRoundLeft => 'Free round today';

  @override
  String get gamesLocked => 'Unlock today to play';

  @override
  String get gamesPlay => 'Play';

  @override
  String get gamesUnlockTitle => 'Unlock today';

  @override
  String get gamesUnlockBody => 'Watch 3 short ads to play every game today.';

  @override
  String gamesAdsProgress(int done, int total) {
    return '$done/$total ads watched';
  }

  @override
  String get gamesWatchAd => 'Watch an ad';

  @override
  String get gamesPassPhone => 'Pass the phone to your partner. No peeking!';

  @override
  String get gamesReady => 'I\'m ready';

  @override
  String get gamesAnswerPrompt => 'Answer for yourself';

  @override
  String get gamesGuessPrompt => 'Guess what they picked';

  @override
  String gamesQuestionCount(int current, int total) {
    return 'Question $current of $total';
  }

  @override
  String get gamesNext => 'Next';

  @override
  String get gamesFinish => 'See result';

  @override
  String gamesScore(int score, int total) {
    return '$score of $total right';
  }

  @override
  String get gamesPlayAgain => 'Play again';

  @override
  String get gamesBackToHub => 'Back to games';

  @override
  String gamesWyrSame(int count) {
    return '$count/10 same brain';
  }

  @override
  String get gamesOptionA => 'Option A';

  @override
  String get gamesOptionB => 'Option B';

  @override
  String get gamesMatch => 'Match';

  @override
  String get gamesMismatch => 'Different';

  @override
  String get gamesWhyLabel => 'Why? (optional)';

  @override
  String get gamesWhyHint => 'One line about your choice';

  @override
  String get gamesSwipeHint =>
      'Swipe right for A, left for B, or tap a button.';

  @override
  String gamesSliderValue(int value) {
    return 'Your answer: $value of 5';
  }

  @override
  String get settingsLanguage => 'Language';

  @override
  String get twoTruthsTitle => 'Two Truths & a Lie';

  @override
  String get twoTruthsBlurb =>
      'Three statements, one lie. Can your partner spot it?';

  @override
  String get twoTruthsWriteTitle => 'Write three statements';

  @override
  String twoTruthsStatementLabel(int number) {
    return 'Statement $number';
  }

  @override
  String get twoTruthsLieLabel => 'This one is the lie';

  @override
  String get twoTruthsSubmit => 'Hide it and pass the phone';

  @override
  String get twoTruthsError => 'Fill in all three and mark the lie.';

  @override
  String get twoTruthsGuessTitle => 'Which one is the lie?';

  @override
  String get twoTruthsGuessButton => 'Guess this one';

  @override
  String get twoTruthsRightGuess => 'You caught it!';

  @override
  String get twoTruthsWrongGuess => 'Not this time.';

  @override
  String twoTruthsRevealLie(int number) {
    return 'The lie was statement $number.';
  }

  @override
  String get sbLdWaiting =>
      'Waiting for your partner to write the next line...';

  @override
  String get sbLdStart => 'Start a new story';

  @override
  String get sbLdErrorBusy => 'Another story is still being written.';

  @override
  String get sbLdErrorGeneric => 'Something went wrong. Try again.';

  @override
  String get sbLdYou => 'You';

  @override
  String get sbLdPartner => 'Partner';

  @override
  String get storyBuilderTitle => 'Story Builder';

  @override
  String get storyBuilderBlurb =>
      'Take turns writing a story, eight turns long.';

  @override
  String storyBuilderTurnOf(int number, int total) {
    return 'Turn $number of $total';
  }

  @override
  String get storyBuilderSeedLabel => 'Start with this';

  @override
  String get storyBuilderSentenceHint => 'Write the next sentence';

  @override
  String get storyBuilderOrPick => 'Or pick a branch';

  @override
  String get storyBuilderAdd => 'Add to the story';

  @override
  String get storyBuilderEmpty => 'Write a sentence first.';

  @override
  String get storyBuilderPassTo => 'Pass the phone to your partner.';

  @override
  String get storyBuilderEnd => 'The End';

  @override
  String get storyBuilderShare => 'Share story card';

  @override
  String get storyBuilderCardCaption => 'Our story, made in Duo';

  @override
  String get storyBuilderShareFailed => 'Could not share the card. Try again.';

  @override
  String get sameBrainTitle => 'Same Brain';

  @override
  String get sameBrainBlurb =>
      'Ten quick questions, ten seconds each. How alike do you think?';

  @override
  String get sameBrainInvite => 'Invite your partner';

  @override
  String get sameBrainWaiting => 'Waiting for your partner to join…';

  @override
  String get sameBrainJoin => 'Join now';

  @override
  String get sameBrainJoinInvite => 'Your partner invited you to play.';

  @override
  String get sameBrainExpired => 'This invite has expired. Send a new one.';

  @override
  String sameBrainQuestionOf(int number, int total) {
    return 'Question $number of $total';
  }

  @override
  String sameBrainSecondsLeft(int seconds) {
    return '${seconds}s';
  }

  @override
  String get sameBrainWaitingAnswer => 'Waiting for your partner\'s answer…';

  @override
  String get sameBrainMatch => 'You matched!';

  @override
  String get sameBrainMismatch => 'Different this time.';

  @override
  String get sameBrainNext => 'Next question';

  @override
  String get sameBrainScoreTitle => 'Your Same Brain score';

  @override
  String sameBrainScorePercent(int percent) {
    return '$percent% Same Brain';
  }

  @override
  String get sameBrainShare => 'Share score card';

  @override
  String get sameBrainRematch => 'Rematch';

  @override
  String get sameBrainCardCaption => 'Same Brain, made in Duo';

  @override
  String get sameBrainErrorExpired =>
      'The lobby closed after five minutes. Send a new invite.';

  @override
  String get sameBrainErrorBusy => 'A round is already in progress.';

  @override
  String get sameBrainErrorGeneric => 'Something went wrong. Please try again.';

  @override
  String get locationTitle => 'Location';

  @override
  String get locationAddPlace => 'Add place';

  @override
  String get locationEditPlace => 'Edit place';

  @override
  String get locationPartnerLabel => 'Your partner';

  @override
  String get locationYou => 'You';

  @override
  String get locationSharingTitle => 'Share my location';

  @override
  String get locationSharingOn => 'Your partner can see you live.';

  @override
  String get locationSharingOff => 'Your partner can\'t see you right now.';

  @override
  String get locationPartnerPaused =>
      'Paused. Your partner has stopped sharing.';

  @override
  String get locationPartnerWaiting => 'Waiting for your partner\'s location';

  @override
  String locationDistanceMeters(String value) {
    return '$value m away';
  }

  @override
  String locationDistanceKilometers(String value) {
    return '$value km away';
  }

  @override
  String get locationDistanceUnknown => 'Turn on sharing to see the distance';

  @override
  String get locationPermissionDenied =>
      'Location permission is off. Allow it to share your location.';

  @override
  String get locationPermissionForever =>
      'Location is blocked for Duo. Allow it in system settings.';

  @override
  String get locationServiceOff =>
      'Turn on location services on this device to share.';

  @override
  String get locationTryAgain => 'Try again';

  @override
  String get locationOpenSettings => 'Open settings';

  @override
  String get locationPlacesTitle => 'Saved places';

  @override
  String get locationNoPlaces => 'No saved places yet. Add your first one.';

  @override
  String get locationPlaceName => 'Name';

  @override
  String get locationPlaceCategory => 'Category';

  @override
  String get locationCategoryFavorite => 'Favorite';

  @override
  String get locationCategoryLove => 'Love';

  @override
  String get locationCategoryHome => 'Home';

  @override
  String get locationCategoryWantToGo => 'Want to go';

  @override
  String get locationSavePlace => 'Save';

  @override
  String get locationDeletePlace => 'Delete';

  @override
  String get locationDeleteTitle => 'Delete this place?';

  @override
  String get locationDeleteBody => 'It will be removed for both of you.';

  @override
  String get locationCancel => 'Cancel';

  @override
  String get locationNameEmpty => 'Enter a name for this place';

  @override
  String locationNameTooLong(String max) {
    return 'Keep the name to $max characters or fewer';
  }

  @override
  String get locationNoCurrentFix =>
      'Could not read your location. Try again when you have a signal.';

  @override
  String get locationSaveFailed =>
      'Could not save. Check your connection and try again.';

  @override
  String get aiTitle => 'Problem fixer';

  @override
  String get aiIntro =>
      'Tell me what happened. I will help you both hear each other.';

  @override
  String get aiInputHint => 'Describe what happened';

  @override
  String get aiSend => 'Send';

  @override
  String get aiTyping => 'Thinking…';

  @override
  String get aiUpgradeTitle => 'You\'ve used your free session';

  @override
  String get aiUpgradeBody => 'Go premium for unlimited sessions.';

  @override
  String get aiUpgradeAction => 'Got it';

  @override
  String get aiCrisisBody =>
      'It sounds like you may be going through something heavy. Please reach out to someone you trust or to local crisis services now.';

  @override
  String get aiSafetyBody =>
      'I can\'t help mediate this one. If anyone feels unsafe, contact local emergency services or a support line.';

  @override
  String get aiFailed => 'Something went wrong. Please try again.';

  @override
  String get aiWriteLetters => 'Write apology letters';

  @override
  String get aiLetterIntro =>
      'Write a short, honest apology in your own words. Your partner sees it once both letters are in.';

  @override
  String get aiLetterHint => 'Your letter';

  @override
  String get aiLetterMinimum => 'At least 80 characters';

  @override
  String get aiLetterSubmit => 'Send my letter';

  @override
  String get aiLetterWaiting =>
      'Your letter is in. Waiting for your partner\'s letter.';

  @override
  String get aiLetterTooShort => 'Your letter needs at least 80 characters.';

  @override
  String get aiPartnerLetterTitle => 'Your partner\'s letter';

  @override
  String get aiAcceptApology => 'Accept apology';

  @override
  String get aiAcceptWarningTitle => 'Accept this apology?';

  @override
  String get aiAcceptWarning =>
      'Accepting closes this session and saves it to your history. You can always open a new session.';

  @override
  String get aiAcceptConfirm => 'Accept';

  @override
  String get aiCancel => 'Cancel';

  @override
  String get aiAcceptedWaiting =>
      'You accepted. Waiting for your partner to accept.';

  @override
  String get aiResolvedTitle => 'Session resolved';

  @override
  String get aiResolvedBody =>
      'You both accepted. It is saved to your history.';

  @override
  String get aiHistoryTitle => 'Session history';

  @override
  String get aiHistoryTooltip => 'History';

  @override
  String get aiHistoryEmpty => 'No sessions yet.';

  @override
  String get aiPhaseActive => 'In progress';

  @override
  String get aiPhaseApology => 'Apology letters';

  @override
  String get aiPhaseResolved => 'Resolved';

  @override
  String get aiNeedsReply =>
      'Get an AI reply first, then write apology letters.';

  @override
  String get aiNewSession => 'New session';

  @override
  String get adRewardMissed =>
      'No ad to show right now. Watch a full ad to earn the unlock.';

  @override
  String get adRewardPending =>
      'Your reward is still being confirmed. Try again in a moment.';

  @override
  String get navHome => 'Home';

  @override
  String get navGames => 'Games';

  @override
  String get navMap => 'Map';

  @override
  String get navAi => 'AI';

  @override
  String get navProfile => 'Profile';

  @override
  String get pairHomeTitle => 'Pair with your partner';

  @override
  String get pairGateTitle => 'Pair first to use this';

  @override
  String get pairCardBody =>
      'Link your accounts to share moods, meetups, games and the map.';

  @override
  String get pairCardAction => 'Pair now';

  @override
  String get profileSave => 'Save';

  @override
  String get settingsName => 'Name';

  @override
  String get settingsBirthday => 'Birthday';

  @override
  String get settingsChangePhoto => 'Change photo';

  @override
  String get settingsRemovePhoto => 'Remove photo';

  @override
  String get photoTooLarge => 'That photo is too large. Try a smaller one.';

  @override
  String get gamesHowTo => 'How to play';

  @override
  String get gamesModeTitle => 'How will you play?';

  @override
  String get gamesModeTogether => 'Together on this phone';

  @override
  String get gamesModeTogetherBody =>
      'You\'re side by side and share one phone.';

  @override
  String get gamesModeLongDistance => 'Long distance';

  @override
  String get gamesModeLongBody =>
      'Your partner joins from their own phone. The game waits until they do.';

  @override
  String get gamesModeComingSoon => 'Coming soon';

  @override
  String get gamesLdInvite => 'Invite your partner';

  @override
  String get gamesLdJoin => 'Join the round';

  @override
  String get gamesLdJoinBody =>
      'Your partner invited you to play. Join when you\'re ready.';

  @override
  String get gamesLdWaitJoin => 'Waiting for your partner to join.';

  @override
  String get gamesLdAnswerIntro =>
      'Answer five questions about your day. Your partner will guess them.';

  @override
  String get gamesLdWaitAnswers => 'Waiting for your partner to answer.';

  @override
  String get gamesLdGuessIntro => 'Guess your partner\'s answers.';

  @override
  String get gamesLdWaitGuess =>
      'Your answers are sent. Waiting for your partner to guess.';

  @override
  String get gamesLdPlayAgain => 'Play again';

  @override
  String get gamesLdBusy => 'A round is already in progress.';

  @override
  String get gamesLdError => 'Something went wrong. Try again.';

  @override
  String get howToPlayTitle => 'How to play';

  @override
  String get howToGuessGoal =>
      'One of you answers five questions, the other guesses the answers.';

  @override
  String get howToGuessStep1 =>
      'Answer for yourself. Pick a choice, an emoji or a number on the slider.';

  @override
  String get howToGuessStep2 =>
      'Pass the phone. Your partner guesses what you picked.';

  @override
  String get howToGuessStep3 =>
      'At the end you see how many guesses were right.';

  @override
  String get howToWyrGoal => 'You both pick between two options, then compare.';

  @override
  String get howToWyrStep1 =>
      'Read both options and pick the one you would choose.';

  @override
  String get howToWyrStep2 =>
      'Swipe right for option A, left for option B, or tap a button.';

  @override
  String get howToWyrStep3 =>
      'Add a short reason if you like, then see where you matched.';

  @override
  String get howToTwoTruthsGoal =>
      'One of you hides the lie, the other finds it.';

  @override
  String get howToTwoTruthsStep1 =>
      'Write three statements about yourself. Mark the one that is a lie.';

  @override
  String get howToTwoTruthsStep2 =>
      'Hide it and pass the phone. Your partner guesses which one is the lie.';

  @override
  String get howToTwoTruthsStep3 => 'The lie is revealed after each guess.';

  @override
  String get howToStoryGoal =>
      'Write one story together, taking turns, eight turns long.';

  @override
  String get howToStoryStep1 =>
      'Read the opening line and write the next sentence, or pick a branch.';

  @override
  String get howToStoryStep2 =>
      'Pass the phone after your turn so your partner can continue.';

  @override
  String get howToStoryStep3 =>
      'After eight turns the story ends. You can share it as a card.';

  @override
  String get howToSameGoal =>
      'Answer ten questions and see how alike you think.';

  @override
  String get howToSameStep1 =>
      'Invite your partner. Each of you joins the round on your own phone.';

  @override
  String get howToSameStep2 =>
      'Answer each question within ten seconds. Your answer stays hidden until you both answer.';

  @override
  String get howToSameStep3 =>
      'See how many matched, and share your score card.';

  @override
  String get aiAdviceLabel => 'A gentle note from the mediator for you';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get paywallTitle => 'Duo Premium';

  @override
  String get paywallBody =>
      'Unlimited AI sessions and every game, every day. One purchase covers you both.';

  @override
  String get paywallBenefitAi => 'Unlimited AI Problem Fixer sessions';

  @override
  String get paywallBenefitGames =>
      'All five games, every day, without watching ads';

  @override
  String get paywallBenefitBoth => 'One purchase covers you and your partner';

  @override
  String get paywallMonthly => 'Monthly';

  @override
  String get paywallYearly => 'Yearly';

  @override
  String paywallPriceMonth(String price) {
    return '$price / month';
  }

  @override
  String paywallPriceYear(String price) {
    return '$price / year';
  }

  @override
  String paywallSave(int percent) {
    return 'Save $percent%';
  }

  @override
  String paywallPromoEnds(int days, int hours, int minutes) {
    return 'Launch offer ends in ${days}d ${hours}h ${minutes}m';
  }

  @override
  String get paywallPurchase => 'Go premium';

  @override
  String get paywallRestore => 'Restore purchases';

  @override
  String get paywallUnavailable =>
      'Purchases aren\'t available right now. Please try again later.';

  @override
  String get paywallPurchased => 'You\'re premium. Enjoy every session.';

  @override
  String get paywallRestored => 'Purchases restored.';

  @override
  String get aiGoPremium => 'Go premium';

  @override
  String get gamesUpgrade => 'Upgrade to Premium';

  @override
  String get paywallLifetime => 'Lifetime';

  @override
  String paywallPriceOnce(String price) {
    return '$price once, covers you both';
  }

  @override
  String paywallOff(int percent) {
    return '$percent% off';
  }

  @override
  String get paywallNewYearBanner =>
      'New Year offer: 50% off until January 31, 2027';
}
