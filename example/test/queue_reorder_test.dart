import 'dart:ui' show PointerDeviceKind;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nib_components_example/examples/queue_reorder_example.dart';
import 'package:nib_motion/nib_motion.dart';

void main() {
  testWidgets('queue reorders from the row and swipes to remove', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: QueueReorderExample())),
    );
    await tester.tap(find.text('Open test queue'));
    await tester.pumpAndSettle();

    final first = find.text('Motion Study');
    final second = find.text('Quiet Signal');
    final last = find.text('Night Drive');
    final secondStart = tester.getTopLeft(second).dy;
    final lastStart = tester.getTopLeft(last).dy;
    final drag = await tester.startGesture(
      tester.getCenter(first),
      kind: PointerDeviceKind.mouse,
    );
    await drag.moveBy(const Offset(0, 40));
    await tester.pump(const Duration(milliseconds: 16));
    await drag.moveBy(const Offset(0, 60));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(second).dy, lessThan(secondStart));
    for (var i = 0; i < 5; i++) {
      await drag.moveBy(const Offset(0, 30));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(last).dy, lessThan(lastStart));
    await drag.up();
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(first).dy,
      greaterThan(tester.getTopLeft(last).dy),
    );

    await tester.timedDrag(
      first,
      Offset(
        -tester.getSize(find.byType(NibSwipeDismiss).first).width * 0.6,
        0,
      ),
      const Duration(milliseconds: 300),
    );
    await tester.pumpAndSettle();
    expect(first, findsNothing);

    await tester.tap(find.byTooltip('Remove Quiet Signal'));
    await tester.pumpAndSettle();
    expect(second, findsNothing);
  });
}
