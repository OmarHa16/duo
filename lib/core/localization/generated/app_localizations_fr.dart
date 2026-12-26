// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'Duo';

  @override
  String get splashTagline => 'Plus proches, même à distance.';

  @override
  String get signInTitle => 'Bienvenue sur Duo';

  @override
  String get signInBody => 'Connectez-vous pour associer votre partenaire.';

  @override
  String get signInGoogle => 'Continuer avec Google';

  @override
  String get signInFailed => 'La connexion a échoué. Veuillez réessayer.';

  @override
  String get onboardingNext => 'Suivant';

  @override
  String get onboardingBack => 'Retour';

  @override
  String get onboardingFinish => 'Terminer';

  @override
  String get onboardingNameTitle => 'Comment devons-nous vous appeler ?';

  @override
  String get onboardingNameHint => 'Votre prénom';

  @override
  String get onboardingNameError =>
      'Saisissez un nom de 30 caractères maximum.';

  @override
  String get onboardingBirthTitle => 'Quelle est votre date de naissance ?';

  @override
  String get onboardingBirthPick => 'Choisissez votre anniversaire';

  @override
  String get onboardingBirthAdultOnly =>
      'Vous devez avoir 18 ans ou plus pour utiliser Duo.';

  @override
  String get onboardingPhotoTitle => 'Ajoutez une photo';

  @override
  String get onboardingPhotoBody =>
      'Votre partenaire la verra sur l\'écran d\'accueil.';

  @override
  String get onboardingPhotoAdd => 'Choisir une photo';

  @override
  String get onboardingPhotoSkip => 'Passer pour l\'instant';

  @override
  String get onboardingLanguageTitle => 'Choisissez votre langue';

  @override
  String get onboardingConsentTitle => 'Avant de commencer';

  @override
  String get onboardingConsentTerms =>
      'J\'accepte les Conditions d\'utilisation';

  @override
  String get onboardingConsentPrivacy =>
      'J\'accepte la Politique de confidentialité';

  @override
  String get onboardingConsentRequired =>
      'Les deux accords sont nécessaires pour continuer.';

  @override
  String get pairingTitle => 'Associez-vous à votre partenaire';

  @override
  String get pairingYourCode => 'Votre code';

  @override
  String pairingExpiresIn(String time) {
    return 'Expire dans $time';
  }

  @override
  String get pairingExpired => 'Ce code a expiré.';

  @override
  String get pairingNewCode => 'Obtenir un nouveau code';

  @override
  String get pairingEnterTitle => 'Vous avez le code de votre partenaire ?';

  @override
  String get pairingEnterHint => 'Saisissez son code';

  @override
  String get pairingEnterButton => 'Associer';

  @override
  String pairingConfirmTitle(String name) {
    return 'Vous associer à $name ?';
  }

  @override
  String get pairingConfirmBody =>
      'Vous partagerez humeurs, rendez-vous et jeux. Vous pourrez vous dissocier plus tard dans les Réglages.';

  @override
  String get pairingConfirm => 'Confirmer';

  @override
  String get pairingDecline => 'Pas maintenant';

  @override
  String get pairingErrorNotFound =>
      'Nous n\'avons pas trouvé ce code. Vérifiez-le et réessayez.';

  @override
  String get pairingErrorExpired =>
      'Ce code a expiré. Demandez un nouveau code à votre partenaire.';

  @override
  String get pairingErrorOwnCode =>
      'C\'est votre propre code. Partagez-le avec votre partenaire.';

  @override
  String get pairingErrorAlreadyPaired =>
      'L\'un de vous est déjà associé à quelqu\'un.';

  @override
  String get homeTitle => 'Accueil';

  @override
  String get homeComingSoon =>
      'Votre page d\'accueil arrive dans la prochaine section.';

  @override
  String get homeOpenSettings => 'Réglages';

  @override
  String get settingsTitle => 'Réglages';

  @override
  String get settingsLogout => 'Se déconnecter';

  @override
  String get settingsUnpair => 'Dissocier';

  @override
  String get settingsLogoutBody =>
      'Vous devrez vous reconnecter pour utiliser Duo.';

  @override
  String get settingsDeleteAccount => 'Supprimer le compte';

  @override
  String get settingsDeleteAccountBody =>
      'Cela supprime définitivement votre compte, votre couple et toutes les données partagées, pour vous deux. Action irréversible.';

  @override
  String get confirmDeleteAccount => 'Supprimer';

  @override
  String get settingsUnpairBody =>
      'Vous et votre partenaire serez tous deux dissociés.';

  @override
  String get confirmCancel => 'Annuler';

  @override
  String get confirmLogout => 'Se déconnecter';

  @override
  String get confirmUnpair => 'Dissocier';

  @override
  String get homeMeetupTitle => 'Prochaine rencontre';

  @override
  String get homeMeetupEmpty => 'Aucune rencontre prévue pour l’instant.';

  @override
  String get homeMeetupSuggest => 'Proposer une rencontre';

  @override
  String homeMeetupWaiting(String name) {
    return 'En attente de l’accord de $name.';
  }

  @override
  String homeMeetupIncoming(String name) {
    return '$name a proposé une rencontre.';
  }

  @override
  String get homeMeetupAgree => 'Accepter';

  @override
  String get homeMeetupSuggestAnother => 'En proposer une autre';

  @override
  String get homeMeetupChange => 'Modifier';

  @override
  String get homeMeetupNow => 'C’est l’heure de se retrouver !';

  @override
  String homeMeetupWhen(String when, String place) {
    return '$when · $place';
  }

  @override
  String get countdownDays => 'JOURS';

  @override
  String get countdownHours => 'HEURES';

  @override
  String get countdownMinutes => 'MIN';

  @override
  String get countdownSeconds => 'SEC';

  @override
  String get meetupSheetTitle => 'Planifier une rencontre';

  @override
  String get meetupSheetDate => 'Date';

  @override
  String get meetupSheetTime => 'Heure';

  @override
  String get meetupSheetPlace => 'Lieu';

  @override
  String get meetupSheetPlaceHint => 'Par exemple, notre café préféré';

  @override
  String get meetupSheetPlaceError =>
      'Indiquez un lieu, 60 caractères maximum.';

  @override
  String get meetupSheetSave => 'Proposer';

  @override
  String moodCardTitle(String name) {
    return 'Humeur de $name';
  }

  @override
  String get moodNotShared => 'Pas encore partagée.';

  @override
  String get moodUpdateMine => 'Mettre à jour mon humeur';

  @override
  String get moodSheetTitle => 'Comment te sens-tu ?';

  @override
  String get moodEcstatic => 'Extatique';

  @override
  String get moodHappy => 'Heureux';

  @override
  String get moodCalm => 'Calme';

  @override
  String get moodNeutral => 'Neutre';

  @override
  String get moodTired => 'Fatigué';

  @override
  String get moodStressed => 'Stressé';

  @override
  String get moodSad => 'Triste';

  @override
  String get moodAnxious => 'Anxieux';

  @override
  String get moodAngry => 'En colère';

  @override
  String get moodLonely => 'Seul';

  @override
  String get moodSick => 'Malade';

  @override
  String get moodExcited => 'Enthousiaste';

  @override
  String get updatedJustNow => 'Mis à jour à l’instant';

  @override
  String updatedMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'il y a $count minutes',
      one: 'il y a 1 minute',
    );
    return 'Mis à jour $_temp0';
  }

  @override
  String updatedHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'il y a $count heures',
      one: 'il y a 1 heure',
    );
    return 'Mis à jour $_temp0';
  }

  @override
  String updatedDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'il y a $count jours',
      one: 'il y a 1 jour',
    );
    return 'Mis à jour $_temp0';
  }

  @override
  String get affectionCardTitle => 'Besoins de proximité';

  @override
  String affectionCardPartner(String name) {
    return 'Besoins de $name';
  }

  @override
  String get affectionLevel1 => 'Juste un câlin';

  @override
  String get affectionLevel2 => 'Envie de proximité';

  @override
  String get affectionLevel3 => 'Tu me manques beaucoup';

  @override
  String get affectionLevel4 => 'Besoin de temps de qualité';

  @override
  String get affectionLevel5 => 'Je veux que tu sois là maintenant';

  @override
  String get affectionUpdateMine => 'Mettre à jour mes besoins';

  @override
  String get affectionSheetTitle => 'De quoi as-tu besoin maintenant ?';

  @override
  String get affectionSave => 'Enregistrer';

  @override
  String get affectionHide => 'Masquer cette carte';

  @override
  String get affectionShow => 'Afficher cette carte';

  @override
  String get affectionHiddenByMe =>
      'Tu as masqué cette carte. Elle reste masquée pour ton ou ta partenaire aussi.';

  @override
  String affectionHiddenByPartner(String name) {
    return '$name a masqué cette carte, elle est donc masquée pour toi aussi.';
  }

  @override
  String get homePartnerFallback => 'Ton ou ta partenaire';

  @override
  String get homeSaveError => 'Enregistrement impossible. Réessaie.';

  @override
  String get homeLoadError =>
      'Chargement impossible. Tire vers le bas pour réessayer.';

  @override
  String get gamesTitle => 'Jeux';

  @override
  String get gamesGuessTitle => 'Devine ma journée';

  @override
  String get gamesGuessBlurb => 'L\'un répond, l\'autre devine.';

  @override
  String get gamesWyrTitle => 'Tu préfères ?';

  @override
  String get wyrLdBlurb =>
      'Invitez votre partenaire. Chacun choisit sur son propre téléphone, puis vous voyez où vous êtes d\'accord.';

  @override
  String get wyrLdInvite => 'Inviter votre partenaire';

  @override
  String get wyrLdJoin => 'Rejoindre';

  @override
  String get wyrLdJoinInvite => 'Votre partenaire vous a invité à jouer.';

  @override
  String get wyrLdWaiting => 'En attente que votre partenaire rejoigne…';

  @override
  String get wyrLdWaitingAnswer =>
      'Vos choix sont enregistrés. En attente de la fin de votre partenaire…';

  @override
  String get wyrLdExpired =>
      'Cette invitation a expiré. Envoyez-en une nouvelle.';

  @override
  String get wyrLdRematch => 'Rejouer';

  @override
  String get wyrLdErrorBusy => 'Une partie est déjà ouverte.';

  @override
  String get wyrLdErrorExpired => 'Cette invitation a expiré.';

  @override
  String get wyrLdErrorGeneric => 'Une erreur est survenue. Réessayez.';

  @override
  String get tnlLdSubmit => 'Envoyer à ton ou ta partenaire';

  @override
  String get tnlLdWaitingGuess =>
      'En attente de la réponse de ton ou ta partenaire...';

  @override
  String get tnlLdErrorBusy => 'Une manche attend encore sa réponse.';

  @override
  String get tnlLdErrorGeneric => 'Une erreur s\'est produite. Réessaie.';

  @override
  String get tnlLdWriterCaught => 'Ton ou ta partenaire a trouvé le mensonge !';

  @override
  String get tnlLdWriterMissed =>
      'Ton ou ta partenaire n\'a pas trouvé le mensonge.';

  @override
  String get gamesWyrBlurb => 'Choisissez, puis voyez où vous êtes d\'accord.';

  @override
  String get gamesComingSoon => 'Bientôt';

  @override
  String get gamesFreeRoundLeft => 'Manche gratuite aujourd’hui';

  @override
  String get gamesLocked => 'Débloquez aujourd\'hui pour jouer';

  @override
  String get gamesPlay => 'Jouer';

  @override
  String get gamesUnlockTitle => 'Débloquer aujourd\'hui';

  @override
  String get gamesUnlockBody =>
      'Regardez 3 courtes pubs pour jouer à tous les jeux aujourd’hui.';

  @override
  String gamesAdsProgress(int done, int total) {
    return '$done/$total pubs regardées';
  }

  @override
  String get gamesWatchAd => 'Regarder une pub';

  @override
  String get gamesPassPhone =>
      'Passez le téléphone à votre partenaire. Pas de triche !';

  @override
  String get gamesReady => 'Je suis prêt';

  @override
  String get gamesAnswerPrompt => 'Répondez pour vous';

  @override
  String get gamesGuessPrompt => 'Devinez ce qu’il ou elle a choisi';

  @override
  String gamesQuestionCount(int current, int total) {
    return 'Question $current sur $total';
  }

  @override
  String get gamesNext => 'Suivant';

  @override
  String get gamesFinish => 'Voir le résultat';

  @override
  String gamesScore(int score, int total) {
    return '$score sur $total justes';
  }

  @override
  String get gamesPlayAgain => 'Rejouer';

  @override
  String get gamesBackToHub => 'Retour aux jeux';

  @override
  String gamesWyrSame(int count) {
    return '$count/10 même façon de penser';
  }

  @override
  String get gamesOptionA => 'Option A';

  @override
  String get gamesOptionB => 'Option B';

  @override
  String get gamesMatch => 'Accord';

  @override
  String get gamesMismatch => 'Différent';

  @override
  String get gamesWhyLabel => 'Pourquoi ? (facultatif)';

  @override
  String get gamesWhyHint => 'Une phrase sur votre choix';

  @override
  String get gamesSwipeHint =>
      'Glissez à droite pour A, à gauche pour B, ou touchez un bouton.';

  @override
  String gamesSliderValue(int value) {
    return 'Votre réponse : $value sur 5';
  }

  @override
  String get settingsLanguage => 'Langue';

  @override
  String get twoTruthsTitle => 'Deux vérités et un mensonge';

  @override
  String get twoTruthsBlurb =>
      'Trois affirmations, un mensonge. Votre partenaire le repérera-t-il ?';

  @override
  String get twoTruthsWriteTitle => 'Écrivez trois affirmations';

  @override
  String twoTruthsStatementLabel(int number) {
    return 'Affirmation $number';
  }

  @override
  String get twoTruthsLieLabel => 'C\'est le mensonge';

  @override
  String get twoTruthsSubmit => 'Cacher et passer le téléphone';

  @override
  String get twoTruthsError => 'Remplissez les trois et marquez le mensonge.';

  @override
  String get twoTruthsGuessTitle => 'Lequel est le mensonge ?';

  @override
  String get twoTruthsGuessButton => 'Deviner celle-ci';

  @override
  String get twoTruthsRightGuess => 'Vous l\'avez repéré !';

  @override
  String get twoTruthsWrongGuess => 'Pas cette fois.';

  @override
  String twoTruthsRevealLie(int number) {
    return 'Le mensonge était l\'affirmation $number.';
  }

  @override
  String get sbLdWaiting =>
      'En attente de la prochaine phrase de ton ou ta partenaire...';

  @override
  String get sbLdStart => 'Commencer une nouvelle histoire';

  @override
  String get sbLdErrorBusy => 'Une autre histoire est encore en cours.';

  @override
  String get sbLdErrorGeneric => 'Une erreur s\'est produite. Réessaie.';

  @override
  String get sbLdYou => 'Toi';

  @override
  String get sbLdPartner => 'Partenaire';

  @override
  String get storyBuilderTitle => 'Créateur d\'histoires';

  @override
  String get storyBuilderBlurb =>
      'Écrivez une histoire à tour de rôle, en huit tours.';

  @override
  String storyBuilderTurnOf(int number, int total) {
    return 'Tour $number sur $total';
  }

  @override
  String get storyBuilderSeedLabel => 'Commencez par ceci';

  @override
  String get storyBuilderSentenceHint => 'Écrivez la phrase suivante';

  @override
  String get storyBuilderOrPick => 'Ou choisissez une suite';

  @override
  String get storyBuilderAdd => 'Ajouter à l\'histoire';

  @override
  String get storyBuilderEmpty => 'Écrivez d\'abord une phrase.';

  @override
  String get storyBuilderPassTo => 'Passez le téléphone à votre partenaire.';

  @override
  String get storyBuilderEnd => 'Fin';

  @override
  String get storyBuilderShare => 'Partager la carte de l\'histoire';

  @override
  String get storyBuilderCardCaption => 'Notre histoire, créée dans Duo';

  @override
  String get storyBuilderShareFailed =>
      'Impossible de partager la carte. Réessayez.';

  @override
  String get sameBrainTitle => 'Même cerveau';

  @override
  String get sameBrainBlurb =>
      'Dix questions rapides, dix secondes chacune. Êtes-vous sur la même longueur d’onde ?';

  @override
  String get sameBrainInvite => 'Invitez votre partenaire';

  @override
  String get sameBrainWaiting => 'En attente de votre partenaire…';

  @override
  String get sameBrainJoin => 'Rejoindre maintenant';

  @override
  String get sameBrainJoinInvite => 'Votre partenaire vous invite à jouer.';

  @override
  String get sameBrainExpired =>
      'Cette invitation a expiré. Envoyez-en une nouvelle.';

  @override
  String sameBrainQuestionOf(int number, int total) {
    return 'Question $number sur $total';
  }

  @override
  String sameBrainSecondsLeft(int seconds) {
    return '$seconds s';
  }

  @override
  String get sameBrainWaitingAnswer =>
      'En attente de la réponse de votre partenaire…';

  @override
  String get sameBrainMatch => 'Vous êtes d’accord !';

  @override
  String get sameBrainMismatch => 'Pas cette fois.';

  @override
  String get sameBrainNext => 'Question suivante';

  @override
  String get sameBrainScoreTitle => 'Votre score Même cerveau';

  @override
  String sameBrainScorePercent(int percent) {
    return '$percent % Même cerveau';
  }

  @override
  String get sameBrainShare => 'Partager la carte du score';

  @override
  String get sameBrainRematch => 'Revanche';

  @override
  String get sameBrainCardCaption => 'Même cerveau, fait dans Duo';

  @override
  String get sameBrainErrorExpired =>
      'Le salon a fermé après cinq minutes. Envoyez une nouvelle invitation.';

  @override
  String get sameBrainErrorBusy => 'Une partie est déjà en cours.';

  @override
  String get sameBrainErrorGeneric => 'Une erreur est survenue. Réessayez.';

  @override
  String get locationTitle => 'Localisation';

  @override
  String get locationAddPlace => 'Ajouter un lieu';

  @override
  String get locationEditPlace => 'Modifier le lieu';

  @override
  String get locationPartnerLabel => 'Votre partenaire';

  @override
  String get locationYou => 'Vous';

  @override
  String get locationSharingTitle => 'Partager ma position';

  @override
  String get locationSharingOn => 'Votre partenaire peut vous voir en direct.';

  @override
  String get locationSharingOff =>
      'Votre partenaire ne peut pas vous voir pour le moment.';

  @override
  String get locationPartnerPaused =>
      'En pause. Votre partenaire a arrêté le partage.';

  @override
  String get locationPartnerWaiting =>
      'En attente de la position de votre partenaire';

  @override
  String locationDistanceMeters(String value) {
    return 'à $value m';
  }

  @override
  String locationDistanceKilometers(String value) {
    return 'à $value km';
  }

  @override
  String get locationDistanceUnknown =>
      'Activez le partage pour voir la distance';

  @override
  String get locationPermissionDenied =>
      'L\'autorisation de localisation est désactivée. Autorisez-la pour partager votre position.';

  @override
  String get locationPermissionForever =>
      'La localisation est bloquée pour Duo. Autorisez-la dans les réglages du système.';

  @override
  String get locationServiceOff =>
      'Activez les services de localisation sur cet appareil pour partager.';

  @override
  String get locationTryAgain => 'Réessayer';

  @override
  String get locationOpenSettings => 'Ouvrir les réglages';

  @override
  String get locationPlacesTitle => 'Lieux enregistrés';

  @override
  String get locationNoPlaces => 'Aucun lieu enregistré. Ajoutez le premier.';

  @override
  String get locationPlaceName => 'Nom';

  @override
  String get locationPlaceCategory => 'Catégorie';

  @override
  String get locationCategoryFavorite => 'Favori';

  @override
  String get locationCategoryLove => 'Amour';

  @override
  String get locationCategoryHome => 'Maison';

  @override
  String get locationCategoryWantToGo => 'À visiter';

  @override
  String get locationSavePlace => 'Enregistrer';

  @override
  String get locationDeletePlace => 'Supprimer';

  @override
  String get locationDeleteTitle => 'Supprimer ce lieu ?';

  @override
  String get locationDeleteBody => 'Il sera supprimé pour vous deux.';

  @override
  String get locationCancel => 'Annuler';

  @override
  String get locationNameEmpty => 'Saisissez un nom pour ce lieu';

  @override
  String locationNameTooLong(String max) {
    return 'Limitez le nom à $max caractères';
  }

  @override
  String get locationNoCurrentFix =>
      'Impossible de lire votre position. Réessayez avec du réseau.';

  @override
  String get locationSaveFailed =>
      'Enregistrement impossible. Vérifiez votre connexion et réessayez.';

  @override
  String get aiTitle => 'Résoudre un problème';

  @override
  String get aiIntro =>
      'Dites-moi ce qui s\'est passé. Je vous aiderai à vous écouter.';

  @override
  String get aiInputHint => 'Décrivez ce qui s\'est passé';

  @override
  String get aiSend => 'Envoyer';

  @override
  String get aiTyping => 'Je réfléchis…';

  @override
  String get aiUpgradeTitle => 'Vous avez utilisé votre session gratuite';

  @override
  String get aiUpgradeBody => 'Passez en premium pour des sessions illimitées.';

  @override
  String get aiUpgradeAction => 'D\'accord';

  @override
  String get aiCrisisBody =>
      'Vous semblez traverser quelque chose de lourd. Contactez dès maintenant une personne de confiance ou les services d\'urgence de votre région.';

  @override
  String get aiSafetyBody =>
      'Je ne peux pas aider à médier sur ce sujet. Si quelqu\'un se sent en danger, contactez les urgences ou une ligne d\'écoute.';

  @override
  String get aiFailed => 'Un problème est survenu. Veuillez réessayer.';

  @override
  String get aiWriteLetters => 'Écrire des lettres d\'excuses';

  @override
  String get aiLetterIntro =>
      'Écrivez des excuses courtes et sincères, avec vos mots. Votre partenaire la verra quand les deux lettres seront prêtes.';

  @override
  String get aiLetterHint => 'Votre lettre';

  @override
  String get aiLetterMinimum => 'Au moins 80 caractères';

  @override
  String get aiLetterSubmit => 'Envoyer ma lettre';

  @override
  String get aiLetterWaiting =>
      'Votre lettre est envoyée. En attente de celle de votre partenaire.';

  @override
  String get aiLetterTooShort =>
      'Votre lettre doit contenir au moins 80 caractères.';

  @override
  String get aiPartnerLetterTitle => 'La lettre de votre partenaire';

  @override
  String get aiAcceptApology => 'Accepter les excuses';

  @override
  String get aiAcceptWarningTitle => 'Accepter ces excuses ?';

  @override
  String get aiAcceptWarning =>
      'Accepter ferme cette session et l\'enregistre dans votre historique. Vous pouvez toujours en ouvrir une nouvelle.';

  @override
  String get aiAcceptConfirm => 'Accepter';

  @override
  String get aiCancel => 'Annuler';

  @override
  String get aiAcceptedWaiting =>
      'Vous avez accepté. En attente de l\'acceptation de votre partenaire.';

  @override
  String get aiResolvedTitle => 'Session résolue';

  @override
  String get aiResolvedBody =>
      'Vous avez tous les deux accepté. Elle est enregistrée dans votre historique.';

  @override
  String get aiHistoryTitle => 'Historique des sessions';

  @override
  String get aiHistoryTooltip => 'Historique';

  @override
  String get aiHistoryEmpty => 'Aucune session pour le moment.';

  @override
  String get aiPhaseActive => 'En cours';

  @override
  String get aiPhaseApology => 'Lettres d\'excuses';

  @override
  String get aiPhaseResolved => 'Résolue';

  @override
  String get aiNeedsReply =>
      'Obtenez d\'abord une réponse de l\'IA, puis écrivez les lettres d\'excuses.';

  @override
  String get aiNewSession => 'Nouvelle session';

  @override
  String get adRewardMissed =>
      'Aucune publicité disponible pour le moment. Regardez une publicité en entier pour débloquer.';

  @override
  String get adRewardPending =>
      'Votre récompense est encore en cours de confirmation. Réessayez dans un instant.';

  @override
  String get navHome => 'Accueil';

  @override
  String get navGames => 'Jeux';

  @override
  String get navMap => 'Carte';

  @override
  String get navAi => 'IA';

  @override
  String get navProfile => 'Profil';

  @override
  String get pairHomeTitle => 'Associez-vous avec votre partenaire';

  @override
  String get pairGateTitle => 'Associez-vous d’abord pour utiliser ceci';

  @override
  String get pairCardBody =>
      'Liez vos comptes pour partager humeurs, rendez-vous, jeux et carte.';

  @override
  String get pairCardAction => 'Associer maintenant';

  @override
  String get profileSave => 'Enregistrer';

  @override
  String get settingsName => 'Prénom';

  @override
  String get settingsBirthday => 'Date de naissance';

  @override
  String get settingsChangePhoto => 'Changer la photo';

  @override
  String get settingsRemovePhoto => 'Supprimer la photo';

  @override
  String get photoTooLarge =>
      'Cette photo est trop lourde. Essayez-en une plus petite.';

  @override
  String get gamesHowTo => 'Comment jouer';

  @override
  String get gamesModeTitle => 'Comment jouerez-vous ?';

  @override
  String get gamesModeTogether => 'Ensemble sur ce téléphone';

  @override
  String get gamesModeTogetherBody =>
      'Vous êtes côte à côte et partagez un téléphone.';

  @override
  String get gamesModeLongDistance => 'À distance';

  @override
  String get gamesModeLongBody =>
      'Votre partenaire rejoint depuis son propre téléphone. La partie attend qu\'il le fasse.';

  @override
  String get gamesModeComingSoon => 'Bientôt';

  @override
  String get gamesLdInvite => 'Inviter votre partenaire';

  @override
  String get gamesLdJoin => 'Rejoindre la partie';

  @override
  String get gamesLdJoinBody =>
      'Votre partenaire vous invite à jouer. Rejoignez-le quand vous voulez.';

  @override
  String get gamesLdWaitJoin =>
      'En attente que votre partenaire rejoigne la partie.';

  @override
  String get gamesLdAnswerIntro =>
      'Répondez à cinq questions sur votre journée. Votre partenaire devinera.';

  @override
  String get gamesLdWaitAnswers =>
      'En attente des réponses de votre partenaire.';

  @override
  String get gamesLdGuessIntro => 'Devinez les réponses de votre partenaire.';

  @override
  String get gamesLdWaitGuess =>
      'Vos réponses sont envoyées. En attente que votre partenaire devine.';

  @override
  String get gamesLdPlayAgain => 'Rejouer';

  @override
  String get gamesLdBusy => 'Une partie est déjà en cours.';

  @override
  String get gamesLdError => 'Un problème est survenu. Réessayez.';

  @override
  String get howToPlayTitle => 'Comment jouer';

  @override
  String get howToGuessGoal =>
      'L’un répond à cinq questions, l’autre devine les réponses.';

  @override
  String get howToGuessStep1 =>
      'Répondez pour vous. Choisissez une option, un emoji ou un nombre sur le curseur.';

  @override
  String get howToGuessStep2 =>
      'Passez le téléphone. Votre partenaire devine ce que vous avez choisi.';

  @override
  String get howToGuessStep3 =>
      'À la fin, vous voyez combien de réponses ont été devinées.';

  @override
  String get howToWyrGoal =>
      'Vous choisissez tous les deux entre deux options, puis vous comparez.';

  @override
  String get howToWyrStep1 =>
      'Lisez les deux options et choisissez celle que vous préférez.';

  @override
  String get howToWyrStep2 =>
      'Glissez à droite pour l’option A, à gauche pour la B, ou touchez un bouton.';

  @override
  String get howToWyrStep3 =>
      'Ajoutez une courte raison si vous voulez, puis voyez où vous êtes d’accord.';

  @override
  String get howToTwoTruthsGoal => 'L’un cache le mensonge, l’autre le trouve.';

  @override
  String get howToTwoTruthsStep1 =>
      'Écrivez trois affirmations sur vous. Marquez celle qui est un mensonge.';

  @override
  String get howToTwoTruthsStep2 =>
      'Cachez-la et passez le téléphone. Votre partenaire devine le mensonge.';

  @override
  String get howToTwoTruthsStep3 =>
      'Le mensonge est révélé après chaque devinette.';

  @override
  String get howToStoryGoal =>
      'Écrivez une histoire ensemble, à tour de rôle, sur huit tours.';

  @override
  String get howToStoryStep1 =>
      'Lisez la phrase de départ et écrivez la suivante, ou choisissez une branche.';

  @override
  String get howToStoryStep2 =>
      'Passez le téléphone après votre tour pour que votre partenaire continue.';

  @override
  String get howToStoryStep3 =>
      'Après huit tours, l’histoire se termine. Vous pouvez la partager en carte.';

  @override
  String get howToSameGoal =>
      'Répondez à dix questions et voyez à quel point vous pensez de la même façon.';

  @override
  String get howToSameStep1 =>
      'Invitez votre partenaire. Chacun rejoint la manche depuis son propre téléphone.';

  @override
  String get howToSameStep2 =>
      'Répondez à chaque question en dix secondes. Votre réponse reste cachée jusqu’à ce que vous ayez répondu tous les deux.';

  @override
  String get howToSameStep3 =>
      'Voyez combien de réponses correspondent et partagez votre carte de score.';

  @override
  String get aiAdviceLabel => 'Un petit mot du médiateur pour toi';

  @override
  String get settingsTheme => 'Thème';

  @override
  String get themeSystem => 'Système';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';

  @override
  String get paywallTitle => 'Duo Premium';

  @override
  String get paywallBody =>
      'Sessions IA illimitées et tous les jeux, chaque jour. Un achat vous couvre tous les deux.';

  @override
  String get paywallBenefitAi =>
      'Sessions illimitées de l\'Assistant de résolution IA';

  @override
  String get paywallBenefitGames =>
      'Les cinq jeux, chaque jour, sans regarder de publicités';

  @override
  String get paywallBenefitBoth => 'Un achat couvre vous et votre partenaire';

  @override
  String get paywallMonthly => 'Mensuel';

  @override
  String get paywallYearly => 'Annuel';

  @override
  String paywallPriceMonth(String price) {
    return '$price / mois';
  }

  @override
  String paywallPriceYear(String price) {
    return '$price / an';
  }

  @override
  String paywallSave(int percent) {
    return 'Économisez $percent %';
  }

  @override
  String paywallPromoEnds(int days, int hours, int minutes) {
    return 'L\'offre de lancement se termine dans $days j $hours h $minutes min';
  }

  @override
  String get paywallPurchase => 'Passer premium';

  @override
  String get paywallRestore => 'Restaurer les achats';

  @override
  String get paywallUnavailable =>
      'Les achats ne sont pas disponibles pour le moment. Réessayez plus tard.';

  @override
  String get paywallPurchased =>
      'Vous êtes premium. Profitez de chaque session.';

  @override
  String get paywallRestored => 'Achats restaurés.';

  @override
  String get aiGoPremium => 'Passer premium';

  @override
  String get gamesUpgrade => 'Passer à Premium';

  @override
  String get paywallLifetime => 'À vie';

  @override
  String paywallPriceOnce(String price) {
    return '$price une fois, vous couvre tous les deux';
  }

  @override
  String paywallOff(int percent) {
    return '-$percent %';
  }

  @override
  String get paywallNewYearBanner =>
      'Offre du Nouvel An : 50 % de réduction jusqu\'au 31 janvier 2027';
}
