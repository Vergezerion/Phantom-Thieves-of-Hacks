// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:purna_seduh/core/constants/app_constants.dart';
import 'package:purna_seduh/main.dart';

void main() {
  testWidgets('PurnaSeduhApp smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const PurnaSeduhApp());

    // Verify that the app title is present.
    expect(find.text(AppConstants.appName), findsWidgets);
  });
}

