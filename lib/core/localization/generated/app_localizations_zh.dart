// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appName => 'Duo';

  @override
  String get splashTagline => '即使相隔千里，也更亲近。';

  @override
  String get signInTitle => '欢迎使用 Duo';

  @override
  String get signInBody => '登录后即可与伴侣配对。';

  @override
  String get signInGoogle => '使用 Google 继续';

  @override
  String get signInFailed => '登录失败，请重试。';

  @override
  String get onboardingNext => '下一步';

  @override
  String get onboardingBack => '返回';

  @override
  String get onboardingFinish => '完成';

  @override
  String get onboardingNameTitle => '我们该怎么称呼你？';

  @override
  String get onboardingNameHint => '你的名字';

  @override
  String get onboardingNameError => '请输入不超过 30 个字符的名字。';

  @override
  String get onboardingBirthTitle => '你的生日是哪天？';

  @override
  String get onboardingBirthPick => '选择生日';

  @override
  String get onboardingBirthAdultOnly => '需年满 18 岁才能使用 Duo。';

  @override
  String get onboardingPhotoTitle => '添加照片';

  @override
  String get onboardingPhotoBody => '你的伴侣会在主页看到它。';

  @override
  String get onboardingPhotoAdd => '选择照片';

  @override
  String get onboardingPhotoSkip => '暂时跳过';

  @override
  String get onboardingLanguageTitle => '选择语言';

  @override
  String get onboardingConsentTitle => '开始之前';

  @override
  String get onboardingConsentTerms => '我同意《服务条款》';

  @override
  String get onboardingConsentPrivacy => '我同意《隐私政策》';

  @override
  String get onboardingConsentRequired => '需同意两项协议才能继续。';

  @override
  String get pairingTitle => '与伴侣配对';

  @override
  String get pairingYourCode => '你的代码';

  @override
  String pairingExpiresIn(String time) {
    return '$time 后过期';
  }

  @override
  String get pairingExpired => '此代码已过期。';

  @override
  String get pairingNewCode => '获取新代码';

  @override
  String get pairingEnterTitle => '有伴侣的代码吗？';

  @override
  String get pairingEnterHint => '输入对方的代码';

  @override
  String get pairingEnterButton => '配对';

  @override
  String pairingConfirmTitle(String name) {
    return '与 $name 配对？';
  }

  @override
  String get pairingConfirmBody => '你们将共享心情、见面计划和游戏。之后可在设置中解除配对。';

  @override
  String get pairingConfirm => '确认';

  @override
  String get pairingDecline => '暂不';

  @override
  String get pairingErrorNotFound => '找不到该代码，请检查后重试。';

  @override
  String get pairingErrorExpired => '该代码已过期，请让伴侣获取新代码。';

  @override
  String get pairingErrorOwnCode => '这是你自己的代码，请把它分享给伴侣。';

  @override
  String get pairingErrorAlreadyPaired => '你们中有一方已与他人配对。';

  @override
  String get homeTitle => '主页';

  @override
  String get homeComingSoon => '主页将在下一部分上线。';

  @override
  String get homeOpenSettings => '设置';

  @override
  String get settingsTitle => '设置';

  @override
  String get settingsLogout => '退出登录';

  @override
  String get settingsUnpair => '解除配对';

  @override
  String get settingsLogoutBody => '需要重新登录才能继续使用 Duo。';

  @override
  String get settingsDeleteAccount => '删除账户';

  @override
  String get settingsDeleteAccountBody => '这将永久删除你的账户、配对关系以及双方共享的所有数据。此操作无法撤销。';

  @override
  String get confirmDeleteAccount => '删除';

  @override
  String get settingsUnpairBody => '你和伴侣都将解除配对。';

  @override
  String get confirmCancel => '取消';

  @override
  String get confirmLogout => '退出登录';

  @override
  String get confirmUnpair => '解除配对';

  @override
  String get homeMeetupTitle => '下次见面';

  @override
  String get homeMeetupEmpty => '还没有安排见面。';

  @override
  String get homeMeetupSuggest => '提议见面';

  @override
  String homeMeetupWaiting(String name) {
    return '等待 $name 确认。';
  }

  @override
  String homeMeetupIncoming(String name) {
    return '$name 提议了一次见面。';
  }

  @override
  String get homeMeetupAgree => '同意';

  @override
  String get homeMeetupSuggestAnother => '再提议一个';

  @override
  String get homeMeetupChange => '更改';

  @override
  String get homeMeetupNow => '是时候见面啦！';

  @override
  String homeMeetupWhen(String when, String place) {
    return '$when · $place';
  }

  @override
  String get countdownDays => '天';

  @override
  String get countdownHours => '小时';

  @override
  String get countdownMinutes => '分';

  @override
  String get countdownSeconds => '秒';

  @override
  String get meetupSheetTitle => '安排见面';

  @override
  String get meetupSheetDate => '日期';

  @override
  String get meetupSheetTime => '时间';

  @override
  String get meetupSheetPlace => '地点';

  @override
  String get meetupSheetPlaceHint => '例如：我们常去的咖啡馆';

  @override
  String get meetupSheetPlaceError => '请输入地点，最多 60 个字符。';

  @override
  String get meetupSheetSave => '提议';

  @override
  String moodCardTitle(String name) {
    return '$name的心情';
  }

  @override
  String get moodNotShared => '还未分享。';

  @override
  String get moodUpdateMine => '更新我的心情';

  @override
  String get moodSheetTitle => '你现在感觉如何？';

  @override
  String get moodEcstatic => '超开心';

  @override
  String get moodHappy => '开心';

  @override
  String get moodCalm => '平静';

  @override
  String get moodNeutral => '一般';

  @override
  String get moodTired => '疲惫';

  @override
  String get moodStressed => '压力大';

  @override
  String get moodSad => '难过';

  @override
  String get moodAnxious => '焦虑';

  @override
  String get moodAngry => '生气';

  @override
  String get moodLonely => '孤单';

  @override
  String get moodSick => '生病';

  @override
  String get moodExcited => '兴奋';

  @override
  String get updatedJustNow => '刚刚更新';

  @override
  String updatedMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 分钟前更新',
    );
    return '$_temp0';
  }

  @override
  String updatedHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 小时前更新',
    );
    return '$_temp0';
  }

  @override
  String updatedDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 天前更新',
    );
    return '$_temp0';
  }

  @override
  String get affectionCardTitle => '亲密需求';

  @override
  String affectionCardPartner(String name) {
    return '$name的需求';
  }

  @override
  String get affectionLevel1 => '只想要一个拥抱';

  @override
  String get affectionLevel2 => '渴望亲近';

  @override
  String get affectionLevel3 => '非常想你';

  @override
  String get affectionLevel4 => '需要优质相处时间';

  @override
  String get affectionLevel5 => '现在就想你在身边';

  @override
  String get affectionUpdateMine => '更新我的需求';

  @override
  String get affectionSheetTitle => '你现在需要什么？';

  @override
  String get affectionSave => '保存';

  @override
  String get affectionHide => '隐藏此卡片';

  @override
  String get affectionShow => '显示此卡片';

  @override
  String get affectionHiddenByMe => '你已隐藏此卡片，伴侣那边也会隐藏。';

  @override
  String affectionHiddenByPartner(String name) {
    return '$name隐藏了此卡片，因此你这边也会隐藏。';
  }

  @override
  String get homePartnerFallback => '你的伴侣';

  @override
  String get homeSaveError => '保存失败，请重试。';

  @override
  String get homeLoadError => '无法加载，下拉重试。';

  @override
  String get gamesTitle => '游戏';

  @override
  String get gamesGuessTitle => '猜猜我的一天';

  @override
  String get gamesGuessBlurb => '一人作答，另一人来猜。';

  @override
  String get gamesWyrTitle => '你更愿意……？';

  @override
  String get wyrLdBlurb => '邀请你的伴侣。你们各自用自己的手机选择，然后看看哪些地方一致。';

  @override
  String get wyrLdInvite => '邀请伴侣';

  @override
  String get wyrLdJoin => '立即加入';

  @override
  String get wyrLdJoinInvite => '你的伴侣邀请你一起玩。';

  @override
  String get wyrLdWaiting => '等待伴侣加入…';

  @override
  String get wyrLdWaitingAnswer => '你的选择已提交，等待伴侣完成…';

  @override
  String get wyrLdExpired => '邀请已过期，请重新发送。';

  @override
  String get wyrLdRematch => '再玩一次';

  @override
  String get wyrLdErrorBusy => '已有一局正在进行。';

  @override
  String get wyrLdErrorExpired => '该邀请已过期。';

  @override
  String get wyrLdErrorGeneric => '出了点问题，请重试。';

  @override
  String get tnlLdSubmit => '发送给伴侣';

  @override
  String get tnlLdWaitingGuess => '等待伴侣猜出谎言……';

  @override
  String get tnlLdErrorBusy => '还有一局在等待猜测。';

  @override
  String get tnlLdErrorGeneric => '出错了，请重试。';

  @override
  String get tnlLdWriterCaught => '伴侣猜中了谎言！';

  @override
  String get tnlLdWriterMissed => '伴侣没有猜中谎言。';

  @override
  String get gamesWyrBlurb => '选一边，看看你们在哪些地方一致。';

  @override
  String get gamesComingSoon => '即将推出';

  @override
  String get gamesFreeRoundLeft => '今日免费一局';

  @override
  String get gamesLocked => '解锁今天即可游玩';

  @override
  String get gamesPlay => '开始';

  @override
  String get gamesUnlockTitle => '解锁今天';

  @override
  String get gamesUnlockBody => '观看 3 段短广告即可今天畅玩所有游戏。';

  @override
  String gamesAdsProgress(int done, int total) {
    return '已看 $done/$total 段广告';
  }

  @override
  String get gamesWatchAd => '观看广告';

  @override
  String get gamesPassPhone => '把手机交给你的伴侣，别偷看！';

  @override
  String get gamesReady => '我准备好了';

  @override
  String get gamesAnswerPrompt => '为自己作答';

  @override
  String get gamesGuessPrompt => '猜猜TA选了什么';

  @override
  String gamesQuestionCount(int current, int total) {
    return '第 $current / $total 题';
  }

  @override
  String get gamesNext => '下一个';

  @override
  String get gamesFinish => '查看结果';

  @override
  String gamesScore(int score, int total) {
    return '答对 $score/$total';
  }

  @override
  String get gamesPlayAgain => '再玩一次';

  @override
  String get gamesBackToHub => '返回游戏';

  @override
  String gamesWyrSame(int count) {
    return '$count/10 想到一起';
  }

  @override
  String get gamesOptionA => '选项 A';

  @override
  String get gamesOptionB => '选项 B';

  @override
  String get gamesMatch => '一致';

  @override
  String get gamesMismatch => '不同';

  @override
  String get gamesWhyLabel => '为什么？（可选）';

  @override
  String get gamesWhyHint => '用一句话说说你的选择';

  @override
  String get gamesSwipeHint => '右滑选 A，左滑选 B，也可点按按钮。';

  @override
  String gamesSliderValue(int value) {
    return '你的答案：$value/5';
  }

  @override
  String get settingsLanguage => '语言';

  @override
  String get twoTruthsTitle => '两真一假';

  @override
  String get twoTruthsBlurb => '三句话，一句谎言。你的伴侣能找出来吗？';

  @override
  String get twoTruthsWriteTitle => '写下三句话';

  @override
  String twoTruthsStatementLabel(int number) {
    return '第 $number 句';
  }

  @override
  String get twoTruthsLieLabel => '这一句是谎言';

  @override
  String get twoTruthsSubmit => '藏好后交给对方';

  @override
  String get twoTruthsError => '请填写三句并选出谎言。';

  @override
  String get twoTruthsGuessTitle => '哪一句是谎言？';

  @override
  String get twoTruthsGuessButton => '猜这一句';

  @override
  String get twoTruthsRightGuess => '你猜对了！';

  @override
  String get twoTruthsWrongGuess => '这次没猜中。';

  @override
  String twoTruthsRevealLie(int number) {
    return '谎言是第 $number 句。';
  }

  @override
  String get sbLdWaiting => '等待伴侣写下下一句……';

  @override
  String get sbLdStart => '开始新故事';

  @override
  String get sbLdErrorBusy => '另一个故事仍在编写中。';

  @override
  String get sbLdErrorGeneric => '出错了，请重试。';

  @override
  String get sbLdYou => '你';

  @override
  String get sbLdPartner => '伴侣';

  @override
  String get storyBuilderTitle => '故事接龙';

  @override
  String get storyBuilderBlurb => '轮流写一个八轮的故事。';

  @override
  String storyBuilderTurnOf(int number, int total) {
    return '第 $number 轮，共 $total 轮';
  }

  @override
  String get storyBuilderSeedLabel => '从这里开始';

  @override
  String get storyBuilderSentenceHint => '写下下一句';

  @override
  String get storyBuilderOrPick => '或选择一个分支';

  @override
  String get storyBuilderAdd => '加入故事';

  @override
  String get storyBuilderEmpty => '请先写一句话。';

  @override
  String get storyBuilderPassTo => '请把手机交给伴侣。';

  @override
  String get storyBuilderEnd => '完';

  @override
  String get storyBuilderShare => '分享故事卡片';

  @override
  String get storyBuilderCardCaption => '我们的故事，来自 Duo';

  @override
  String get storyBuilderShareFailed => '无法分享卡片，请重试。';

  @override
  String get sameBrainTitle => '心有灵犀';

  @override
  String get sameBrainBlurb => '十道快问题，每题十秒。你们有多心有灵犀？';

  @override
  String get sameBrainInvite => '邀请你的伴侣';

  @override
  String get sameBrainWaiting => '等待伴侣加入…';

  @override
  String get sameBrainJoin => '立即加入';

  @override
  String get sameBrainJoinInvite => '你的伴侣邀请你一起玩。';

  @override
  String get sameBrainExpired => '该邀请已过期，请重新发送。';

  @override
  String sameBrainQuestionOf(int number, int total) {
    return '第 $number 题，共 $total 题';
  }

  @override
  String sameBrainSecondsLeft(int seconds) {
    return '$seconds 秒';
  }

  @override
  String get sameBrainWaitingAnswer => '等待伴侣作答…';

  @override
  String get sameBrainMatch => '你们一致！';

  @override
  String get sameBrainMismatch => '这次不一样。';

  @override
  String get sameBrainNext => '下一题';

  @override
  String get sameBrainScoreTitle => '你们的心有灵犀分数';

  @override
  String sameBrainScorePercent(int percent) {
    return '心有灵犀 $percent%';
  }

  @override
  String get sameBrainShare => '分享分数卡片';

  @override
  String get sameBrainRematch => '再来一局';

  @override
  String get sameBrainCardCaption => '心有灵犀，来自 Duo';

  @override
  String get sameBrainErrorExpired => '大厅在五分钟后关闭，请重新发送邀请。';

  @override
  String get sameBrainErrorBusy => '已有一局正在进行。';

  @override
  String get sameBrainErrorGeneric => '出了点问题，请重试。';

  @override
  String get locationTitle => '位置';

  @override
  String get locationAddPlace => '添加地点';

  @override
  String get locationEditPlace => '编辑地点';

  @override
  String get locationPartnerLabel => '你的伴侣';

  @override
  String get locationYou => '你';

  @override
  String get locationSharingTitle => '分享我的位置';

  @override
  String get locationSharingOn => '你的伴侣可以实时看到你。';

  @override
  String get locationSharingOff => '你的伴侣现在看不到你。';

  @override
  String get locationPartnerPaused => '已暂停，你的伴侣已停止分享。';

  @override
  String get locationPartnerWaiting => '等待伴侣的位置';

  @override
  String locationDistanceMeters(String value) {
    return '相距 $value 米';
  }

  @override
  String locationDistanceKilometers(String value) {
    return '相距 $value 公里';
  }

  @override
  String get locationDistanceUnknown => '开启分享即可查看距离';

  @override
  String get locationPermissionDenied => '位置权限已关闭，请允许后再分享位置。';

  @override
  String get locationPermissionForever => 'Duo 的位置权限已被阻止，请在系统设置中允许。';

  @override
  String get locationServiceOff => '请在此设备上开启定位服务后再分享。';

  @override
  String get locationTryAgain => '重试';

  @override
  String get locationOpenSettings => '打开设置';

  @override
  String get locationPlacesTitle => '已保存的地点';

  @override
  String get locationNoPlaces => '还没有保存的地点，添加第一个吧。';

  @override
  String get locationPlaceName => '名称';

  @override
  String get locationPlaceCategory => '类别';

  @override
  String get locationCategoryFavorite => '最爱';

  @override
  String get locationCategoryLove => '心动';

  @override
  String get locationCategoryHome => '家';

  @override
  String get locationCategoryWantToGo => '想去';

  @override
  String get locationSavePlace => '保存';

  @override
  String get locationDeletePlace => '删除';

  @override
  String get locationDeleteTitle => '删除这个地点？';

  @override
  String get locationDeleteBody => '将为你们两人一起删除。';

  @override
  String get locationCancel => '取消';

  @override
  String get locationNameEmpty => '请为这个地点输入名称';

  @override
  String locationNameTooLong(String max) {
    return '名称请不超过 $max 个字符';
  }

  @override
  String get locationNoCurrentFix => '无法读取你的位置，请在有信号时重试。';

  @override
  String get locationSaveFailed => '保存失败，请检查网络后重试。';

  @override
  String get aiTitle => '问题解决';

  @override
  String get aiIntro => '告诉我发生了什么，我会帮你们互相倾听。';

  @override
  String get aiInputHint => '描述发生的事情';

  @override
  String get aiSend => '发送';

  @override
  String get aiTyping => '思考中…';

  @override
  String get aiUpgradeTitle => '你的免费会话已用完';

  @override
  String get aiUpgradeBody => '升级为高级版即可无限次使用。';

  @override
  String get aiUpgradeAction => '知道了';

  @override
  String get aiCrisisBody => '看起来你正在经历一些艰难的事情。请立即联系你信任的人或当地的危机援助服务。';

  @override
  String get aiSafetyBody => '这件事我无法协助调解。如果任何人感到不安全，请联系当地紧急服务或支持热线。';

  @override
  String get aiFailed => '出了点问题，请重试。';

  @override
  String get aiWriteLetters => '撰写道歉信';

  @override
  String get aiLetterIntro => '用你自己的话写一封简短而真诚的道歉信。两封信都提交后，你的伴侣才会看到。';

  @override
  String get aiLetterHint => '你的信';

  @override
  String get aiLetterMinimum => '至少 80 个字符';

  @override
  String get aiLetterSubmit => '发送我的信';

  @override
  String get aiLetterWaiting => '你的信已提交，等待伴侣的信。';

  @override
  String get aiLetterTooShort => '你的信至少需要 80 个字符。';

  @override
  String get aiPartnerLetterTitle => '伴侣的信';

  @override
  String get aiAcceptApology => '接受道歉';

  @override
  String get aiAcceptWarningTitle => '接受这份道歉吗？';

  @override
  String get aiAcceptWarning => '接受后，本次会话将关闭并保存到历史记录中。你随时可以开启新的会话。';

  @override
  String get aiAcceptConfirm => '接受';

  @override
  String get aiCancel => '取消';

  @override
  String get aiAcceptedWaiting => '你已接受，等待伴侣接受。';

  @override
  String get aiResolvedTitle => '会话已解决';

  @override
  String get aiResolvedBody => '你们双方都已接受，已保存到历史记录中。';

  @override
  String get aiHistoryTitle => '会话历史';

  @override
  String get aiHistoryTooltip => '历史';

  @override
  String get aiHistoryEmpty => '还没有会话。';

  @override
  String get aiPhaseActive => '进行中';

  @override
  String get aiPhaseApology => '道歉信';

  @override
  String get aiPhaseResolved => '已解决';

  @override
  String get aiNeedsReply => '请先获得 AI 回复，然后再撰写道歉信。';

  @override
  String get aiNewSession => '新会话';

  @override
  String get adRewardMissed => '现在没有可播放的广告。请完整观看一则广告以解锁。';

  @override
  String get adRewardPending => '奖励仍在确认中，请稍后再试。';

  @override
  String get navHome => '首页';

  @override
  String get navGames => '游戏';

  @override
  String get navMap => '地图';

  @override
  String get navAi => 'AI';

  @override
  String get navProfile => '我的';

  @override
  String get pairHomeTitle => '与伴侣配对';

  @override
  String get pairGateTitle => '先配对才能使用';

  @override
  String get pairCardBody => '关联账号，即可共享心情、见面计划、游戏和地图。';

  @override
  String get pairCardAction => '立即配对';

  @override
  String get profileSave => '保存';

  @override
  String get settingsName => '名字';

  @override
  String get settingsBirthday => '生日';

  @override
  String get settingsChangePhoto => '更换照片';

  @override
  String get settingsRemovePhoto => '移除照片';

  @override
  String get photoTooLarge => '照片太大了，请换一张小一点的。';

  @override
  String get gamesHowTo => '玩法';

  @override
  String get gamesModeTitle => '你们怎么玩？';

  @override
  String get gamesModeTogether => '在同一部手机上一起玩';

  @override
  String get gamesModeTogetherBody => '你们在一起，共用一部手机。';

  @override
  String get gamesModeLongDistance => '异地';

  @override
  String get gamesModeLongBody => '伴侣用自己的手机加入。在对方加入前，游戏会等待。';

  @override
  String get gamesModeComingSoon => '即将推出';

  @override
  String get gamesLdInvite => '邀请你的伴侣';

  @override
  String get gamesLdJoin => '加入这一轮';

  @override
  String get gamesLdJoinBody => '你的伴侣邀请你一起玩，准备好就加入吧。';

  @override
  String get gamesLdWaitJoin => '等待伴侣加入。';

  @override
  String get gamesLdAnswerIntro => '回答五个关于你这一天的问题，伴侣会来猜。';

  @override
  String get gamesLdWaitAnswers => '等待伴侣回答。';

  @override
  String get gamesLdGuessIntro => '猜猜伴侣的答案。';

  @override
  String get gamesLdWaitGuess => '你的答案已发送，等待伴侣来猜。';

  @override
  String get gamesLdPlayAgain => '再玩一次';

  @override
  String get gamesLdBusy => '已有一轮正在进行。';

  @override
  String get gamesLdError => '出了点问题，请再试一次。';

  @override
  String get howToPlayTitle => '玩法';

  @override
  String get howToGuessGoal => '一人回答五个问题，另一人猜对方的答案。';

  @override
  String get howToGuessStep1 => '为自己作答：选择一个选项、表情，或在滑块上选一个数字。';

  @override
  String get howToGuessStep2 => '把手机传给伴侣，对方猜你选了什么。';

  @override
  String get howToGuessStep3 => '最后可以看到猜对了几个。';

  @override
  String get howToWyrGoal => '两人都在两个选项中选一个，然后对比。';

  @override
  String get howToWyrStep1 => '看清两个选项，选出你更想选的那个。';

  @override
  String get howToWyrStep2 => '向右滑选 A，向左滑选 B，也可以点按钮。';

  @override
  String get howToWyrStep3 => '愿意的话写一句理由，然后看看你们在哪些地方一致。';

  @override
  String get howToTwoTruthsGoal => '一人隐藏谎言，另一人去找出来。';

  @override
  String get howToTwoTruthsStep1 => '写下三条关于自己的陈述，标出其中的谎言。';

  @override
  String get howToTwoTruthsStep2 => '藏好后把手机传给伴侣，对方猜哪一条是谎言。';

  @override
  String get howToTwoTruthsStep3 => '每次猜测后都会揭晓谎言。';

  @override
  String get howToStoryGoal => '两人轮流合写一个故事，共八轮。';

  @override
  String get howToStoryStep1 => '阅读开头，写下下一句，或选择一个分支。';

  @override
  String get howToStoryStep2 => '轮到你之后把手机传给伴侣，让对方接着写。';

  @override
  String get howToStoryStep3 => '八轮结束后故事完结，你可以把它分享为卡片。';

  @override
  String get howToSameGoal => '回答十个问题，看看你们的想法有多相似。';

  @override
  String get howToSameStep1 => '邀请伴侣。你们各自用自己的手机加入这一局。';

  @override
  String get howToSameStep2 => '每题限时十秒作答。两人都答完之前，你的答案都会保密。';

  @override
  String get howToSameStep3 => '看看有几题一致，并分享你的得分卡。';

  @override
  String get aiAdviceLabel => '调解员为你留下的温馨提示';

  @override
  String get settingsTheme => '主题';

  @override
  String get themeSystem => '跟随系统';

  @override
  String get themeLight => '浅色';

  @override
  String get themeDark => '深色';

  @override
  String get paywallTitle => 'Duo 高级版';

  @override
  String get paywallBody => '每天无限次 AI 会话，畅玩所有游戏。一次购买，两人共享。';

  @override
  String get paywallBenefitAi => '无限次 AI 问题调解会话';

  @override
  String get paywallBenefitGames => '每天畅玩全部五款游戏，无需观看广告';

  @override
  String get paywallBenefitBoth => '一次购买，您和伴侣共享';

  @override
  String get paywallMonthly => '按月';

  @override
  String get paywallYearly => '按年';

  @override
  String paywallPriceMonth(String price) {
    return '$price / 月';
  }

  @override
  String paywallPriceYear(String price) {
    return '$price / 年';
  }

  @override
  String paywallSave(int percent) {
    return '节省 $percent%';
  }

  @override
  String paywallPromoEnds(int days, int hours, int minutes) {
    return '上线优惠将在 $days 天 $hours 小时 $minutes 分钟后结束';
  }

  @override
  String get paywallPurchase => '升级高级版';

  @override
  String get paywallRestore => '恢复购买';

  @override
  String get paywallUnavailable => '目前无法购买，请稍后再试。';

  @override
  String get paywallPurchased => '您已是高级用户，尽情享用吧。';

  @override
  String get paywallRestored => '购买已恢复。';

  @override
  String get aiGoPremium => '升级高级版';

  @override
  String get gamesUpgrade => '升级到高级版';

  @override
  String get paywallLifetime => '终身';

  @override
  String paywallPriceOnce(String price) {
    return '$price 一次性购买，两人共享';
  }

  @override
  String paywallOff(int percent) {
    return '减 $percent%';
  }

  @override
  String get paywallNewYearBanner => '新年优惠：50% 折扣，截至 2027 年 1 月 31 日';
}
