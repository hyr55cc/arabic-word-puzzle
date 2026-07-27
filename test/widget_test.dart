import 'package:arabic_word_puzzle/presentation/widgets/bouncy_button.dart';
import 'package:arabic_word_puzzle/presentation/widgets/glass_card.dart';
import 'package:arabic_word_puzzle/presentation/widgets/stars_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget wrap(Widget child) => MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(body: Center(child: child)),
        ),
      );

  testWidgets('GlassCard يعرض المحتوى', (WidgetTester tester) async {
    await tester.pumpWidget(wrap(const GlassCard(child: Text('مرحبا'))));
    expect(find.text('مرحبا'), findsOneWidget);
  });

  testWidgets('BouncyButton يستدعي onPressed عند الضغط',
      (WidgetTester tester) async {
    bool pressed = false;
    await tester.pumpWidget(
      wrap(
        BouncyButton(
          onPressed: () => pressed = true,
          child: const Text('اضغط'),
        ),
      ),
    );
    await tester.tap(find.text('اضغط'));
    await tester.pumpAndSettle();
    expect(pressed, isTrue);
  });

  testWidgets('StarsRow يعرض ثلاث نجوم دائمًا', (WidgetTester tester) async {
    await tester.pumpWidget(wrap(const StarsRow(stars: 2)));
    expect(find.byIcon(Icons.star_rounded), findsNWidgets(2));
    expect(find.byIcon(Icons.star_outline_rounded), findsOneWidget);
  });
}
