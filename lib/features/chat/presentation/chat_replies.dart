import '../../../l10n/app_localizations.dart';
import '../application/chat_engine.dart';

/// ข้อความตอบของน้องหมึก (จาก ARB) เรื่องที่มีหลายข้อความจะหมุนเวียนกันไป
String chatReplyText(AppLocalizations l10n, ChatAnswer a) {
  String rotate(List<String> options) => options[a.turn % options.length];
  return switch (a.topic) {
    ChatTopic.crisis => l10n.chatCrisis,
    ChatTopic.greeting => rotate([l10n.chatGreeting1, l10n.chatGreeting2]),
    ChatTopic.howAreYou => l10n.chatHowAreYou,
    ChatTopic.whoAreYou => l10n.chatWhoAreYou,
    ChatTopic.areYouAi => l10n.chatAreYouAi,
    ChatTopic.capabilities => l10n.chatCapabilities,
    ChatTopic.thanks => l10n.chatThanks,
    ChatTopic.bye => l10n.chatBye,
    ChatTopic.joke => rotate([l10n.chatJoke1, l10n.chatJoke2, l10n.chatJoke3]),
    ChatTopic.colorFact => rotate([
      l10n.chatFact1,
      l10n.chatFact2,
      l10n.chatFact3,
    ]),
    ChatTopic.favoriteColor => l10n.chatFavoriteColor,
    ChatTopic.colorVision => l10n.chatColorVision,
    ChatTopic.bored => l10n.chatBored,
    ChatTopic.sad => l10n.chatSad,
    ChatTopic.praise => l10n.chatPraise,
    ChatTopic.hungry => l10n.chatHungry,
    ChatTopic.privacy => l10n.chatPrivacy,
    ChatTopic.offline => l10n.chatOffline,
    ChatTopic.feature =>
      a.module!.chatGuide(l10n) ?? l10n.chatGuideOther(a.module!.title(l10n)),
    ChatTopic.fallback => rotate([l10n.chatFallback1, l10n.chatFallback2]),
  };
}
