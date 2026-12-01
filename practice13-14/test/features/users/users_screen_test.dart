import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:users_api/features/users/fake_user_repository.dart';
import 'package:users_api/features/users/users_model.dart';
import 'package:users_api/features/users/users_screen.dart';

void main() {
  testWidgets('shows the offline view and retries the same repository', (
    tester,
  ) async {
    final repo = FakeUserRepository(
      fail: true,
      delay: const Duration(milliseconds: 100),
    );
    final model = UsersModel(repo);
    final first = model.load();
    await tester.pump(const Duration(milliseconds: 100));
    await first;
    await tester.pumpWidget(
      MaterialApp(
        home: ChangeNotifierProvider.value(
          value: model,
          child: const UsersScreen(),
        ),
      ),
    );
    expect(find.text('No connection'), findsOneWidget);
    repo.fail = false;
    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('Leanne Graham'), findsOneWidget);
  });
}
