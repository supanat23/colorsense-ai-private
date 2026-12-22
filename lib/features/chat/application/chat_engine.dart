import 'dart:math' as math;

import 'package:material_ui/material_ui.dart' show immutable;

import '../../../core/navigation/feature_module.dart';
import '../../../core/navigation/feature_registry.dart';
import '../../../core/orb/voice_command_router.dart';

/// เรื่องที่น้องหมึกคุยได้ (ข้อความตอบอยู่ใน ARB ดู chat_replies.dart)
enum ChatTopic {
  /// ข้อความที่ผู้พูดอาจกำลังอยู่ในอันตราย: ตอบด้วยช่องทางขอความช่วยเหลือเสมอ
  crisis,
  greeting,
  howAreYou,
  whoAreYou,
  areYouAi,
  capabilities,
  thanks,
  bye,
  joke,
  colorFact,
  favoriteColor,
  colorVision,
  bored,
  sad,
  praise,
  hungry,
  privacy,
  offline,

  /// แนะนำฟีเจอร์ (ดู [ChatAnswer.module])
  feature,
  fallback,
}

/// คำตอบหนึ่งข้อ: เรื่อง + ลำดับ (ใช้หมุนเวียนข้อความในเรื่องเดียวกันไม่ให้ซ้ำ)
@immutable
class ChatAnswer {
  const ChatAnswer(this.topic, {this.turn = 0, this.module});

  final ChatTopic topic;
  final int turn;

  /// ฟีเจอร์ที่แนะนำ (มีปุ่มให้เปิดได้เลย)
  final FeatureModule? module;
}

/// คำที่บอกว่าคุยเรื่องอะไร (แนวเดียวกับ keywords ของ OrbCommand)
const Map<ChatTopic, List<String>> _keywords = {
  ChatTopic.crisis: [
    'อยากตาย', 'ฆ่าตัวตาย', 'ไม่อยากอยู่แล้ว', 'ไม่อยากมีชีวิต', //
    'ทำร้ายตัวเอง', 'suicide', 'kill myself', 'want to die', 'hurt myself',
    'self harm',
  ],
  ChatTopic.greeting: [
    'สวัสดี', 'หวัดดี', 'ดีจ้า', 'ฮัลโหล', 'hello', 'hi', 'hey', //
    'good morning', 'good evening',
  ],
  ChatTopic.howAreYou: [
    'เป็นไงบ้าง', 'เป็นยังไงบ้าง', 'สบายดีไหม', 'สบายดีมั้ย', //
    'how are you',
  ],
  ChatTopic.whoAreYou: [
    'เธอเป็นใคร', 'คุณเป็นใคร', 'เธอคือใคร', 'คุณคือใคร', 'ชื่ออะไร', //
    'who are you', 'your name',
  ],
  ChatTopic.areYouAi: [
    'เป็นเอไอ', 'เป็นai', 'เป็นคนไหม', 'เป็นคนจริง', 'หุ่นยนต์', 'บอท', //
    'chatgpt', 'are you ai', 'are you an ai', 'are you human', 'are you real',
    'robot', 'bot',
  ],
  ChatTopic.capabilities: [
    'ทำอะไรได้', 'ช่วยอะไรได้', 'ใช้งานยังไง', 'ใช้งานอย่างไร', 'วิธีใช้', //
    'ใช้ยังไง', 'มีอะไรบ้าง', 'แนะนำแอป', 'ฟีเจอร์', 'ช่วยเหลือ',
    'what can you do', 'how to use', 'features', 'help',
  ],
  ChatTopic.thanks: ['ขอบคุณ', 'ขอบใจ', 'thank you', 'thanks', 'thank'],
  ChatTopic.bye: ['บ๊ายบาย', 'บายบาย', 'ลาก่อน', 'ไปแล้วนะ', 'bye', 'goodbye'],
  ChatTopic.joke: ['มุก', 'เรื่องตลก', 'ขำ', 'joke', 'funny'],
  ChatTopic.colorFact: [
    'เกร็ด', 'เรื่องสี', 'ความรู้เรื่องสี', 'fun fact', 'color fact', //
    'colour fact', 'about colors',
  ],
  ChatTopic.favoriteColor: [
    'ชอบสีอะไร', 'สีโปรด', 'favorite color', 'favourite colour', //
  ],
  ChatTopic.colorVision: [
    'ตาบอดสีคือ', 'ตาบอดสีเกิดจาก', 'ตาบอดสีหาย', 'ทำไมเห็นสีไม่เหมือน', //
    'เห็นสีไม่เหมือนคนอื่น', 'what is color blindness',
    'what is colour blindness', 'why do i see colors differently',
  ],
  ChatTopic.bored: ['เบื่อ', 'เหงา', 'bored', 'lonely'],
  ChatTopic.sad: [
    'เศร้า', 'เครียด', 'เหนื่อย', 'ท้อ', 'เสียใจ', 'sad', 'tired', //
    'stressed', 'upset',
  ],
  ChatTopic.praise: [
    'น่ารัก', 'เก่งมาก', 'เก่งจัง', 'ชอบเธอ', 'รักนะ', 'รักน้อง', 'cute', //
    'love you', 'good job', 'well done',
  ],
  ChatTopic.hungry: ['หิว', 'กินอะไรดี', 'hungry'],
  ChatTopic.privacy: [
    'ความเป็นส่วนตัว', 'เก็บข้อมูล', 'ส่งข้อมูล', 'ส่งรูป', 'ปลอดภัยไหม', //
    'privacy', 'my data',
  ],
  ChatTopic.offline: [
    'ไม่มีเน็ต', 'ไม่มีอินเทอร์เน็ต', 'ออฟไลน์', 'offline', 'no internet', //
  ],
};

/// เลือกเรื่องที่จะตอบจากข้อความ ทำงานในเครื่องทั้งหมด ไม่ใช้เน็ตและไม่มีค่าใช้จ่าย
///
/// เป็นการจับคำสำคัญ ไม่ใช่โมเดลภาษา: เรื่องนอกเหนือจาก [ChatTopic] จะตอบว่า
/// ยังไม่เข้าใจ และชวนไปเรื่องที่ตอบได้
class ChatEngine {
  ChatEngine(FeatureRegistry registry)
    : _registry = registry,
      // คุยอยู่ในแชทแล้ว ไม่ต้องแนะนำให้เปิดแชท
      _matcher = VoiceCommandMatcher([
        for (final c in registry.orbCommands)
          if (c.location != '/chat') c,
      ]);

  final FeatureRegistry _registry;
  final VoiceCommandMatcher _matcher;
  final Map<ChatTopic, int> _turns = {};

  static final _latin = RegExp(r'^[a-z ]+$');

  /// ความยาวของคำสำคัญที่ยาวที่สุดที่พบ (0 = ไม่พบ)
  static int _hit(String text, ChatTopic topic) {
    final compact = text.replaceAll(' ', '');
    var best = 0;
    for (final k in _keywords[topic]!) {
      // คำอังกฤษต้องตรงทั้งคำ ("hi" ไม่ตรงกับ "this")
      final found = _latin.hasMatch(k)
          ? ' $text '.contains(' $k ')
          : compact.contains(k.replaceAll(' ', ''));
      if (found) best = math.max(best, k.length);
    }
    return best;
  }

  ChatAnswer _answer(ChatTopic topic, {FeatureModule? module}) {
    final turn = _turns[topic] ?? 0;
    _turns[topic] = turn + 1;
    return ChatAnswer(topic, turn: turn, module: module);
  }

  FeatureModule? _moduleFor(String location) {
    for (final m in _registry.modules) {
      if (m.location == location) return m;
    }
    FeatureModule? best;
    for (final m in _registry.modules) {
      if (m.location != '/' &&
          location.startsWith('${m.location}/') &&
          m.location.length > (best?.location.length ?? 0)) {
        best = m;
      }
    }
    return best;
  }

  ChatAnswer reply(String message) {
    final text = normalizeSpeech(message);
    if (_hit(text, ChatTopic.crisis) > 0) return _answer(ChatTopic.crisis);

    ChatTopic? topic;
    var topicLength = 0;
    for (final t in _keywords.keys) {
      final n = _hit(text, t);
      if (n > topicLength) {
        topic = t;
        topicLength = n;
      }
    }

    final command = _matcher.match(message);
    if (command != null) {
      final module = _moduleFor(command.command.location);
      // คำทักทายสั้น ๆ นำหน้าคำสั่งได้ จึงให้คำที่เจาะจงกว่า (ยาวกว่า) ชนะ
      if (module != null && command.keyword.length > topicLength) {
        return _answer(ChatTopic.feature, module: module);
      }
    }
    return _answer(topic ?? ChatTopic.fallback);
  }
}
