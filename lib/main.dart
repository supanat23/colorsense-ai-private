import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const ProviderScope(child: ColorSenseApp()));
}

/// โครงแอปชั่วคราวของ Phase 0
/// ระบบธีม (ColorTokens) มาใน Phase 1 และข้อความใน ARB มาใน Phase 2
class ColorSenseApp extends StatelessWidget {
  const ColorSenseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ColorSense AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true),
      home: const HomePlaceholderPage(),
    );
  }
}

class HomePlaceholderPage extends StatelessWidget {
  const HomePlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text(
          'ColorSense AI',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
      ),
    );
  }
}
