// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'ColorSense AI';

  @override
  String get themePreviewTitle => 'Theme preview (temporary)';

  @override
  String get visionProfileLabel => 'My colors';

  @override
  String get profileNormal => 'Standard colors';

  @override
  String get profileProtanopia => 'Red is hard to see (Protanopia)';

  @override
  String get profileDeuteranopia => 'Green is hard to see (Deuteranopia)';

  @override
  String get profileTritanopia => 'Blue is hard to see (Tritanopia)';

  @override
  String get profileMonochromacy => 'I see mostly grays (Monochromacy)';

  @override
  String get darkModeLabel => 'Dark mode';

  @override
  String get accentLabel => 'Accent color';

  @override
  String get accentBlue => 'Blue';

  @override
  String get accentTeal => 'Teal';

  @override
  String get accentPurple => 'Purple';

  @override
  String get sampleCardTitle => 'Sample card';

  @override
  String get samplePrimaryText => 'Primary text: easy to read on every theme.';

  @override
  String get sampleSecondaryText =>
      'Secondary text: for descriptions and hints.';

  @override
  String get sampleLinkText => 'Primary color text';

  @override
  String get buttonEnabled => 'Button';

  @override
  String get buttonDisabled => 'Disabled button';

  @override
  String get statusSectionTitle => 'Status';

  @override
  String get statusSuccess => 'Success';

  @override
  String get statusWarning => 'Warning';

  @override
  String get statusError => 'Error';

  @override
  String get tokensSectionTitle => 'Color tokens';

  @override
  String get languageLabel => 'Language';

  @override
  String get languageSystem => 'Device language';

  @override
  String get languageThai => 'ไทย';

  @override
  String get languageEnglish => 'English';

  @override
  String get fontScaleLabel => 'Text size';

  @override
  String get fontScaleNormal => 'Normal';

  @override
  String get fontScaleLarge => 'Large';

  @override
  String get fontScaleExtraLarge => 'Extra large';

  @override
  String get screenWelcome => 'Welcome & language';

  @override
  String get screenScreening => 'Find the number';

  @override
  String get screenVisionProfile => 'My colors';

  @override
  String get screenDashboard => 'Home';

  @override
  String get screenAnalyze => 'Analyze color';

  @override
  String get screenFood => 'Is it ripe?';

  @override
  String get screenFashion => 'Outfit color matching';

  @override
  String get screenTraffic => 'Traffic light helper';

  @override
  String get screenHistory => 'History';

  @override
  String get screenSettings => 'Settings';

  @override
  String get subtitleAnalyze => 'Point the camera and know the color';

  @override
  String get subtitleFood => 'See if fruit is ripe and how meat looks';

  @override
  String get subtitleFashion => 'Which colors look good together';

  @override
  String get subtitleTraffic => 'Tells you which light is on';

  @override
  String get subtitleHistory => 'Colors and results you saved';

  @override
  String get subtitleSettings => 'Language, text size, voice, privacy';

  @override
  String get dashboardMainMenu => 'Main menu';

  @override
  String get dashboardMoreMenu => 'App info and more';

  @override
  String dashboardCurrentProfile(String profile) {
    return 'Vision profile: $profile';
  }

  @override
  String get placeholderBody => 'This screen will be built in a later phase.';

  @override
  String get disclaimerScreening =>
      'This only helps you pick colors. It is a basic screening, not a medical diagnosis.';

  @override
  String get disclaimerFood =>
      'Results from a photo cannot confirm that food is safe. If in doubt, do not eat it.';

  @override
  String get disclaimerTraffic =>
      'Use this as an aid only. Always watch your surroundings and the real signals.';

  @override
  String get offlineFoodLimitation =>
      'AI assessment of meat needs the internet. Fruit works offline.';

  @override
  String get welcomeTagline =>
      'Know the colors around you, with words, symbols and sound';

  @override
  String get welcomeChooseLanguage => 'Choose your language';

  @override
  String get languageThaiFull => 'ภาษาไทย';

  @override
  String get next => 'Next';

  @override
  String get back => 'Back';

  @override
  String get welcomeScreeningTitle =>
      'Let\'s find the colors that feel best for you';

  @override
  String get welcomeScreeningBody =>
      'Everyone\'s eyes see color in their own way. Play a short find-the-number game and the app will suggest colors that may suit you, or just pick them yourself.';

  @override
  String get welcomeDoScreening => 'Let\'s play';

  @override
  String get welcomeSkipScreening => 'Not now, I\'ll pick my colors';

  @override
  String get onboardingToProfile => 'Next: choose a vision profile';

  @override
  String get onboardingFinish => 'Start using ColorSense AI';

  @override
  String get visionProfileIntro =>
      'Tap the one that fits you best. You can change it any time.';

  @override
  String get visionProfilePreviewDark => 'Preview dark mode';

  @override
  String get profileNormalDesc => 'I can tell most colors apart';

  @override
  String get profileProtanopiaDesc => 'Red looks dark, or a bit like green';

  @override
  String get profileDeuteranopiaDesc => 'Green and red look alike';

  @override
  String get profileTritanopiaDesc =>
      'Blue and green, or yellow and pink, look alike';

  @override
  String get profileMonochromacyDesc =>
      'I see very little color, or only white, gray and black';

  @override
  String get inUse => 'In use';

  @override
  String get swatchPrimary => 'Primary';

  @override
  String get swatchAccent => 'Accent';

  @override
  String get captureHint =>
      'Point the circle at the color you want, then take a photo.';

  @override
  String get captureCrosshair => 'Aiming circle in the center of the screen';

  @override
  String get captureTakePhoto => 'Take photo';

  @override
  String get captureGallery => 'Choose from gallery';

  @override
  String get captureTorchOn => 'Light: on';

  @override
  String get captureTorchOff => 'Light: off';

  @override
  String get captureZoom => 'Zoom';

  @override
  String captureZoomValue(String value) {
    return '${value}x';
  }

  @override
  String get cameraPermissionTitle => 'Camera access';

  @override
  String get cameraPermissionBody =>
      'ColorSense AI uses the camera to analyze and name the colors you point it at. Photos stay on your device unless you choose to share them. You can also pick a photo from your gallery instead.';

  @override
  String get cameraPermissionAllow => 'Allow camera';

  @override
  String get cameraPermissionDeniedBody =>
      'Camera access is turned off. To use the camera, open Settings and allow Camera for ColorSense AI. You can still pick photos from your gallery.';

  @override
  String get cameraPermissionOpenSettings => 'Open Settings';

  @override
  String get cameraPermissionRetry => 'Check again';

  @override
  String get cameraUnavailableTitle => 'Camera not available';

  @override
  String get cameraUnavailableBody =>
      'The camera could not be opened on this device. You can still pick photos from your gallery.';

  @override
  String get photoTitle => 'Choose a spot to measure';

  @override
  String get photoTapHint => 'Tap the photo to choose the spot to measure.';

  @override
  String get photoZoomIn => 'Zoom in';

  @override
  String get photoZoomOut => 'Zoom out';

  @override
  String get photoZoomReset => 'Reset zoom to show the whole photo';

  @override
  String get photoZoomHint =>
      'Pinch or double-tap to zoom in for a closer look. Drag to move around the photo.';

  @override
  String photoZoomValue(String value) {
    return '$value×';
  }

  @override
  String photoZoomLevel(String value) {
    return 'Zoom $value times';
  }

  @override
  String get photoMeasured => 'Measured color';

  @override
  String photoRgb(int r, int g, int b) {
    return 'RGB $r, $g, $b';
  }

  @override
  String get photoRetake => 'Retake';

  @override
  String get photoPickAnother => 'Gallery';

  @override
  String get photoProcessing => 'Opening photo…';

  @override
  String get photoDecodeError => 'This file could not be opened as a photo.';

  @override
  String resultNearName(String name) {
    return 'Close to $name';
  }

  @override
  String resultHex(String hex) {
    return 'HEX $hex';
  }

  @override
  String resultConfidenceHigh(int percent) {
    return 'High confidence ($percent%)';
  }

  @override
  String resultConfidenceMedium(int percent) {
    return 'Medium confidence ($percent%)';
  }

  @override
  String resultConfidenceLow(int percent) {
    return 'Low confidence ($percent%)';
  }

  @override
  String get resultLowHint =>
      'Lighting or material may shift the color. Try again in daylight or pick another spot.';

  @override
  String resultOffline(int ms) {
    return 'Analyzed on this device in $ms ms';
  }

  @override
  String get resultAlternativesTitle => 'Other close colors';

  @override
  String get screenAbout => 'About';

  @override
  String get subtitleAbout => 'Sources and credits';

  @override
  String get aboutIntro =>
      'ColorSense AI helps people with color vision deficiency identify colors with the phone camera. Color analysis runs on this device.';

  @override
  String get aboutColorSymTitle => 'ColorSym color symbols';

  @override
  String get aboutColorSymBody =>
      'Every color name in this app is shown with its ColorSym symbol. ColorSym is a free, open color-identification system created by Chris Eastridge and Luis Francisco (colorsym.com). The symbol shapes are unmodified. The app only matches the line color to the theme and enlarges them to make them easier to see.';

  @override
  String get aboutColorSymLicense =>
      'The symbols are licensed under CC BY-SA 4.0 (© 2026 ColorSym). You may share and adapt them with credit, and any adapted version must be shared under the same license.';

  @override
  String get aboutColorSymShadeNote =>
      'ColorSym has one symbol per base or combined color and no separate light or dark symbols, so light and dark shades of a color share one symbol. The color name shown beside it gives the shade.';

  @override
  String get aboutColorScienceTitle => 'Color science';

  @override
  String get aboutColorScienceBody =>
      'Color differences use the CIEDE2000 formula, checked against the test data of Sharma, Wu and Dalal (2005), Color Research & Application 30(1).';

  @override
  String get aboutNotMedical =>
      'This app helps identify colors. It is not a medical diagnosis.';

  @override
  String speakResult(String name, String level) {
    return 'This is $name. $level';
  }

  @override
  String speakResultNear(String name, String level) {
    return 'This looks close to $name. $level';
  }

  @override
  String get confidenceWordHigh => 'I\'m pretty sure.';

  @override
  String get confidenceWordMedium => 'I think so.';

  @override
  String get confidenceWordLow =>
      'But I\'m not too sure. Try again in better light.';

  @override
  String get resultSpeakAgain => 'Listen';

  @override
  String get ttsThaiMissingTitle => 'This device has no Thai voice yet';

  @override
  String get ttsThaiMissingAndroid =>
      'To install it: open Settings > System > Languages & input > Text-to-speech output, choose Speech Services by Google, open its settings > Install voice data, then download Thai. Menu names can differ by phone brand.';

  @override
  String get ttsThaiMissingIos =>
      'To install it: open Settings > Accessibility > Spoken Content > Voices, choose Thai, then download a voice.';

  @override
  String get ttsHelpDismiss => 'Dismiss';

  @override
  String get ttsEnglishMissingTitle => 'This device has no English voice yet';

  @override
  String get ttsEnglishMissingAndroid =>
      'To install it: open Settings > System > Languages & input > Text-to-speech output, choose Speech Services by Google, open its settings > Install voice data, then download English (United States). Menu names can differ by phone brand.';

  @override
  String get ttsEnglishMissingIos =>
      'To install it: open Settings > Accessibility > Spoken Content > Voices, choose English, then download a voice.';

  @override
  String get ttsNoEngineTitle => 'This device has no text-to-speech app';

  @override
  String get ttsNoEngineAndroid =>
      'Install Speech Services by Google from the Play Store, then open Settings > System > Languages & input > Text-to-speech output and pick it as the preferred engine. Emulators such as BlueStacks usually do not include one.';

  @override
  String get ttsFailedTitle => 'Nothing was heard';

  @override
  String get ttsFailedBody =>
      'Check that media volume is turned up and the device is not muted, then try Test voice in Settings again. On an emulator such as BlueStacks, also check that the emulator itself is not muted and uses the right speaker on your computer.';

  @override
  String get voiceCommandButton => 'Voice command';

  @override
  String get voiceListening => 'I\'m listening, go ahead';

  @override
  String voiceHeard(String text) {
    return 'Heard: “$text”';
  }

  @override
  String get voiceNotUnderstood =>
      'Oops, I didn\'t catch that. Try saying it again.';

  @override
  String get voiceAvailableCommands => 'Commands you can say';

  @override
  String get voiceNoSpeech => 'I didn\'t hear anything. Try again.';

  @override
  String get voiceUnavailable =>
      'Voice commands are not available. Check microphone permission and speech recognition in your phone settings.';

  @override
  String get voiceTryAgain => 'Try again';

  @override
  String get voiceOnlineNote =>
      'Some phones recognize Thai speech only when online.';

  @override
  String get orbListening => 'I\'m listening… go ahead (tap me to stop)';

  @override
  String orbHeardNotUnderstood(String text, String examples) {
    return 'I heard “$text” but I\'m not sure what to do. Try something like: $examples';
  }

  @override
  String get orbVoiceNoSpeech =>
      'I didn\'t hear anything. Hold me, wait for “Listening…”, then speak close to the mic.';

  @override
  String get orbVoiceNoService =>
      'This phone can\'t listen to speech yet. Install or turn on the Google app (Speech Recognition and Synthesis by Google), then try again.';

  @override
  String get orbVoiceNoPermission =>
      'I can\'t use the microphone yet. Allow the microphone for ColorSense AI in your phone settings.';

  @override
  String get orbVoiceNetwork =>
      'This phone needs the internet to understand speech. Check your connection, or download the language for offline use, then try again.';

  @override
  String get orbVoiceLanguageMissing =>
      'This phone\'s speech recognition doesn\'t support the app language yet. Add the language under Settings > System > Languages (or Google app > Voice), then try again.';

  @override
  String orbVoiceFallback(String locale) {
    return 'This phone has no Thai speech recognition, so it listened in $locale. To speak Thai, add Thai under Settings > System > Languages > Speech recognition.';
  }

  @override
  String get settingsAutoSpeak => 'Read results aloud automatically';

  @override
  String get settingsSpeechRate => 'Speech rate';

  @override
  String get resultSave => 'Save';

  @override
  String get resultSaved => 'Saved';

  @override
  String get lightTitle => 'What is the light like now?';

  @override
  String lightButton(String name) {
    return 'Light: $name';
  }

  @override
  String lightButtonSemantics(String name) {
    return 'Current light: $name. Tap to change.';
  }

  @override
  String get lightNormal => 'Normal';

  @override
  String get lightNormalHint => 'Use the colors as the camera sees them';

  @override
  String get lightSun => 'Sun';

  @override
  String get lightSunHint => 'Outdoors in direct sunlight';

  @override
  String get lightShade => 'Shade';

  @override
  String get lightShadeHint => 'Under a tree or roof, or a cloudy day';

  @override
  String get lightWarmBulb => 'Orange bulb';

  @override
  String get lightWarmBulbHint =>
      'Orange-looking lights at home or in restaurants';

  @override
  String get lightWhiteBulb => 'White bulb';

  @override
  String get lightWhiteBulbHint =>
      'Classroom, office or convenience store lights';

  @override
  String get whiteRefStart => 'Compare with white in the photo (more accurate)';

  @override
  String get whiteRefHint =>
      'Use this when the photo has something you know is white, such as paper.';

  @override
  String get whiteRefPick => 'Tap something white in the photo, such as paper.';

  @override
  String get whiteRefCancel => 'Cancel';

  @override
  String get whiteRefClear => 'Stop comparing with white';

  @override
  String get whiteRefApplied =>
      'The color name allows for the lighting. HEX and RGB are the real values from the photo.';

  @override
  String get whiteRefRejected =>
      'This spot is too dark or too colorful. Try another white spot.';

  @override
  String get resultSaveImage => 'Also save the photo';

  @override
  String get resultSaveImageHint => 'The photo stays on this device only.';

  @override
  String get resultSaveError => 'Could not save. Please try again.';

  @override
  String get historySearchHint => 'Search by color name or type';

  @override
  String get historyFilterAll => 'All';

  @override
  String get historyEmpty =>
      'No history yet. Tap Save on a result to keep it here.';

  @override
  String get historyNoMatch => 'Nothing matches your search.';

  @override
  String get historyDeleteAll => 'Delete all';

  @override
  String get historyDeleteAllTitle => 'Delete all history?';

  @override
  String get historyDeleteAllBody =>
      'All saved results and photos will be removed from this device. This cannot be undone.';

  @override
  String get historyDeleteOne => 'Delete this item';

  @override
  String get historyDeleteTitle => 'Delete this item?';

  @override
  String get historyDeleteBody =>
      'The result and its photo (if any) will be removed from this device. This cannot be undone.';

  @override
  String get historyDelete => 'Delete';

  @override
  String get historyCancel => 'Cancel';

  @override
  String get historyDeleted => 'Deleted';

  @override
  String get historyHasPhoto => 'Photo saved';

  @override
  String get historySwipeHint =>
      'Swipe left on an item, or use its delete button, to remove it.';

  @override
  String get screeningIntroTitle => 'Quick setup';

  @override
  String get screeningTipBrightness => 'Turn screen brightness up high';

  @override
  String get screeningTipFilter =>
      'Turn off Night Light / Night Shift, eye comfort mode and any system color filters';

  @override
  String get screeningTipDistance =>
      'Hold the phone about 40 cm from your eyes in good light';

  @override
  String get screeningTipGlasses => 'If you usually wear glasses, keep them on';

  @override
  String screeningTipAnswer(int count) {
    return 'There are $count pictures, each with one number. If you don\'t see one, just tap \"No number\". There are no wrong answers';
  }

  @override
  String get screeningAccuracyNote =>
      'These plates are generated by the app. Their accuracy has not been clinically validated, and colors differ between screens.';

  @override
  String get screeningStart => 'Start';

  @override
  String get screeningSkip => 'Skip and pick my colors';

  @override
  String screeningProgress(int current, int total) {
    return 'Picture $current of $total';
  }

  @override
  String get screeningQuestion => 'Which number do you see?';

  @override
  String get screeningCantSee => 'No number';

  @override
  String screeningPlateLabel(int current) {
    return 'Colored dot picture $current';
  }

  @override
  String screeningAnswerLabel(int digit) {
    return 'Answer $digit';
  }

  @override
  String get screeningResultTitle => 'Colors that may suit you';

  @override
  String screeningScore(int correct, int total) {
    return 'You read $correct of $total numbers';
  }

  @override
  String get screeningOutcomeNone =>
      'You told these colors apart easily. The standard colors should work well';

  @override
  String get screeningOutcomeRedGreen =>
      'Red and green may look close to each other for you. The app has colors that make them easier to tell apart';

  @override
  String get screeningOutcomeRedGreenUnclear =>
      'There are two color sets for red and green. Try both and keep the one that feels better.';

  @override
  String get screeningOutcomeBlueYellow =>
      'Blue and yellow may look close to each other for you. The app has colors that make them easier to tell apart';

  @override
  String get screeningOutcomeBroad =>
      'Several colors may look close to each other for you. The app can use brightness and shapes to help';

  @override
  String get screeningOutcomeInconclusive =>
      'No suggestion this time. Turn the brightness up, turn off color filters and play again.';

  @override
  String screeningSuggested(String profile) {
    return 'Suggested colors: $profile';
  }

  @override
  String get screeningSeeDoctor =>
      'To know more about your color vision, an eye doctor can do a full check';

  @override
  String get screeningUseProfile => 'Use these colors';

  @override
  String get screeningChooseSelf => 'I\'ll pick myself';

  @override
  String get screeningRetry => 'Play again';

  @override
  String screeningApplied(String profile) {
    return 'Switched to $profile';
  }

  @override
  String get settingsSectionLanguage => 'Language';

  @override
  String get settingsSectionDisplay => 'Display';

  @override
  String get settingsSectionSound => 'Sound';

  @override
  String get settingsSectionAi => 'AI analysis';

  @override
  String get settingsSectionPrivacy => 'Privacy';

  @override
  String get settingsSectionAbout => 'About';

  @override
  String get settingsThemeMode => 'Light or dark';

  @override
  String get themeModeLight => 'Light';

  @override
  String get themeModeDark => 'Dark';

  @override
  String get themeModeSystem => 'System';

  @override
  String get settingsProfileDetails => 'See descriptions and color samples';

  @override
  String get settingsGradientTheme => 'Experimental theme: Gradient';

  @override
  String get settingsGradientThemeHint =>
      'Rounded cards, with gradient buttons, tabs, sliders and charts that follow your vision profile. All text stays readable (contrast at least 4.5:1)';

  @override
  String get settingsGradientThemeActiveNote =>
      'While the experimental theme is on, its gradients follow your vision profile and the light/dark mode you chose, and this theme\'s accent replaces your chosen accent. Status colors stay the same as your vision profile\'s usual theme';

  @override
  String get settingsAccentNormalOnly =>
      'Accent color can be chosen with \"Standard colors\"';

  @override
  String get settingsSpeechRateSlow => 'Slow';

  @override
  String get settingsSpeechRateFast => 'Fast';

  @override
  String get settingsTestSpeech => 'Test voice';

  @override
  String get settingsTestSpeechSample =>
      'Hi, it\'s Inky! Does this voice sound nice? This is red. I\'m pretty sure.';

  @override
  String get aiModeOffline => 'Offline';

  @override
  String get aiModeOnline => 'Online';

  @override
  String get aiModeAuto => 'Automatic';

  @override
  String get aiModeOfflineHint =>
      'Analyzes on this device only. Photos never leave it.';

  @override
  String get aiModeOnlineHint =>
      'Sends photos to a server for analysis. Needs internet.';

  @override
  String get aiModeAutoHint =>
      'Uses online when internet is available, otherwise offline.';

  @override
  String get settingsCancel => 'Cancel';

  @override
  String get settingsMetrics => 'Collect usage metrics';

  @override
  String get settingsMetricsHint =>
      'Counts usage and processing time. Kept on this device only, no photos.';

  @override
  String get settingsPrivacyPolicy => 'Data policy';

  @override
  String get settingsDeleteHistory => 'Delete all history';

  @override
  String get settingsDeleteHistoryHint =>
      'Removes saved results and photos. Settings stay.';

  @override
  String get settingsHistoryDeleted => 'All history deleted';

  @override
  String get settingsWipeAll => 'Delete all data and start over';

  @override
  String get settingsWipeAllHint => 'Returns the app to a fresh install';

  @override
  String get wipeStep1Title => 'Delete all data?';

  @override
  String get wipeStep1Body =>
      'This removes history, saved photos, screening results, settings and all other app data on this device, then starts again from the welcome screen.';

  @override
  String get wipeStep1Continue => 'Continue';

  @override
  String get wipeStep2Title => 'Final confirmation';

  @override
  String get wipeStep2Body =>
      'Deleted data cannot be recovered. Delete everything?';

  @override
  String get wipeStep2Confirm => 'Delete everything';

  @override
  String get wipeFailed => 'Could not delete the data. Please try again.';

  @override
  String get screenPrivacy => 'Data policy';

  @override
  String get privacyIntro =>
      'ColorSense AI is designed to keep your data on your device.';

  @override
  String get privacyWhatTitle => 'What we store';

  @override
  String get privacyWhatBody =>
      '• Settings such as language, theme and text size\n• History you choose to save: color values, color names and times\n• Photos, only when \"Also save the photo\" is on\n• Color vision screening results\n• A random user ID created on the device, with no name, email or phone number\n• Usage metrics, only when turned on in Settings';

  @override
  String get privacyWhereTitle => 'Where it is stored';

  @override
  String get privacyWhereBody =>
      'Everything is kept in the app\'s own storage on this device: an SQLite database, key-value settings and the app\'s photo folder. The AI server token and a random device code for online mode go in the system\'s secure storage. Android automatic backup is turned off for this app. On iOS, app data may be included in your device backup (iCloud or computer) if you have it turned on.';

  @override
  String get privacySendTitle => 'When anything leaves the device';

  @override
  String get privacySendBody =>
      '• By default colors are analyzed on the device, and no photos or history are sent anywhere\n• Photos are sent out only if you choose the online or automatic AI mode and allow it on the consent screen: a reduced copy goes to the app\'s server on Cloudflare, which passes it to Anthropic\'s Claude for analysis. The app\'s server keeps neither photos nor results\n• The statistics CSV leaves the device only when you export it yourself\n• Voice commands use the phone\'s speech recognition (Google or Apple), which may process audio on that provider\'s servers\n• Spoken results use the phone\'s text-to-speech. If you pick an online voice in Settings, the text being read is sent to that voice\'s provider';

  @override
  String get privacyDeleteTitle => 'How to delete it';

  @override
  String get privacyDeleteBody =>
      '• Delete single items in History (swipe or tap delete). Their photos are deleted too\n• Settings > Delete all history\n• Settings > Delete all data and start over: removes everything above\n• Uninstall the app: the system removes all of its data';

  @override
  String get orbName => 'Inky, the CS Orb';

  @override
  String orbSemantics(String state) {
    return 'Inky, the CS Orb: $state';
  }

  @override
  String get orbHint =>
      'Tap to chat or open shortcuts. Long-press to give a voice command.';

  @override
  String get orbStateIdle => 'Ready to help';

  @override
  String get orbStateListening => 'Listening…';

  @override
  String get orbStateProcessing => 'Let me think…';

  @override
  String get orbStateSpeaking => 'Speaking…';

  @override
  String get orbStateOffline => 'Offline';

  @override
  String get orbStateError => 'A little problem';

  @override
  String get orbOfflineHint =>
      'No internet. Color analysis works on the device as usual, but voice commands may not work.';

  @override
  String get orbShortcutsTitle => 'What can I do for you?';

  @override
  String get orbShortcutAnalyze => 'What color is it?';

  @override
  String get orbShortcutSpeakLast => 'Hear the last color';

  @override
  String get orbShortcutHistory => 'History';

  @override
  String get orbShortcutSettings => 'Settings';

  @override
  String get orbShortcutVoice =>
      'Long-press Inky to give a voice command. Drag Inky elsewhere if it covers a button.';

  @override
  String get orbNoResult =>
      'There\'s no color to read yet. Try checking a color first.';

  @override
  String orbLastSaved(String name) {
    return 'The last one you saved is $name';
  }

  @override
  String orbNotUnderstood(String examples) {
    return 'I didn\'t catch that. Try something like: $examples';
  }

  @override
  String get orbVoiceMissing =>
      'No Thai voice on this phone yet. See Settings > Sound > Test voice for how to install it.';

  @override
  String get fashionTitle => 'Outfit color match';

  @override
  String get fashionModeDominant =>
      'Using the main color in the center box. Tap the photo to pick a spot yourself.';

  @override
  String get fashionModePoint => 'Using the color at the spot you tapped';

  @override
  String get fashionUseDominant => 'Use center main color';

  @override
  String get fashionGarmentColor => 'Clothing color';

  @override
  String get fashionMatchesTitle => 'Colors that go well';

  @override
  String get fashionRuleNeutral => 'Neutrals';

  @override
  String get fashionRuleNeutralWhy =>
      'White, grey, black, navy and beige go with every color. These differ most in lightness, so they stand out clearly.';

  @override
  String get fashionRuleComplementary => 'Complementary';

  @override
  String get fashionRuleComplementaryWhy =>
      'Opposite on the color wheel, so both colors stand out. Best as a small accent.';

  @override
  String get fashionRuleAnalogous => 'Analogous';

  @override
  String get fashionRuleAnalogousWhy =>
      'Next to each other on the color wheel, so they blend calmly.';

  @override
  String get fashionRuleMonochromatic => 'Same tone';

  @override
  String get fashionRuleMonochromaticWhy =>
      'The same color, lighter or darker. Looks tidy and coordinated.';

  @override
  String get fashionRuleAccent => 'Bright accent';

  @override
  String get fashionRuleAccentWhy =>
      'The clothing is a neutral, so almost any bright color works as one accent.';

  @override
  String get fashionNote =>
      'Suggestions follow color theory rules. They are a guide only; your own taste matters most.';

  @override
  String get trafficTitle => 'Traffic assistant result';

  @override
  String get trafficHint =>
      'Aim the small box at the lit lamp, or at the curb stripes, then take a photo.';

  @override
  String get trafficAim => 'Aiming box in the center';

  @override
  String get trafficTapHint => 'Tap the photo to move the aiming box';

  @override
  String get trafficModeSignal => 'Signal light';

  @override
  String get trafficModeCurb => 'Curb marking';

  @override
  String get trafficRedLight => 'Red light';

  @override
  String get trafficYellowLight => 'Yellow light';

  @override
  String get trafficGreenLight => 'Green light';

  @override
  String get trafficUnknownLight => 'Can\'t read the light';

  @override
  String get trafficRedAction => 'STOP';

  @override
  String get trafficYellowAction => 'CAUTION';

  @override
  String get trafficGreenAction => 'GO';

  @override
  String get trafficUnknownAction => 'NOT SURE';

  @override
  String get trafficUnknownHelp =>
      'Don\'t rely on this result. Fill the box with the lit lamp and try again.';

  @override
  String get trafficPositionTitle => 'Usual lamp position';

  @override
  String get trafficPositionTop => 'Top';

  @override
  String get trafficPositionMiddle => 'Middle';

  @override
  String get trafficPositionBottom => 'Bottom';

  @override
  String get trafficPositionRed =>
      'Top lamp (on horizontal signals, usually the leftmost)';

  @override
  String get trafficPositionYellow => 'Middle lamp';

  @override
  String get trafficPositionGreen =>
      'Bottom lamp (on horizontal signals, usually the rightmost)';

  @override
  String trafficConfidence(int percent) {
    return 'Confidence $percent%';
  }

  @override
  String get trafficColorsFound => 'Colors found';

  @override
  String trafficSpoken(String result, String action) {
    return '$result. $action. Remember to always check the real signal too.';
  }

  @override
  String get curbRedWhite => 'Red and white curb';

  @override
  String get curbRedWhiteMeaning =>
      'No stopping or parking of any kind, including picking up or dropping off.';

  @override
  String get curbYellowWhite => 'Yellow and white curb';

  @override
  String get curbYellowWhiteMeaning =>
      'No parking, but a brief stop to pick up or drop off is allowed. Common at bus stops.';

  @override
  String get curbBlackWhite => 'Black and white curb';

  @override
  String get curbBlackWhiteMeaning =>
      'Makes the curb or an obstacle easier to see. Parking is allowed if no sign forbids it; park close to the curb.';

  @override
  String get curbYellow => 'Yellow curb or line';

  @override
  String get curbYellowMeaning =>
      'Often divides traffic directions or marks a restriction. Check nearby signs.';

  @override
  String get curbUnknown => 'Not sure';

  @override
  String get curbUnknownMeaning =>
      'Couldn\'t read the stripes. Aim the box over several stripes of the curb and try again.';

  @override
  String get curbReference =>
      'Reference information based on Thai traffic rules only. Signs, other markings and officers on site always take priority.';

  @override
  String get foodPickTitle => 'Choose the food first';

  @override
  String get foodPickHint => 'Each food uses its own color rules';

  @override
  String foodHint(String food) {
    return 'Aim the box at the $food so its surface fills the box in good light, then take a photo.';
  }

  @override
  String get foodAim => 'Aiming box in the center';

  @override
  String get foodTapHint => 'Tap the photo to move the box';

  @override
  String foodResultTitle(String food) {
    return '$food result';
  }

  @override
  String get foodStageUnripe => 'Unripe';

  @override
  String get foodStageRipening => 'Ripening';

  @override
  String get foodStageRipe => 'Ripe';

  @override
  String get foodStageOverripe => 'Overripe';

  @override
  String get foodStageUnknown => 'Not sure';

  @override
  String foodUnknownHelp(String food) {
    return 'The colors in the box don\'t match the $food rules. Aim the box on the skin in good light and try again.';
  }

  @override
  String foodConfidence(int percent) {
    return 'Confidence $percent%';
  }

  @override
  String get foodBasedOn => 'Based on the skin colors in the box';

  @override
  String foodRuleMin(String colors, int percent) {
    return 'Rule for this stage: $colors at least $percent%';
  }

  @override
  String foodRuleMax(String colors, int percent) {
    return 'and $colors at most $percent%';
  }

  @override
  String foodOtherColors(int percent) {
    return 'Other colors not used $percent%';
  }

  @override
  String get meatMeasured => 'Measured color (for reference)';

  @override
  String get meatCheckTitle => 'Check these yourself';

  @override
  String get meatCheckSmell =>
      'Smell: there should be no sour, musty or sharp unusual smell.';

  @override
  String get meatCheckSlime =>
      'Texture: it should not feel sticky or slimy; the meat should spring back when pressed.';

  @override
  String get meatCheckExpiry =>
      'Expiry date: check the label; don\'t eat it after that date.';

  @override
  String get meatCheckStorage =>
      'Storage: it should stay in the fridge or freezer, not at room temperature for long.';

  @override
  String get meatCheckColor =>
      'Color: if it looks different from usual, dull, darkened or has odd spots, don\'t eat it.';

  @override
  String get meatOnlineLater =>
      'Online AI assessment will come in a later version, when online mode is on.';

  @override
  String foodSpokenMeat(String food, String color) {
    return 'No freshness level for this $food. It measures as $color. Check the smell, texture, expiry date and storage yourself.';
  }

  @override
  String get metricsConsentTitle => 'Keep usage statistics on this device?';

  @override
  String get metricsConsentBody =>
      'This helps measure how fast and accurate the app is. Only processing times, how often each feature is used, whether voice commands worked, and a rough device model are kept.\n\nNo photos, spoken words or personal details are kept. The data stays on this device unless you export a CSV yourself, and you can turn it off any time in Settings.';

  @override
  String get metricsConsentAllow => 'Allow';

  @override
  String get metricsConsentDeny => 'Don\'t allow';

  @override
  String get settingsUsageStats => 'Usage statistics';

  @override
  String get settingsUsageStatsHint => 'Analysis times, counts and CSV export';

  @override
  String get statsTitle => 'Usage statistics';

  @override
  String get statsOffNotice => 'Statistics are off. Nothing new is recorded.';

  @override
  String get statsOnNotice =>
      'Statistics are kept on this device, with no photos, spoken words or personal details.';

  @override
  String get statsEmpty => 'No statistics yet';

  @override
  String get statsTimingTitle => 'Analysis time';

  @override
  String statsTimingRow(int count, String mean, String median, int max) {
    return '$count times · mean $mean ms · median $median ms · max $max ms';
  }

  @override
  String statsSuccessRow(int success, int count) {
    return '$success of $count succeeded';
  }

  @override
  String get statsFeatureTitle => 'Times each feature was opened';

  @override
  String statsTimes(int count) {
    return '$count times';
  }

  @override
  String get statsVoiceTitle => 'Voice commands';

  @override
  String statsVoiceRate(int success, int total, int percent) {
    return '$success of $total succeeded ($percent%)';
  }

  @override
  String get statsVoiceNone => 'No voice commands yet';

  @override
  String get statsOtherTitle => 'Other use';

  @override
  String statsAppOpens(int count) {
    return 'App opened $count times';
  }

  @override
  String statsOrbUses(int count) {
    return 'CS Orb used $count times';
  }

  @override
  String statsProfileChanges(int count) {
    return 'Vision profile changed $count times';
  }

  @override
  String get statsDeviceTitle => 'Device (rough details)';

  @override
  String statsDeviceRam(int ram) {
    return 'About $ram GB RAM';
  }

  @override
  String get statsDeviceUnknown => 'No device details yet';

  @override
  String get statsFeatureCurb => 'Curb marking';

  @override
  String get statsExport => 'Export CSV';

  @override
  String get statsExportHint =>
      'You choose where it goes, using your phone\'s share menu.';

  @override
  String get statsExportSubject => 'ColorSense AI usage statistics';

  @override
  String get statsExportError => 'Export failed';

  @override
  String get statsClear => 'Clear statistics';

  @override
  String get statsClearTitle => 'Clear all statistics?';

  @override
  String get statsClearBody =>
      'This deletes all analysis times and usage events. Your analysis history is kept. This can\'t be undone.';

  @override
  String get statsCleared => 'Statistics cleared';

  @override
  String get aiModeNote =>
      'Color values (HEX/RGB) are always measured on this device. Online mode adds the object type and a description. You\'ll be asked before the first photo is sent, and if sending fails the offline result is used.';

  @override
  String get onlineConsentTitle => 'Send photos for online analysis?';

  @override
  String get onlineConsentIntro =>
      'The mode you chose sends photos to an AI that describes what is in them. Please read this before you decide.';

  @override
  String get onlineConsentWhereTitle => 'Where the photo goes';

  @override
  String onlineConsentWhereBody(String host) {
    return 'Over an encrypted connection to the app\'s server ($host) on Cloudflare, which passes it to Anthropic\'s Claude for analysis.';
  }

  @override
  String get onlineConsentWhatTitle => 'What is sent';

  @override
  String get onlineConsentWhatBody =>
      'Only a reduced copy (longest side up to 768 pixels) of the photo being analyzed, the feature name, the language and a random device code used for rate limiting. No name, account or location.';

  @override
  String get onlineConsentKeepTitle => 'Photos are not kept on the server';

  @override
  String get onlineConsentKeepBody =>
      'The app\'s server uses the photo only to answer that request and keeps neither the photo nor the result. Anthropic processes it under Anthropic\'s data policy.';

  @override
  String get onlineConsentColorsTitle =>
      'Colors are still measured on the device';

  @override
  String get onlineConsentColorsBody =>
      'The HEX/RGB values shown always come from measuring pixels on the device. The AI only adds the object type and a description.';

  @override
  String get onlineConsentChoiceTitle => 'Your choice';

  @override
  String get onlineConsentChoiceBody =>
      'If you don\'t allow it, the app switches back to offline mode and keeps working. You can change this in Settings.';

  @override
  String get onlineConsentAllow => 'Allow sending photos';

  @override
  String get onlineConsentDeny => 'Don\'t allow, stay offline';

  @override
  String get onlineLoading =>
      'Asking the AI for a description… the result above was measured on this device.';

  @override
  String get onlineBadge => 'Online result';

  @override
  String get offlineBadge => 'Offline result';

  @override
  String get onlineObjectType => 'What the AI sees';

  @override
  String onlineConfidence(int percent) {
    return 'AI confidence $percent%';
  }

  @override
  String get onlineSupplementNote =>
      'The color values above were measured on this device. This is an extra description from the AI and may be wrong.';

  @override
  String get offlineReasonDeclined =>
      'Photo not sent. Using the on-device result.';

  @override
  String get offlineReasonNotConfigured =>
      'This version of the app has no AI server set up, so the on-device result is used.';

  @override
  String get offlineReasonNoNetwork =>
      'No internet, so the on-device result is used.';

  @override
  String get offlineReasonTimeout =>
      'The AI didn\'t answer in time, so the on-device result is used.';

  @override
  String get offlineReasonServer =>
      'The AI server had a problem, so the on-device result is used.';

  @override
  String get offlineReasonRateLimited =>
      'Too many AI requests. Wait a moment and try again. Using the on-device result for now.';

  @override
  String get switchOn => 'ON';

  @override
  String get switchOff => 'OFF';

  @override
  String get statsLoading => 'Loading usage statistics…';

  @override
  String get liveColorToggle => 'Live';

  @override
  String get liveColorSwitchLabel =>
      'Live color: name the color at the aiming circle without taking a photo';

  @override
  String get liveColorSearching => 'Reading color…';

  @override
  String liveColorSemantics(String name) {
    return 'Live color: $name. Tap to hear';
  }

  @override
  String get liveColorSearchingSemantics => 'Live color: reading color';

  @override
  String get liveColorUnavailable =>
      'Live color isn\'t available on this device. You can still take a photo.';

  @override
  String get liveTargetLabel => 'Sample';

  @override
  String get liveTapHint =>
      'Tap the picture to put the sample box on a far or small object. Take a photo for full details.';

  @override
  String liveTargetSemantics(String position) {
    return 'Color sample box, $position. Tap the camera picture to move it.';
  }

  @override
  String liveTargetMoved(String position) {
    return 'Sample box moved: $position';
  }

  @override
  String get liveTargetReset => 'Center';

  @override
  String get liveTargetResetSemantics =>
      'Move the sample box back to the center';

  @override
  String get liveSampleSizeLabel => 'Box size';

  @override
  String get liveSampleSizeSmall => 'Small';

  @override
  String get liveSampleSizeMedium => 'Medium';

  @override
  String get liveSampleSizeLarge => 'Large';

  @override
  String liveSampleSizeSemantics(String size) {
    return 'Sample box size: $size';
  }

  @override
  String get liveMixedHint =>
      'Mixed colors in the box. Zoom in, or tap right on the object.';

  @override
  String get livePosTopLeft => 'top left';

  @override
  String get livePosTop => 'top';

  @override
  String get livePosTopRight => 'top right';

  @override
  String get livePosLeft => 'left';

  @override
  String get livePosCenter => 'center';

  @override
  String get livePosRight => 'right';

  @override
  String get livePosBottomLeft => 'bottom left';

  @override
  String get livePosBottom => 'bottom';

  @override
  String get livePosBottomRight => 'bottom right';

  @override
  String get trafficModelTitle =>
      'Second opinion from the AI model (experimental)';

  @override
  String get trafficModelLoading => 'Loading the model…';

  @override
  String get trafficModelUnavailable =>
      'The AI model can\'t run on this device. The result above comes from the usual color analysis.';

  @override
  String get trafficModelSaysRed => 'The model sees a red light';

  @override
  String get trafficModelSaysYellow => 'The model sees a yellow light';

  @override
  String get trafficModelSaysGreen => 'The model sees a green light';

  @override
  String get trafficModelNoLight =>
      'The model found no traffic light in the photo';

  @override
  String trafficModelUnsure(int percent, int threshold) {
    return 'The model isn\'t sure, so it gives no answer (top confidence $percent%, below the $threshold% threshold)';
  }

  @override
  String get trafficModelAgree => 'Matches the color analysis above';

  @override
  String get trafficModelDisagree =>
      'Doesn\'t match the color analysis above. Look at the real signal yourself and wait until you\'re sure.';

  @override
  String get trafficModelNote =>
      'The model looks at the whole area around the chosen point and was trained on a limited set of photos. Use it only as extra information; the main result still comes from the color analysis in the aim box.';

  @override
  String get settingsSectionExperimental => 'Experimental features';

  @override
  String get experimentalBadge => 'Experimental';

  @override
  String get settingsLiveTrafficLock => 'Live traffic light lock';

  @override
  String get settingsLiveTrafficLockHint =>
      'On the traffic assistant camera, lock onto a lit traffic light and say which light it is without taking a photo.';

  @override
  String get settingsLiveTrafficLockWarning =>
      'Experimental and may be wrong. Never rely on it instead of looking at the real signal. Always watch your surroundings.';

  @override
  String get settingsLiveTrafficLockVoice =>
      'Announce the locked light by voice';

  @override
  String get trafficLockTitle => 'Live lock (experimental)';

  @override
  String get trafficLockSearching =>
      'Looking for a lit traffic light. Aim the box at the lamp.';

  @override
  String trafficLockLocked(String light) {
    return 'Locked: $light';
  }

  @override
  String get trafficLockUnsure =>
      'Not sure: the color check doesn\'t agree. Look at the real signal.';

  @override
  String get trafficLockUnavailable =>
      'Live lock isn\'t available on this device. You can still take a photo.';

  @override
  String get trafficLockFrame => 'Highlight around the locked light';

  @override
  String trafficLockSemantics(String light, String action) {
    return 'Live lock: $light. $action. Always check the real signal too.';
  }

  @override
  String trafficLockUnsureSemantics(String light) {
    return 'Live lock not sure, possibly $light. Look at the real signal.';
  }

  @override
  String trafficLockMaybe(String light) {
    return 'Maybe: $light';
  }

  @override
  String trafficLockHere(String light) {
    return '$light here';
  }

  @override
  String trafficLockInAim(String light) {
    return '$light in the aim box';
  }

  @override
  String get trafficLockZoomed => 'Zoomed in on the light';

  @override
  String get mangoModelTitle => 'Mango ripeness estimate (experimental)';

  @override
  String get mangoModelLoading => 'Loading model…';

  @override
  String get mangoModelUnavailable =>
      'The AI model can\'t run on this device. The result above comes from the usual color analysis.';

  @override
  String get mangoModelUnripe => 'The model thinks it is unripe';

  @override
  String get mangoModelNearlyRipe => 'The model thinks it is nearly ripe';

  @override
  String get mangoModelRipe => 'The model thinks it is ripe';

  @override
  String get mangoModelOverripe => 'The model thinks it is overripe';

  @override
  String get mangoModelRotten => 'The model thinks it may be rotten';

  @override
  String get mangoModelNoMango => 'The model found no mango in the photo';

  @override
  String mangoModelUnsure(int percent, int threshold) {
    return 'The model is unsure, so it gives no answer (top confidence $percent%, below the $threshold% threshold)';
  }

  @override
  String get mangoModelUnripeHelp =>
      'Most of the skin still looks unripe. The flesh is usually firm and sour.';

  @override
  String get mangoModelNearlyRipeHelp =>
      'It is starting to ripen. Press gently; if it is still firm, wait a little longer.';

  @override
  String get mangoModelRipeHelp =>
      'Ready to eat. It should give slightly when pressed and smell sweet near the stem.';

  @override
  String get mangoModelOverripeHelp =>
      'Very ripe. The flesh may be mushy, so eat it soon or check the inside first.';

  @override
  String get mangoModelRottenHelp =>
      'Parts may be rotten. Check the smell, bruises, mold and the flesh inside yourself.';

  @override
  String get mangoModelNoMangoHelp =>
      'Take a photo where the mango fills most of the frame, or tap on the mango in the photo.';

  @override
  String get mangoModelUnsureHelp =>
      'Try again in good light with the mango skin clearly visible.';

  @override
  String get mangoModelAgree => 'Matches the color analysis above';

  @override
  String get mangoModelDisagree =>
      'Does not match the color analysis above. Press it, smell it and check the flesh as well.';

  @override
  String get mangoModelNote =>
      'This is a rough estimate from a model trained on a limited set of photos. Use it only as a hint. Never rely on the rotten result alone to decide whether food is safe.';

  @override
  String get settingsMangoModel => 'AI mango ripeness estimate';

  @override
  String get settingsMangoModelHint =>
      'Show a second opinion from an on-device AI model on the mango result page. Photos never leave the device.';

  @override
  String get meatModelTitle =>
      'Meat freshness level (preliminary, experimental)';

  @override
  String get meatModelBeef => 'Beef';

  @override
  String get meatModelChickenPork => 'Pork/Chicken';

  @override
  String get meatModelLoading => 'Loading model…';

  @override
  String get meatModelUnavailable => 'The AI model can\'t run on this device.';

  @override
  String get meatModelFresh =>
      'Preliminary estimate: looks like raw meat with no visible signs of spoilage';

  @override
  String get meatModelStartingToSpoil =>
      'Preliminary estimate: may be starting to spoil';

  @override
  String get meatModelSpoiled => 'Preliminary estimate: may be spoiled';

  @override
  String get meatModelUncertain =>
      'Uncertain: no meat clearly visible in the photo';

  @override
  String meatModelLowConfidence(int percent, int threshold) {
    return 'Uncertain: top confidence $percent% is below the $threshold% threshold, so no answer is given';
  }

  @override
  String get meatModelFreshHelp =>
      'A photo can\'t tell everything. Still smell it and check for slime, the expiry date and how it was stored.';

  @override
  String get meatModelStartingToSpoilHelp =>
      'It may be starting to smell or get slimy. Smell and touch it yourself; if in doubt, throw it out.';

  @override
  String get meatModelSpoiledHelp =>
      'Check the smell, slime and color yourself. If it smells bad or feels slimy, throw it out.';

  @override
  String get meatModelUncertainHelp =>
      'Take a photo where the meat fills most of the frame, or tap on the meat, and pick the right meat type.';

  @override
  String get meatModelLowConfidenceHelp =>
      'Try again in good light with the meat surface clearly visible, and pick the right meat type.';

  @override
  String get meatLevelFresh => 'Raw (fresh)';

  @override
  String get meatLevelStartingToSpoil => 'Starting to spoil';

  @override
  String get meatLevelSpoiled => 'Spoiled';

  @override
  String get meatLevelUncertain => 'Uncertain';

  @override
  String get meatTrackTitle => 'Freshness level (not cooking doneness)';

  @override
  String get meatNoLevel => 'No level estimate';

  @override
  String get meatNoLevelOff =>
      'The AI freshness estimate is turned off. You can turn it on in Settings > Experimental features.';

  @override
  String get meatNoLevelHelp =>
      'Check the meat with the list below, and use the measured color as a hint.';

  @override
  String meatSpokenLevel(String food, String level, int percent) {
    return '$food freshness level: $level, confidence $percent%.';
  }

  @override
  String meatSpokenUncertain(String food) {
    return '$food: freshness level uncertain.';
  }

  @override
  String get meatSpokenChecks =>
      'Check the smell, texture, expiry date and storage yourself.';

  @override
  String get meatModelCaution => 'Caution';

  @override
  String get meatModelLowConfidenceBadge => 'Low confidence';

  @override
  String get meatModelNote =>
      'This is a preliminary estimate from a model trained on a limited set of photos. It cannot confirm that the food is safe. Always check the smell, texture and expiry date yourself.';

  @override
  String get settingsMeatModel => 'AI meat freshness estimate';

  @override
  String get settingsMeatModelHint =>
      'Show a preliminary freshness level from an on-device AI model on the pork/chicken and beef result pages. Photos never leave the device.';

  @override
  String get bananaModelTitle =>
      'Preliminary banana ripeness estimate (experimental)';

  @override
  String get bananaModelLoading => 'Loading model…';

  @override
  String get bananaModelUnavailable =>
      'The AI model can\'t run on this device. The result above comes from the usual color analysis.';

  @override
  String get bananaModelUnripe => 'Preliminary estimate: green banana, unripe';

  @override
  String get bananaModelRipe => 'Preliminary estimate: yellow banana, ripe';

  @override
  String get bananaModelOverripe =>
      'Preliminary estimate: yellow-brown banana, overripe';

  @override
  String get bananaModelRotten =>
      'Preliminary estimate: dark brown to black banana, may be rotten';

  @override
  String get bananaModelUncertain =>
      'Uncertain: no banana clearly visible in the photo';

  @override
  String get bananaModelUncertainShort => 'Uncertain';

  @override
  String bananaModelLowConfidence(int percent, int threshold) {
    return 'Uncertain: top confidence $percent% is below the $threshold% threshold, so no answer is given';
  }

  @override
  String get bananaModelUnripeHelp =>
      'The peel is still green. The flesh is usually firm and astringent; it may need a little longer.';

  @override
  String get bananaModelRipeHelp =>
      'The peel is mostly yellow. The flesh is usually soft and sweet.';

  @override
  String get bananaModelOverripeHelp =>
      'The peel has brown spots or patches. The flesh is very soft and sweet, so check the inside first.';

  @override
  String get bananaModelRottenHelp =>
      'Parts may be rotten. Check the smell, mold, leaking juice and the flesh inside yourself; if in doubt, throw it out.';

  @override
  String get bananaModelUncertainHelp =>
      'Take a photo where the banana fills most of the frame, or tap on the banana in the photo.';

  @override
  String get bananaModelLowConfidenceHelp =>
      'Try again in good light with the banana peel clearly visible.';

  @override
  String get bananaModelCaution => 'Caution';

  @override
  String get bananaModelLowConfidenceBadge => 'Low confidence';

  @override
  String get bananaModelNote =>
      'This is a preliminary estimate from a model trained on a limited set of photos. It cannot confirm that the food is safe. Always check the peel, the flesh inside and the smell yourself.';

  @override
  String get settingsBananaModel => 'AI banana ripeness estimate';

  @override
  String get settingsBananaModelHint =>
      'Use an on-device AI model as the main result on the banana page. Turn it off to use the usual color analysis. Photos never leave the device.';

  @override
  String foodSpokenUnripe(String food) {
    return 'This $food isn\'t ripe yet. Give it some time.';
  }

  @override
  String foodSpokenRipening(String food) {
    return 'This $food is almost ripe. Just a little longer.';
  }

  @override
  String foodSpokenRipe(String food) {
    return 'This $food looks nicely ripe.';
  }

  @override
  String foodSpokenOverripe(String food) {
    return 'This $food may have gone bad. Smell it and check inside first.';
  }

  @override
  String foodSpokenUnknown(String food) {
    return 'I can\'t tell how ripe the $food is. Try again in good light.';
  }

  @override
  String get settingsVoice => 'Voice';

  @override
  String get settingsVoiceAuto => 'Pick for me';

  @override
  String settingsVoiceNumber(int number) {
    return 'Voice $number';
  }

  @override
  String settingsVoiceOnline(int number) {
    return 'Voice $number (online)';
  }

  @override
  String get settingsVoiceOnlineNote =>
      'Online voices often sound more human, but the text being read is sent to your phone\'s voice provider, such as Google.';

  @override
  String get settingsSpeechPitch => 'Voice tone';

  @override
  String get settingsSpeechPitchLow => 'Deep';

  @override
  String get settingsSpeechPitchHigh => 'High';

  @override
  String get profileSampleTitle => 'This is how the app will look';

  @override
  String get profileTryGame => 'Not sure? Play the number game';

  @override
  String get dashboardGreeting => 'What shall we look at today?';

  @override
  String get dashboardBackAgain =>
      'You\'re on Home. Press back again to leave the app.';

  @override
  String get captureGridOn => 'Grid: on';

  @override
  String get captureGridOff => 'Grid: off';

  @override
  String captureZoomTo(String value) {
    return 'Zoom $value times';
  }

  @override
  String get captureZoomSliderShow => 'Fine zoom';

  @override
  String get captureSampleSizeButton => 'Color frame size';

  @override
  String get liveColorOn => 'Live: on';

  @override
  String get liveColorOff => 'Live: off';

  @override
  String get screenChat => 'Chat with Inky';

  @override
  String get subtitleChat => 'Have a chat, ask how things work';

  @override
  String get chatNote =>
      'Inky answers on this phone, offline, and keeps no chat history. Inky only knows a set list of topics.';

  @override
  String get chatInputHint => 'Type to Inky';

  @override
  String get chatSend => 'Send';

  @override
  String get chatMic => 'Speak instead of typing';

  @override
  String get chatMicStop => 'Stop listening';

  @override
  String get chatSpeak => 'Hear this message';

  @override
  String chatYou(String text) {
    return 'You: $text';
  }

  @override
  String chatInky(String text) {
    return 'Inky: $text';
  }

  @override
  String chatOpenFeature(String feature) {
    return 'Open $feature';
  }

  @override
  String get chatChipHelp => 'What can you do?';

  @override
  String get chatChipColor => 'Help me check a color';

  @override
  String get chatChipFact => 'Tell me a color fact';

  @override
  String get chatChipJoke => 'Tell me a joke';

  @override
  String get chatWelcome =>
      'Hi! I\'m Inky, the octopus with seven colors. Chat with me, or ask what this app can do.';

  @override
  String get chatGreeting1 =>
      'Hi there! Nice to see you. What color shall we check today?';

  @override
  String get chatGreeting2 => 'Hello! I\'m waving all my arms at you.';

  @override
  String get chatHowAreYou =>
      'I\'m great, all my arms are wiggling. How about you?';

  @override
  String get chatWhoAreYou =>
      'I\'m Inky, the helper in ColorSense. Colors are my thing. I have seven of them!';

  @override
  String get chatAreYouAi =>
      'I\'m a cartoon helper in this app, not a real person. I only know a set list of topics, so sorry if I miss the point.';

  @override
  String get chatCapabilities =>
      'Lots of things! I can help you name a color, see if fruit is ripe, match your outfit, check a traffic light, and keep results for later. Just ask about any of them.';

  @override
  String get chatThanks => 'You\'re welcome! Call me any time.';

  @override
  String get chatBye => 'Bye! Come chat again soon.';

  @override
  String get chatJoke1 =>
      'Why is an octopus never lonely? It has plenty of arms for a hug.';

  @override
  String get chatJoke2 =>
      'Which color is always cold? Blue. It\'s a cool tone.';

  @override
  String get chatJoke3 =>
      'I\'m good at writing, you know. I always carry my own ink.';

  @override
  String get chatFact1 =>
      'Did you know? Many octopuses can change color, yet most are thought not to see color the way people do.';

  @override
  String get chatFact2 =>
      'Yellow is very bright next to other colors, so it stands out on black. That\'s why warning signs love that pair.';

  @override
  String get chatFact3 =>
      'The same color can look different under different light. To be sure, check it in daylight.';

  @override
  String get chatFavoriteColor =>
      'Hard to choose! I love all seven on my arms, but my head is purple, so I\'m a bit biased.';

  @override
  String get chatColorVision =>
      'Our eyes have several kinds of color cells, and they work a little differently in each person. Most differences are there from birth. An eye doctor can tell you about yours for sure.';

  @override
  String get chatBored =>
      'Let\'s play! Find things around you in all seven of my colors, and check each one with the camera.';

  @override
  String get chatSad =>
      'Sounds like a hard day. Take a little break, have some water, breathe slowly. If there\'s someone you trust, try telling them about it.';

  @override
  String get chatPraise => 'Aw, you\'re making me blush. Thank you!';

  @override
  String get chatHungry =>
      'Got any fruit at home? The camera can help guess which one is ripe. Smell it and look inside before eating though, a photo can\'t tell if it\'s safe.';

  @override
  String get chatPrivacy =>
      'The app normally checks colors right on this phone and photos stay here. They are only sent if you choose online AI and allow it yourself.';

  @override
  String get chatOffline =>
      'No internet, no problem. Checking colors and chatting with me both work offline. Only voice commands may need the internet on some phones.';

  @override
  String get chatCrisis =>
      'I\'m really worried about you. I can\'t help with this myself, but people can. In Thailand, call the mental health hotline 1323, free, 24 hours. If you are in danger now, call 1669 or your local emergency number, or go to someone you trust.';

  @override
  String get chatFallback1 =>
      'I don\'t get that one yet. Try asking about colors, or what the app can do.';

  @override
  String get chatFallback2 =>
      'That\'s a bit beyond my reach. How about one of the topics below?';

  @override
  String get chatGuideAnalyze =>
      'Point the camera at something and the app names its color. You can also take or pick a photo, then tap the spot you\'re curious about.';

  @override
  String get chatGuideFood =>
      'Pick the food, then take a clear photo of its skin. The app guesses how ripe it is. A photo can\'t confirm that food is safe, so smell and check it yourself too.';

  @override
  String get chatGuideFashion =>
      'Take a photo of one piece of clothing and the app suggests colors that go with it.';

  @override
  String get chatGuideTraffic =>
      'Aim at the light and the app tells you its color. It\'s only an aid, so always look at the real signal and your surroundings before you go.';

  @override
  String get chatGuideHistory =>
      'Everything you saved is here. You can search it or delete items one by one.';

  @override
  String get chatGuideSettings =>
      'Change the language, text size, voice and privacy options here.';

  @override
  String get chatGuideVision =>
      'Choose the colors that feel best for you. The whole app changes as soon as you tap.';

  @override
  String get chatGuideScreening =>
      'It\'s a short find-the-number game that suggests colors for you. It is a basic screening, not a medical diagnosis.';

  @override
  String chatGuideOther(String feature) {
    return 'You can find that on the $feature page.';
  }

  @override
  String get screenLibrary => 'Color library';

  @override
  String get subtitleLibrary => 'Learn the ColorSym symbols';

  @override
  String get chatGuideLibrary =>
      'The library has short books on reading ColorSym color symbols. Start with just 3, then mix them for the rest. There is a small game too.';

  @override
  String get libraryWelcome =>
      'Make yourself comfortable and pick any book. They are all short.';

  @override
  String libraryBookNumber(int number) {
    return 'Book $number';
  }

  @override
  String get libraryBookIntro => 'What is ColorSym?';

  @override
  String get libraryBookBasics => 'The basic symbols';

  @override
  String get libraryBookMixing => 'Mixing symbols';

  @override
  String get libraryBookSymbols => 'All the symbols';

  @override
  String get libraryBookQuiz => 'Color mixing game';

  @override
  String get libraryRead => 'Read aloud';

  @override
  String get libraryStopReading => 'Stop reading';

  @override
  String libraryNextBook(String title) {
    return 'Next book: $title';
  }

  @override
  String get libraryIntroWhat =>
      'ColorSym is a set of symbols that stand for colors. Each color has its own shape, so knowing the shape tells you the color without having to tell colors apart by eye.';

  @override
  String get libraryIntroWhyTitle => 'How it helps';

  @override
  String get libraryIntroWhy =>
      'Some colors look very alike to people who see color differently, such as red and green. With a symbol beside them, they are easy to tell apart.';

  @override
  String get libraryIntroAppTitle => 'Where you will see it';

  @override
  String get libraryIntroApp =>
      'Whenever the app names a color, its symbol sits in front of it, like this.';

  @override
  String get libraryCreditTitle => 'Who made it';

  @override
  String get libraryBasicsLead =>
      'Learn these 3 shapes first. Other colors are made by combining them.';

  @override
  String get libraryNeutralTitle => 'White and black';

  @override
  String get libraryNeutralLead => 'These two have their own large circle.';

  @override
  String get libraryMixingLead =>
      'Mix the colors and you combine their shapes. Red is a dot and yellow is a line, so orange has both a dot and a line.';

  @override
  String libraryMixSpoken(String parts, String result) {
    return '$parts makes $result';
  }

  @override
  String get librarySymbolsLead =>
      'All 11 symbols. Light and dark shades of a color share one symbol, and the name beside it tells you the shade.';

  @override
  String get librarySameSymbol => 'Other colors with this symbol';

  @override
  String get symShapeR => 'One solid dot';

  @override
  String get symShapeY => 'One horizontal line';

  @override
  String get symShapeB => 'A point facing up, like a roof';

  @override
  String get symShapeW => 'A large hollow circle';

  @override
  String get symShapeK => 'A large solid circle with a slanted line';

  @override
  String get symShapeO => 'A dot above a line';

  @override
  String get symShapeG => 'A roof above a line';

  @override
  String get symShapeV => 'A roof above a dot';

  @override
  String get symShapeN => 'A roof, a dot and a line, all three shapes';

  @override
  String get symShapeP => 'A dot inside a hollow circle';

  @override
  String get symShapeA => 'A hollow circle with a slanted line';

  @override
  String libraryQuizProgress(int number, int total) {
    return 'Question $number of $total';
  }

  @override
  String get libraryQuizQuestion => 'What color do they make?';

  @override
  String get libraryQuizRight => 'That\'s it!';

  @override
  String get libraryQuizWrong =>
      'Not quite. Look at the shapes being combined and try again.';

  @override
  String get libraryQuizNext => 'Next';

  @override
  String get libraryQuizDone => 'All done, well played!';

  @override
  String libraryQuizScore(int right, int total) {
    return 'Right on the first try: $right of $total';
  }

  @override
  String get libraryQuizAgain => 'Play again';

  @override
  String get screenGame => 'Game mode';

  @override
  String get subtitleGame => '3 mini games, earn coins for goodies';

  @override
  String get chatGuideGame =>
      'Game mode has 3 games: pick ripe fruit, catch the right ride and read the traffic lights. Finish a round to earn coins for themes and outfits for me!';

  @override
  String get gameEnterTitle => 'Enter game mode?';

  @override
  String get gameEnterBody =>
      'This opens full-screen games (in Thai). Tap Exit game at the top right whenever you want to come back.';

  @override
  String get gameEnterConfirm => 'Let\'s play';

  @override
  String get gameEnterCancel => 'Not now';

  @override
  String get gameExitButton => 'Exit game';

  @override
  String get gameExitTitle => 'Leave game mode?';

  @override
  String get gameExitBody =>
      'Your coins and unlocked items are safe, but the round you are playing will not be saved.';

  @override
  String get gameExitConfirm => 'Exit game';

  @override
  String get gameExitCancel => 'Keep playing';

  @override
  String get gameFailed =>
      'The game could not be opened. Please leave and try again.';

  @override
  String get screenGuide => 'How to use';

  @override
  String get guideIntro => 'Tap a topic. Each one takes a few seconds.';

  @override
  String guideOpen(String feature) {
    return 'Go to $feature';
  }

  @override
  String get guideGroupStart => 'Getting started';

  @override
  String get guideGroupHelpers => 'Helpers';

  @override
  String get guideGroupMore => 'Settings and more';

  @override
  String get guideAnalyzeTitle => 'Find out a color';

  @override
  String get guideAnalyze1 =>
      'Tap the camera button in the middle of the bottom bar on the home page.';

  @override
  String get guideAnalyze2 =>
      'Point the circle at the color and take a photo, or pick one from your phone.';

  @override
  String get guideAnalyze3 =>
      'Tap another spot on the photo to check its color.';

  @override
  String get guideCameraTitle => 'Camera buttons';

  @override
  String get guideCameraLive =>
      'Live color: names the color without taking a photo.';

  @override
  String get guideCameraSize =>
      'Frame size: use a small frame for small things.';

  @override
  String get guideCameraTorch => 'Flashlight: turn it on in dark places.';

  @override
  String get guideCameraGrid => 'Grid: helps you line up the photo.';

  @override
  String get guideResultTitle => 'Read the result';

  @override
  String get guideResult1 =>
      'Read the color name. The mark in front of it is its ColorSym symbol.';

  @override
  String get guideResult2 =>
      'If the confidence is low, try again in better light.';

  @override
  String get guideResult3 =>
      'Retake, Save and Gallery are in the bar at the bottom.';

  @override
  String get guideFood1 => 'Choose the kind of food first.';

  @override
  String get guideFood2 => 'Take a clear photo of the surface in good light.';

  @override
  String get guideFashion1 => 'Take a photo of one piece of clothing.';

  @override
  String get guideFashion2 =>
      'See which colors the app suggests wearing with it.';

  @override
  String get guideTraffic1 =>
      'Point the frame at the lit signal and take a photo.';

  @override
  String get guideTraffic2 =>
      'The app tells you the light in words, shapes and sound.';

  @override
  String get guideHistory1 =>
      'Tap Save on a result, then find it again in History.';

  @override
  String get guideHistory2 =>
      'Search by color name, or delete items one at a time.';

  @override
  String get guideSettingsTitle => 'Make it yours';

  @override
  String get guideSettings1 =>
      'Tap Settings at the top right of the home page.';

  @override
  String get guideSettings2 =>
      'Change the language, text size, and light or dark mode.';

  @override
  String get guideSettings3 =>
      'Choose the voice and speed, or turn off automatic reading.';

  @override
  String get guideVision1 =>
      'Pick the colors that look best to you. The whole app changes right away.';

  @override
  String get guideVision2 =>
      'Not sure? Play the number game and the app will suggest one.';

  @override
  String get guideOrbTitle => 'What the octopus can do';

  @override
  String get guideOrb1 => 'Tap the octopus to open shortcuts.';

  @override
  String get guideOrb2 =>
      'Press and hold to use your voice, for example \"analyze color\".';

  @override
  String get guideOrb3 =>
      'In the way? Drag it elsewhere, or tap it and choose Hide. Turn it back on in Settings.';

  @override
  String get guideLearnTitle => 'Library and games';

  @override
  String get guideLearn1 =>
      'The color library teaches ColorSym symbols step by step.';

  @override
  String get guideLearn2 =>
      'Game mode has 3 games. Earn coins to trade for decorations.';

  @override
  String get guidePrivacyTitle => 'Your photos and data';

  @override
  String get orbHide => 'Hide the octopus';

  @override
  String get orbHiddenNote => 'Octopus hidden. Turn it back on in Settings.';

  @override
  String get orbShowAgain => 'Bring back';

  @override
  String get settingsSectionOrb => 'Inky the octopus';

  @override
  String get settingsOrbVisible => 'Show Inky on screen';

  @override
  String get settingsOrbVisibleHint =>
      'When off, you can still chat from the Learn topic, but not use voice commands.';

  @override
  String get homeTabHelpers => 'Helpers';

  @override
  String get homeTabLearn => 'Learn';

  @override
  String get homeTabMine => 'Mine';

  @override
  String get simTitle => 'Color blindness simulation';

  @override
  String get simHint =>
      'The camera view and photos look roughly the way a color-blind person sees them. Color names and values still come from the real colors. Not used on the traffic light screen.';

  @override
  String get simType => 'Type';

  @override
  String get simSeverity => 'Severity';

  @override
  String get simSeverityMild => 'Mild';

  @override
  String get simSeverityFull => 'Full';

  @override
  String simSeverityValue(int percent) {
    return '$percent%';
  }

  @override
  String get simPreview => 'Preview';

  @override
  String get simPreviewReal => 'Real colors';

  @override
  String get simPreviewSimulated => 'Simulated';

  @override
  String get simNote =>
      'This is an approximation. Everyone sees color differently, and this is not a medical diagnosis.';

  @override
  String get simShortProtan => 'red is hard to see';

  @override
  String get simShortDeutan => 'green is hard to see';

  @override
  String get simShortTritan => 'blue is hard to see';

  @override
  String get simShortMono => 'mostly grays';

  @override
  String simBadge(String type, int percent) {
    return 'Simulated: $type $percent%';
  }

  @override
  String simBadgeSemantics(String type, int percent) {
    return 'Showing a simulated view, $type, $percent percent. Tap to turn off and see the real colors';
  }

  @override
  String get homeLastColor => 'Last color you checked';

  @override
  String get homeLastColorSaved => 'Last color you saved';

  @override
  String get homeLastColorEmpty =>
      'No color yet. Tap the camera button below and take a photo.';

  @override
  String get homeLastColorSpeak => 'Hear the color name';

  @override
  String get homeShortcuts => 'Shortcuts';

  @override
  String get homeShortcutsEditing => 'Tap one to change it';

  @override
  String get homeShortcutsEdit => 'Customize';

  @override
  String get homeShortcutsDone => 'Done';

  @override
  String get homeShortcutsTapToChange => 'Tap to change';

  @override
  String homeShortcutsPick(int slot) {
    return 'Choose a feature for shortcut $slot';
  }

  @override
  String homeShortcutsSwap(int slot) {
    return 'Already shortcut $slot. Choose it to swap.';
  }

  @override
  String get guideAnalyze4 =>
      'Hold the camera button to check something else, like fruit or meat.';

  @override
  String get cameraMenuTitle => 'What would you like to check?';

  @override
  String get cameraMenuHint => 'choose what to check';

  @override
  String get cameraMenuMango => 'Is the mango ripe?';

  @override
  String get cameraMenuBanana => 'Is the banana ripe?';

  @override
  String get cameraMenuPork => 'Check pork or chicken';

  @override
  String get cameraMenuBeef => 'Check beef';

  @override
  String get cameraMenuTraffic => 'What color is the traffic light?';

  @override
  String get cameraHoldTip => 'Hold to choose what to check';

  @override
  String get cameraHoldTipClose => 'Close tip';
}
