import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tirehub_customer/core/auth/session.dart';
import 'package:tirehub_customer/features/cart/application/cart_controller.dart';
import 'package:tirehub_customer/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _SignedOut extends SessionController {
  @override
  Future<SessionUser?> build() async => null;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('signed-out user lands on the login page', (tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [sessionProvider.overrideWith(_SignedOut.new)],
      child: const TireHubApp(),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Log in'), findsWidgets);
    expect(find.text('Create account'), findsOneWidget);
  });

  test('cart merges lines and only exposes SKU + qty to the API', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final cart = container.read(cartProvider.notifier);
    cart.add('SKU-1', 'Tire A', qty: 2);
    cart.add('SKU-1', 'Tire A', qty: 2);
    cart.add('SKU-2', 'Tire B', qty: 1);
    expect(cart.apiItems, [
      {'item': 'SKU-1', 'qty': 4},
      {'item': 'SKU-2', 'qty': 1},
    ]);
    cart.setQty('SKU-2', 0);
    expect(container.read(cartProvider).length, 1);
  });
}
