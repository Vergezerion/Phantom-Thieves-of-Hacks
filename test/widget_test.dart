import 'package:flutter_test/flutter_test.dart';
import 'package:purna_seduh/core/constants/app_constants.dart';
import 'package:purna_seduh/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('PurnaSeduhApp smoke test shows RoleSelectionView',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const PurnaSeduhApp());
    await tester.pumpAndSettle();

    expect(find.text(AppConstants.appName), findsWidgets);
    expect(find.text('Pilih jenis akun'), findsOneWidget);
  });
}
