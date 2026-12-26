// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appName => 'Duo';

  @override
  String get splashTagline => 'Más cerca, incluso a distancia.';

  @override
  String get signInTitle => 'Bienvenido a Duo';

  @override
  String get signInBody =>
      'Inicia sesión para empezar a vincularte con tu pareja.';

  @override
  String get signInGoogle => 'Continuar con Google';

  @override
  String get signInFailed => 'No se pudo iniciar sesión. Inténtalo de nuevo.';

  @override
  String get onboardingNext => 'Siguiente';

  @override
  String get onboardingBack => 'Atrás';

  @override
  String get onboardingFinish => 'Terminar';

  @override
  String get onboardingNameTitle => '¿Cómo te llamamos?';

  @override
  String get onboardingNameHint => 'Tu nombre';

  @override
  String get onboardingNameError => 'Escribe un nombre de hasta 30 caracteres.';

  @override
  String get onboardingBirthTitle => '¿Cuándo naciste?';

  @override
  String get onboardingBirthPick => 'Elige tu cumpleaños';

  @override
  String get onboardingBirthAdultOnly =>
      'Debes tener 18 años o más para usar Duo.';

  @override
  String get onboardingPhotoTitle => 'Añade una foto';

  @override
  String get onboardingPhotoBody =>
      'Tu pareja la verá en la pantalla de inicio.';

  @override
  String get onboardingPhotoAdd => 'Elegir foto';

  @override
  String get onboardingPhotoSkip => 'Omitir por ahora';

  @override
  String get onboardingLanguageTitle => 'Elige tu idioma';

  @override
  String get onboardingConsentTitle => 'Antes de empezar';

  @override
  String get onboardingConsentTerms => 'Acepto los Términos de servicio';

  @override
  String get onboardingConsentPrivacy => 'Acepto la Política de privacidad';

  @override
  String get onboardingConsentRequired =>
      'Debes aceptar ambos acuerdos para continuar.';

  @override
  String get pairingTitle => 'Vincúlate con tu pareja';

  @override
  String get pairingYourCode => 'Tu código';

  @override
  String pairingExpiresIn(String time) {
    return 'Caduca en $time';
  }

  @override
  String get pairingExpired => 'Este código ha caducado.';

  @override
  String get pairingNewCode => 'Obtener un código nuevo';

  @override
  String get pairingEnterTitle => '¿Tienes el código de tu pareja?';

  @override
  String get pairingEnterHint => 'Escribe su código';

  @override
  String get pairingEnterButton => 'Vincular';

  @override
  String pairingConfirmTitle(String name) {
    return '¿Vincularte con $name?';
  }

  @override
  String get pairingConfirmBody =>
      'Compartirán estados de ánimo, planes y juegos. Puedes desvincularte después en Ajustes.';

  @override
  String get pairingConfirm => 'Confirmar';

  @override
  String get pairingDecline => 'Ahora no';

  @override
  String get pairingErrorNotFound =>
      'No encontramos ese código. Revísalo e inténtalo de nuevo.';

  @override
  String get pairingErrorExpired =>
      'Ese código ha caducado. Pide a tu pareja uno nuevo.';

  @override
  String get pairingErrorOwnCode =>
      'Ese es tu propio código. Compártelo con tu pareja.';

  @override
  String get pairingErrorAlreadyPaired =>
      'Uno de los dos ya está vinculado con alguien.';

  @override
  String get homeTitle => 'Inicio';

  @override
  String get homeComingSoon =>
      'Tu página de inicio llega en la siguiente sección.';

  @override
  String get homeOpenSettings => 'Ajustes';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get settingsLogout => 'Cerrar sesión';

  @override
  String get settingsUnpair => 'Desvincular';

  @override
  String get settingsLogoutBody =>
      'Tendrás que volver a iniciar sesión para usar Duo.';

  @override
  String get settingsDeleteAccount => 'Eliminar cuenta';

  @override
  String get settingsDeleteAccountBody =>
      'Esto elimina de forma permanente tu cuenta, tu pareja y todos los datos compartidos, para ambos. No se puede deshacer.';

  @override
  String get confirmDeleteAccount => 'Eliminar';

  @override
  String get settingsUnpairBody => 'Ustedes dos quedarán desvinculados.';

  @override
  String get confirmCancel => 'Cancelar';

  @override
  String get confirmLogout => 'Cerrar sesión';

  @override
  String get confirmUnpair => 'Desvincular';

  @override
  String get homeMeetupTitle => 'Próximo encuentro';

  @override
  String get homeMeetupEmpty => 'Aún no hay ningún encuentro planeado.';

  @override
  String get homeMeetupSuggest => 'Proponer un encuentro';

  @override
  String homeMeetupWaiting(String name) {
    return 'Esperando a que $name lo acepte.';
  }

  @override
  String homeMeetupIncoming(String name) {
    return '$name propuso un encuentro.';
  }

  @override
  String get homeMeetupAgree => 'Aceptar';

  @override
  String get homeMeetupSuggestAnother => 'Proponer otro';

  @override
  String get homeMeetupChange => 'Cambiar';

  @override
  String get homeMeetupNow => '¡Es hora de verse!';

  @override
  String homeMeetupWhen(String when, String place) {
    return '$when · $place';
  }

  @override
  String get countdownDays => 'DÍAS';

  @override
  String get countdownHours => 'HORAS';

  @override
  String get countdownMinutes => 'MIN';

  @override
  String get countdownSeconds => 'SEG';

  @override
  String get meetupSheetTitle => 'Planear un encuentro';

  @override
  String get meetupSheetDate => 'Fecha';

  @override
  String get meetupSheetTime => 'Hora';

  @override
  String get meetupSheetPlace => 'Lugar';

  @override
  String get meetupSheetPlaceHint => 'Por ejemplo, nuestra cafetería favorita';

  @override
  String get meetupSheetPlaceError =>
      'Escribe un lugar de hasta 60 caracteres.';

  @override
  String get meetupSheetSave => 'Proponer';

  @override
  String moodCardTitle(String name) {
    return 'Estado de ánimo de $name';
  }

  @override
  String get moodNotShared => 'Aún no lo ha compartido.';

  @override
  String get moodUpdateMine => 'Actualizar mi estado de ánimo';

  @override
  String get moodSheetTitle => '¿Cómo te sientes?';

  @override
  String get moodEcstatic => 'Eufórico';

  @override
  String get moodHappy => 'Feliz';

  @override
  String get moodCalm => 'Tranquilo';

  @override
  String get moodNeutral => 'Neutral';

  @override
  String get moodTired => 'Cansado';

  @override
  String get moodStressed => 'Estresado';

  @override
  String get moodSad => 'Triste';

  @override
  String get moodAnxious => 'Ansioso';

  @override
  String get moodAngry => 'Enojado';

  @override
  String get moodLonely => 'Solo';

  @override
  String get moodSick => 'Enfermo';

  @override
  String get moodExcited => 'Emocionado';

  @override
  String get updatedJustNow => 'Actualizado hace un momento';

  @override
  String updatedMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hace $count minutos',
      one: 'hace 1 minuto',
    );
    return 'Actualizado $_temp0';
  }

  @override
  String updatedHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hace $count horas',
      one: 'hace 1 hora',
    );
    return 'Actualizado $_temp0';
  }

  @override
  String updatedDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hace $count días',
      one: 'hace 1 día',
    );
    return 'Actualizado $_temp0';
  }

  @override
  String get affectionCardTitle => 'Necesidades de cercanía';

  @override
  String affectionCardPartner(String name) {
    return 'Necesidades de $name';
  }

  @override
  String get affectionLevel1 => 'Solo quiero un abrazo';

  @override
  String get affectionLevel2 => 'Me muero por cercanía';

  @override
  String get affectionLevel3 => 'Te extraño mucho';

  @override
  String get affectionLevel4 => 'Necesito tiempo de calidad';

  @override
  String get affectionLevel5 => 'Te quiero aquí ahora';

  @override
  String get affectionUpdateMine => 'Actualizar mis necesidades';

  @override
  String get affectionSheetTitle => '¿Qué necesitas ahora mismo?';

  @override
  String get affectionSave => 'Guardar';

  @override
  String get affectionHide => 'Ocultar esta tarjeta';

  @override
  String get affectionShow => 'Mostrar esta tarjeta';

  @override
  String get affectionHiddenByMe =>
      'Ocultaste esta tarjeta. También queda oculta para tu pareja.';

  @override
  String affectionHiddenByPartner(String name) {
    return '$name ocultó esta tarjeta, así que también está oculta para ti.';
  }

  @override
  String get homePartnerFallback => 'Tu pareja';

  @override
  String get homeSaveError => 'No se pudo guardar. Inténtalo de nuevo.';

  @override
  String get homeLoadError =>
      'No se pudo cargar. Desliza hacia abajo para reintentar.';

  @override
  String get gamesTitle => 'Juegos';

  @override
  String get gamesGuessTitle => 'Adivina mi día';

  @override
  String get gamesGuessBlurb => 'Uno responde y el otro adivina.';

  @override
  String get gamesWyrTitle => '¿Qué preferirías?';

  @override
  String get wyrLdBlurb =>
      'Invita a tu pareja. Cada uno elige en su propio teléfono y luego veis en qué coincidís.';

  @override
  String get wyrLdInvite => 'Invita a tu pareja';

  @override
  String get wyrLdJoin => 'Unirse ahora';

  @override
  String get wyrLdJoinInvite => 'Tu pareja te invitó a jugar.';

  @override
  String get wyrLdWaiting => 'Esperando a que tu pareja se una…';

  @override
  String get wyrLdWaitingAnswer =>
      'Tus elecciones están listas. Esperando a que tu pareja termine…';

  @override
  String get wyrLdExpired => 'La invitación caducó. Envía una nueva.';

  @override
  String get wyrLdRematch => 'Jugar de nuevo';

  @override
  String get wyrLdErrorBusy => 'Ya hay una partida abierta.';

  @override
  String get wyrLdErrorExpired => 'Esa invitación caducó.';

  @override
  String get wyrLdErrorGeneric => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get tnlLdSubmit => 'Enviar a tu pareja';

  @override
  String get tnlLdWaitingGuess =>
      'Esperando a que tu pareja adivine la mentira...';

  @override
  String get tnlLdErrorBusy => 'Todavía hay una ronda esperando su respuesta.';

  @override
  String get tnlLdErrorGeneric => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get tnlLdWriterCaught => '¡Tu pareja descubrió la mentira!';

  @override
  String get tnlLdWriterMissed => 'Tu pareja no descubrió la mentira.';

  @override
  String get gamesWyrBlurb => 'Elige una opción y mira en qué coincidís.';

  @override
  String get gamesComingSoon => 'Próximamente';

  @override
  String get gamesFreeRoundLeft => 'Ronda gratis hoy';

  @override
  String get gamesLocked => 'Desbloquea hoy para jugar';

  @override
  String get gamesPlay => 'Jugar';

  @override
  String get gamesUnlockTitle => 'Desbloquear hoy';

  @override
  String get gamesUnlockBody =>
      'Mira 3 anuncios cortos para jugar a todos los juegos hoy.';

  @override
  String gamesAdsProgress(int done, int total) {
    return '$done/$total anuncios vistos';
  }

  @override
  String get gamesWatchAd => 'Ver un anuncio';

  @override
  String get gamesPassPhone => 'Pasa el móvil a tu pareja. ¡Nada de mirar!';

  @override
  String get gamesReady => 'Estoy listo';

  @override
  String get gamesAnswerPrompt => 'Responde por ti';

  @override
  String get gamesGuessPrompt => 'Adivina lo que eligió';

  @override
  String gamesQuestionCount(int current, int total) {
    return 'Pregunta $current de $total';
  }

  @override
  String get gamesNext => 'Siguiente';

  @override
  String get gamesFinish => 'Ver resultado';

  @override
  String gamesScore(int score, int total) {
    return '$score de $total acertadas';
  }

  @override
  String get gamesPlayAgain => 'Jugar otra vez';

  @override
  String get gamesBackToHub => 'Volver a los juegos';

  @override
  String gamesWyrSame(int count) {
    return '$count/10 misma mente';
  }

  @override
  String get gamesOptionA => 'Opción A';

  @override
  String get gamesOptionB => 'Opción B';

  @override
  String get gamesMatch => 'Coincidencia';

  @override
  String get gamesMismatch => 'Distinto';

  @override
  String get gamesWhyLabel => '¿Por qué? (opcional)';

  @override
  String get gamesWhyHint => 'Una línea sobre tu elección';

  @override
  String get gamesSwipeHint =>
      'Desliza a la derecha para A, a la izquierda para B, o toca un botón.';

  @override
  String gamesSliderValue(int value) {
    return 'Tu respuesta: $value de 5';
  }

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get twoTruthsTitle => 'Dos verdades y una mentira';

  @override
  String get twoTruthsBlurb =>
      'Tres afirmaciones, una mentira. ¿Tu pareja la descubre?';

  @override
  String get twoTruthsWriteTitle => 'Escribe tres afirmaciones';

  @override
  String twoTruthsStatementLabel(int number) {
    return 'Afirmación $number';
  }

  @override
  String get twoTruthsLieLabel => 'Esta es la mentira';

  @override
  String get twoTruthsSubmit => 'Ocultar y pasar el teléfono';

  @override
  String get twoTruthsError => 'Completa las tres y marca la mentira.';

  @override
  String get twoTruthsGuessTitle => '¿Cuál es la mentira?';

  @override
  String get twoTruthsGuessButton => 'Adivinar esta';

  @override
  String get twoTruthsRightGuess => '¡Lo descubriste!';

  @override
  String get twoTruthsWrongGuess => 'Esta vez no.';

  @override
  String twoTruthsRevealLie(int number) {
    return 'La mentira era la afirmación $number.';
  }

  @override
  String get sbLdWaiting =>
      'Esperando a que tu pareja escriba la siguiente línea...';

  @override
  String get sbLdStart => 'Empezar una historia nueva';

  @override
  String get sbLdErrorBusy => 'Otra historia aún se está escribiendo.';

  @override
  String get sbLdErrorGeneric => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get sbLdYou => 'Tú';

  @override
  String get sbLdPartner => 'Pareja';

  @override
  String get storyBuilderTitle => 'Constructor de historias';

  @override
  String get storyBuilderBlurb =>
      'Turnos alternos para escribir una historia de ocho turnos.';

  @override
  String storyBuilderTurnOf(int number, int total) {
    return 'Turno $number de $total';
  }

  @override
  String get storyBuilderSeedLabel => 'Empieza con esto';

  @override
  String get storyBuilderSentenceHint => 'Escribe la siguiente frase';

  @override
  String get storyBuilderOrPick => 'O elige una rama';

  @override
  String get storyBuilderAdd => 'Añadir a la historia';

  @override
  String get storyBuilderEmpty => 'Escribe una frase primero.';

  @override
  String get storyBuilderPassTo => 'Pasa el teléfono a tu pareja.';

  @override
  String get storyBuilderEnd => 'Fin';

  @override
  String get storyBuilderShare => 'Compartir tarjeta de historia';

  @override
  String get storyBuilderCardCaption => 'Nuestra historia, hecha en Duo';

  @override
  String get storyBuilderShareFailed =>
      'No se pudo compartir la tarjeta. Inténtalo de nuevo.';

  @override
  String get sameBrainTitle => 'Mismo cerebro';

  @override
  String get sameBrainBlurb =>
      'Diez preguntas rápidas, diez segundos cada una. ¿Qué tan parecidos son?';

  @override
  String get sameBrainInvite => 'Invita a tu pareja';

  @override
  String get sameBrainWaiting => 'Esperando a que tu pareja se una…';

  @override
  String get sameBrainJoin => 'Unirse ahora';

  @override
  String get sameBrainJoinInvite => 'Tu pareja te invitó a jugar.';

  @override
  String get sameBrainExpired => 'Esta invitación caducó. Envía una nueva.';

  @override
  String sameBrainQuestionOf(int number, int total) {
    return 'Pregunta $number de $total';
  }

  @override
  String sameBrainSecondsLeft(int seconds) {
    return '$seconds s';
  }

  @override
  String get sameBrainWaitingAnswer => 'Esperando la respuesta de tu pareja…';

  @override
  String get sameBrainMatch => '¡Coincidieron!';

  @override
  String get sameBrainMismatch => 'Esta vez no coincidieron.';

  @override
  String get sameBrainNext => 'Siguiente pregunta';

  @override
  String get sameBrainScoreTitle => 'Tu puntuación de mismo cerebro';

  @override
  String sameBrainScorePercent(int percent) {
    return '$percent % de mismo cerebro';
  }

  @override
  String get sameBrainShare => 'Compartir tarjeta de puntuación';

  @override
  String get sameBrainRematch => 'Revancha';

  @override
  String get sameBrainCardCaption => 'Mismo cerebro, hecho en Duo';

  @override
  String get sameBrainErrorExpired =>
      'La sala se cerró tras cinco minutos. Envía una nueva invitación.';

  @override
  String get sameBrainErrorBusy => 'Ya hay una partida en curso.';

  @override
  String get sameBrainErrorGeneric => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get locationTitle => 'Ubicación';

  @override
  String get locationAddPlace => 'Añadir lugar';

  @override
  String get locationEditPlace => 'Editar lugar';

  @override
  String get locationPartnerLabel => 'Tu pareja';

  @override
  String get locationYou => 'Tú';

  @override
  String get locationSharingTitle => 'Compartir mi ubicación';

  @override
  String get locationSharingOn => 'Tu pareja puede verte en vivo.';

  @override
  String get locationSharingOff => 'Tu pareja no puede verte ahora.';

  @override
  String get locationPartnerPaused => 'En pausa. Tu pareja dejó de compartir.';

  @override
  String get locationPartnerWaiting => 'Esperando la ubicación de tu pareja';

  @override
  String locationDistanceMeters(String value) {
    return 'a $value m de distancia';
  }

  @override
  String locationDistanceKilometers(String value) {
    return 'a $value km de distancia';
  }

  @override
  String get locationDistanceUnknown =>
      'Activa para compartir y ver la distancia';

  @override
  String get locationPermissionDenied =>
      'El permiso de ubicación está desactivado. Permítelo para compartir tu ubicación.';

  @override
  String get locationPermissionForever =>
      'La ubicación está bloqueada para Duo. Permítela en los ajustes del sistema.';

  @override
  String get locationServiceOff =>
      'Activa los servicios de ubicación en este dispositivo para compartir.';

  @override
  String get locationTryAgain => 'Intentar de nuevo';

  @override
  String get locationOpenSettings => 'Abrir ajustes';

  @override
  String get locationPlacesTitle => 'Lugares guardados';

  @override
  String get locationNoPlaces =>
      'Aún no hay lugares guardados. Añade el primero.';

  @override
  String get locationPlaceName => 'Nombre';

  @override
  String get locationPlaceCategory => 'Categoría';

  @override
  String get locationCategoryFavorite => 'Favorito';

  @override
  String get locationCategoryLove => 'Amor';

  @override
  String get locationCategoryHome => 'Casa';

  @override
  String get locationCategoryWantToGo => 'Por visitar';

  @override
  String get locationSavePlace => 'Guardar';

  @override
  String get locationDeletePlace => 'Eliminar';

  @override
  String get locationDeleteTitle => '¿Eliminar este lugar?';

  @override
  String get locationDeleteBody => 'Se eliminará para los dos.';

  @override
  String get locationCancel => 'Cancelar';

  @override
  String get locationNameEmpty => 'Escribe un nombre para este lugar';

  @override
  String locationNameTooLong(String max) {
    return 'Usa $max caracteres o menos';
  }

  @override
  String get locationNoCurrentFix =>
      'No se pudo leer tu ubicación. Inténtalo cuando tengas señal.';

  @override
  String get locationSaveFailed =>
      'No se pudo guardar. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get aiTitle => 'Resolver problemas';

  @override
  String get aiIntro => 'Cuéntame qué pasó. Os ayudaré a escucharos.';

  @override
  String get aiInputHint => 'Describe lo que pasó';

  @override
  String get aiSend => 'Enviar';

  @override
  String get aiTyping => 'Pensando…';

  @override
  String get aiUpgradeTitle => 'Has usado tu sesión gratuita';

  @override
  String get aiUpgradeBody => 'Hazte premium para sesiones ilimitadas.';

  @override
  String get aiUpgradeAction => 'Entendido';

  @override
  String get aiCrisisBody =>
      'Parece que estás pasando por algo muy duro. Por favor, contacta ahora con alguien de confianza o con los servicios de crisis de tu zona.';

  @override
  String get aiSafetyBody =>
      'No puedo ayudar a mediar en esto. Si alguien se siente en peligro, contacta con los servicios de emergencia o una línea de apoyo.';

  @override
  String get aiFailed => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get aiWriteLetters => 'Escribir cartas de disculpa';

  @override
  String get aiLetterIntro =>
      'Escribe una disculpa breve y sincera con tus propias palabras. Tu pareja la verá cuando ambas cartas estén listas.';

  @override
  String get aiLetterHint => 'Tu carta';

  @override
  String get aiLetterMinimum => 'Al menos 80 caracteres';

  @override
  String get aiLetterSubmit => 'Enviar mi carta';

  @override
  String get aiLetterWaiting =>
      'Tu carta está lista. Esperando la carta de tu pareja.';

  @override
  String get aiLetterTooShort => 'Tu carta necesita al menos 80 caracteres.';

  @override
  String get aiPartnerLetterTitle => 'La carta de tu pareja';

  @override
  String get aiAcceptApology => 'Aceptar disculpa';

  @override
  String get aiAcceptWarningTitle => '¿Aceptar esta disculpa?';

  @override
  String get aiAcceptWarning =>
      'Al aceptar, se cierra esta sesión y se guarda en tu historial. Siempre puedes abrir una nueva sesión.';

  @override
  String get aiAcceptConfirm => 'Aceptar';

  @override
  String get aiCancel => 'Cancelar';

  @override
  String get aiAcceptedWaiting =>
      'Aceptaste. Esperando a que tu pareja acepte.';

  @override
  String get aiResolvedTitle => 'Sesión resuelta';

  @override
  String get aiResolvedBody => 'Ambos aceptaron. Se guardó en tu historial.';

  @override
  String get aiHistoryTitle => 'Historial de sesiones';

  @override
  String get aiHistoryTooltip => 'Historial';

  @override
  String get aiHistoryEmpty => 'No hay sesiones todavía.';

  @override
  String get aiPhaseActive => 'En curso';

  @override
  String get aiPhaseApology => 'Cartas de disculpa';

  @override
  String get aiPhaseResolved => 'Resuelta';

  @override
  String get aiNeedsReply =>
      'Primero recibe una respuesta de la IA y luego escribe las cartas de disculpa.';

  @override
  String get aiNewSession => 'Nueva sesión';

  @override
  String get adRewardMissed =>
      'No hay anuncio disponible ahora. Mira un anuncio completo para desbloquear.';

  @override
  String get adRewardPending =>
      'Tu recompensa aún se está confirmando. Inténtalo de nuevo en un momento.';

  @override
  String get navHome => 'Inicio';

  @override
  String get navGames => 'Juegos';

  @override
  String get navMap => 'Mapa';

  @override
  String get navAi => 'IA';

  @override
  String get navProfile => 'Perfil';

  @override
  String get pairHomeTitle => 'Empareja con tu pareja';

  @override
  String get pairGateTitle => 'Empareja primero para usar esto';

  @override
  String get pairCardBody =>
      'Vincula vuestras cuentas para compartir estados de ánimo, encuentros, juegos y el mapa.';

  @override
  String get pairCardAction => 'Emparejar ahora';

  @override
  String get profileSave => 'Guardar';

  @override
  String get settingsName => 'Nombre';

  @override
  String get settingsBirthday => 'Cumpleaños';

  @override
  String get settingsChangePhoto => 'Cambiar foto';

  @override
  String get settingsRemovePhoto => 'Quitar foto';

  @override
  String get photoTooLarge =>
      'Esa foto es demasiado grande. Prueba con una más pequeña.';

  @override
  String get gamesHowTo => 'Cómo se juega';

  @override
  String get gamesModeTitle => '¿Cómo jugarán?';

  @override
  String get gamesModeTogether => 'Juntos en este teléfono';

  @override
  String get gamesModeTogetherBody => 'Están juntos y comparten un teléfono.';

  @override
  String get gamesModeLongDistance => 'A distancia';

  @override
  String get gamesModeLongBody =>
      'Tu pareja se une desde su propio teléfono. El juego espera hasta que lo haga.';

  @override
  String get gamesModeComingSoon => 'Próximamente';

  @override
  String get gamesLdInvite => 'Invita a tu pareja';

  @override
  String get gamesLdJoin => 'Unirse a la partida';

  @override
  String get gamesLdJoinBody =>
      'Tu pareja te invitó a jugar. Únete cuando quieras.';

  @override
  String get gamesLdWaitJoin => 'Esperando a que tu pareja se una.';

  @override
  String get gamesLdAnswerIntro =>
      'Responde cinco preguntas sobre tu día. Tu pareja intentará adivinarlas.';

  @override
  String get gamesLdWaitAnswers => 'Esperando a que tu pareja responda.';

  @override
  String get gamesLdGuessIntro => 'Adivina las respuestas de tu pareja.';

  @override
  String get gamesLdWaitGuess =>
      'Tus respuestas están enviadas. Esperando a que tu pareja adivine.';

  @override
  String get gamesLdPlayAgain => 'Jugar de nuevo';

  @override
  String get gamesLdBusy => 'Ya hay una partida en curso.';

  @override
  String get gamesLdError => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get howToPlayTitle => 'Cómo se juega';

  @override
  String get howToGuessGoal =>
      'Uno responde cinco preguntas y el otro adivina las respuestas.';

  @override
  String get howToGuessStep1 =>
      'Responde por ti. Elige una opción, un emoji o un número en el deslizador.';

  @override
  String get howToGuessStep2 =>
      'Pasa el teléfono. Tu pareja adivina lo que elegiste.';

  @override
  String get howToGuessStep3 =>
      'Al final ves cuántas adivinanzas fueron correctas.';

  @override
  String get howToWyrGoal =>
      'Los dos eligen entre dos opciones y luego comparan.';

  @override
  String get howToWyrStep1 => 'Lee las dos opciones y elige la que prefieras.';

  @override
  String get howToWyrStep2 =>
      'Desliza a la derecha para la opción A, a la izquierda para la B, o toca un botón.';

  @override
  String get howToWyrStep3 =>
      'Añade una razón corta si quieres y mira en qué coincidieron.';

  @override
  String get howToTwoTruthsGoal =>
      'Uno esconde la mentira y el otro la encuentra.';

  @override
  String get howToTwoTruthsStep1 =>
      'Escribe tres afirmaciones sobre ti. Marca la que es mentira.';

  @override
  String get howToTwoTruthsStep2 =>
      'Escóndela y pasa el teléfono. Tu pareja adivina cuál es la mentira.';

  @override
  String get howToTwoTruthsStep3 =>
      'La mentira se revela después de cada adivinanza.';

  @override
  String get howToStoryGoal =>
      'Escriban una historia juntos, por turnos, de ocho turnos en total.';

  @override
  String get howToStoryStep1 =>
      'Lee la frase inicial y escribe la siguiente, o elige una rama.';

  @override
  String get howToStoryStep2 =>
      'Pasa el teléfono después de tu turno para que tu pareja continúe.';

  @override
  String get howToStoryStep3 =>
      'Tras ocho turnos la historia termina. Puedes compartirla como tarjeta.';

  @override
  String get howToSameGoal =>
      'Responde diez preguntas y descubre lo parecido que pensáis.';

  @override
  String get howToSameStep1 =>
      'Invita a tu pareja. Cada uno se une a la ronda desde su propio teléfono.';

  @override
  String get howToSameStep2 =>
      'Responde cada pregunta en diez segundos. Tu respuesta queda oculta hasta que los dos respondáis.';

  @override
  String get howToSameStep3 =>
      'Mira cuántas coincidieron y comparte tu tarjeta de puntuación.';

  @override
  String get aiAdviceLabel => 'Una nota amable del mediador para ti';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get paywallTitle => 'Duo Premium';

  @override
  String get paywallBody =>
      'Sesiones de IA ilimitadas y todos los juegos, todos los días. Una compra los cubre a los dos.';

  @override
  String get paywallBenefitAi =>
      'Sesiones ilimitadas del Solucionador de problemas con IA';

  @override
  String get paywallBenefitGames =>
      'Los cinco juegos, todos los días, sin ver anuncios';

  @override
  String get paywallBenefitBoth => 'Una compra cubre a ti y a tu pareja';

  @override
  String get paywallMonthly => 'Mensual';

  @override
  String get paywallYearly => 'Anual';

  @override
  String paywallPriceMonth(String price) {
    return '$price / mes';
  }

  @override
  String paywallPriceYear(String price) {
    return '$price / año';
  }

  @override
  String paywallSave(int percent) {
    return 'Ahorra $percent%';
  }

  @override
  String paywallPromoEnds(int days, int hours, int minutes) {
    return 'La oferta de lanzamiento termina en ${days}d ${hours}h ${minutes}m';
  }

  @override
  String get paywallPurchase => 'Hazte premium';

  @override
  String get paywallRestore => 'Restaurar compras';

  @override
  String get paywallUnavailable =>
      'Las compras no están disponibles ahora. Inténtalo más tarde.';

  @override
  String get paywallPurchased => 'Ya eres premium. Disfruta cada sesión.';

  @override
  String get paywallRestored => 'Compras restauradas.';

  @override
  String get aiGoPremium => 'Hazte premium';

  @override
  String get gamesUpgrade => 'Pasar a Premium';

  @override
  String get paywallLifetime => 'Para siempre';

  @override
  String paywallPriceOnce(String price) {
    return '$price una vez, os cubre a los dos';
  }

  @override
  String paywallOff(int percent) {
    return '$percent% de descuento';
  }

  @override
  String get paywallNewYearBanner =>
      'Oferta de Año Nuevo: 50 % de descuento hasta el 31 de enero de 2027';
}
