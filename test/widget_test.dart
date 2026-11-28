import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sfu_mobile_app/main.dart';
import 'package:sfu_mobile_app/src/portal.dart';
import 'package:sfu_mobile_app/src/style.dart';

void main() {
  Future<void> tap(WidgetTester tester, String label) async {
    final target = find.text(label).last;
    if (find.text(label).evaluate().isEmpty) {
      await tester.scrollUntilVisible(
        find.text(label),
        250,
        scrollable: find.byType(Scrollable).first,
      );
    }
    await tester.pumpAndSettle();
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  Future<void> open(WidgetTester tester, int page) async {
    await tester.tap(find.byTooltip('Open navigation'));
    await tester.pumpAndSettle();
    await tap(tester, sections[page].toUpperCase());
  }

  test('Tuition figures reconcile with every fee row', () {
    expect(originalTotal, 28500);
    expect(discountTotal, 8550);
    expect(remainingTotal, 19950);
    expect(fees.fold<int>(0, (sum, fee) => sum + fee.balance), remainingTotal);
  });
  testWidgets('Login enters dashboard directly and logout returns to login', (
    tester,
  ) async {
    await tester.pumpWidget(const SfuApp());
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'student@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'sample123');
    await tap(tester, 'Log in');
    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('₱19,950'), findsOneWidget);
    await tester.tap(find.byTooltip('Open navigation'));
    await tester.pumpAndSettle();
    await tap(tester, 'Log out');
    expect(find.text('Log in'), findsOneWidget);
  });
  testWidgets('Sign up validates matching password and opens dashboard', (
    tester,
  ) async {
    await tester.pumpWidget(const SfuApp());
    await tap(tester, 'Sign up');
    for (var i = 0; i < 4; i++) {
      await tester.enterText(
        find.byType(TextFormField).at(i),
        ['student@example.com', 'Student', 'sample123', 'different'][i],
      );
    }
    await tap(tester, 'Create Account');
    expect(find.text('Passwords do not match'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).at(3), 'sample123');
    await tap(tester, 'Create Account');
    expect(find.text('Dashboard'), findsOneWidget);
  });
  testWidgets('Settings save and cancel session preferences', (tester) async {
    await tester.pumpWidget(MaterialApp(theme: sfuTheme, home: const Portal()));
    await open(tester, 3);
    await tester.ensureVisible(find.byType(Switch).first);
    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Unsaved changes'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Unsaved changes'), findsOneWidget);
    await tap(tester, 'CANCEL');
    expect((tester.widget(find.byType(Switch).first) as Switch).value, isTrue);
    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();
    await tap(tester, 'SAVE CHANGES');
    expect(find.text('All changes saved'), findsOneWidget);
    expect((tester.widget(find.byType(Switch).first) as Switch).value, isFalse);
  });
  testWidgets('Personal information edits persist between screens', (
    tester,
  ) async {
    await tester.pumpWidget(MaterialApp(theme: sfuTheme, home: const Portal()));
    await open(tester, 2);
    await tap(tester, 'EDIT INFORMATION');
    await tester.enterText(find.byType(TextFormField).first, 'Alex Student');
    await tap(tester, 'Save');
    expect(find.text('Alex Student'), findsWidgets);
    await open(tester, 0);
    await open(tester, 2);
    expect(find.text('Alex Student'), findsWidgets);
  });
  testWidgets('Photo selection updates avatar; cancel and error preserve it', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    const channel = MethodChannel('sfu/photos');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    addTearDown(() {
      debugDefaultTargetPlatformOverride = null;
      messenger.setMockMethodCallHandler(channel, null);
    });
    final bytes = (await rootBundle.load('assets/ui/avatar.png')).buffer
        .asUint8List();
    Object? response = bytes;
    messenger.setMockMethodCallHandler(channel, (call) async {
      expect(call.method, 'pickProfilePhoto');
      if (response is PlatformException) throw response;
      return response;
    });
    await tester.pumpWidget(MaterialApp(theme: sfuTheme, home: const Portal()));
    await open(tester, 2);
    expect(
      tester.widget<CircleAvatar>(find.byType(CircleAvatar)).backgroundImage,
      isA<AssetImage>(),
    );
    await tap(tester, 'Change Photo');
    final selected = tester
        .widget<CircleAvatar>(find.byType(CircleAvatar))
        .backgroundImage;
    expect(selected, isA<MemoryImage>());
    response = null;
    await tap(tester, 'Change Photo');
    expect(
      tester.widget<CircleAvatar>(find.byType(CircleAvatar)).backgroundImage,
      selected,
    );
    tester
        .state<ScaffoldMessengerState>(find.byType(ScaffoldMessenger))
        .removeCurrentSnackBar();
    await tester.pumpAndSettle();
    response = PlatformException(
      code: 'PHOTO_ERROR',
      message: 'Choose a valid image.',
    );
    await tap(tester, 'Change Photo');
    expect(find.text('Choose a valid image.'), findsOneWidget);
    expect(
      tester.widget<CircleAvatar>(find.byType(CircleAvatar)).backgroundImage,
      selected,
    );
    expect(tester.takeException(), isNull);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('All screens fit 320px with enlarged text', (tester) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: sfuTheme,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(1.4)),
          child: child!,
        ),
        home: const Portal(),
      ),
    );
    for (var i = 0; i < 4; i++) {
      if (i > 0) await open(tester, i);
      for (var j = 0; j < 5; j++) {
        await tester.drag(find.byType(ListView).first, const Offset(0, -400));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: sections[i]);
      }
    }
  });
}
