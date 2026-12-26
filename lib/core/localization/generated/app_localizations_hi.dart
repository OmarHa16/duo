// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appName => 'Duo';

  @override
  String get splashTagline => 'दूर रहकर भी करीब।';

  @override
  String get signInTitle => 'Duo में आपका स्वागत है';

  @override
  String get signInBody => 'अपने साथी से जुड़ने के लिए साइन इन करें।';

  @override
  String get signInGoogle => 'Google से जारी रखें';

  @override
  String get signInFailed => 'साइन इन नहीं हो सका। कृपया फिर से कोशिश करें।';

  @override
  String get onboardingNext => 'आगे';

  @override
  String get onboardingBack => 'पीछे';

  @override
  String get onboardingFinish => 'समाप्त करें';

  @override
  String get onboardingNameTitle => 'हम आपको किस नाम से बुलाएँ?';

  @override
  String get onboardingNameHint => 'आपका नाम';

  @override
  String get onboardingNameError => '30 अक्षरों तक का नाम लिखें।';

  @override
  String get onboardingBirthTitle => 'आपका जन्म कब हुआ था?';

  @override
  String get onboardingBirthPick => 'अपनी जन्मतिथि चुनें';

  @override
  String get onboardingBirthAdultOnly =>
      'Duo इस्तेमाल करने के लिए आपकी उम्र 18 या उससे अधिक होनी चाहिए।';

  @override
  String get onboardingPhotoTitle => 'फ़ोटो जोड़ें';

  @override
  String get onboardingPhotoBody => 'आपका साथी इसे होम स्क्रीन पर देखेगा।';

  @override
  String get onboardingPhotoAdd => 'फ़ोटो चुनें';

  @override
  String get onboardingPhotoSkip => 'अभी छोड़ें';

  @override
  String get onboardingLanguageTitle => 'अपनी भाषा चुनें';

  @override
  String get onboardingConsentTitle => 'शुरू करने से पहले';

  @override
  String get onboardingConsentTerms => 'मैं सेवा की शर्तों से सहमत हूँ';

  @override
  String get onboardingConsentPrivacy => 'मैं गोपनीयता नीति से सहमत हूँ';

  @override
  String get onboardingConsentRequired =>
      'आगे बढ़ने के लिए दोनों समझौतों से सहमत होना ज़रूरी है।';

  @override
  String get pairingTitle => 'अपने साथी से जुड़ें';

  @override
  String get pairingYourCode => 'आपका कोड';

  @override
  String pairingExpiresIn(String time) {
    return '$time में समाप्त';
  }

  @override
  String get pairingExpired => 'यह कोड समाप्त हो चुका है।';

  @override
  String get pairingNewCode => 'नया कोड लें';

  @override
  String get pairingEnterTitle => 'साथी का कोड है?';

  @override
  String get pairingEnterHint => 'उनका कोड लिखें';

  @override
  String get pairingEnterButton => 'जुड़ें';

  @override
  String pairingConfirmTitle(String name) {
    return '$name से जुड़ें?';
  }

  @override
  String get pairingConfirmBody =>
      'आप मूड, मुलाकात की योजनाएँ और खेल साझा करेंगे। बाद में सेटिंग्स में अलग हो सकते हैं।';

  @override
  String get pairingConfirm => 'पुष्टि करें';

  @override
  String get pairingDecline => 'अभी नहीं';

  @override
  String get pairingErrorNotFound =>
      'यह कोड नहीं मिला। जाँचकर फिर से कोशिश करें।';

  @override
  String get pairingErrorExpired =>
      'यह कोड समाप्त हो चुका है। साथी से नया कोड माँगें।';

  @override
  String get pairingErrorOwnCode =>
      'यह आपका अपना कोड है। इसे अपने साथी के साथ साझा करें।';

  @override
  String get pairingErrorAlreadyPaired =>
      'आप दोनों में से एक पहले से किसी और से जुड़ा है।';

  @override
  String get homeTitle => 'होम';

  @override
  String get homeComingSoon => 'आपका होम पेज अगले भाग में आएगा।';

  @override
  String get homeOpenSettings => 'सेटिंग्स';

  @override
  String get settingsTitle => 'सेटिंग्स';

  @override
  String get settingsLogout => 'लॉग आउट';

  @override
  String get settingsUnpair => 'जुड़ाव हटाएँ';

  @override
  String get settingsLogoutBody =>
      'Duo इस्तेमाल करने के लिए आपको दोबारा साइन इन करना होगा।';

  @override
  String get settingsDeleteAccount => 'खाता हटाएं';

  @override
  String get settingsDeleteAccountBody =>
      'इससे आपका खाता, आपका जोड़ा और सभी साझा डेटा, आप दोनों के लिए, स्थायी रूप से हट जाएगा। इसे वापस नहीं किया जा सकता।';

  @override
  String get confirmDeleteAccount => 'हटाएं';

  @override
  String get settingsUnpairBody => 'आप और आपका साथी दोनों अलग हो जाएँगे।';

  @override
  String get confirmCancel => 'रद्द करें';

  @override
  String get confirmLogout => 'लॉग आउट';

  @override
  String get confirmUnpair => 'जुड़ाव हटाएँ';

  @override
  String get homeMeetupTitle => 'अगली मुलाकात';

  @override
  String get homeMeetupEmpty => 'अभी कोई मुलाकात तय नहीं है।';

  @override
  String get homeMeetupSuggest => 'मुलाकात का सुझाव दें';

  @override
  String homeMeetupWaiting(String name) {
    return '$name की सहमति का इंतज़ार है।';
  }

  @override
  String homeMeetupIncoming(String name) {
    return '$name ने एक मुलाकात सुझाई है।';
  }

  @override
  String get homeMeetupAgree => 'सहमत हैं';

  @override
  String get homeMeetupSuggestAnother => 'कोई और सुझाएँ';

  @override
  String get homeMeetupChange => 'बदलें';

  @override
  String get homeMeetupNow => 'मिलने का समय हो गया है!';

  @override
  String homeMeetupWhen(String when, String place) {
    return '$when · $place';
  }

  @override
  String get countdownDays => 'दिन';

  @override
  String get countdownHours => 'घंटे';

  @override
  String get countdownMinutes => 'मिनट';

  @override
  String get countdownSeconds => 'सेकंड';

  @override
  String get meetupSheetTitle => 'मुलाकात की योजना बनाएँ';

  @override
  String get meetupSheetDate => 'तारीख';

  @override
  String get meetupSheetTime => 'समय';

  @override
  String get meetupSheetPlace => 'जगह';

  @override
  String get meetupSheetPlaceHint => 'जैसे, हमारा पसंदीदा कैफ़े';

  @override
  String get meetupSheetPlaceError => 'जगह लिखें, 60 अक्षरों तक।';

  @override
  String get meetupSheetSave => 'सुझाएँ';

  @override
  String moodCardTitle(String name) {
    return '$name का मूड';
  }

  @override
  String get moodNotShared => 'अभी तक साझा नहीं किया गया।';

  @override
  String get moodUpdateMine => 'मेरा मूड बदलें';

  @override
  String get moodSheetTitle => 'आप कैसा महसूस कर रहे हैं?';

  @override
  String get moodEcstatic => 'बेहद खुश';

  @override
  String get moodHappy => 'खुश';

  @override
  String get moodCalm => 'शांत';

  @override
  String get moodNeutral => 'सामान्य';

  @override
  String get moodTired => 'थका हुआ';

  @override
  String get moodStressed => 'तनाव में';

  @override
  String get moodSad => 'उदास';

  @override
  String get moodAnxious => 'बेचैन';

  @override
  String get moodAngry => 'गुस्से में';

  @override
  String get moodLonely => 'अकेला';

  @override
  String get moodSick => 'बीमार';

  @override
  String get moodExcited => 'उत्साहित';

  @override
  String get updatedJustNow => 'अभी अपडेट किया गया';

  @override
  String updatedMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count मिनट पहले अपडेट किया गया',
    );
    return '$_temp0';
  }

  @override
  String updatedHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count घंटे पहले अपडेट किया गया',
    );
    return '$_temp0';
  }

  @override
  String updatedDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन पहले अपडेट किया गया',
    );
    return '$_temp0';
  }

  @override
  String get affectionCardTitle => 'नज़दीकी की ज़रूरतें';

  @override
  String affectionCardPartner(String name) {
    return '$name की ज़रूरतें';
  }

  @override
  String get affectionLevel1 => 'बस एक गले लगना है';

  @override
  String get affectionLevel2 => 'नज़दीकी की चाह';

  @override
  String get affectionLevel3 => 'तुम्हारी बहुत याद आ रही है';

  @override
  String get affectionLevel4 => 'क्वालिटी टाइम की ज़रूरत';

  @override
  String get affectionLevel5 => 'अभी तुम्हारा साथ चाहिए';

  @override
  String get affectionUpdateMine => 'मेरी ज़रूरतें बदलें';

  @override
  String get affectionSheetTitle => 'अभी आपको क्या चाहिए?';

  @override
  String get affectionSave => 'सहेजें';

  @override
  String get affectionHide => 'यह कार्ड छिपाएँ';

  @override
  String get affectionShow => 'यह कार्ड दिखाएँ';

  @override
  String get affectionHiddenByMe =>
      'आपने यह कार्ड छिपाया है। यह आपके साथी के लिए भी छिपा रहेगा।';

  @override
  String affectionHiddenByPartner(String name) {
    return '$name ने यह कार्ड छिपाया है, इसलिए यह आपके लिए भी छिपा है।';
  }

  @override
  String get homePartnerFallback => 'आपका साथी';

  @override
  String get homeSaveError => 'सहेजा नहीं जा सका। फिर से कोशिश करें।';

  @override
  String get homeLoadError =>
      'लोड नहीं हो सका। दोबारा कोशिश के लिए नीचे खींचें।';

  @override
  String get gamesTitle => 'खेल';

  @override
  String get gamesGuessTitle => 'मेरा दिन अंदाज़ा लगाओ';

  @override
  String get gamesGuessBlurb => 'एक जवाब देता है, दूसरा अंदाज़ा लगाता है।';

  @override
  String get gamesWyrTitle => 'आप क्या चुनेंगे?';

  @override
  String get wyrLdBlurb =>
      'अपने साथी को आमंत्रित करें। आप दोनों अपने-अपने फ़ोन पर चुनेंगे, फिर देखेंगे कहाँ मेल है।';

  @override
  String get wyrLdInvite => 'साथी को आमंत्रित करें';

  @override
  String get wyrLdJoin => 'अभी जुड़ें';

  @override
  String get wyrLdJoinInvite => 'आपके साथी ने आपको खेलने के लिए बुलाया है।';

  @override
  String get wyrLdWaiting => 'आपके साथी के जुड़ने का इंतज़ार है…';

  @override
  String get wyrLdWaitingAnswer =>
      'आपके चुनाव दर्ज हो गए हैं। साथी के पूरा करने का इंतज़ार है…';

  @override
  String get wyrLdExpired => 'यह आमंत्रण समाप्त हो गया है। नया भेजें।';

  @override
  String get wyrLdRematch => 'फिर से खेलें';

  @override
  String get wyrLdErrorBusy => 'एक खेल पहले से खुला है।';

  @override
  String get wyrLdErrorExpired => 'यह आमंत्रण समाप्त हो गया है।';

  @override
  String get wyrLdErrorGeneric => 'कुछ गलत हुआ। फिर से कोशिश करें।';

  @override
  String get tnlLdSubmit => 'साथी को भेजें';

  @override
  String get tnlLdWaitingGuess => 'आपके साथी के झूठ पहचानने का इंतज़ार है...';

  @override
  String get tnlLdErrorBusy => 'एक राउंड अभी भी अनुमान का इंतज़ार कर रहा है।';

  @override
  String get tnlLdErrorGeneric => 'कुछ गलत हो गया। फिर से कोशिश करें।';

  @override
  String get tnlLdWriterCaught => 'आपके साथी ने झूठ पहचान लिया!';

  @override
  String get tnlLdWriterMissed => 'आपके साथी ने झूठ नहीं पहचाना।';

  @override
  String get gamesWyrBlurb => 'एक पक्ष चुनें, फिर देखें कहाँ मेल है।';

  @override
  String get gamesComingSoon => 'जल्द आ रहा है';

  @override
  String get gamesFreeRoundLeft => 'आज एक मुफ़्त राउंड';

  @override
  String get gamesLocked => 'खेलने के लिए आज अनलॉक करें';

  @override
  String get gamesPlay => 'खेलें';

  @override
  String get gamesUnlockTitle => 'आज अनलॉक करें';

  @override
  String get gamesUnlockBody => 'आज हर गेम खेलने के लिए 3 छोटे विज्ञापन देखें।';

  @override
  String gamesAdsProgress(int done, int total) {
    return '$done/$total विज्ञापन देखे गए';
  }

  @override
  String get gamesWatchAd => 'विज्ञापन देखें';

  @override
  String get gamesPassPhone => 'फ़ोन अपने साथी को दें। झाँकना मना है!';

  @override
  String get gamesReady => 'मैं तैयार हूँ';

  @override
  String get gamesAnswerPrompt => 'अपना जवाब दें';

  @override
  String get gamesGuessPrompt => 'उन्होंने क्या चुना, अंदाज़ा लगाएँ';

  @override
  String gamesQuestionCount(int current, int total) {
    return 'प्रश्न $current / $total';
  }

  @override
  String get gamesNext => 'आगे';

  @override
  String get gamesFinish => 'परिणाम देखें';

  @override
  String gamesScore(int score, int total) {
    return '$total में से $score सही';
  }

  @override
  String get gamesPlayAgain => 'फिर से खेलें';

  @override
  String get gamesBackToHub => 'खेलों पर वापस जाएँ';

  @override
  String gamesWyrSame(int count) {
    return '$count/10 एक ही सोच';
  }

  @override
  String get gamesOptionA => 'विकल्प A';

  @override
  String get gamesOptionB => 'विकल्प B';

  @override
  String get gamesMatch => 'मेल';

  @override
  String get gamesMismatch => 'अलग';

  @override
  String get gamesWhyLabel => 'क्यों? (वैकल्पिक)';

  @override
  String get gamesWhyHint => 'अपनी पसंद पर एक पंक्ति';

  @override
  String get gamesSwipeHint =>
      'A के लिए दाएँ, B के लिए बाएँ स्वाइप करें, या बटन दबाएँ।';

  @override
  String gamesSliderValue(int value) {
    return 'आपका जवाब: 5 में से $value';
  }

  @override
  String get settingsLanguage => 'भाषा';

  @override
  String get twoTruthsTitle => 'दो सच और एक झूठ';

  @override
  String get twoTruthsBlurb =>
      'तीन बातें, एक झूठ। क्या आपका साथी उसे पहचान पाएगा?';

  @override
  String get twoTruthsWriteTitle => 'तीन बातें लिखें';

  @override
  String twoTruthsStatementLabel(int number) {
    return 'बात $number';
  }

  @override
  String get twoTruthsLieLabel => 'यह झूठ है';

  @override
  String get twoTruthsSubmit => 'छिपाएँ और फ़ोन दें';

  @override
  String get twoTruthsError => 'तीनों भरें और झूठ चुनें।';

  @override
  String get twoTruthsGuessTitle => 'कौन सा झूठ है?';

  @override
  String get twoTruthsGuessButton => 'यह अनुमान लगाएँ';

  @override
  String get twoTruthsRightGuess => 'आपने पकड़ लिया!';

  @override
  String get twoTruthsWrongGuess => 'इस बार नहीं।';

  @override
  String twoTruthsRevealLie(int number) {
    return 'झूठ बात $number थी।';
  }

  @override
  String get sbLdWaiting => 'आपके साथी के अगली पंक्ति लिखने का इंतज़ार है...';

  @override
  String get sbLdStart => 'नई कहानी शुरू करें';

  @override
  String get sbLdErrorBusy => 'एक और कहानी अभी लिखी जा रही है।';

  @override
  String get sbLdErrorGeneric => 'कुछ गलत हो गया। फिर से कोशिश करें।';

  @override
  String get sbLdYou => 'आप';

  @override
  String get sbLdPartner => 'साथी';

  @override
  String get storyBuilderTitle => 'कहानी बनाने वाला';

  @override
  String get storyBuilderBlurb => 'बारी-बारी से आठ बार में एक कहानी लिखें।';

  @override
  String storyBuilderTurnOf(int number, int total) {
    return 'बारी $number / $total';
  }

  @override
  String get storyBuilderSeedLabel => 'इससे शुरू करें';

  @override
  String get storyBuilderSentenceHint => 'अगला वाक्य लिखें';

  @override
  String get storyBuilderOrPick => 'या कोई विकल्प चुनें';

  @override
  String get storyBuilderAdd => 'कहानी में जोड़ें';

  @override
  String get storyBuilderEmpty => 'पहले एक वाक्य लिखें।';

  @override
  String get storyBuilderPassTo => 'फ़ोन अपने साथी को दें।';

  @override
  String get storyBuilderEnd => 'अंत';

  @override
  String get storyBuilderShare => 'कहानी कार्ड साझा करें';

  @override
  String get storyBuilderCardCaption => 'हमारी कहानी, Duo में बनी';

  @override
  String get storyBuilderShareFailed =>
      'कार्ड साझा नहीं हो सका। फिर से कोशिश करें।';

  @override
  String get sameBrainTitle => 'एक जैसा दिमाग';

  @override
  String get sameBrainBlurb =>
      'दस तेज़ सवाल, हर एक के लिए दस सेकंड। आप दोनों कितने मिलते हैं?';

  @override
  String get sameBrainInvite => 'अपने साथी को आमंत्रित करें';

  @override
  String get sameBrainWaiting => 'आपके साथी के जुड़ने का इंतज़ार है…';

  @override
  String get sameBrainJoin => 'अभी जुड़ें';

  @override
  String get sameBrainJoinInvite => 'आपके साथी ने आपको खेलने के लिए बुलाया है।';

  @override
  String get sameBrainExpired => 'यह निमंत्रण समाप्त हो गया है। नया भेजें।';

  @override
  String sameBrainQuestionOf(int number, int total) {
    return 'सवाल $number / $total';
  }

  @override
  String sameBrainSecondsLeft(int seconds) {
    return '$seconds सेकंड';
  }

  @override
  String get sameBrainWaitingAnswer => 'आपके साथी के जवाब का इंतज़ार है…';

  @override
  String get sameBrainMatch => 'आप दोनों एक जैसे रहे!';

  @override
  String get sameBrainMismatch => 'इस बार अलग रहे।';

  @override
  String get sameBrainNext => 'अगला सवाल';

  @override
  String get sameBrainScoreTitle => 'आपका एक जैसा दिमाग स्कोर';

  @override
  String sameBrainScorePercent(int percent) {
    return '$percent% एक जैसा दिमाग';
  }

  @override
  String get sameBrainShare => 'स्कोर कार्ड साझा करें';

  @override
  String get sameBrainRematch => 'फिर से खेलें';

  @override
  String get sameBrainCardCaption => 'एक जैसा दिमाग, Duo में बना';

  @override
  String get sameBrainErrorExpired =>
      'लॉबी पाँच मिनट बाद बंद हो गई। नया निमंत्रण भेजें।';

  @override
  String get sameBrainErrorBusy => 'एक राउंड पहले से चल रहा है।';

  @override
  String get sameBrainErrorGeneric => 'कुछ गलत हो गया। फिर से कोशिश करें।';

  @override
  String get locationTitle => 'स्थान';

  @override
  String get locationAddPlace => 'जगह जोड़ें';

  @override
  String get locationEditPlace => 'जगह बदलें';

  @override
  String get locationPartnerLabel => 'आपका साथी';

  @override
  String get locationYou => 'आप';

  @override
  String get locationSharingTitle => 'मेरी लोकेशन साझा करें';

  @override
  String get locationSharingOn => 'आपका साथी आपको लाइव देख सकता है।';

  @override
  String get locationSharingOff => 'आपका साथी अभी आपको नहीं देख सकता।';

  @override
  String get locationPartnerPaused =>
      'रुका हुआ है। आपके साथी ने साझा करना बंद कर दिया है।';

  @override
  String get locationPartnerWaiting => 'आपके साथी की लोकेशन का इंतज़ार है';

  @override
  String locationDistanceMeters(String value) {
    return '$value मीटर दूर';
  }

  @override
  String locationDistanceKilometers(String value) {
    return '$value किमी दूर';
  }

  @override
  String get locationDistanceUnknown => 'दूरी देखने के लिए साझा करना चालू करें';

  @override
  String get locationPermissionDenied =>
      'लोकेशन की अनुमति बंद है। अपनी लोकेशन साझा करने के लिए इसे अनुमति दें।';

  @override
  String get locationPermissionForever =>
      'Duo के लिए लोकेशन ब्लॉक है। सिस्टम सेटिंग्स में इसे अनुमति दें।';

  @override
  String get locationServiceOff =>
      'साझा करने के लिए इस डिवाइस पर लोकेशन सेवाएँ चालू करें।';

  @override
  String get locationTryAgain => 'फिर से कोशिश करें';

  @override
  String get locationOpenSettings => 'सेटिंग्स खोलें';

  @override
  String get locationPlacesTitle => 'सहेजी गई जगहें';

  @override
  String get locationNoPlaces =>
      'अभी कोई जगह सहेजी नहीं गई है। पहली जगह जोड़ें।';

  @override
  String get locationPlaceName => 'नाम';

  @override
  String get locationPlaceCategory => 'श्रेणी';

  @override
  String get locationCategoryFavorite => 'पसंदीदा';

  @override
  String get locationCategoryLove => 'प्यार';

  @override
  String get locationCategoryHome => 'घर';

  @override
  String get locationCategoryWantToGo => 'जाना है';

  @override
  String get locationSavePlace => 'सहेजें';

  @override
  String get locationDeletePlace => 'हटाएँ';

  @override
  String get locationDeleteTitle => 'यह जगह हटाएँ?';

  @override
  String get locationDeleteBody => 'यह आप दोनों के लिए हटा दी जाएगी।';

  @override
  String get locationCancel => 'रद्द करें';

  @override
  String get locationNameEmpty => 'इस जगह का नाम लिखें';

  @override
  String locationNameTooLong(String max) {
    return 'नाम $max अक्षरों या उससे कम रखें';
  }

  @override
  String get locationNoCurrentFix =>
      'आपकी लोकेशन नहीं पढ़ी जा सकी। सिग्नल होने पर फिर कोशिश करें।';

  @override
  String get locationSaveFailed =>
      'सहेजा नहीं जा सका। अपना कनेक्शन जांचें और फिर कोशिश करें।';

  @override
  String get aiTitle => 'समस्या सुलझाएँ';

  @override
  String get aiIntro =>
      'मुझे बताइए क्या हुआ। मैं आप दोनों को एक-दूसरे की बात सुनने में मदद करूँगा।';

  @override
  String get aiInputHint => 'जो हुआ उसका वर्णन करें';

  @override
  String get aiSend => 'भेजें';

  @override
  String get aiTyping => 'सोच रहा हूँ…';

  @override
  String get aiUpgradeTitle => 'आपका मुफ़्त सत्र खत्म हो गया है';

  @override
  String get aiUpgradeBody => 'असीमित सत्रों के लिए प्रीमियम लें।';

  @override
  String get aiUpgradeAction => 'समझ गया';

  @override
  String get aiCrisisBody =>
      'लगता है आप किसी भारी स्थिति से गुज़र रहे हैं। कृपया अभी किसी भरोसेमंद व्यक्ति या अपने क्षेत्र की संकट सहायता सेवा से संपर्क करें।';

  @override
  String get aiSafetyBody =>
      'इसमें मैं मध्यस्थता नहीं कर सकता। अगर कोई खुद को असुरक्षित महसूस करता है, तो स्थानीय आपातकालीन सेवा या हेल्पलाइन से संपर्क करें।';

  @override
  String get aiFailed => 'कुछ गड़बड़ हो गई। कृपया फिर से कोशिश करें।';

  @override
  String get aiWriteLetters => 'माफ़ी पत्र लिखें';

  @override
  String get aiLetterIntro =>
      'अपने शब्दों में एक छोटी, सच्ची माफ़ी लिखें। दोनों पत्र आने के बाद आपका साथी इसे देखेगा।';

  @override
  String get aiLetterHint => 'आपका पत्र';

  @override
  String get aiLetterMinimum => 'कम से कम 80 अक्षर';

  @override
  String get aiLetterSubmit => 'मेरा पत्र भेजें';

  @override
  String get aiLetterWaiting =>
      'आपका पत्र पहुँच गया है। साथी के पत्र का इंतज़ार है।';

  @override
  String get aiLetterTooShort => 'आपके पत्र में कम से कम 80 अक्षर होने चाहिए।';

  @override
  String get aiPartnerLetterTitle => 'आपके साथी का पत्र';

  @override
  String get aiAcceptApology => 'माफ़ी स्वीकार करें';

  @override
  String get aiAcceptWarningTitle => 'यह माफ़ी स्वीकार करें?';

  @override
  String get aiAcceptWarning =>
      'स्वीकार करने पर यह सत्र बंद होकर आपके इतिहास में सहेजा जाएगा। आप हमेशा नया सत्र खोल सकते हैं।';

  @override
  String get aiAcceptConfirm => 'स्वीकार करें';

  @override
  String get aiCancel => 'रद्द करें';

  @override
  String get aiAcceptedWaiting =>
      'आपने स्वीकार कर लिया है। साथी के स्वीकार करने का इंतज़ार है।';

  @override
  String get aiResolvedTitle => 'सत्र हल हो गया';

  @override
  String get aiResolvedBody =>
      'आप दोनों ने स्वीकार किया। यह आपके इतिहास में सहेजा गया है।';

  @override
  String get aiHistoryTitle => 'सत्र इतिहास';

  @override
  String get aiHistoryTooltip => 'इतिहास';

  @override
  String get aiHistoryEmpty => 'अभी कोई सत्र नहीं है।';

  @override
  String get aiPhaseActive => 'चल रहा है';

  @override
  String get aiPhaseApology => 'माफ़ी पत्र';

  @override
  String get aiPhaseResolved => 'हल हो गया';

  @override
  String get aiNeedsReply => 'पहले AI का जवाब लें, फिर माफ़ी पत्र लिखें।';

  @override
  String get aiNewSession => 'नया सत्र';

  @override
  String get adRewardMissed =>
      'अभी कोई विज्ञापन उपलब्ध नहीं है। अनलॉक पाने के लिए पूरा विज्ञापन देखें।';

  @override
  String get adRewardPending =>
      'आपका इनाम अभी पुष्टि हो रहा है। कुछ देर में फिर कोशिश करें।';

  @override
  String get navHome => 'होम';

  @override
  String get navGames => 'गेम्स';

  @override
  String get navMap => 'नक्शा';

  @override
  String get navAi => 'AI';

  @override
  String get navProfile => 'प्रोफ़ाइल';

  @override
  String get pairHomeTitle => 'अपने साथी के साथ जुड़ें';

  @override
  String get pairGateTitle => 'इसे इस्तेमाल करने के लिए पहले जुड़ें';

  @override
  String get pairCardBody =>
      'मूड, मुलाकातें, गेम और नक्शा साझा करने के लिए अपने खाते जोड़ें।';

  @override
  String get pairCardAction => 'अभी जुड़ें';

  @override
  String get profileSave => 'सहेजें';

  @override
  String get settingsName => 'नाम';

  @override
  String get settingsBirthday => 'जन्मदिन';

  @override
  String get settingsChangePhoto => 'फ़ोटो बदलें';

  @override
  String get settingsRemovePhoto => 'फ़ोटो हटाएँ';

  @override
  String get photoTooLarge => 'यह फ़ोटो बहुत बड़ी है। कोई छोटी फ़ोटो चुनें।';

  @override
  String get gamesHowTo => 'कैसे खेलें';

  @override
  String get gamesModeTitle => 'आप कैसे खेलेंगे?';

  @override
  String get gamesModeTogether => 'इस फ़ोन पर साथ में';

  @override
  String get gamesModeTogetherBody =>
      'आप साथ बैठे हैं और एक फ़ोन साझा करते हैं।';

  @override
  String get gamesModeLongDistance => 'दूर से';

  @override
  String get gamesModeLongBody =>
      'आपका साथी अपने फ़ोन से जुड़ता है। जब तक वे नहीं जुड़ते, खेल इंतज़ार करेगा।';

  @override
  String get gamesModeComingSoon => 'जल्द आ रहा है';

  @override
  String get gamesLdInvite => 'अपने साथी को बुलाएँ';

  @override
  String get gamesLdJoin => 'दौर में जुड़ें';

  @override
  String get gamesLdJoinBody =>
      'आपके साथी ने आपको खेलने के लिए बुलाया है। जब चाहें जुड़ें।';

  @override
  String get gamesLdWaitJoin => 'आपके साथी के जुड़ने का इंतज़ार है।';

  @override
  String get gamesLdAnswerIntro =>
      'अपने दिन के बारे में पाँच सवालों के जवाब दें। आपका साथी उन्हें बूझेगा।';

  @override
  String get gamesLdWaitAnswers => 'आपके साथी के जवाब का इंतज़ार है।';

  @override
  String get gamesLdGuessIntro => 'अपने साथी के जवाब बूझें।';

  @override
  String get gamesLdWaitGuess =>
      'आपके जवाब भेज दिए गए हैं। साथी के बूझने का इंतज़ार है।';

  @override
  String get gamesLdPlayAgain => 'फिर से खेलें';

  @override
  String get gamesLdBusy => 'एक दौर पहले से चल रहा है।';

  @override
  String get gamesLdError => 'कुछ गड़बड़ हुई। फिर से कोशिश करें।';

  @override
  String get howToPlayTitle => 'कैसे खेलें';

  @override
  String get howToGuessGoal =>
      'एक व्यक्ति पाँच सवालों के जवाब देता है, दूसरा जवाब का अनुमान लगाता है।';

  @override
  String get howToGuessStep1 =>
      'अपने लिए जवाब दें। कोई विकल्प, इमोजी या स्लाइडर पर संख्या चुनें।';

  @override
  String get howToGuessStep2 =>
      'फ़ोन पास करें। आपका साथी अनुमान लगाता है कि आपने क्या चुना।';

  @override
  String get howToGuessStep3 => 'अंत में देखें कि कितने अनुमान सही निकले।';

  @override
  String get howToWyrGoal =>
      'आप दोनों दो विकल्पों में से चुनते हैं, फिर तुलना करते हैं।';

  @override
  String get howToWyrStep1 => 'दोनों विकल्प पढ़ें और जो पसंद हो उसे चुनें।';

  @override
  String get howToWyrStep2 =>
      'विकल्प A के लिए दाईं ओर, B के लिए बाईं ओर स्वाइप करें, या बटन दबाएँ।';

  @override
  String get howToWyrStep3 =>
      'चाहें तो एक छोटा कारण लिखें, फिर देखें कि आप कहाँ मेल खाते हैं।';

  @override
  String get howToTwoTruthsGoal =>
      'एक व्यक्ति झूठ छिपाता है, दूसरा उसे खोजता है।';

  @override
  String get howToTwoTruthsStep1 =>
      'अपने बारे में तीन बातें लिखें। जो झूठ है उसे चिह्नित करें।';

  @override
  String get howToTwoTruthsStep2 =>
      'उसे छिपाकर फ़ोन पास करें। आपका साथी बताए कि झूठ कौन-सा है।';

  @override
  String get howToTwoTruthsStep3 => 'हर अनुमान के बाद झूठ सामने आ जाता है।';

  @override
  String get howToStoryGoal =>
      'मिलकर एक कहानी लिखें, बारी-बारी से, आठ बारी तक।';

  @override
  String get howToStoryStep1 =>
      'शुरुआती पंक्ति पढ़ें और अगली पंक्ति लिखें, या कोई शाखा चुनें।';

  @override
  String get howToStoryStep2 =>
      'अपनी बारी के बाद फ़ोन पास करें ताकि साथी कहानी आगे बढ़ा सके।';

  @override
  String get howToStoryStep3 =>
      'आठ बारी के बाद कहानी खत्म होती है। आप इसे कार्ड के रूप में साझा कर सकते हैं।';

  @override
  String get howToSameGoal =>
      'दस सवालों के जवाब दें और देखें कि आप कितना एक जैसा सोचते हैं।';

  @override
  String get howToSameStep1 =>
      'अपने साथी को आमंत्रित करें। दोनों अपने-अपने फ़ोन से राउंड में शामिल होते हैं।';

  @override
  String get howToSameStep2 =>
      'हर सवाल का जवाब दस सेकंड में दें। दोनों के जवाब देने तक आपका जवाब छिपा रहता है।';

  @override
  String get howToSameStep3 =>
      'देखें कि कितने जवाब मिले, और अपना स्कोर कार्ड साझा करें।';

  @override
  String get aiAdviceLabel => 'मध्यस्थ की ओर से आपके लिए एक प्यारा संदेश';

  @override
  String get settingsTheme => 'थीम';

  @override
  String get themeSystem => 'सिस्टम';

  @override
  String get themeLight => 'लाइट';

  @override
  String get themeDark => 'डार्क';

  @override
  String get paywallTitle => 'Duo प्रीमियम';

  @override
  String get paywallBody =>
      'असीमित AI सत्र और हर दिन सारे गेम। एक खरीद में आप दोनों शामिल हैं।';

  @override
  String get paywallBenefitAi => 'AI समस्या-समाधान के असीमित सत्र';

  @override
  String get paywallBenefitGames => 'पाँचों गेम, हर दिन, बिना विज्ञापन देखे';

  @override
  String get paywallBenefitBoth => 'एक खरीद में आप और आपका साथी दोनों शामिल';

  @override
  String get paywallMonthly => 'मासिक';

  @override
  String get paywallYearly => 'वार्षिक';

  @override
  String paywallPriceMonth(String price) {
    return '$price / माह';
  }

  @override
  String paywallPriceYear(String price) {
    return '$price / वर्ष';
  }

  @override
  String paywallSave(int percent) {
    return '$percent% बचाएँ';
  }

  @override
  String paywallPromoEnds(int days, int hours, int minutes) {
    return 'लॉन्च ऑफ़र $days दिन $hours घंटे $minutes मिनट में समाप्त';
  }

  @override
  String get paywallPurchase => 'प्रीमियम लें';

  @override
  String get paywallRestore => 'खरीद पुनर्स्थापित करें';

  @override
  String get paywallUnavailable =>
      'अभी खरीद उपलब्ध नहीं है। कृपया बाद में फिर कोशिश करें।';

  @override
  String get paywallPurchased => 'आप प्रीमियम हैं। हर सत्र का आनंद लें।';

  @override
  String get paywallRestored => 'खरीद पुनर्स्थापित हो गई।';

  @override
  String get aiGoPremium => 'प्रीमियम लें';

  @override
  String get gamesUpgrade => 'प्रीमियम में अपग्रेड करें';

  @override
  String get paywallLifetime => 'आजीवन';

  @override
  String paywallPriceOnce(String price) {
    return '$price एक बार, आप दोनों के लिए';
  }

  @override
  String paywallOff(int percent) {
    return '$percent% छूट';
  }

  @override
  String get paywallNewYearBanner => 'नव वर्ष ऑफ़र: 31 जनवरी 2027 तक 50% छूट';
}
