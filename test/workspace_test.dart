import 'dart:io';
import 'dart:ui' as ui;

// Use the SDK Material facade for cross-version Flutter compatibility.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockwise/main.dart';
import 'package:stockwise/features/workspace/data/repository.dart';
import 'package:stockwise/features/workspace/domain/config.dart';

Future<void> capture(WidgetTester tester, GlobalKey key, String name) async {
  if (Platform.environment['CAPTURE_SCREENSHOTS'] != '1') return;
  await tester.runAsync(() async {
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 2);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    await Directory('docs/screenshots').create(recursive: true);
    await File('docs/screenshots/$name.png')
        .writeAsBytes(bytes!.buffer.asUint8List());
    image.dispose();
  });
}

void main() {
  testWidgets('dashboard, filter, record action and insights', (tester) async {
    if (Platform.environment['CAPTURE_SCREENSHOTS'] == '1') {
      final root = Platform.environment['FLUTTER_ROOT']!;
      await tester.runAsync(() async {
        for (final spec in [
          ('Roboto', 'Roboto-Regular.ttf'),
          ('MaterialIcons', 'MaterialIcons-Regular.otf'),
        ]) {
          final loader = FontLoader(spec.$1)
            ..addFont(
              File('$root/bin/cache/artifacts/material_fonts/${spec.$2}')
                  .readAsBytes()
                  .then(ByteData.sublistView),
            );
          await loader.load();
        }
      });
    }
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final key = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: PortfolioApp(repository: DemoRepository()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(tagline), findsOneWidget);
    await capture(tester, key, 'overview');
    await tester.tap(find.text('Workspace'));
    await tester.pumpAndSettle();
    await capture(tester, key, 'workspace');
    await tester.enterText(find.byKey(const Key('search')), "SKU-1001");
    await tester.pumpAndSettle();
    await tester.tap(find.text("USB-C Cable"));
    await tester.pumpAndSettle();
    await capture(tester, key, 'detail');
    if (actionType != 'advance') {
      await tester.enterText(find.byKey(const Key('action-input')), "-5");
    }
    await tester.ensureVisible(find.widgetWithText(FilledButton, actionLabel));
    await tester.tap(find.widgetWithText(FilledButton, actionLabel));
    await tester.pumpAndSettle();
    expect(find.text('Revision 1'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Insights'));
    await tester.pumpAndSettle();
    expect(find.text('Status breakdown'), findsOneWidget);
    await capture(tester, key, 'insights');
  });
}
