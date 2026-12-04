import 'dart:io';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sfu_mobile_app/main.dart';
import 'package:sfu_mobile_app/src/portal.dart';
import 'package:sfu_mobile_app/src/model.dart';
import 'package:sfu_mobile_app/src/style.dart';

void main() {
  setUpAll(() async {
    for (final entry in {
      'Montserrat': 'Montserrat.ttf',
      'Roboto': 'roboto-regular.ttf',
    }.entries) {
      await (FontLoader(
        entry.key,
      )..addFont(rootBundle.load('assets/fonts/${entry.value}'))).load();
    }
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
    SharedPreferences.setMockInitialValues({});
  });
  testWidgets('Render all seven SFU designs', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(412, 917);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final key = GlobalKey();
    Future<void> capture(String name) async {
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        for (final asset in [
          'school-logo',
          'google',
          'avatar',
          'saver',
          'amasser',
          'hoarder',
          'stockpiler',
        ]) {
          await precacheImage(
            AssetImage('assets/ui/$asset.png'),
            tester.element(find.byType(MaterialApp)),
          );
        }
      });
      await tester.pumpAndSettle();
      final render =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      await tester.runAsync(() async {
        final image = await render.toImage();
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        final file = File('build/previews/$name.png');
        await file.parent.create(recursive: true);
        await file.writeAsBytes(bytes!.buffer.asUint8List());
        image.dispose();
      });
      expect(tester.takeException(), isNull, reason: name);
    }

    await tester.pumpWidget(RepaintBoundary(key: key, child: const SfuApp()));
    await capture('login');
    await tester.ensureVisible(find.text('Sign up'));
    await tester.tap(find.text('Sign up'));
    await capture('signup');
    for (var i = 0; i < 4; i++) {
      tester.view.physicalSize = Size(412, i == 2 ? 1700 : 917);
      await tester.binding.setSurfaceSize(Size(412, i == 2 ? 1700 : 917));
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: sfuTheme,
            home: Portal(key: ValueKey(i), state: AppState()),
          ),
        ),
      );
      await tester.pumpAndSettle();
      if (i > 0) {
        await tester.tap(find.byTooltip('Open navigation'));
        await tester.pumpAndSettle();
        await tester.tap(find.text(sections[i].toUpperCase()).last);
        await tester.pumpAndSettle();
      }
      await capture(['dashboard', 'tuition', 'profile', 'settings'][i]);
    }
    await tester.tap(find.byTooltip('Open navigation'));
    await capture('navigation');
  });
}
