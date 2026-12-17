import '../../l10n/app_localizations.dart';
import 'vision_profile.dart';

/// ชื่อของ Vision Profile ตามภาษาที่เลือก
String visionProfileLabel(AppLocalizations l10n, VisionProfile p) => switch (p) {
      VisionProfile.normal => l10n.profileNormal,
      VisionProfile.protanopia => l10n.profileProtanopia,
      VisionProfile.deuteranopia => l10n.profileDeuteranopia,
      VisionProfile.tritanopia => l10n.profileTritanopia,
      VisionProfile.monochromacy => l10n.profileMonochromacy,
    };
