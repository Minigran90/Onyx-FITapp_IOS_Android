import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:onyx_fitapp/app.dart';
import 'package:onyx_fitapp/data/app_repository.dart';
import 'package:onyx_fitapp/data/local_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Welcome screen shows brand on first launch', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repo = AppRepository(LocalStore(prefs));

    await tester.pumpWidget(OnyxFitApp(repository: repo));
    await tester.pump();

    expect(find.textContaining('ONYX'), findsWidgets);
    await tester.pump(const Duration(milliseconds: 1700));
  });
}
