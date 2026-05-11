import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smart_agri_app/app.dart';
import 'package:smart_agri_app/data/farm_repository.dart';

void main() {
  testWidgets('launches from splash to dashboard', (tester) async {
    GoogleFonts.config.allowRuntimeFetching = false;

    await tester.pumpWidget(
      SmartPlantApp(repository: DemoFarmRepository(), firebaseEnabled: false),
    );

    expect(find.textContaining('Smart Plant'), findsWidgets);

    await tester.pump(const Duration(milliseconds: 1500));
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();

    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('Quick Overview'), findsOneWidget);
  });

  testWidgets('mobile navigation renders core screens', (tester) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      SmartPlantApp(repository: DemoFarmRepository(), firebaseEnabled: false),
    );

    await tester.pump(const Duration(milliseconds: 1500));
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();

    expect(find.text('Dashboard'), findsOneWidget);
    await tester.tap(find.text('Analytics'));
    await tester.pumpAndSettle();
    expect(find.text('Day'), findsOneWidget);

    await tester.tap(find.text('Control'));
    await tester.pumpAndSettle();
    expect(find.text('Manual Control'), findsOneWidget);
  });

  testWidgets('desktop add device screen renders without overflow', (
    tester,
  ) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      SmartPlantApp(repository: DemoFarmRepository(), firebaseEnabled: false),
    );

    await tester.pump(const Duration(milliseconds: 1500));
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add Device'));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Searching for devices...'), findsOneWidget);
    expect(find.text('Devices Found'), findsOneWidget);
    expect(find.text('Connect'), findsOneWidget);
  });
}
