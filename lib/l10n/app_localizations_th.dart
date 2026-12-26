// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Thai (`th`).
class AppLocalizationsTh extends AppLocalizations {
  AppLocalizationsTh([String locale = 'th']) : super(locale);

  @override
  String get appTitle => 'ColorSense AI';

  @override
  String get themePreviewTitle => 'ตัวอย่างธีม (ชั่วคราว)';

  @override
  String get visionProfileLabel => 'ชุดสีที่ดูสบายตา';

  @override
  String get profileNormal => 'เห็นสีทั่วไป';

  @override
  String get profileProtanopia => 'แยกสีแดงยาก (Protanopia)';

  @override
  String get profileDeuteranopia => 'แยกสีเขียวยาก (Deuteranopia)';

  @override
  String get profileTritanopia => 'แยกสีน้ำเงินยาก (Tritanopia)';

  @override
  String get profileMonochromacy => 'เห็นเป็นโทนเทา (Monochromacy)';

  @override
  String get darkModeLabel => 'โหมดมืด';

  @override
  String get accentLabel => 'สีเน้น';

  @override
  String get accentBlue => 'ฟ้า';

  @override
  String get accentTeal => 'เขียวน้ำทะเล';

  @override
  String get accentPurple => 'ม่วง';

  @override
  String get sampleCardTitle => 'การ์ดตัวอย่าง';

  @override
  String get samplePrimaryText => 'ข้อความหลัก: อ่านง่ายในทุกธีม';

  @override
  String get sampleSecondaryText => 'ข้อความรอง: ใช้กับคำอธิบายและคำแนะนำ';

  @override
  String get sampleLinkText => 'ข้อความสีหลัก';

  @override
  String get buttonEnabled => 'ปุ่ม';

  @override
  String get buttonDisabled => 'ปุ่มที่กดไม่ได้';

  @override
  String get statusSectionTitle => 'สถานะ';

  @override
  String get statusSuccess => 'สำเร็จ';

  @override
  String get statusWarning => 'คำเตือน';

  @override
  String get statusError => 'ผิดพลาด';

  @override
  String get tokensSectionTitle => 'Color token';

  @override
  String get languageLabel => 'ภาษา';

  @override
  String get languageSystem => 'ตามภาษาของเครื่อง';

  @override
  String get languageThai => 'ไทย';

  @override
  String get languageEnglish => 'English';

  @override
  String get fontScaleLabel => 'ขนาดตัวอักษร';

  @override
  String get fontScaleNormal => 'ปกติ';

  @override
  String get fontScaleLarge => 'ใหญ่';

  @override
  String get fontScaleExtraLarge => 'ใหญ่มาก';

  @override
  String get screenWelcome => 'ยินดีต้อนรับและเลือกภาษา';

  @override
  String get screenScreening => 'เกมหาตัวเลข เลือกชุดสี';

  @override
  String get screenVisionProfile => 'ชุดสีที่ดูสบายตา';

  @override
  String get screenDashboard => 'หน้าหลัก';

  @override
  String get screenAnalyze => 'วิเคราะห์สี';

  @override
  String get screenFood => 'อาหารสุกหรือยัง';

  @override
  String get screenFashion => 'จับคู่สีเสื้อผ้า';

  @override
  String get screenTraffic => 'ผู้ช่วยดูไฟจราจร';

  @override
  String get screenHistory => 'ประวัติ';

  @override
  String get screenSettings => 'ตั้งค่า';

  @override
  String get subtitleAnalyze => 'ส่องกล้องแล้วรู้เลยว่าสีอะไร';

  @override
  String get subtitleFood => 'ดูว่าผลไม้สุกหรือยัง เนื้อยังดูดีไหม';

  @override
  String get subtitleFashion => 'สีไหนใส่ด้วยกันแล้วสวย';

  @override
  String get subtitleTraffic => 'ช่วยบอกว่าไฟสีอะไร';

  @override
  String get subtitleHistory => 'สีและผลที่เคยบันทึกไว้';

  @override
  String get subtitleSettings => 'ภาษา ตัวอักษร เสียง ความเป็นส่วนตัว';

  @override
  String get dashboardMainMenu => 'เมนูหลัก';

  @override
  String get dashboardMoreMenu => 'ข้อมูลแอปและอื่น ๆ';

  @override
  String dashboardCurrentProfile(String profile) {
    return 'รูปแบบการมองเห็น: $profile';
  }

  @override
  String get placeholderBody => 'หน้านี้จะพร้อมใช้งานในขั้นตอนถัดไป';

  @override
  String get disclaimerScreening =>
      'ใช้ช่วยเลือกชุดสีเท่านั้น เป็นการคัดกรองเบื้องต้น ไม่ใช่การวินิจฉัยทางการแพทย์';

  @override
  String get disclaimerFood =>
      'ดูจากรูปไม่สามารถยืนยันความปลอดภัยของอาหารได้นะ ถ้าไม่มั่นใจอย่าเพิ่งกิน';

  @override
  String get disclaimerTraffic =>
      'ใช้ประกอบการตัดสินใจเท่านั้น ต้องสังเกตสภาพแวดล้อมและสัญญาณจริงทุกครั้ง';

  @override
  String get offlineFoodLimitation =>
      'การประเมินเนื้อสัตว์ด้วย AI ต้องใช้อินเทอร์เน็ต ส่วนผลไม้ใช้งานออฟไลน์ได้';

  @override
  String get welcomeTagline => 'รู้จักสีรอบตัวด้วยชื่อ สัญลักษณ์ และเสียง';

  @override
  String get welcomeChooseLanguage => 'เลือกภาษา';

  @override
  String get languageThaiFull => 'ภาษาไทย';

  @override
  String get next => 'ถัดไป';

  @override
  String get back => 'ย้อนกลับ';

  @override
  String get welcomeScreeningTitle => 'มาหาชุดสีที่ดูสบายตาสำหรับคุณกัน';

  @override
  String get welcomeScreeningBody =>
      'ดวงตาของแต่ละคนเห็นสีไม่เหมือนกัน ลองเล่นหาตัวเลขในภาพสั้น ๆ แล้วแอปจะแนะนำชุดสีที่น่าจะเข้ากับคุณ หรือจะเลือกเองเลยก็ได้';

  @override
  String get welcomeDoScreening => 'ลองเล่นดู';

  @override
  String get welcomeSkipScreening => 'ไว้ก่อน ขอเลือกชุดสีเอง';

  @override
  String get onboardingToProfile => 'ถัดไป: เลือกรูปแบบการมองเห็น';

  @override
  String get onboardingFinish => 'เริ่มใช้งาน ColorSense AI';

  @override
  String get visionProfileIntro =>
      'ข้อไหนตรงกับคุณที่สุด แตะเลือกได้เลย เปลี่ยนใหม่ได้ตลอด';

  @override
  String get visionProfilePreviewDark => 'ดูตัวอย่างแบบโหมดมืด';

  @override
  String get profileNormalDesc => 'แยกสีต่าง ๆ ได้ตามปกติ';

  @override
  String get profileProtanopiaDesc => 'สีแดงดูมืด หรือดูคล้ายสีเขียว';

  @override
  String get profileDeuteranopiaDesc => 'สีเขียวกับสีแดงดูคล้ายกัน';

  @override
  String get profileTritanopiaDesc =>
      'สีน้ำเงินกับสีเขียว หรือเหลืองกับชมพู ดูคล้ายกัน';

  @override
  String get profileMonochromacyDesc => 'เห็นสีน้อยมาก หรือเห็นเป็นขาว เทา ดำ';

  @override
  String get inUse => 'กำลังใช้';

  @override
  String get swatchPrimary => 'สีหลัก';

  @override
  String get swatchAccent => 'สีเน้น';

  @override
  String get captureHint => 'เล็งวงกลมไปที่สีที่ต้องการ แล้วกดถ่ายภาพ';

  @override
  String get captureCrosshair => 'วงกลมเล็งกลางจอ';

  @override
  String get captureTakePhoto => 'ถ่ายภาพ';

  @override
  String get captureGallery => 'เลือกจากแกลเลอรี';

  @override
  String get captureTorchOn => 'ไฟฉาย: เปิด';

  @override
  String get captureTorchOff => 'ไฟฉาย: ปิด';

  @override
  String get captureZoom => 'ซูม';

  @override
  String captureZoomValue(String value) {
    return '${value}x';
  }

  @override
  String get cameraPermissionTitle => 'สิทธิ์ใช้กล้อง';

  @override
  String get cameraPermissionBody =>
      'ColorSense AI ใช้กล้องเพื่อวิเคราะห์และบอกชื่อสีของสิ่งที่คุณเล็ง ภาพจะอยู่ในเครื่องเท่านั้น เว้นแต่คุณเลือกส่งเอง หรือจะเลือกภาพจากแกลเลอรีแทนก็ได้';

  @override
  String get cameraPermissionAllow => 'อนุญาตใช้กล้อง';

  @override
  String get cameraPermissionDeniedBody =>
      'สิทธิ์ใช้กล้องถูกปิดอยู่ หากต้องการใช้กล้อง ให้เปิดการตั้งค่าแล้วอนุญาตกล้องสำหรับ ColorSense AI ระหว่างนี้ยังเลือกภาพจากแกลเลอรีได้';

  @override
  String get cameraPermissionOpenSettings => 'เปิดการตั้งค่า';

  @override
  String get cameraPermissionRetry => 'ตรวจอีกครั้ง';

  @override
  String get cameraUnavailableTitle => 'ใช้กล้องไม่ได้';

  @override
  String get cameraUnavailableBody =>
      'เปิดกล้องของเครื่องนี้ไม่ได้ ยังเลือกภาพจากแกลเลอรีได้';

  @override
  String get photoTitle => 'เลือกจุดที่ต้องการวัดสี';

  @override
  String get photoTapHint => 'แตะบนภาพเพื่อเลือกจุดที่ต้องการวัด';

  @override
  String get photoZoomIn => 'ซูมเข้า';

  @override
  String get photoZoomOut => 'ซูมออก';

  @override
  String get photoZoomReset => 'รีเซ็ตการซูม แสดงทั้งภาพ';

  @override
  String get photoZoomHint =>
      'บีบนิ้วหรือแตะสองครั้งเพื่อซูมดูใกล้ ๆ ลากเพื่อเลื่อนดูส่วนอื่นของภาพ';

  @override
  String photoZoomValue(String value) {
    return '$value×';
  }

  @override
  String photoZoomLevel(String value) {
    return 'ซูม $value เท่า';
  }

  @override
  String get photoMeasured => 'สีที่วัดได้';

  @override
  String photoRgb(int r, int g, int b) {
    return 'RGB $r, $g, $b';
  }

  @override
  String get photoRetake => 'ถ่ายใหม่';

  @override
  String get photoPickAnother => 'ภาพอื่น';

  @override
  String get photoProcessing => 'กำลังเปิดภาพ…';

  @override
  String get photoDecodeError => 'เปิดไฟล์นี้เป็นภาพไม่ได้';

  @override
  String resultNearName(String name) {
    return 'ใกล้เคียงสี$name';
  }

  @override
  String resultHex(String hex) {
    return 'HEX $hex';
  }

  @override
  String resultConfidenceHigh(int percent) {
    return 'ความมั่นใจสูง ($percent%)';
  }

  @override
  String resultConfidenceMedium(int percent) {
    return 'ความมั่นใจปานกลาง ($percent%)';
  }

  @override
  String resultConfidenceLow(int percent) {
    return 'ความมั่นใจต่ำ ($percent%)';
  }

  @override
  String get resultLowHint =>
      'แสงหรือพื้นผิวอาจทำให้สีคลาดเคลื่อน ลองถ่ายใหม่ในที่แสงธรรมชาติหรือเลือกจุดอื่น';

  @override
  String resultOffline(int ms) {
    return 'วิเคราะห์ในเครื่อง ใช้เวลา $ms มิลลิวินาที';
  }

  @override
  String get resultAlternativesTitle => 'สีที่ใกล้เคียงรองลงมา';

  @override
  String get screenAbout => 'เกี่ยวกับแอป';

  @override
  String get subtitleAbout => 'แหล่งที่มาและผู้สร้างสรรค์';

  @override
  String get aboutIntro =>
      'ColorSense AI ช่วยผู้มีภาวะบกพร่องการมองเห็นสีระบุสีด้วยกล้องมือถือ การวิเคราะห์สีทำงานในเครื่องนี้';

  @override
  String get aboutColorSymTitle => 'สัญลักษณ์สี ColorSym';

  @override
  String get aboutColorSymBody =>
      'ทุกชื่อสีในแอปแสดงคู่กับสัญลักษณ์ ColorSym ซึ่งเป็นระบบระบุสีแบบเปิดและใช้ได้ฟรี สร้างโดย Chris Eastridge และ Luis Francisco (colorsym.com) แอปใช้สัญลักษณ์ตามต้นฉบับ ไม่แก้รูปทรง เพียงเปลี่ยนสีเส้นให้ตรงกับธีมและขยายให้มองง่าย';

  @override
  String get aboutColorSymLicense =>
      'สัญลักษณ์อยู่ภายใต้สัญญาอนุญาต CC BY-SA 4.0 (© 2026 ColorSym) นำไปใช้และดัดแปลงได้เมื่อให้เครดิต และงานที่ดัดแปลงต้องเผยแพร่ภายใต้สัญญาอนุญาตเดียวกัน';

  @override
  String get aboutColorSymShadeNote =>
      'ColorSym มีสัญลักษณ์อย่างละหนึ่งตัวต่อสีหลักหรือสีผสม ไม่มีสัญลักษณ์แยกสีอ่อนหรือสีเข้ม สีอ่อนและเข้มของสีเดียวกันจึงใช้สัญลักษณ์เดียวกัน ชื่อสีที่แสดงข้าง ๆ จะบอกระดับสี';

  @override
  String get aboutColorScienceTitle => 'หลักการวัดสี';

  @override
  String get aboutColorScienceBody =>
      'คำนวณความต่างของสีด้วยสูตร CIEDE2000 และตรวจกับข้อมูลทดสอบของ Sharma, Wu และ Dalal (2005) วารสาร Color Research & Application 30(1)';

  @override
  String get aboutNotMedical => 'แอปนี้ช่วยระบุสี ไม่ใช่การวินิจฉัยทางการแพทย์';

  @override
  String speakResult(String name, String level) {
    return 'อันนี้สี$nameนะ $level';
  }

  @override
  String speakResultNear(String name, String level) {
    return 'ดูคล้ายสี$nameนะ $level';
  }

  @override
  String get confidenceWordHigh => 'มั่นใจเลย';

  @override
  String get confidenceWordMedium => 'น่าจะใช่อยู่';

  @override
  String get confidenceWordLow =>
      'แต่ยังไม่ค่อยชัวร์ ลองถ่ายในที่สว่างกว่านี้ดูนะ';

  @override
  String get resultSpeakAgain => 'ฟังเสียง';

  @override
  String get ttsThaiMissingTitle => 'เครื่องนี้ยังไม่มีเสียงอ่านภาษาไทย';

  @override
  String get ttsThaiMissingAndroid =>
      'วิธีติดตั้ง: เปิด การตั้งค่า > ระบบ > ภาษาและการป้อนข้อมูล > เอาต์พุตการอ่านออกเสียง เลือก Speech Services by Google แล้วเข้าการตั้งค่าของบริการ > ติดตั้งข้อมูลเสียง แล้วดาวน์โหลดภาษาไทย (ชื่อเมนูอาจต่างกันในแต่ละยี่ห้อ)';

  @override
  String get ttsThaiMissingIos =>
      'วิธีติดตั้ง: เปิด การตั้งค่า > การช่วยการเข้าถึง > เนื้อหาที่พูด > เสียง เลือกภาษาไทย แล้วดาวน์โหลดเสียง';

  @override
  String get ttsHelpDismiss => 'ปิด';

  @override
  String get ttsEnglishMissingTitle => 'เครื่องนี้ยังไม่มีเสียงอ่านภาษาอังกฤษ';

  @override
  String get ttsEnglishMissingAndroid =>
      'วิธีติดตั้ง: เปิด การตั้งค่า > ระบบ > ภาษาและการป้อนข้อมูล > เอาต์พุตการอ่านออกเสียง เลือก Speech Services by Google แล้วเข้าการตั้งค่าของบริการ > ติดตั้งข้อมูลเสียง แล้วดาวน์โหลดภาษาอังกฤษ (สหรัฐอเมริกา) (ชื่อเมนูอาจต่างกันในแต่ละยี่ห้อ)';

  @override
  String get ttsEnglishMissingIos =>
      'วิธีติดตั้ง: เปิด การตั้งค่า > การช่วยการเข้าถึง > เนื้อหาที่พูด > เสียง เลือกภาษาอังกฤษ แล้วดาวน์โหลดเสียง';

  @override
  String get ttsNoEngineTitle => 'เครื่องนี้ไม่มีโปรแกรมอ่านออกเสียง';

  @override
  String get ttsNoEngineAndroid =>
      'ติดตั้งแอป Speech Services by Google จาก Play Store แล้วเปิด การตั้งค่า > ระบบ > ภาษาและการป้อนข้อมูล > เอาต์พุตการอ่านออกเสียง แล้วเลือกเป็นโปรแกรมหลัก (โปรแกรมจำลองอย่าง BlueStacks มักไม่มีมาให้ ต้องติดตั้งเอง)';

  @override
  String get ttsFailedTitle => 'สั่งอ่านแล้วแต่ไม่มีเสียงออก';

  @override
  String get ttsFailedBody =>
      'ตรวจว่าเปิดเสียงสื่อ (Media) ของเครื่องแล้วและไม่ได้ปิดเสียงไว้ แล้วลองกด ทดลองฟัง ในการตั้งค่าอีกครั้ง ถ้าใช้โปรแกรมจำลองอย่าง BlueStacks ให้ตรวจด้วยว่าไม่ได้ปิดเสียงของโปรแกรม และเลือกลำโพงของคอมพิวเตอร์ถูกตัว';

  @override
  String get voiceCommandButton => 'สั่งด้วยเสียง';

  @override
  String get voiceListening => 'น้องหมึกฟังอยู่ พูดมาได้เลย';

  @override
  String voiceHeard(String text) {
    return 'ได้ยินว่า “$text”';
  }

  @override
  String get voiceNotUnderstood => 'เอ๊ะ ฟังไม่ทันเลย ลองพูดใหม่อีกทีนะ';

  @override
  String get voiceAvailableCommands => 'คำสั่งที่ใช้ได้';

  @override
  String get voiceNoSpeech => 'ไม่ได้ยินเสียงเลย ลองอีกทีนะ';

  @override
  String get voiceUnavailable =>
      'ใช้คำสั่งเสียงไม่ได้ ตรวจสิทธิ์ไมโครโฟนและการรู้จำเสียงในการตั้งค่าของเครื่อง';

  @override
  String get voiceTryAgain => 'ลองอีกครั้ง';

  @override
  String get voiceOnlineNote =>
      'บางเครื่องรู้จำเสียงภาษาไทยได้เฉพาะเมื่อต่ออินเทอร์เน็ต';

  @override
  String get orbListening => 'ฟังอยู่นะ… พูดมาได้เลย (แตะน้องหมึกเพื่อหยุด)';

  @override
  String orbHeardNotUnderstood(String text, String examples) {
    return 'ได้ยินว่า “$text” แต่ยังไม่รู้ว่าให้ทำอะไร ลองพูดแบบนี้ดูนะ: $examples';
  }

  @override
  String get orbVoiceNoSpeech =>
      'ไม่ได้ยินเสียงเลย กดน้องหมึกค้างไว้ รอขึ้นว่า “กำลังฟัง…” แล้วพูดใกล้ ๆ ไมค์นะ';

  @override
  String get orbVoiceNoService =>
      'เครื่องนี้ยังฟังเสียงพูดไม่ได้ ลองติดตั้งหรือเปิดแอป Google (Speech Recognition and Synthesis by Google) แล้วลองใหม่นะ';

  @override
  String get orbVoiceNoPermission =>
      'ยังใช้ไมโครโฟนไม่ได้ เปิดสิทธิ์ไมโครโฟนให้ ColorSense AI ในการตั้งค่าของเครื่องก่อนนะ';

  @override
  String get orbVoiceNetwork =>
      'เครื่องนี้ต้องต่ออินเทอร์เน็ตถึงจะฟังเสียงพูดได้ ลองเช็กเน็ต หรือโหลดภาษาไว้ใช้ออฟไลน์ แล้วลองใหม่นะ';

  @override
  String get orbVoiceLanguageMissing =>
      'เครื่องนี้ยังฟังภาษาไทยไม่ได้ เพิ่มภาษาไทยได้ที่ การตั้งค่า > ระบบ > ภาษา (หรือแอป Google > เสียง) แล้วลองใหม่นะ';

  @override
  String orbVoiceFallback(String locale) {
    return 'เครื่องนี้ยังฟังภาษาไทยไม่ได้ เลยฟังเป็นภาษา $locale แทน ถ้าอยากพูดไทย เพิ่มภาษาไทยได้ที่ การตั้งค่า > ระบบ > ภาษา > การรู้จำเสียง';
  }

  @override
  String get settingsAutoSpeak => 'อ่านผลออกเสียงอัตโนมัติ';

  @override
  String get settingsSpeechRate => 'ความเร็วเสียงอ่าน';

  @override
  String get resultSave => 'บันทึก';

  @override
  String get resultSaved => 'บันทึกแล้ว';

  @override
  String get lightTitle => 'ตอนนี้แสงเป็นแบบไหน';

  @override
  String lightButton(String name) {
    return 'แสง: $name';
  }

  @override
  String lightButtonSemantics(String name) {
    return 'ชนิดแสงตอนนี้ $name แตะเพื่อเปลี่ยน';
  }

  @override
  String get lightNormal => 'ปกติ';

  @override
  String get lightNormalHint => 'ใช้สีตามที่กล้องเห็น';

  @override
  String get lightSun => 'แดด';

  @override
  String get lightSunHint => 'กลางแจ้ง แดดส่องตรง';

  @override
  String get lightShade => 'ร่มเงา';

  @override
  String get lightShadeHint => 'ใต้ต้นไม้ ใต้หลังคา หรือวันฟ้าครึ้ม';

  @override
  String get lightWarmBulb => 'หลอดไฟสีส้ม';

  @override
  String get lightWarmBulbHint => 'ไฟบ้านหรือร้านอาหารที่ออกส้ม';

  @override
  String get lightWhiteBulb => 'หลอดไฟสีขาว';

  @override
  String get lightWhiteBulbHint => 'ไฟห้องเรียน ออฟฟิศ หรือร้านสะดวกซื้อ';

  @override
  String get whiteRefStart => 'เทียบกับของสีขาวในภาพ (แม่นกว่า)';

  @override
  String get whiteRefHint => 'ใช้เมื่อในภาพมีของที่รู้ว่าเป็นสีขาว เช่น กระดาษ';

  @override
  String get whiteRefPick => 'แตะของสีขาวในภาพ เช่น กระดาษ';

  @override
  String get whiteRefCancel => 'ยกเลิก';

  @override
  String get whiteRefClear => 'เลิกเทียบกับสีขาว';

  @override
  String get whiteRefApplied =>
      'ชื่อสีคิดเผื่อแสงแล้ว ส่วนค่า HEX และ RGB เป็นค่าจริงจากภาพ';

  @override
  String get whiteRefRejected =>
      'จุดนี้มืดหรือสีจัดเกินไป ลองแตะของสีขาวจุดอื่น';

  @override
  String get resultSaveImage => 'บันทึกภาพด้วย';

  @override
  String get resultSaveImageHint => 'ภาพจะเก็บไว้ในเครื่องนี้เท่านั้น';

  @override
  String get resultSaveError => 'บันทึกไม่สำเร็จ ลองอีกครั้ง';

  @override
  String get historySearchHint => 'ค้นหาด้วยชื่อสีหรือประเภท';

  @override
  String get historyFilterAll => 'ทั้งหมด';

  @override
  String get historyEmpty =>
      'ยังไม่มีประวัติ กดบันทึกในหน้าผลวิเคราะห์เพื่อเก็บไว้ที่นี่';

  @override
  String get historyNoMatch => 'ไม่พบรายการที่ตรงกับการค้นหา';

  @override
  String get historyDeleteAll => 'ลบทั้งหมด';

  @override
  String get historyDeleteAllTitle => 'ลบประวัติทั้งหมด?';

  @override
  String get historyDeleteAllBody =>
      'ผลที่บันทึกและภาพทั้งหมดจะถูกลบออกจากเครื่องนี้ และย้อนกลับไม่ได้';

  @override
  String get historyDeleteOne => 'ลบรายการนี้';

  @override
  String get historyDeleteTitle => 'ลบรายการนี้?';

  @override
  String get historyDeleteBody =>
      'ผลนี้และภาพ (ถ้ามี) จะถูกลบออกจากเครื่องนี้ และย้อนกลับไม่ได้';

  @override
  String get historyDelete => 'ลบ';

  @override
  String get historyCancel => 'ยกเลิก';

  @override
  String get historyDeleted => 'ลบแล้ว';

  @override
  String get historyHasPhoto => 'มีภาพที่บันทึกไว้';

  @override
  String get historySwipeHint =>
      'ปัดรายการไปทางซ้าย หรือกดปุ่มลบของรายการ เพื่อลบ';

  @override
  String get screeningIntroTitle => 'เตรียมตัวแป๊บเดียว';

  @override
  String get screeningTipBrightness => 'เพิ่มความสว่างหน้าจอให้สูง';

  @override
  String get screeningTipFilter =>
      'ปิด Night Light / Night Shift โหมดถนอมสายตา และฟิลเตอร์สีของระบบ';

  @override
  String get screeningTipDistance =>
      'ถือโทรศัพท์ห่างจากตาประมาณ 40 ซม. ในที่ที่มีแสงสว่างพอ';

  @override
  String get screeningTipGlasses => 'ถ้าปกติใส่แว่นสายตา ให้ใส่ไว้ด้วยนะ';

  @override
  String screeningTipAnswer(int count) {
    return 'มีทั้งหมด $count ภาพ แต่ละภาพมีตัวเลข 1 ตัว ภาพไหนไม่เห็นตัวเลขก็กด \"ไม่เห็นตัวเลข\" ได้เลย ไม่มีถูกหรือผิด';
  }

  @override
  String get screeningAccuracyNote =>
      'แผ่นภาพสร้างขึ้นเองในแอป ยังไม่ผ่านการตรวจสอบความแม่นยำทางคลินิก และสีบนจอแต่ละเครื่องอาจต่างกัน';

  @override
  String get screeningStart => 'เริ่มเลย';

  @override
  String get screeningSkip => 'ข้ามไปเลือกชุดสีเอง';

  @override
  String screeningProgress(int current, int total) {
    return 'ภาพที่ $current จาก $total';
  }

  @override
  String get screeningQuestion => 'เห็นเลขอะไรในวงกลม';

  @override
  String get screeningCantSee => 'ไม่เห็นตัวเลข';

  @override
  String screeningPlateLabel(int current) {
    return 'ภาพจุดสี ภาพที่ $current';
  }

  @override
  String screeningAnswerLabel(int digit) {
    return 'ตอบเลข $digit';
  }

  @override
  String get screeningResultTitle => 'ชุดสีที่น่าจะเหมาะกับคุณ';

  @override
  String screeningScore(int correct, int total) {
    return 'อ่านตัวเลขได้ $correct จาก $total ภาพ';
  }

  @override
  String get screeningOutcomeNone => 'คุณแยกสีในภาพได้สบาย ใช้ชุดสีปกติได้เลย';

  @override
  String get screeningOutcomeRedGreen =>
      'สีแดงกับสีเขียวอาจดูใกล้กันสำหรับคุณ แอปมีชุดสีที่ช่วยให้แยกง่ายขึ้น';

  @override
  String get screeningOutcomeRedGreenUnclear =>
      'มีชุดสีสำหรับแดงกับเขียวอยู่ 2 แบบ ลองเปิดดูทั้งคู่ แล้วเลือกแบบที่สบายตากว่า';

  @override
  String get screeningOutcomeBlueYellow =>
      'สีน้ำเงินกับสีเหลืองอาจดูใกล้กันสำหรับคุณ แอปมีชุดสีที่ช่วยให้แยกง่ายขึ้น';

  @override
  String get screeningOutcomeBroad =>
      'หลายสีอาจดูใกล้กันสำหรับคุณ แอปมีชุดสีที่ใช้ความสว่างและรูปทรงช่วยแยก';

  @override
  String get screeningOutcomeInconclusive =>
      'รอบนี้ยังแนะนำไม่ได้ ลองเพิ่มความสว่างหน้าจอ ปิดฟิลเตอร์สี แล้วเล่นใหม่อีกรอบนะ';

  @override
  String screeningSuggested(String profile) {
    return 'แนะนำชุดสี: $profile';
  }

  @override
  String get screeningSeeDoctor =>
      'ถ้าอยากรู้เรื่องการมองเห็นสีให้แน่ชัด จักษุแพทย์ช่วยตรวจอย่างละเอียดได้';

  @override
  String get screeningUseProfile => 'ใช้ชุดสีนี้';

  @override
  String get screeningChooseSelf => 'ขอเลือกเอง';

  @override
  String get screeningRetry => 'เล่นอีกรอบ';

  @override
  String screeningApplied(String profile) {
    return 'เปลี่ยนเป็นชุดสี $profile แล้ว';
  }

  @override
  String get settingsSectionLanguage => 'ภาษา';

  @override
  String get settingsSectionDisplay => 'การแสดงผล';

  @override
  String get settingsSectionSound => 'เสียง';

  @override
  String get settingsSectionAi => 'การวิเคราะห์ด้วย AI';

  @override
  String get settingsSectionPrivacy => 'ความเป็นส่วนตัว';

  @override
  String get settingsSectionAbout => 'เกี่ยวกับแอป';

  @override
  String get settingsThemeMode => 'โหมดสว่าง/มืด';

  @override
  String get themeModeLight => 'สว่าง';

  @override
  String get themeModeDark => 'มืด';

  @override
  String get themeModeSystem => 'ตามระบบ';

  @override
  String get settingsProfileDetails => 'ดูคำอธิบายและตัวอย่างสี';

  @override
  String get settingsGradientTheme => 'ธีมทดลอง: ไล่สี';

  @override
  String get settingsGradientThemeHint =>
      'การ์ดมุมโค้ง ปุ่ม แท็บ สไลเดอร์ และกราฟไล่สีตามรูปแบบการมองเห็นของคุณ ข้อความทุกตัวยังอ่านชัด (คอนทราสต์อย่างน้อย 4.5:1)';

  @override
  String get settingsGradientThemeActiveNote =>
      'ขณะเปิดธีมทดลอง สีไล่เปลี่ยนตามรูปแบบการมองเห็นและโหมดสว่าง/มืดที่เลือก และใช้สีเน้นของธีมนี้แทนสีเน้นที่เลือกไว้ สีสถานะยังเหมือนธีมเดิมของรูปแบบการมองเห็นของคุณ';

  @override
  String get settingsAccentNormalOnly =>
      'สีเน้นเลือกได้เมื่อใช้ชุดสี \"เห็นสีทั่วไป\"';

  @override
  String get settingsSpeechRateSlow => 'ช้า';

  @override
  String get settingsSpeechRateFast => 'เร็ว';

  @override
  String get settingsTestSpeech => 'ทดลองฟัง';

  @override
  String get settingsTestSpeechSample =>
      'สวัสดี น้องหมึกเองนะ เสียงแบบนี้ฟังสบายไหม อันนี้สีแดงนะ มั่นใจเลย';

  @override
  String get aiModeOffline => 'ออฟไลน์';

  @override
  String get aiModeOnline => 'ออนไลน์';

  @override
  String get aiModeAuto => 'อัตโนมัติ';

  @override
  String get aiModeOfflineHint =>
      'วิเคราะห์ในเครื่องเท่านั้น ภาพไม่ออกนอกเครื่อง';

  @override
  String get aiModeOnlineHint =>
      'ส่งภาพไปวิเคราะห์ที่เซิร์ฟเวอร์ ต้องใช้อินเทอร์เน็ต';

  @override
  String get aiModeAutoHint =>
      'ใช้ออนไลน์เมื่อมีอินเทอร์เน็ต ไม่มีก็ใช้ออฟไลน์';

  @override
  String get settingsCancel => 'ยกเลิก';

  @override
  String get settingsMetrics => 'เก็บตัวชี้วัดการใช้งาน';

  @override
  String get settingsMetricsHint =>
      'นับการใช้งานและเวลาประมวลผล เก็บในเครื่องเท่านั้น ไม่มีภาพ';

  @override
  String get settingsPrivacyPolicy => 'นโยบายข้อมูล';

  @override
  String get settingsDeleteHistory => 'ลบประวัติทั้งหมด';

  @override
  String get settingsDeleteHistoryHint =>
      'ลบผลที่บันทึกและภาพ การตั้งค่ายังอยู่';

  @override
  String get settingsHistoryDeleted => 'ลบประวัติทั้งหมดแล้ว';

  @override
  String get settingsWipeAll => 'ลบข้อมูลทั้งหมดและเริ่มใหม่';

  @override
  String get settingsWipeAllHint => 'ให้แอปกลับเป็นเหมือนติดตั้งใหม่';

  @override
  String get wipeStep1Title => 'ลบข้อมูลทั้งหมด?';

  @override
  String get wipeStep1Body =>
      'จะลบประวัติ ภาพที่บันทึก ผลคัดกรอง การตั้งค่า และข้อมูลอื่นทั้งหมดของแอปในเครื่องนี้ แล้วเริ่มต้นใหม่ที่หน้าต้อนรับ';

  @override
  String get wipeStep1Continue => 'ดำเนินการต่อ';

  @override
  String get wipeStep2Title => 'ยืนยันครั้งสุดท้าย';

  @override
  String get wipeStep2Body =>
      'ข้อมูลที่ลบแล้วกู้คืนไม่ได้ ต้องการลบทั้งหมดจริงหรือไม่';

  @override
  String get wipeStep2Confirm => 'ลบทั้งหมด';

  @override
  String get wipeFailed => 'ลบข้อมูลไม่สำเร็จ ลองอีกครั้ง';

  @override
  String get screenPrivacy => 'นโยบายข้อมูล';

  @override
  String get privacyIntro => 'ColorSense AI ออกแบบให้ข้อมูลอยู่ในเครื่องของคุณ';

  @override
  String get privacyWhatTitle => 'เก็บอะไร';

  @override
  String get privacyWhatBody =>
      '• การตั้งค่า เช่น ภาษา ธีม และขนาดตัวอักษร\n• ประวัติผลวิเคราะห์ที่คุณกดบันทึก: ค่าสี ชื่อสี และเวลา\n• ภาพ เฉพาะเมื่อเปิด \"บันทึกภาพด้วย\"\n• ผลแบบคัดกรองการมองเห็นสี\n• รหัสผู้ใช้แบบสุ่มที่สร้างในเครื่อง ไม่มีชื่อ อีเมล หรือเบอร์โทร\n• ตัวชี้วัดการใช้งาน เฉพาะเมื่อเปิดในหน้าตั้งค่า';

  @override
  String get privacyWhereTitle => 'เก็บที่ไหน';

  @override
  String get privacyWhereBody =>
      'ทุกอย่างเก็บในพื้นที่ของแอปในเครื่องนี้: ฐานข้อมูล SQLite การตั้งค่าแบบ key-value และโฟลเดอร์ภาพของแอป token ของเซิร์ฟเวอร์ AI และรหัสสุ่มของเครื่องสำหรับโหมดออนไลน์ เก็บใน secure storage ของระบบ แอปปิดการสำรองข้อมูลอัตโนมัติของ Android ไว้ บน iOS ข้อมูลของแอปอาจรวมอยู่ในการสำรองข้อมูลของเครื่อง (iCloud หรือคอมพิวเตอร์) หากคุณเปิดไว้';

  @override
  String get privacySendTitle => 'ส่งออกนอกเครื่องเมื่อไร';

  @override
  String get privacySendBody =>
      '• ค่าเริ่มต้นวิเคราะห์สีในเครื่อง และไม่ส่งภาพหรือประวัติออกนอกเครื่อง\n• ภาพจะถูกส่งออกเฉพาะเมื่อคุณเลือกโหมด AI ออนไลน์หรืออัตโนมัติ และกดอนุญาตในหน้าขอความยินยอมแล้ว: ส่งสำเนาที่ย่อแล้วไปที่เซิร์ฟเวอร์ของแอปบน Cloudflare ซึ่งส่งต่อให้ Claude ของ Anthropic วิเคราะห์ เซิร์ฟเวอร์ของแอปไม่เก็บภาพหรือผล\n• ไฟล์สถิติ CSV ออกจากเครื่องเมื่อคุณกดส่งออกเองเท่านั้น\n• คำสั่งเสียงใช้ระบบรู้จำเสียงของเครื่อง (Google หรือ Apple) ซึ่งอาจประมวลผลเสียงบนเซิร์ฟเวอร์ของผู้ให้บริการนั้น\n• เสียงอ่านผลใช้ระบบอ่านออกเสียงของเครื่อง ถ้าคุณเลือกเสียงที่ใช้เน็ตในหน้าตั้งค่า ข้อความที่อ่านจะถูกส่งไปที่ผู้ให้บริการเสียงนั้น';

  @override
  String get privacyDeleteTitle => 'ลบอย่างไร';

  @override
  String get privacyDeleteBody =>
      '• ลบทีละรายการในหน้าประวัติ (ปัดหรือกดปุ่มลบ) ภาพของรายการนั้นถูกลบด้วย\n• ตั้งค่า > ลบประวัติทั้งหมด\n• ตั้งค่า > ลบข้อมูลทั้งหมดและเริ่มใหม่: ลบทุกอย่างข้างต้น\n• ถอนการติดตั้งแอป ระบบจะลบข้อมูลของแอปทั้งหมด';

  @override
  String get orbName => 'น้องหมึก CS Orb';

  @override
  String orbSemantics(String state) {
    return 'น้องหมึก CS Orb: $state';
  }

  @override
  String get orbHint => 'แตะเพื่อคุยหรือเปิดปุ่มลัด กดค้างเพื่อสั่งด้วยเสียง';

  @override
  String get orbStateIdle => 'พร้อมช่วยแล้ว';

  @override
  String get orbStateListening => 'กำลังฟัง…';

  @override
  String get orbStateProcessing => 'ขอคิดแป๊บนะ…';

  @override
  String get orbStateSpeaking => 'กำลังพูด…';

  @override
  String get orbStateOffline => 'ไม่มีเน็ต';

  @override
  String get orbStateError => 'มีปัญหานิดหน่อย';

  @override
  String get orbOfflineHint =>
      'ไม่มีอินเทอร์เน็ต วิเคราะห์สีในเครื่องได้ตามปกติ แต่คำสั่งเสียงอาจใช้ไม่ได้';

  @override
  String get orbShortcutsTitle => 'ให้ช่วยอะไรดี';

  @override
  String get orbShortcutAnalyze => 'ดูว่าสีอะไร';

  @override
  String get orbShortcutSpeakLast => 'ฟังสีล่าสุดอีกที';

  @override
  String get orbShortcutHistory => 'ประวัติ';

  @override
  String get orbShortcutSettings => 'ตั้งค่า';

  @override
  String get orbShortcutVoice =>
      'กดน้องหมึกค้างไว้ เพื่อสั่งด้วยเสียง หรือลากไปวางที่อื่นได้ถ้าบังปุ่ม';

  @override
  String get orbNoResult => 'ยังไม่มีสีให้อ่านเลย ลองถ่ายดูสีก่อนนะ';

  @override
  String orbLastSaved(String name) {
    return 'อันล่าสุดที่บันทึกไว้คือ $name';
  }

  @override
  String orbNotUnderstood(String examples) {
    return 'ฟังไม่ทันเลย ลองพูดแบบนี้ดูนะ: $examples';
  }

  @override
  String get orbVoiceMissing =>
      'เครื่องนี้ยังไม่มีเสียงภาษาไทย ดูวิธีเพิ่มได้ที่ ตั้งค่า > เสียง > ทดลองฟัง';

  @override
  String get fashionTitle => 'ผลจับคู่สีเสื้อผ้า';

  @override
  String get fashionModeDominant =>
      'ใช้สีเด่นในกรอบกลางภาพ แตะภาพเพื่อเลือกจุดเอง';

  @override
  String get fashionModePoint => 'ใช้สีจากจุดที่แตะ';

  @override
  String get fashionUseDominant => 'ใช้สีเด่นกลางภาพ';

  @override
  String get fashionGarmentColor => 'สีของเสื้อผ้า';

  @override
  String get fashionMatchesTitle => 'ชุดสีที่เข้ากัน';

  @override
  String get fashionRuleNeutral => 'สีกลาง';

  @override
  String get fashionRuleNeutralWhy =>
      'ขาว เทา ดำ กรมท่า และเบจ เข้ากับทุกสี เลือกสีที่ต่างความสว่างให้ดูตัดกันชัด';

  @override
  String get fashionRuleComplementary => 'สีตรงข้าม';

  @override
  String get fashionRuleComplementaryWhy =>
      'อยู่ฝั่งตรงข้ามบนวงล้อสี ทำให้ทั้งสองสีดูเด่น เหมาะใช้เป็นจุดเล็ก ๆ';

  @override
  String get fashionRuleAnalogous => 'สีใกล้เคียง';

  @override
  String get fashionRuleAnalogousWhy =>
      'อยู่ติดกันบนวงล้อสี ดูกลมกลืนและสบายตา';

  @override
  String get fashionRuleMonochromatic => 'โทนเดียวกัน';

  @override
  String get fashionRuleMonochromaticWhy =>
      'สีเดียวกันแต่อ่อนหรือเข้มกว่า ดูเรียบร้อยเป็นชุดเดียวกัน';

  @override
  String get fashionRuleAccent => 'สีสดเป็นจุดเด่น';

  @override
  String get fashionRuleAccentWhy =>
      'เสื้อผ้าเป็นสีกลาง จึงเข้ากับสีสดได้เกือบทุกสี ใช้เป็นจุดเด่นหนึ่งจุด';

  @override
  String get fashionNote =>
      'คำแนะนำมาจากกฎทฤษฎีสี เป็นแนวทางเท่านั้น ความชอบส่วนตัวสำคัญที่สุด';

  @override
  String get trafficTitle => 'ผลผู้ช่วยจราจร';

  @override
  String get trafficHint =>
      'เล็งกรอบเล็กไปที่ดวงไฟที่ติดอยู่ หรือแถบสีของขอบทางเท้า แล้วกดถ่ายภาพ';

  @override
  String get trafficAim => 'กรอบเล็งดวงไฟกลางจอ';

  @override
  String get trafficTapHint => 'แตะบนภาพเพื่อย้ายกรอบเล็ง';

  @override
  String get trafficModeSignal => 'สัญญาณไฟ';

  @override
  String get trafficModeCurb => 'ขอบทางเท้า';

  @override
  String get trafficRedLight => 'ไฟแดง';

  @override
  String get trafficYellowLight => 'ไฟเหลือง';

  @override
  String get trafficGreenLight => 'ไฟเขียว';

  @override
  String get trafficUnknownLight => 'อ่านสีไฟไม่ได้';

  @override
  String get trafficRedAction => 'หยุด';

  @override
  String get trafficYellowAction => 'ระวัง';

  @override
  String get trafficGreenAction => 'ไปได้';

  @override
  String get trafficUnknownAction => 'ไม่แน่ใจ';

  @override
  String get trafficUnknownHelp =>
      'อย่าใช้ผลนี้ตัดสินใจ เล็งให้ดวงไฟที่ติดอยู่เต็มกรอบ แล้วลองใหม่';

  @override
  String get trafficPositionTitle => 'ตำแหน่งดวงไฟปกติ';

  @override
  String get trafficPositionTop => 'บน';

  @override
  String get trafficPositionMiddle => 'กลาง';

  @override
  String get trafficPositionBottom => 'ล่าง';

  @override
  String get trafficPositionRed =>
      'ดวงบนสุด (ถ้าโคมเป็นแนวนอน มักเป็นดวงซ้ายสุด)';

  @override
  String get trafficPositionYellow => 'ดวงกลาง';

  @override
  String get trafficPositionGreen =>
      'ดวงล่างสุด (ถ้าโคมเป็นแนวนอน มักเป็นดวงขวาสุด)';

  @override
  String trafficConfidence(int percent) {
    return 'ความมั่นใจ $percent%';
  }

  @override
  String get trafficColorsFound => 'สีที่พบ';

  @override
  String trafficSpoken(String result, String action) {
    return '$result $actionนะ อย่าลืมมองไฟจริงด้วยทุกครั้ง';
  }

  @override
  String get curbRedWhite => 'ขอบทางขาวแดง';

  @override
  String get curbRedWhiteMeaning =>
      'ห้ามหยุดและห้ามจอดรถทุกชนิด รวมถึงการหยุดรับส่งคนหรือสิ่งของ';

  @override
  String get curbYellowWhite => 'ขอบทางขาวเหลือง';

  @override
  String get curbYellowWhiteMeaning =>
      'ห้ามจอดรถ แต่หยุดรับส่งคนหรือสิ่งของได้ชั่วขณะ มักพบบริเวณป้ายรถประจำทาง';

  @override
  String get curbBlackWhite => 'ขอบทางขาวดำ';

  @override
  String get curbBlackWhiteMeaning =>
      'ช่วยให้เห็นขอบทางหรือสิ่งกีดขวางชัดขึ้น จอดได้ถ้าไม่มีป้ายห้าม และต้องจอดชิดขอบทาง';

  @override
  String get curbYellow => 'ขอบทางหรือเส้นสีเหลือง';

  @override
  String get curbYellowMeaning =>
      'มักใช้แบ่งทิศทางจราจรหรือเป็นเครื่องหมายห้าม ให้ดูป้ายจราจรประกอบ';

  @override
  String get curbUnknown => 'ไม่แน่ใจ';

  @override
  String get curbUnknownMeaning =>
      'อ่านแถบสีไม่ได้ เล็งกรอบให้ครอบแถบสีของขอบทางหลายช่วง แล้วลองใหม่';

  @override
  String get curbReference =>
      'ข้อมูลอ้างอิงตามกฎจราจรไทยเท่านั้น ป้ายจราจร เครื่องหมายอื่น และเจ้าหน้าที่ ณ จุดนั้นสำคัญกว่าเสมอ';

  @override
  String get foodPickTitle => 'เลือกชนิดอาหารก่อน';

  @override
  String get foodPickHint => 'แต่ละชนิดใช้กฎสีต่างกัน';

  @override
  String foodHint(String food) {
    return 'เล็งกรอบไปที่ผิว$food ให้ผิวเต็มกรอบในที่แสงสว่างพอ แล้วกดถ่ายภาพ';
  }

  @override
  String get foodAim => 'กรอบเล็งกลางจอ';

  @override
  String get foodTapHint => 'แตะบนภาพเพื่อย้ายกรอบ';

  @override
  String foodResultTitle(String food) {
    return 'ผลประเมิน$food';
  }

  @override
  String get foodStageUnripe => 'ยังไม่สุก';

  @override
  String get foodStageRipening => 'กำลังสุก';

  @override
  String get foodStageRipe => 'สุก';

  @override
  String get foodStageOverripe => 'เน่า';

  @override
  String get foodStageUnknown => 'ไม่แน่ใจ';

  @override
  String foodUnknownHelp(String food) {
    return 'สีผิวในกรอบไม่ตรงกับกฎของ$food เล็งกรอบให้อยู่บนผิวผลไม้ในที่แสงสว่างพอ แล้วลองใหม่';
  }

  @override
  String foodConfidence(int percent) {
    return 'ความมั่นใจ $percent%';
  }

  @override
  String get foodBasedOn => 'ตัดสินจากสีผิวในกรอบ';

  @override
  String foodRuleMin(String colors, int percent) {
    return 'เกณฑ์ของระดับนี้: $colors อย่างน้อย $percent%';
  }

  @override
  String foodRuleMax(String colors, int percent) {
    return 'และ $colors ไม่เกิน $percent%';
  }

  @override
  String foodOtherColors(int percent) {
    return 'สีอื่นที่ไม่ได้ใช้ตัดสิน $percent%';
  }

  @override
  String get meatMeasured => 'สีที่วัดได้ (ข้อมูลประกอบ)';

  @override
  String get meatCheckTitle => 'สิ่งที่ควรตรวจเอง';

  @override
  String get meatCheckSmell =>
      'กลิ่น: ไม่ควรมีกลิ่นเหม็นเปรี้ยว เหม็นอับ หรือกลิ่นฉุนผิดปกติ';

  @override
  String get meatCheckSlime =>
      'ผิวสัมผัส: ไม่ควรเหนียวเมือกหรือลื่น เนื้อควรยืดหยุ่น กดแล้วคืนตัว';

  @override
  String get meatCheckExpiry =>
      'วันหมดอายุ: ดูวันที่บนฉลาก ถ้าเลยวันแล้วไม่ควรรับประทาน';

  @override
  String get meatCheckStorage =>
      'การเก็บรักษา: ควรอยู่ในตู้เย็นหรือช่องแช่แข็งตลอด ไม่ควรวางไว้ที่อุณหภูมิห้องนาน';

  @override
  String get meatCheckColor =>
      'สี: ถ้าสีเปลี่ยนไปจากปกติ ดูหมอง คล้ำ หรือมีจุดสีแปลก ๆ ไม่ควรรับประทาน';

  @override
  String get meatOnlineLater =>
      'การให้ AI ออนไลน์ช่วยประเมินจะเพิ่มในรุ่นถัดไป เมื่อเปิดใช้โหมดออนไลน์';

  @override
  String foodSpokenMeat(String food, String color) {
    return '$foodชิ้นนี้ ไม่มีผลประเมินระดับความสด วัดได้สี$color ลองดมกลิ่น จับเนื้อดู เช็กวันหมดอายุ และดูว่าเก็บในตู้เย็นตลอดหรือเปล่า';
  }

  @override
  String get metricsConsentTitle => 'เก็บสถิติการใช้งานในเครื่องไหม';

  @override
  String get metricsConsentBody =>
      'ช่วยให้วัดความเร็วและความแม่นยำของแอปได้ โดยเก็บเฉพาะเวลาประมวลผล จำนวนครั้งที่ใช้แต่ละฟีเจอร์ ผลของคำสั่งเสียง (สำเร็จหรือไม่) และรุ่นเครื่องแบบคร่าว ๆ\n\nไม่เก็บภาพ ข้อความที่พูด หรือข้อมูลที่ระบุตัวคุณ ข้อมูลอยู่ในเครื่องนี้เท่านั้น จะออกจากเครื่องเมื่อคุณกดส่งออก CSV เอง และปิดได้ตลอดเวลาในหน้าตั้งค่า';

  @override
  String get metricsConsentAllow => 'อนุญาต';

  @override
  String get metricsConsentDeny => 'ไม่อนุญาต';

  @override
  String get settingsUsageStats => 'สถิติการใช้งาน';

  @override
  String get settingsUsageStatsHint => 'เวลาวิเคราะห์ จำนวนครั้ง และส่งออก CSV';

  @override
  String get statsTitle => 'สถิติการใช้งาน';

  @override
  String get statsOffNotice => 'การเก็บสถิติปิดอยู่ จะไม่มีการบันทึกเพิ่ม';

  @override
  String get statsOnNotice =>
      'กำลังเก็บสถิติในเครื่องนี้ ไม่มีภาพ ข้อความที่พูด หรือข้อมูลระบุตัวตน';

  @override
  String get statsEmpty => 'ยังไม่มีสถิติ';

  @override
  String get statsTimingTitle => 'เวลาวิเคราะห์';

  @override
  String statsTimingRow(int count, String mean, String median, int max) {
    return '$count ครั้ง · เฉลี่ย $mean ms · มัธยฐาน $median ms · สูงสุด $max ms';
  }

  @override
  String statsSuccessRow(int success, int count) {
    return 'สำเร็จ $success จาก $count ครั้ง';
  }

  @override
  String get statsFeatureTitle => 'จำนวนครั้งที่เปิดแต่ละฟีเจอร์';

  @override
  String statsTimes(int count) {
    return '$count ครั้ง';
  }

  @override
  String get statsVoiceTitle => 'คำสั่งเสียง';

  @override
  String statsVoiceRate(int success, int total, int percent) {
    return 'สำเร็จ $success จาก $total ครั้ง ($percent%)';
  }

  @override
  String get statsVoiceNone => 'ยังไม่เคยใช้คำสั่งเสียง';

  @override
  String get statsOtherTitle => 'การใช้งานอื่น';

  @override
  String statsAppOpens(int count) {
    return 'เปิดแอป $count ครั้ง';
  }

  @override
  String statsOrbUses(int count) {
    return 'ใช้ CS Orb $count ครั้ง';
  }

  @override
  String statsProfileChanges(int count) {
    return 'เปลี่ยนโปรไฟล์การมองเห็น $count ครั้ง';
  }

  @override
  String get statsDeviceTitle => 'อุปกรณ์ (ข้อมูลแบบคร่าว ๆ)';

  @override
  String statsDeviceRam(int ram) {
    return 'RAM ประมาณ $ram GB';
  }

  @override
  String get statsDeviceUnknown => 'ยังไม่มีข้อมูลอุปกรณ์';

  @override
  String get statsFeatureCurb => 'ขอบทางเท้า';

  @override
  String get statsExport => 'ส่งออก CSV';

  @override
  String get statsExportHint =>
      'เลือกเองว่าจะส่งไปที่ใด ผ่านเมนูแชร์ของเครื่อง';

  @override
  String get statsExportSubject => 'สถิติการใช้งาน ColorSense AI';

  @override
  String get statsExportError => 'ส่งออกไม่สำเร็จ';

  @override
  String get statsClear => 'ล้างสถิติ';

  @override
  String get statsClearTitle => 'ล้างสถิติทั้งหมด?';

  @override
  String get statsClearBody =>
      'ลบเวลาวิเคราะห์และเหตุการณ์การใช้งานทั้งหมด ประวัติการวิเคราะห์ไม่ถูกลบ และย้อนกลับไม่ได้';

  @override
  String get statsCleared => 'ล้างสถิติแล้ว';

  @override
  String get aiModeNote =>
      'ค่าสี HEX/RGB วัดจากภาพในเครื่องเสมอ โหมดออนไลน์เพิ่มชนิดวัตถุและคำอธิบาย ก่อนส่งภาพครั้งแรกจะถามความยินยอม และถ้าส่งไม่สำเร็จจะใช้ผลออฟไลน์แทน';

  @override
  String get onlineConsentTitle => 'ส่งภาพไปวิเคราะห์ออนไลน์?';

  @override
  String get onlineConsentIntro =>
      'โหมดที่คุณเลือกจะส่งภาพไปให้ AI ช่วยบอกว่าในภาพคืออะไร อ่านรายละเอียดก่อนตัดสินใจ';

  @override
  String get onlineConsentWhereTitle => 'ภาพจะถูกส่งไปที่ไหน';

  @override
  String onlineConsentWhereBody(String host) {
    return 'ส่งผ่านอินเทอร์เน็ตแบบเข้ารหัสไปที่เซิร์ฟเวอร์ของแอป ($host) บน Cloudflare แล้วส่งต่อให้ Claude ของ Anthropic เพื่อวิเคราะห์';
  }

  @override
  String get onlineConsentWhatTitle => 'ส่งอะไรบ้าง';

  @override
  String get onlineConsentWhatBody =>
      'เฉพาะสำเนาภาพที่ย่อแล้ว (ด้านยาวไม่เกิน 768 พิกเซล) ของภาพที่กำลังวิเคราะห์ ชื่อฟีเจอร์ ภาษา และรหัสสุ่มของเครื่องสำหรับจำกัดจำนวนครั้ง ไม่มีชื่อ บัญชี หรือตำแหน่งของคุณ';

  @override
  String get onlineConsentKeepTitle => 'ภาพไม่ถูกเก็บบนเซิร์ฟเวอร์';

  @override
  String get onlineConsentKeepBody =>
      'เซิร์ฟเวอร์ของแอปใช้ภาพเพื่อตอบคำขอนั้นแล้วทิ้งทันที ไม่บันทึกภาพหรือผล ส่วน Anthropic ประมวลผลตามนโยบายข้อมูลของ Anthropic';

  @override
  String get onlineConsentColorsTitle => 'ค่าสียังวัดในเครื่อง';

  @override
  String get onlineConsentColorsBody =>
      'ค่าสี HEX/RGB ที่แสดงมาจากการวัดพิกเซลในเครื่องเสมอ AI ช่วยเพิ่มเฉพาะชนิดวัตถุและคำอธิบาย';

  @override
  String get onlineConsentChoiceTitle => 'เลือกได้เสมอ';

  @override
  String get onlineConsentChoiceBody =>
      'ถ้าไม่อนุญาต แอปจะกลับไปใช้โหมดออฟไลน์และใช้งานต่อได้ตามปกติ เปลี่ยนใจได้ที่หน้าตั้งค่า';

  @override
  String get onlineConsentAllow => 'อนุญาตให้ส่งภาพ';

  @override
  String get onlineConsentDeny => 'ไม่อนุญาต ใช้ออฟไลน์';

  @override
  String get onlineLoading => 'กำลังขอคำอธิบายจาก AI… ผลด้านบนวัดในเครื่องแล้ว';

  @override
  String get onlineBadge => 'ผลออนไลน์';

  @override
  String get offlineBadge => 'ผลออฟไลน์';

  @override
  String get onlineObjectType => 'สิ่งที่ AI เห็น';

  @override
  String onlineConfidence(int percent) {
    return 'ความมั่นใจของ AI $percent%';
  }

  @override
  String get onlineSupplementNote =>
      'ค่าสีด้านบนวัดในเครื่อง ส่วนนี้เป็นคำอธิบายเสริมจาก AI อาจผิดพลาดได้';

  @override
  String get offlineReasonDeclined => 'ไม่ได้ส่งภาพ ใช้ผลวิเคราะห์ในเครื่อง';

  @override
  String get offlineReasonNotConfigured =>
      'แอปรุ่นนี้ยังไม่ได้ตั้งค่าเซิร์ฟเวอร์ AI จึงใช้ผลวิเคราะห์ในเครื่อง';

  @override
  String get offlineReasonNoNetwork =>
      'ไม่มีอินเทอร์เน็ต จึงใช้ผลวิเคราะห์ในเครื่อง';

  @override
  String get offlineReasonTimeout =>
      'AI ตอบไม่ทันเวลา จึงใช้ผลวิเคราะห์ในเครื่อง';

  @override
  String get offlineReasonServer =>
      'เซิร์ฟเวอร์ AI ขัดข้อง จึงใช้ผลวิเคราะห์ในเครื่อง';

  @override
  String get offlineReasonRateLimited =>
      'ใช้ AI ถี่เกินไป รอสักครู่แล้วลองใหม่ ตอนนี้ใช้ผลวิเคราะห์ในเครื่อง';

  @override
  String get switchOn => 'เปิด';

  @override
  String get switchOff => 'ปิด';

  @override
  String get statsLoading => 'กำลังโหลดสถิติการใช้งาน…';

  @override
  String get liveColorToggle => 'สีสด';

  @override
  String get liveColorSwitchLabel =>
      'สีสด: บอกชื่อสีที่วงกลมเล็งโดยไม่ต้องถ่ายภาพ';

  @override
  String get liveColorSearching => 'กำลังอ่านสี…';

  @override
  String liveColorSemantics(String name) {
    return 'สีสด: $name แตะเพื่อฟัง';
  }

  @override
  String get liveColorSearchingSemantics => 'สีสด: กำลังอ่านสี';

  @override
  String get liveColorUnavailable =>
      'เครื่องนี้ใช้สีสดไม่ได้ ยังถ่ายภาพเพื่อวิเคราะห์ได้ตามปกติ';

  @override
  String get liveTargetLabel => 'จุดวัด';

  @override
  String get liveTapHint =>
      'แตะบนภาพเพื่อวางกรอบวัดสีที่วัตถุไกลหรือเล็ก ถ่ายภาพเพื่อดูรายละเอียดเต็ม';

  @override
  String liveTargetSemantics(String position) {
    return 'กรอบวัดสี อยู่$position แตะบนภาพกล้องเพื่อย้าย';
  }

  @override
  String liveTargetMoved(String position) {
    return 'ย้ายกรอบวัดสีไป$position';
  }

  @override
  String get liveTargetReset => 'กลับกลางจอ';

  @override
  String get liveTargetResetSemantics => 'ย้ายกรอบวัดสีกลับไปกลางจอ';

  @override
  String get liveSampleSizeLabel => 'ขนาดกรอบ';

  @override
  String get liveSampleSizeSmall => 'เล็ก';

  @override
  String get liveSampleSizeMedium => 'กลาง';

  @override
  String get liveSampleSizeLarge => 'ใหญ่';

  @override
  String liveSampleSizeSemantics(String size) {
    return 'ขนาดกรอบวัดสี: $size';
  }

  @override
  String get liveMixedHint =>
      'ในกรอบมีหลายสีปนกัน ลองซูมเข้า หรือแตะให้ตรงวัตถุ';

  @override
  String get livePosTopLeft => 'ซ้ายบน';

  @override
  String get livePosTop => 'ด้านบน';

  @override
  String get livePosTopRight => 'ขวาบน';

  @override
  String get livePosLeft => 'ด้านซ้าย';

  @override
  String get livePosCenter => 'กลางจอ';

  @override
  String get livePosRight => 'ด้านขวา';

  @override
  String get livePosBottomLeft => 'ซ้ายล่าง';

  @override
  String get livePosBottom => 'ด้านล่าง';

  @override
  String get livePosBottomRight => 'ขวาล่าง';

  @override
  String get trafficModelTitle => 'ความเห็นเสริมจากโมเดล AI (ทดลอง)';

  @override
  String get trafficModelLoading => 'กำลังโหลดโมเดล…';

  @override
  String get trafficModelUnavailable =>
      'ใช้โมเดล AI ในเครื่องนี้ไม่ได้ ผลด้านบนมาจากการวิเคราะห์สีตามปกติ';

  @override
  String get trafficModelSaysRed => 'โมเดลเห็นว่าเป็นไฟแดง';

  @override
  String get trafficModelSaysYellow => 'โมเดลเห็นว่าเป็นไฟเหลือง';

  @override
  String get trafficModelSaysGreen => 'โมเดลเห็นว่าเป็นไฟเขียว';

  @override
  String get trafficModelNoLight => 'โมเดลไม่พบไฟจราจรในภาพ';

  @override
  String trafficModelUnsure(int percent, int threshold) {
    return 'โมเดลไม่แน่ใจ จึงไม่ฟันธง (ความมั่นใจสูงสุด $percent% ต่ำกว่าเกณฑ์ $threshold%)';
  }

  @override
  String get trafficModelAgree => 'ตรงกับผลวิเคราะห์สีด้านบน';

  @override
  String get trafficModelDisagree =>
      'ไม่ตรงกับผลวิเคราะห์สีด้านบน ให้ดูสัญญาณจริงด้วยตาตัวเองและรอจนแน่ใจ';

  @override
  String get trafficModelNote =>
      'โมเดลดูภาพทั้งช่วงรอบจุดที่เลือก และเทรนจากภาพจำนวนจำกัด ใช้เป็นข้อมูลเสริมเท่านั้น ผลหลักยังมาจากการวิเคราะห์สีในกรอบเล็ง';

  @override
  String get settingsSectionExperimental => 'ฟีเจอร์ทดลอง';

  @override
  String get experimentalBadge => 'ทดลอง';

  @override
  String get settingsLiveTrafficLock => 'ล็อกไฟจราจรแบบสด';

  @override
  String get settingsLiveTrafficLockHint =>
      'บนหน้ากล้องผู้ช่วยจราจร ล็อกไฟจราจรที่กำลังติดอยู่และบอกว่าเป็นไฟอะไรโดยไม่ต้องกดถ่าย';

  @override
  String get settingsLiveTrafficLockWarning =>
      'เป็นฟีเจอร์ทดลองและอาจผิดพลาด ห้ามใช้แทนการมองสัญญาณไฟจริง ต้องสังเกตสภาพแวดล้อมจริงทุกครั้ง';

  @override
  String get settingsLiveTrafficLockVoice => 'ประกาศไฟที่ล็อกได้ด้วยเสียง';

  @override
  String get trafficLockTitle => 'ล็อกสด (ทดลอง)';

  @override
  String get trafficLockSearching =>
      'กำลังมองหาไฟจราจรที่ติดอยู่ เล็งกรอบไปที่ดวงไฟ';

  @override
  String trafficLockLocked(String light) {
    return 'ล็อกแล้ว: $light';
  }

  @override
  String get trafficLockUnsure =>
      'ไม่แน่ใจ: ผลตรวจสีไม่ตรงกัน ให้ดูสัญญาณไฟจริง';

  @override
  String get trafficLockUnavailable =>
      'เครื่องนี้ใช้ล็อกสดไม่ได้ ยังถ่ายภาพได้ตามปกติ';

  @override
  String get trafficLockFrame => 'กรอบไฮไลต์รอบไฟที่ล็อก';

  @override
  String trafficLockSemantics(String light, String action) {
    return 'ล็อกสด: $light $action ต้องดูสัญญาณจริงด้วยทุกครั้ง';
  }

  @override
  String trafficLockUnsureSemantics(String light) {
    return 'ล็อกสดไม่แน่ใจ อาจเป็น$light ให้ดูสัญญาณไฟจริง';
  }

  @override
  String trafficLockMaybe(String light) {
    return 'อาจเป็น: $light';
  }

  @override
  String trafficLockHere(String light) {
    return '$light อยู่ตรงนี้';
  }

  @override
  String trafficLockInAim(String light) {
    return '$light ในกรอบเล็ง';
  }

  @override
  String get trafficLockZoomed => 'ซูมเข้าหาดวงไฟแล้ว';

  @override
  String get mangoModelTitle => 'ประเมินความสุกมะม่วง (ทดลอง)';

  @override
  String get mangoModelLoading => 'กำลังโหลดโมเดล…';

  @override
  String get mangoModelUnavailable =>
      'ใช้โมเดล AI ในเครื่องนี้ไม่ได้ ผลด้านบนมาจากการวิเคราะห์สีตามปกติ';

  @override
  String get mangoModelUnripe => 'โมเดลเห็นว่ายังไม่สุก';

  @override
  String get mangoModelNearlyRipe => 'โมเดลเห็นว่าเกือบสุก';

  @override
  String get mangoModelRipe => 'โมเดลเห็นว่าสุกกำลังดี';

  @override
  String get mangoModelOverripe => 'โมเดลเห็นว่าสุกเกินไป';

  @override
  String get mangoModelRotten => 'โมเดลเห็นว่าอาจเน่าแล้ว';

  @override
  String get mangoModelNoMango => 'โมเดลไม่พบมะม่วงในภาพ';

  @override
  String mangoModelUnsure(int percent, int threshold) {
    return 'โมเดลไม่แน่ใจ จึงไม่ฟันธง (ความมั่นใจสูงสุด $percent% ต่ำกว่าเกณฑ์ $threshold%)';
  }

  @override
  String get mangoModelUnripeHelp =>
      'ผิวส่วนใหญ่ยังดูดิบ เนื้อมักแข็งและเปรี้ยว';

  @override
  String get mangoModelNearlyRipeHelp =>
      'เริ่มสุกแล้ว ลองกดเบา ๆ ถ้ายังแข็งอยู่อาจรออีกสักหน่อย';

  @override
  String get mangoModelRipeHelp =>
      'อยู่ในช่วงที่น่ากิน เมื่อกดเบา ๆ ควรนิ่มเล็กน้อย และมีกลิ่นหอมที่ขั้ว';

  @override
  String get mangoModelOverripeHelp =>
      'สุกมากแล้ว เนื้ออาจนิ่มเละ ควรรีบกินหรือตรวจดูเนื้อด้านในก่อน';

  @override
  String get mangoModelRottenHelp =>
      'อาจมีส่วนที่เน่า ให้ตรวจกลิ่น รอยช้ำ เชื้อรา และเนื้อด้านในด้วยตัวเอง';

  @override
  String get mangoModelNoMangoHelp =>
      'ถ่ายให้เห็นผลมะม่วงชัด ๆ เกือบเต็มภาพ หรือแตะที่ตัวมะม่วงในภาพ';

  @override
  String get mangoModelUnsureHelp =>
      'ลองถ่ายใหม่ในที่แสงสว่างพอ ให้เห็นผิวมะม่วงชัด ๆ';

  @override
  String get mangoModelAgree => 'ตรงกับผลวิเคราะห์สีด้านบน';

  @override
  String get mangoModelDisagree =>
      'ไม่ตรงกับผลวิเคราะห์สีด้านบน ให้ตรวจด้วยการกด ดมกลิ่น และดูเนื้อประกอบ';

  @override
  String get mangoModelNote =>
      'เป็นการประเมินเบื้องต้นจากโมเดลที่เทรนจากภาพจำนวนจำกัด ใช้ประกอบการตัดสินใจเท่านั้น ผลเรื่องเน่าไม่ควรใช้ตัดสินความปลอดภัยของอาหารเพียงอย่างเดียว';

  @override
  String get settingsMangoModel => 'ประเมินความสุกมะม่วงด้วย AI';

  @override
  String get settingsMangoModelHint =>
      'แสดงความเห็นเสริมจากโมเดล AI ในเครื่องบนหน้าผลมะม่วง ไม่ส่งภาพออกนอกเครื่อง';

  @override
  String get meatModelTitle => 'ระดับความสดของเนื้อ (ประเมินเบื้องต้น ทดลอง)';

  @override
  String get meatModelBeef => 'เนื้อวัว';

  @override
  String get meatModelChickenPork => 'เนื้อหมู/ไก่';

  @override
  String get meatModelLoading => 'กำลังโหลดโมเดล…';

  @override
  String get meatModelUnavailable => 'โหลดโมเดล AI ในเครื่องนี้ไม่ได้';

  @override
  String get meatModelFresh =>
      'ประเมินเบื้องต้น: ดูเหมือนเนื้อดิบที่ยังไม่เห็นลักษณะเน่า';

  @override
  String get meatModelStartingToSpoil => 'ประเมินเบื้องต้น: อาจเริ่มเน่า';

  @override
  String get meatModelSpoiled => 'ประเมินเบื้องต้น: อาจเน่าแล้ว';

  @override
  String get meatModelUncertain => 'ไม่แน่ใจ: ไม่เห็นเนื้อสัตว์ชัดเจนในภาพ';

  @override
  String meatModelLowConfidence(int percent, int threshold) {
    return 'ไม่แน่ใจ: ความมั่นใจสูงสุด $percent% ต่ำกว่าเกณฑ์ $threshold% จึงไม่ฟันธง';
  }

  @override
  String get meatModelFreshHelp =>
      'ภาพอย่างเดียวบอกได้ไม่หมด ยังต้องดมกลิ่น ดูเมือก วันหมดอายุ และการเก็บรักษาด้วยตัวเอง';

  @override
  String get meatModelStartingToSpoilHelp =>
      'อาจเริ่มมีกลิ่นหรือเมือก ให้ดมกลิ่นและสัมผัสด้วยตัวเอง ถ้าสงสัยควรทิ้ง';

  @override
  String get meatModelSpoiledHelp =>
      'ให้ตรวจกลิ่น เมือก และสีด้วยตัวเอง ถ้ามีกลิ่นเหม็นหรือเป็นเมือก ควรทิ้ง';

  @override
  String get meatModelUncertainHelp =>
      'ถ่ายให้เห็นเนื้อชัด ๆ เกือบเต็มภาพ หรือแตะที่ตัวเนื้อในภาพ และเลือกชนิดเนื้อให้ตรง';

  @override
  String get meatModelLowConfidenceHelp =>
      'ลองถ่ายใหม่ในที่แสงสว่างพอ ให้เห็นผิวเนื้อชัด ๆ และเลือกชนิดเนื้อให้ตรง';

  @override
  String get meatLevelFresh => 'ดิบ (สด)';

  @override
  String get meatLevelStartingToSpoil => 'เริ่มเน่า';

  @override
  String get meatLevelSpoiled => 'เน่า';

  @override
  String get meatLevelUncertain => 'ไม่แน่ใจ';

  @override
  String get meatTrackTitle => 'ระดับความสด (ไม่ใช่ความสุกจากการปรุง)';

  @override
  String get meatNoLevel => 'ไม่มีผลประเมินระดับ';

  @override
  String get meatNoLevelOff =>
      'การประเมินระดับความสดด้วย AI ปิดอยู่ เปิดได้ที่ ตั้งค่า > ฟีเจอร์ทดลอง';

  @override
  String get meatNoLevelHelp =>
      'ให้ตรวจเนื้อด้วยรายการด้านล่าง และดูสีที่วัดได้ประกอบ';

  @override
  String meatSpokenLevel(String food, String level, int percent) {
    return '$food ระดับความสด $level ความมั่นใจ $percent%';
  }

  @override
  String meatSpokenUncertain(String food) {
    return '$food ไม่แน่ใจระดับความสด';
  }

  @override
  String get meatSpokenChecks =>
      'ลองดมกลิ่น จับเนื้อดู เช็กวันหมดอายุ และดูว่าเก็บในตู้เย็นตลอดหรือเปล่า';

  @override
  String get meatModelCaution => 'ควรระวัง';

  @override
  String get meatModelLowConfidenceBadge => 'ความมั่นใจต่ำ';

  @override
  String get meatModelNote =>
      'เป็นการประเมินเบื้องต้นจากโมเดลที่เทรนจากภาพจำนวนจำกัด ไม่สามารถยืนยันได้ว่าอาหารปลอดภัย ให้ตรวจกลิ่น สัมผัส และวันหมดอายุด้วยตัวเองเสมอ';

  @override
  String get settingsMeatModel => 'ประเมินความสดเนื้อสัตว์ด้วย AI';

  @override
  String get settingsMeatModelHint =>
      'แสดงระดับความสดเบื้องต้นจากโมเดล AI ในเครื่อง บนหน้าผลเนื้อหมู/ไก่ และเนื้อวัว ไม่ส่งภาพออกนอกเครื่อง';

  @override
  String get bananaModelTitle => 'ประเมินความสุกกล้วยเบื้องต้น (ทดลอง)';

  @override
  String get bananaModelLoading => 'กำลังโหลดโมเดล…';

  @override
  String get bananaModelUnavailable =>
      'ใช้โมเดล AI ในเครื่องนี้ไม่ได้ ผลด้านบนมาจากการวิเคราะห์สีตามปกติ';

  @override
  String get bananaModelUnripe => 'ประเมินเบื้องต้น: กล้วยเขียว ยังดิบ';

  @override
  String get bananaModelRipe => 'ประเมินเบื้องต้น: กล้วยเหลือง สุก';

  @override
  String get bananaModelOverripe =>
      'ประเมินเบื้องต้น: กล้วยเหลืองปนน้ำตาล สุกงอม';

  @override
  String get bananaModelRotten =>
      'ประเมินเบื้องต้น: กล้วยน้ำตาลเข้มถึงดำ อาจเน่าแล้ว';

  @override
  String get bananaModelUncertain => 'ไม่แน่ใจ: ไม่เห็นกล้วยชัดเจนในภาพ';

  @override
  String get bananaModelUncertainShort => 'ไม่แน่ใจ';

  @override
  String bananaModelLowConfidence(int percent, int threshold) {
    return 'ไม่แน่ใจ: ความมั่นใจสูงสุด $percent% ต่ำกว่าเกณฑ์ $threshold% จึงไม่ฟันธง';
  }

  @override
  String get bananaModelUnripeHelp =>
      'เปลือกยังเขียว เนื้อมักแข็งและฝาด อาจรออีกสักหน่อย';

  @override
  String get bananaModelRipeHelp => 'เปลือกส่วนใหญ่เหลือง เนื้อมักนิ่มและหวาน';

  @override
  String get bananaModelOverripeHelp =>
      'เปลือกเริ่มมีจุดหรือปื้นน้ำตาล เนื้อนิ่มมากและหวานจัด ควรดูเนื้อด้านในก่อน';

  @override
  String get bananaModelRottenHelp =>
      'อาจมีส่วนที่เน่า ให้ตรวจกลิ่น เชื้อรา น้ำเยิ้ม และเนื้อด้านในด้วยตัวเอง ถ้าสงสัยควรทิ้ง';

  @override
  String get bananaModelUncertainHelp =>
      'ถ่ายให้เห็นผลกล้วยชัด ๆ เกือบเต็มภาพ หรือแตะที่ตัวกล้วยในภาพ';

  @override
  String get bananaModelLowConfidenceHelp =>
      'ลองถ่ายใหม่ในที่แสงสว่างพอ ให้เห็นเปลือกกล้วยชัด ๆ';

  @override
  String get bananaModelCaution => 'ควรระวัง';

  @override
  String get bananaModelLowConfidenceBadge => 'ความมั่นใจต่ำ';

  @override
  String get bananaModelNote =>
      'เป็นการประเมินเบื้องต้นจากโมเดลที่เทรนจากภาพจำนวนจำกัด ไม่สามารถยืนยันได้ว่าอาหารปลอดภัย ให้ดูเปลือก เนื้อด้านใน และกลิ่นด้วยตัวเองเสมอ';

  @override
  String get settingsBananaModel => 'ประเมินความสุกกล้วยด้วย AI';

  @override
  String get settingsBananaModelHint =>
      'ใช้ผลจากโมเดล AI ในเครื่องเป็นผลหลักของหน้าผลกล้วย ปิดแล้วใช้การวิเคราะห์สีแบบเดิม ไม่ส่งภาพออกนอกเครื่อง';

  @override
  String foodSpokenUnripe(String food) {
    return '$foodลูกนี้ยังไม่สุกเลย รออีกหน่อยนะ';
  }

  @override
  String foodSpokenRipening(String food) {
    return '$foodลูกนี้กำลังจะสุกแล้ว อีกนิดเดียว';
  }

  @override
  String foodSpokenRipe(String food) {
    return '$foodลูกนี้สุกกำลังดีเลย';
  }

  @override
  String foodSpokenOverripe(String food) {
    return '$foodลูกนี้น่าจะเน่าแล้วนะ ลองดมและดูเนื้อข้างในก่อน';
  }

  @override
  String foodSpokenUnknown(String food) {
    return 'ยังดูไม่ออกเลยว่า$foodสุกแค่ไหน ลองถ่ายใหม่ในที่สว่าง ๆ นะ';
  }

  @override
  String get settingsVoice => 'เสียงพูด';

  @override
  String get settingsVoiceAuto => 'เลือกให้อัตโนมัติ';

  @override
  String settingsVoiceNumber(int number) {
    return 'เสียงที่ $number';
  }

  @override
  String settingsVoiceOnline(int number) {
    return 'เสียงที่ $number (ใช้เน็ต)';
  }

  @override
  String get settingsVoiceOnlineNote =>
      'เสียงที่ใช้เน็ตมักเหมือนคนกว่า แต่ข้อความที่อ่านจะถูกส่งไปที่ผู้ให้บริการเสียงของเครื่อง เช่น Google';

  @override
  String get settingsSpeechPitch => 'โทนเสียง';

  @override
  String get settingsSpeechPitchLow => 'ทุ้ม';

  @override
  String get settingsSpeechPitchHigh => 'แหลม';

  @override
  String get profileSampleTitle => 'สีในแอปจะเป็นแบบนี้';

  @override
  String get profileTryGame => 'ไม่แน่ใจ ลองเล่นเกมหาตัวเลข';

  @override
  String get dashboardGreeting => 'วันนี้ให้ช่วยดูอะไรดี';

  @override
  String get dashboardBackAgain =>
      'นี่คือหน้าหลักแล้ว กดย้อนอีกครั้งเพื่อออกจากแอป';

  @override
  String get captureGridOn => 'เส้นตาราง: เปิด';

  @override
  String get captureGridOff => 'เส้นตาราง: ปิด';

  @override
  String captureZoomTo(String value) {
    return 'ซูม $value เท่า';
  }

  @override
  String get captureZoomSliderShow => 'ปรับซูมละเอียด';

  @override
  String get captureSampleSizeButton => 'ขนาดกรอบวัดสี';

  @override
  String get liveColorOn => 'สีสด: เปิด';

  @override
  String get liveColorOff => 'สีสด: ปิด';

  @override
  String get screenChat => 'คุยกับน้องหมึก';

  @override
  String get subtitleChat => 'คุยเล่น ถามวิธีใช้แอป';

  @override
  String get chatNote =>
      'น้องหมึกตอบจากในเครื่อง ไม่ใช้เน็ตและไม่เก็บบทสนทนา คุยได้เฉพาะเรื่องที่เตรียมไว้';

  @override
  String get chatInputHint => 'พิมพ์คุยกับน้องหมึก';

  @override
  String get chatSend => 'ส่ง';

  @override
  String get chatMic => 'พูดแทนการพิมพ์';

  @override
  String get chatMicStop => 'หยุดฟัง';

  @override
  String get chatSpeak => 'ฟังข้อความนี้';

  @override
  String chatYou(String text) {
    return 'คุณ: $text';
  }

  @override
  String chatInky(String text) {
    return 'น้องหมึก: $text';
  }

  @override
  String chatOpenFeature(String feature) {
    return 'เปิด$feature';
  }

  @override
  String get chatChipHelp => 'ทำอะไรได้บ้าง';

  @override
  String get chatChipColor => 'ช่วยดูสีหน่อย';

  @override
  String get chatChipFact => 'เล่าเกร็ดเรื่องสี';

  @override
  String get chatChipJoke => 'เล่ามุกหน่อย';

  @override
  String get chatWelcome =>
      'สวัสดี เราน้องหมึกหนวด 7 สี คุยเล่นกันได้ หรือถามได้เลยว่าแอปทำอะไรได้บ้าง';

  @override
  String get chatGreeting1 => 'สวัสดี ดีใจที่ได้เจอ วันนี้อยากดูสีอะไรดี';

  @override
  String get chatGreeting2 => 'หวัดดี โบกหนวดให้ครบทุกเส้นเลย';

  @override
  String get chatHowAreYou =>
      'สบายดีมาก หนวดพลิ้วทุกเส้น แล้วคุณล่ะ เป็นยังไงบ้าง';

  @override
  String get chatWhoAreYou =>
      'เราชื่อน้องหมึก เป็นผู้ช่วยในแอป ColorSense ถนัดเรื่องสีเป็นพิเศษ เพราะมีหนวดตั้ง 7 สี';

  @override
  String get chatAreYouAi =>
      'เราเป็นตัวการ์ตูนในแอป ไม่ใช่คนจริงนะ ตอบได้เฉพาะเรื่องที่เตรียมไว้ ถ้าตอบไม่ตรงก็ขอโทษด้วย';

  @override
  String get chatCapabilities =>
      'ช่วยได้หลายอย่างเลย ดูว่าของชิ้นนี้สีอะไร ดูผลไม้สุกหรือยัง จับคู่สีเสื้อผ้า ช่วยดูไฟจราจร และเก็บสีที่ชอบไว้ดูทีหลัง อยากรู้เรื่องไหนพิมพ์ถามได้เลย';

  @override
  String get chatThanks => 'ยินดีมาก มีอะไรให้ช่วยอีกเรียกได้เสมอนะ';

  @override
  String get chatBye => 'บ๊ายบาย ไว้มาคุยกันใหม่นะ';

  @override
  String get chatJoke1 =>
      'ทำไมปลาหมึกถึงไม่เคยเหงา เพราะมีหนวดไว้กอดตัวเองตั้งหลายเส้น';

  @override
  String get chatJoke2 => 'สีอะไรขี้หนาวที่สุด สีฟ้า เพราะเป็นโทนเย็น';

  @override
  String get chatJoke3 => 'หมึกอย่างเราเขียนหนังสือเก่งนะ เพราะพกหมึกมาเอง';

  @override
  String get chatFact1 =>
      'รู้ไหม ปลาหมึกหลายชนิดเปลี่ยนสีตัวเองได้ แต่เชื่อกันว่าส่วนใหญ่มองเห็นสีไม่เหมือนคน';

  @override
  String get chatFact2 =>
      'สีเหลืองสว่างมากเมื่อเทียบกับสีอื่น เลยเห็นได้ชัดบนพื้นดำ ป้ายเตือนถึงชอบใช้คู่นี้';

  @override
  String get chatFact3 =>
      'สีเดียวกันอาจดูต่างกันเมื่อแสงเปลี่ยน ถ้าอยากรู้สีให้ชัวร์ ลองดูใต้แสงธรรมชาตินะ';

  @override
  String get chatFavoriteColor =>
      'เลือกยากจัง ชอบทั้ง 7 สีบนหนวดเลย แต่หัวเราสีม่วง เลยแอบลำเอียงนิดนึง';

  @override
  String get chatColorVision =>
      'ในตาเรามีเซลล์รับสีอยู่หลายแบบ แต่ละคนทำงานไม่เท่ากัน เลยเห็นสีต่างกันได้ ส่วนใหญ่เป็นมาแต่เกิด ถ้าอยากรู้ของตัวเองให้แน่ชัด จักษุแพทย์ช่วยตรวจได้';

  @override
  String get chatBored =>
      'งั้นมาเล่นกัน ลองหาของรอบตัวให้ครบ 7 สีเหมือนหนวดเรา แล้วส่องกล้องเช็กทีละชิ้นเลย';

  @override
  String get chatSad =>
      'วันนี้หนักหน่อยเนอะ พักสักแป๊บ ดื่มน้ำ หายใจลึก ๆ ถ้ามีคนที่ไว้ใจ ลองเล่าให้เขาฟังดูนะ';

  @override
  String get chatPraise => 'เขินเลย หนวดเป็นสีชมพูหมดแล้ว ขอบคุณนะ';

  @override
  String get chatHungry =>
      'ลองดูผลไม้ในบ้านไหม ส่องกล้องดูได้ว่าลูกไหนน่าจะสุกแล้ว แต่ก่อนกินดมกลิ่นและดูเนื้อข้างในด้วยนะ ดูจากรูปบอกไม่ได้ว่าปลอดภัย';

  @override
  String get chatPrivacy =>
      'ปกติแอปดูสีในเครื่องนี้เลย รูปไม่ถูกส่งออกไปไหน จะส่งก็ต่อเมื่อคุณเลือกโหมด AI ออนไลน์และกดอนุญาตเอง';

  @override
  String get chatOffline =>
      'ไม่มีเน็ตก็ดูสีได้ตามปกติ คุยกับเราก็ได้ด้วย มีแค่การสั่งด้วยเสียงที่บางเครื่องต้องใช้เน็ต';

  @override
  String get chatCrisis =>
      'เราเป็นห่วงคุณมากนะ เรื่องนี้เราช่วยเองไม่ได้ แต่มีคนที่ช่วยได้จริง ๆ ในไทยโทรสายด่วนสุขภาพจิต 1323 ได้ฟรีตลอด 24 ชั่วโมง ถ้าอันตรายตอนนี้โทร 1669 หรือไปหาคนที่ไว้ใจทันที';

  @override
  String get chatFallback1 =>
      'อันนี้ยังไม่เข้าใจเลย ลองถามเรื่องสี หรือถามว่าแอปทำอะไรได้บ้างนะ';

  @override
  String get chatFallback2 => 'เกินหนวดเราไปนิด ลองแตะหัวข้อด้านล่างดูไหม';

  @override
  String get chatGuideAnalyze =>
      'ส่องกล้องไปที่ของที่อยากรู้ แอปจะบอกชื่อสีให้เลย ถ่ายรูปไว้ หรือเลือกรูปจากเครื่องก็ได้ แล้วแตะตรงจุดที่สงสัย';

  @override
  String get chatGuideFood =>
      'เลือกชนิดอาหารก่อน แล้วถ่ายให้เห็นผิวชัด ๆ แอปจะช่วยเดาว่าสุกหรือยัง แต่ดูจากรูปบอกไม่ได้ว่ากินได้ปลอดภัย ต้องดมและดูเองด้วยนะ';

  @override
  String get chatGuideFashion =>
      'ถ่ายเสื้อผ้าสักตัว แล้วแอปจะแนะนำสีที่ใส่คู่กันแล้วเข้ากัน';

  @override
  String get chatGuideTraffic =>
      'เล็งไปที่ดวงไฟ แอปจะช่วยบอกว่าไฟสีอะไร ใช้เป็นตัวช่วยเท่านั้นนะ ก่อนข้ามถนนหรือออกรถ ต้องมองไฟจริงและรอบตัวทุกครั้ง';

  @override
  String get chatGuideHistory =>
      'สีและผลที่กดบันทึกไว้อยู่ตรงนี้ทั้งหมด ค้นหาหรือลบทีละอันก็ได้';

  @override
  String get chatGuideSettings =>
      'ปรับภาษา ขนาดตัวอักษร เสียงพูด และเรื่องความเป็นส่วนตัวได้ที่นี่';

  @override
  String get chatGuideVision =>
      'เลือกชุดสีที่ดูสบายตาสำหรับคุณ แตะแล้วทั้งแอปเปลี่ยนให้ทันที';

  @override
  String get chatGuideScreening =>
      'เป็นเกมหาตัวเลขสั้น ๆ ช่วยแนะนำชุดสีที่น่าจะเหมาะ ใช้คัดกรองเบื้องต้นเท่านั้น ไม่ใช่การวินิจฉัยทางการแพทย์นะ';

  @override
  String chatGuideOther(String feature) {
    return 'เรื่องนี้ดูได้ที่หน้า$featureเลย';
  }

  @override
  String get screenLibrary => 'ห้องสมุดสี';

  @override
  String get subtitleLibrary => 'เรียนรู้สัญลักษณ์ ColorSym';

  @override
  String get chatGuideLibrary =>
      'ในห้องสมุดมีหนังสือสั้น ๆ สอนอ่านสัญลักษณ์สี ColorSym จำแค่ 3 ตัวก่อน ที่เหลือก็ผสมเอา มีเกมให้ลองทายด้วยนะ';

  @override
  String get libraryWelcome =>
      'นั่งสบาย ๆ แล้วหยิบเล่มที่อยากอ่านได้เลย แต่ละเล่มสั้นนิดเดียว';

  @override
  String libraryBookNumber(int number) {
    return 'เล่ม $number';
  }

  @override
  String get libraryBookIntro => 'ColorSym คืออะไร';

  @override
  String get libraryBookBasics => 'สัญลักษณ์พื้นฐาน';

  @override
  String get libraryBookMixing => 'ผสมสัญลักษณ์';

  @override
  String get libraryBookSymbols => 'สมุดรวมสัญลักษณ์';

  @override
  String get libraryBookQuiz => 'เกมทายสีผสม';

  @override
  String get libraryRead => 'อ่านให้ฟัง';

  @override
  String get libraryStopReading => 'หยุดอ่าน';

  @override
  String libraryNextBook(String title) {
    return 'เล่มต่อไป: $title';
  }

  @override
  String get libraryIntroWhat =>
      'ColorSym คือสัญลักษณ์แทนสี แต่ละสีมีรูปของตัวเอง แค่จำรูปได้ก็รู้ว่าเป็นสีอะไร โดยไม่ต้องแยกสีด้วยตา';

  @override
  String get libraryIntroWhyTitle => 'ช่วยอะไรได้บ้าง';

  @override
  String get libraryIntroWhy =>
      'บางสีดูคล้ายกันมากสำหรับคนที่มองเห็นสีต่างจากคนส่วนใหญ่ เช่น แดงกับเขียว พอมีสัญลักษณ์กำกับ ก็แยกออกได้ทันที';

  @override
  String get libraryIntroAppTitle => 'เจอได้ที่ไหนในแอปนี้';

  @override
  String get libraryIntroApp =>
      'ทุกครั้งที่แอปบอกชื่อสี จะมีสัญลักษณ์อยู่ข้างหน้าเสมอ แบบนี้';

  @override
  String get libraryCreditTitle => 'ใครเป็นคนสร้าง';

  @override
  String get libraryBasicsLead =>
      'จำแค่ 3 รูปนี้ก่อน เพราะสีอื่นเอารูปพวกนี้มาผสมกัน';

  @override
  String get libraryNeutralTitle => 'ขาวกับดำ';

  @override
  String get libraryNeutralLead => 'สองสีนี้มีรูปวงกลมใหญ่เป็นของตัวเอง';

  @override
  String get libraryMixingLead =>
      'ผสมสีไหน ก็เอารูปของสีนั้นมารวมกัน เช่น แดงเป็นจุด เหลืองเป็นเส้น ส้มจึงมีทั้งจุดและเส้น';

  @override
  String libraryMixSpoken(String parts, String result) {
    return '$parts ได้ $result';
  }

  @override
  String get librarySymbolsLead =>
      'ครบทั้ง 11 สัญลักษณ์ สีอ่อนกับสีเข้มของสีเดียวกันใช้รูปเดียวกัน ดูชื่อสีข้าง ๆ เพื่อรู้ว่าอ่อนหรือเข้ม';

  @override
  String get librarySameSymbol => 'สีอื่นที่ใช้รูปเดียวกัน';

  @override
  String get symShapeR => 'จุดกลมทึบหนึ่งจุด';

  @override
  String get symShapeY => 'เส้นแนวนอนหนึ่งเส้น';

  @override
  String get symShapeB => 'ปลายแหลมชี้ขึ้น เหมือนหลังคา';

  @override
  String get symShapeW => 'วงกลมใหญ่ ข้างในโปร่ง';

  @override
  String get symShapeK => 'วงกลมใหญ่ทึบ มีเส้นเฉียงพาด';

  @override
  String get symShapeO => 'จุดอยู่เหนือเส้น';

  @override
  String get symShapeG => 'หลังคาอยู่เหนือเส้น';

  @override
  String get symShapeV => 'หลังคาอยู่เหนือจุด';

  @override
  String get symShapeN => 'หลังคา จุด และเส้น ครบทั้งสามรูป';

  @override
  String get symShapeP => 'จุดอยู่ในวงกลมโปร่ง';

  @override
  String get symShapeA => 'วงกลมโปร่ง มีเส้นเฉียงพาด';

  @override
  String libraryQuizProgress(int number, int total) {
    return 'ข้อ $number จาก $total';
  }

  @override
  String get libraryQuizQuestion => 'ผสมกันแล้วได้สีอะไร';

  @override
  String get libraryQuizRight => 'ใช่เลย!';

  @override
  String get libraryQuizWrong => 'ยังไม่ใช่ ลองดูรูปที่เอามาผสมกันอีกที';

  @override
  String get libraryQuizNext => 'ข้อต่อไป';

  @override
  String get libraryQuizDone => 'จบเกมแล้ว เก่งมาก!';

  @override
  String libraryQuizScore(int right, int total) {
    return 'ตอบถูกตั้งแต่ครั้งแรก $right จาก $total ข้อ';
  }

  @override
  String get libraryQuizAgain => 'เล่นอีกรอบ';

  @override
  String get screenGame => 'โหมดเกม';

  @override
  String get subtitleGame => '3 มินิเกม เก็บเหรียญแลกของแต่ง';

  @override
  String get chatGuideGame =>
      'โหมดเกมมี 3 เกม คัดผลไม้ ขึ้นรถให้ถูกสาย และดูไฟจราจร เล่นจบได้เหรียญไปแลกธีมกับชุดแต่งตัวของเราด้วยนะ';

  @override
  String get gameEnterTitle => 'เข้าโหมดเกมไหม';

  @override
  String get gameEnterBody =>
      'จะเปิดเป็นหน้าเกมเต็มจอ อยากกลับเมื่อไหร่กดปุ่มออกจากเกมมุมขวาบนได้เลย';

  @override
  String get gameEnterConfirm => 'เข้าเล่นเลย';

  @override
  String get gameEnterCancel => 'ยังก่อน';

  @override
  String get gameExitButton => 'ออกจากเกม';

  @override
  String get gameExitTitle => 'ออกจากโหมดเกมไหม';

  @override
  String get gameExitBody =>
      'เหรียญและของที่แลกไว้ยังอยู่ครบ แต่รอบที่กำลังเล่นอยู่จะไม่ถูกบันทึก';

  @override
  String get gameExitConfirm => 'ออกจากเกม';

  @override
  String get gameExitCancel => 'เล่นต่อ';

  @override
  String get gameFailed => 'เปิดเกมไม่ได้ ลองออกแล้วเข้าใหม่อีกครั้งนะ';

  @override
  String get screenGuide => 'วิธีใช้';

  @override
  String get guideIntro => 'แตะหัวข้อที่อยากรู้ อ่านแป๊บเดียวจบ';

  @override
  String guideOpen(String feature) {
    return 'ไปที่$feature';
  }

  @override
  String get guideGroupStart => 'เริ่มใช้งาน';

  @override
  String get guideGroupHelpers => 'ตัวช่วยต่าง ๆ';

  @override
  String get guideGroupMore => 'ปรับแต่งและอื่น ๆ';

  @override
  String get guideAnalyzeTitle => 'ดูว่าเป็นสีอะไร';

  @override
  String get guideAnalyze1 => 'กดปุ่มกล้องตรงกลางแถบล่างของหน้าหลัก';

  @override
  String get guideAnalyze2 =>
      'เล็งวงกลมไปที่สี แล้วกดถ่าย หรือเลือกรูปจากเครื่อง';

  @override
  String get guideAnalyze3 => 'แตะจุดอื่นบนรูปได้ ถ้าอยากรู้สีตรงนั้น';

  @override
  String get guideCameraTitle => 'ปุ่มบนหน้ากล้อง';

  @override
  String get guideCameraLive => 'สีสด: บอกชื่อสีให้เลยโดยไม่ต้องถ่าย';

  @override
  String get guideCameraSize => 'ขนาดกรอบ: ของชิ้นเล็กใช้กรอบเล็ก';

  @override
  String get guideCameraTorch => 'ไฟฉาย: เปิดเมื่อที่มืด';

  @override
  String get guideCameraGrid => 'เส้นตาราง: ช่วยจัดภาพให้ตรง';

  @override
  String get guideResultTitle => 'อ่านหน้าผล';

  @override
  String get guideResult1 =>
      'ดูชื่อสี รูปที่อยู่หน้าชื่อคือสัญลักษณ์ ColorSym ของสีนั้น';

  @override
  String get guideResult2 => 'ถ้าความมั่นใจต่ำ ลองถ่ายใหม่ในที่สว่างขึ้น';

  @override
  String get guideResult3 => 'ปุ่มถ่ายใหม่ บันทึก และภาพอื่น อยู่แถบล่าง';

  @override
  String get guideFood1 => 'เลือกชนิดอาหารก่อน';

  @override
  String get guideFood2 => 'ถ่ายให้เห็นผิวชัด ๆ ในที่สว่าง';

  @override
  String get guideFashion1 => 'ถ่ายเสื้อผ้าหนึ่งชิ้น';

  @override
  String get guideFashion2 => 'ดูชุดสีที่แอปแนะนำว่าใส่ด้วยกันแล้วเข้ากัน';

  @override
  String get guideTraffic1 => 'เล็งกรอบไปที่ดวงไฟที่ติดอยู่ แล้วกดถ่าย';

  @override
  String get guideTraffic2 => 'แอปบอกสีไฟด้วยข้อความ รูปทรง และเสียง';

  @override
  String get guideHistory1 => 'กดบันทึกที่หน้าผล แล้วกลับมาดูได้ที่ประวัติ';

  @override
  String get guideHistory2 => 'ค้นหาด้วยชื่อสี หรือลบทีละรายการได้';

  @override
  String get guideSettingsTitle => 'ตั้งค่าให้เหมาะกับคุณ';

  @override
  String get guideSettings1 => 'กดตั้งค่าที่มุมขวาบนของหน้าหลัก';

  @override
  String get guideSettings2 => 'ปรับภาษา ขนาดตัวอักษร และโหมดสว่างหรือมืด';

  @override
  String get guideSettings3 =>
      'เลือกเสียงอ่านและความเร็ว หรือปิดการอ่านอัตโนมัติ';

  @override
  String get guideVision1 =>
      'เลือกชุดสีที่ดูแล้วสบายตา ทั้งแอปจะเปลี่ยนตามทันที';

  @override
  String get guideVision2 =>
      'ไม่แน่ใจว่าแบบไหน ลองเล่นเกมหาตัวเลขให้แอปช่วยแนะนำ';

  @override
  String get guideOrbTitle => 'น้องหมึกช่วยอะไรได้';

  @override
  String get guideOrb1 => 'แตะน้องหมึกเพื่อเปิดปุ่มลัด';

  @override
  String get guideOrb2 => 'กดค้างไว้เพื่อสั่งด้วยเสียง เช่น \"วิเคราะห์สี\"';

  @override
  String get guideOrb3 =>
      'ถ้าเกะกะ ลากไปวางที่อื่น หรือแตะแล้วกดซ่อนได้ เปิดคืนได้ในตั้งค่า';

  @override
  String get guideLearnTitle => 'ห้องสมุดและเกม';

  @override
  String get guideLearn1 => 'ห้องสมุดสีสอนอ่านสัญลักษณ์ ColorSym ทีละนิด';

  @override
  String get guideLearn2 => 'โหมดเกมมี 3 เกม เล่นเก็บเหรียญไปแลกของแต่งได้';

  @override
  String get guidePrivacyTitle => 'รูปและข้อมูลของคุณ';

  @override
  String get orbHide => 'ซ่อนน้องหมึก';

  @override
  String get orbHiddenNote => 'ซ่อนน้องหมึกแล้ว เปิดคืนได้ในตั้งค่า';

  @override
  String get orbShowAgain => 'เรียกกลับ';

  @override
  String get settingsSectionOrb => 'น้องหมึก';

  @override
  String get settingsOrbVisible => 'แสดงน้องหมึกบนหน้าจอ';

  @override
  String get settingsOrbVisibleHint =>
      'ปิดแล้วยังคุยได้ที่หัวข้อเรียนรู้ แต่จะสั่งด้วยเสียงไม่ได้';

  @override
  String get homeTabHelpers => 'ตัวช่วย';

  @override
  String get homeTabLearn => 'เรียนรู้';

  @override
  String get homeTabMine => 'ของฉัน';

  @override
  String get simTitle => 'จำลองมุมมองตาบอดสี';

  @override
  String get simHint =>
      'ภาพจากกล้องและรูปถ่ายจะแสดงคล้ายที่คนตาบอดสีเห็น ส่วนชื่อสีและค่าสียังวัดจากสีจริง ไม่ใช้กับหน้าไฟจราจร';

  @override
  String get simType => 'ประเภท';

  @override
  String get simSeverity => 'ความรุนแรง';

  @override
  String get simSeverityMild => 'น้อย';

  @override
  String get simSeverityFull => 'มากสุด';

  @override
  String simSeverityValue(int percent) {
    return '$percent%';
  }

  @override
  String get simPreview => 'ตัวอย่าง';

  @override
  String get simPreviewReal => 'สีจริง';

  @override
  String get simPreviewSimulated => 'แบบจำลอง';

  @override
  String get simNote =>
      'เป็นภาพจำลองโดยประมาณ แต่ละคนเห็นสีไม่เหมือนกัน และไม่ใช่การวินิจฉัยทางการแพทย์';

  @override
  String get simShortProtan => 'แยกสีแดงยาก';

  @override
  String get simShortDeutan => 'แยกสีเขียวยาก';

  @override
  String get simShortTritan => 'แยกสีน้ำเงินยาก';

  @override
  String get simShortMono => 'เห็นเป็นโทนเทา';

  @override
  String simBadge(String type, int percent) {
    return 'ภาพจำลอง: $type $percent%';
  }

  @override
  String simBadgeSemantics(String type, int percent) {
    return 'กำลังแสดงภาพจำลอง $type $percent เปอร์เซ็นต์ แตะเพื่อปิดและดูสีจริง';
  }

  @override
  String get homeLastColor => 'สีล่าสุดที่ดู';

  @override
  String get homeLastColorSaved => 'สีล่าสุดที่บันทึกไว้';

  @override
  String get homeLastColorEmpty =>
      'ยังไม่มีสีเลย กดปุ่มกล้องด้านล่างแล้วถ่ายดูสีได้เลย';

  @override
  String get homeLastColorSpeak => 'ฟังชื่อสี';

  @override
  String get homeShortcuts => 'ปุ่มลัด';

  @override
  String get homeShortcutsEditing => 'แตะปุ่มที่อยากเปลี่ยน';

  @override
  String get homeShortcutsEdit => 'เลือกเอง';

  @override
  String get homeShortcutsDone => 'เสร็จแล้ว';

  @override
  String get homeShortcutsTapToChange => 'แตะเพื่อเปลี่ยน';

  @override
  String homeShortcutsPick(int slot) {
    return 'เลือกฟีเจอร์ให้ปุ่มที่ $slot';
  }

  @override
  String homeShortcutsSwap(int slot) {
    return 'อยู่ที่ปุ่ม $slot แล้ว เลือกเพื่อสลับที่กัน';
  }

  @override
  String get guideAnalyze4 =>
      'กดปุ่มกล้องค้างไว้ เพื่อเลือกดูอย่างอื่น เช่น ผลไม้หรือเนื้อ';

  @override
  String get cameraMenuTitle => 'อยากดูอะไรดี';

  @override
  String get cameraMenuHint => 'เลือกประเภทที่จะดู';

  @override
  String get cameraMenuMango => 'มะม่วงสุกหรือยัง';

  @override
  String get cameraMenuBanana => 'กล้วยสุกหรือยัง';

  @override
  String get cameraMenuPork => 'ดูเนื้อหมู/ไก่';

  @override
  String get cameraMenuBeef => 'ดูเนื้อวัว';

  @override
  String get cameraMenuTraffic => 'ไฟจราจรสีอะไร';

  @override
  String get cameraHoldTip => 'กดค้างเพื่อเลือกประเภท';

  @override
  String get cameraHoldTipClose => 'ปิดคำแนะนำ';
}
