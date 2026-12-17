import 'package:colorsense_ai/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('หน้าแรกแสดงชื่อแอป ColorSense AI', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: ColorSenseApp()));

    expect(find.text('ColorSense AI'), findsOneWidget);
  });
}
