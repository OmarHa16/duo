// Pure push-message rules (Section 4). No Firebase imports, so it can be unit
// tested. The invite copy follows the six app languages; unknown languages
// fall back to English.

/** Data type a Same Brain invite push carries. Matches sameBrainInvitePushType in Dart. */
export const SAME_BRAIN_PUSH_TYPE = "same_brain_invite";

export interface PushCopy {
  title: string;
  body: string;
}

interface LanguageCopy {
  title: string;
  /** Body with the inviter's name filled in. */
  body: (name: string) => string;
  /** Used when the inviter has no display name. */
  partnerFallback: string;
}

const COPY: Record<string, LanguageCopy> = {
  en: {
    title: "Same Brain",
    body: (name) => `${name} invited you to Same Brain. Join within five minutes.`,
    partnerFallback: "Your partner",
  },
  es: {
    title: "Mismo cerebro",
    body: (name) => `${name} te invitó a Mismo cerebro. Únete en cinco minutos.`,
    partnerFallback: "Tu pareja",
  },
  fr: {
    title: "Même cerveau",
    body: (name) => `${name} vous invite à Même cerveau. Rejoignez-le dans les cinq minutes.`,
    partnerFallback: "Votre partenaire",
  },
  hi: {
    title: "एक जैसा दिमाग",
    body: (name) => `${name} ने आपको एक जैसा दिमाग खेलने के लिए बुलाया है। पाँच मिनट में जुड़ें।`,
    partnerFallback: "आपके साथी",
  },
  zh: {
    title: "心有灵犀",
    body: (name) => `${name} 邀请你玩心有灵犀，请在五分钟内加入。`,
    partnerFallback: "你的伴侣",
  },
  ar: {
    title: "عقل واحد",
    body: (name) => `دعاك ${name} إلى عقل واحد. انضم خلال خمس دقائق.`,
    partnerFallback: "شريكك",
  },
};

/** The title and body for a Same Brain invite to a partner who speaks [language]. */
export function inviteCopy(language: unknown, inviterName: unknown): PushCopy {
  const code = typeof language === "string" && language in COPY ? language : "en";
  const copy = COPY[code];
  const name =
    typeof inviterName === "string" && inviterName.trim() !== ""
      ? inviterName.trim()
      : copy.partnerFallback;
  return { title: copy.title, body: copy.body(name) };
}

/** Data type a Guess My Day invite push carries. Matches guessInvitePushType in Dart. */
export const GUESS_PUSH_TYPE = "guess_my_day_invite";

const GUESS_COPY: Record<string, LanguageCopy> = {
  en: {
    title: "Guess My Day",
    body: (name) => `${name} invited you to Guess My Day. Join when you're ready.`,
    partnerFallback: "Your partner",
  },
  es: {
    title: "Adivina mi día",
    body: (name) => `${name} te invitó a Adivina mi día. Únete cuando quieras.`,
    partnerFallback: "Tu pareja",
  },
  fr: {
    title: "Devine ma journée",
    body: (name) => `${name} vous invite à Devine ma journée. Rejoignez-le quand vous voulez.`,
    partnerFallback: "Votre partenaire",
  },
  hi: {
    title: "मेरा दिन बूझो",
    body: (name) => `${name} ने आपको मेरा दिन बूझो खेलने के लिए बुलाया है। जब चाहें जुड़ें।`,
    partnerFallback: "आपके साथी",
  },
  zh: {
    title: "猜猜我的一天",
    body: (name) => `${name} 邀请你玩猜猜我的一天，准备好就加入吧。`,
    partnerFallback: "你的伴侣",
  },
  ar: {
    title: "خمّن يومي",
    body: (name) => `دعاك ${name} إلى خمّن يومي. انضم حين تكون جاهزًا.`,
    partnerFallback: "شريكك",
  },
};

/** The title and body for a Guess My Day invite to a partner who speaks [language]. */
export function guessInviteCopy(language: unknown, inviterName: unknown): PushCopy {
  const code = typeof language === "string" && language in GUESS_COPY ? language : "en";
  const copy = GUESS_COPY[code];
  const name =
    typeof inviterName === "string" && inviterName.trim() !== ""
      ? inviterName.trim()
      : copy.partnerFallback;
  return { title: copy.title, body: copy.body(name) };
}

/** Data type a Would You Rather invite push carries. Matches wyrInvitePushType in Dart. */
export const WYR_PUSH_TYPE = "would_you_rather_invite";

const WYR_COPY: Record<string, LanguageCopy> = {
  en: {
    title: "Would You Rather",
    body: (name) => `${name} invited you to Would You Rather. Join when you're ready.`,
    partnerFallback: "Your partner",
  },
  es: {
    title: "Qué prefieres",
    body: (name) => `${name} te invitó a Qué prefieres. Únete cuando quieras.`,
    partnerFallback: "Tu pareja",
  },
  fr: {
    title: "Tu préfères",
    body: (name) => `${name} vous invite à Tu préfères. Rejoignez-le quand vous voulez.`,
    partnerFallback: "Votre partenaire",
  },
  hi: {
    title: "क्या चुनोगे",
    body: (name) => `${name} ने आपको क्या चुनोगे खेलने के लिए बुलाया है। जब चाहें जुड़ें।`,
    partnerFallback: "आपके साथी",
  },
  zh: {
    title: "你会选哪个",
    body: (name) => `${name} 邀请你玩你会选哪个，准备好时加入吧。`,
    partnerFallback: "你的伴侣",
  },
  ar: {
    title: "أيهما تفضل",
    body: (name) => `دعاك ${name} إلى أيهما تفضل. انضم عندما تكون جاهزا.`,
    partnerFallback: "شريكك",
  },
};

/** The title and body for a Would You Rather invite to a partner who speaks [language]. */
export function wyrInviteCopy(language: unknown, inviterName: unknown): PushCopy {
  const code = typeof language === "string" && language in WYR_COPY ? language : "en";
  const copy = WYR_COPY[code];
  const name =
    typeof inviterName === "string" && inviterName.trim() !== ""
      ? inviterName.trim()
      : copy.partnerFallback;
  return { title: copy.title, body: copy.body(name) };
}
