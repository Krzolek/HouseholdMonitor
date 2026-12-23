// Runs the real app on a real device, with its real database and plugins:
//   flutter test integration_test -d windows
import 'package:flutter_test/flutter_test.dart';
import 'package:household_monitor/app.dart';
import 'package:household_monitor/main.dart' as app;
import 'package:household_monitor/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('starts, saves and reads back', (tester) async {
    await app.main();
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(HouseholdApp));
    final repo = ProviderScope.containerOf(
      context,
      listen: false,
    ).read(repositoryProvider);
    final id = await repo.saveMember(
      name: 'Integration Test',
      color: 0,
      tracked: const {},
    );
    await tester.pumpAndSettle();
    expect(find.text('Integration Test'), findsWidgets);
    await repo.deleteMember(id);
    await tester.pumpAndSettle();
    expect(find.text('Integration Test'), findsNothing);
  });
}
