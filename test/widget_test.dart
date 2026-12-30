import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tecnostore_app/main.dart';
import 'package:tecnostore_app/screens/auth/login_screen.dart';

void main() {
  testWidgets('Sin sesión guardada, la app abre en el login', (tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const TecnoStoreApp());
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
