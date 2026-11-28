import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skyrush/main.dart';
import 'package:skyrush/screens/difficulty_screen.dart';
import 'package:skyrush/services/storage_service.dart';

void main() {
  testWidgets('SkyRush shows the splash screen and difficulty choices', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await StorageService.instance.init();

    await tester.pumpWidget(const SkyRushApp());

    expect(find.text('SKYRUSH'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 2200));

    await tester.pumpWidget(const MaterialApp(home: DifficultyScreen()));
    expect(find.text('Easy'), findsOneWidget);
    expect(find.text('Medium'), findsOneWidget);
    expect(find.text('Hard'), findsOneWidget);
    expect(find.text('START EASY'), findsOneWidget);
  });
}
