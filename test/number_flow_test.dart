import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:animated_number_flow/animated_number_flow.dart';

Widget harness(Widget child) =>
    MaterialApp(home: Scaffold(body: Center(child: child)));

void main() {
  testWidgets('renders the formatted value', (tester) async {
    await tester.pumpWidget(
      harness(
        NumberFlow(value: 1247, format: NumberFlowDefaults.thousandsLong()),
      ),
    );
    expect(find.text('1'), findsOneWidget);
    expect(find.text(','), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    expect(find.text('7'), findsOneWidget);
  });

  testWidgets('updates rendered characters when the value changes',
      (tester) async {
    var value = 10;
    await tester.pumpWidget(
      harness(
        StatefulBuilder(
          builder: (context, setState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                NumberFlow(value: value),
                TextButton(
                  onPressed: () => setState(() => value = 12),
                  child: const Text('bump'),
                ),
              ],
            );
          },
        ),
      ),
    );

    expect(find.text('1'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);

    await tester.tap(find.text('bump'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // Animation settles on the new value.
    expect(find.text('2'), findsOneWidget);
  });

  testWidgets('renders a single number_flow row', (tester) async {
    await tester.pumpWidget(harness(const NumberFlow(value: 42)));
    expect(find.byType(NumberFlow), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
  });
}
