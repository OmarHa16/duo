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
