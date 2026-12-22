import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/auth/presentation/login_page.dart';
import '../../features/auth/presentation/otp_page.dart';
import '../../features/auth/presentation/register_page.dart';
import '../../features/cart/application/cart_controller.dart';
import '../../features/cart/presentation/cart_page.dart';
import '../../features/cart/presentation/checkout_page.dart';
import '../../features/chat/presentation/chat_page.dart';
import '../../features/home/presentation/home_page.dart';
import '../../features/orders/data/orders_repository.dart';
import '../../features/orders/presentation/instapay_page.dart';
import '../../features/orders/presentation/orders_page.dart';
import '../../features/orders/presentation/tracking_page.dart';
import '../../features/profile/presentation/profile_pages.dart';
import '../../features/services/presentation/services_pages.dart';
import '../../features/support/presentation/support_pages.dart';
import '../../features/tires/presentation/product_page.dart';
import '../../features/tires/presentation/search_page.dart';
import '../auth/session.dart';
import '../widgets/common.dart';

const _publicRoutes = {'/login', '/register', '/otp', '/forgot'};

/// Re-evaluates redirects whenever the session changes.
class _SessionListenable extends ChangeNotifier {
  _SessionListenable(Ref ref) {
    ref.listen(sessionProvider, (_, _) => notifyListeners());
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    refreshListenable: _SessionListenable(ref),
    redirect: (context, state) {
      final session = ref.read(sessionProvider);
      if (session.isLoading) return null;
      final loggedIn = session.value != null;
      final public = _publicRoutes.contains(state.matchedLocation);
      if (!loggedIn && !public) return '/login';
      if (loggedIn && public) return '/';
      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (_, _) => const LoginPage()),
      GoRoute(path: '/register', builder: (_, _) => const RegisterPage()),
      GoRoute(path: '/forgot', builder: (_, _) => const ForgotPasswordPage()),
      GoRoute(
        path: '/otp',
        builder: (_, s) {
          final extra = s.extra as Map<String, String>? ?? const {};
          return OtpPage(identifier: extra['identifier'] ?? '', purpose: extra['purpose'] ?? 'login');
        },
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => _Shell(shell),
        branches: [
          StatefulShellBranch(routes: [GoRoute(path: '/', builder: (_, _) => const HomePage())]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/search', builder: (_, _) => const SearchPage()),
          ]),
          StatefulShellBranch(routes: [GoRoute(path: '/cart', builder: (_, _) => const CartPage())]),
          StatefulShellBranch(routes: [GoRoute(path: '/orders', builder: (_, _) => const OrdersPage())]),
          StatefulShellBranch(routes: [GoRoute(path: '/profile', builder: (_, _) => const ProfilePage())]),
        ],
      ),
      GoRoute(path: '/product/:sku', builder: (_, s) => ProductPage(sku: s.pathParameters['sku']!)),
      GoRoute(path: '/checkout', builder: (_, _) => const CheckoutPage()),
      GoRoute(path: '/orders/:name', builder: (_, s) => OrderDetailPage(name: s.pathParameters['name']!)),
      GoRoute(path: '/orders/:name/instapay', builder: (_, s) => InstaPayPage(order: s.pathParameters['name']!)),
      GoRoute(path: '/orders/:name/track', builder: (_, s) => TrackingPage(order: s.pathParameters['name']!)),
      GoRoute(
        path: '/orders/:name/return',
        builder: (_, s) => ReturnRequestPage(order: s.extra as Map<String, dynamic>),
      ),
      GoRoute(path: '/services', builder: (_, _) => const ServicesPage()),
      GoRoute(path: '/services/new', builder: (_, s) => ServiceRequestPage(initialType: s.uri.queryParameters['type'])),
      GoRoute(path: '/promotions', builder: (_, _) => const PromotionsPage()),
      GoRoute(path: '/addresses', builder: (_, _) => const AddressesPage()),
      GoRoute(path: '/addresses/new', builder: (_, _) => const AddressFormPage()),
      GoRoute(path: '/notifications', builder: (_, _) => const NotificationsPage()),
      GoRoute(path: '/support', builder: (_, _) => const SupportPage()),
      GoRoute(path: '/support/new', builder: (_, s) => NewTicketPage(order: s.uri.queryParameters['order'])),
      GoRoute(
        path: '/chat/:id',
        builder: (_, s) => ChatPage(conversation: s.pathParameters['id']!, title: s.uri.queryParameters['title']),
      ),
    ],
    errorBuilder: (_, s) => Scaffold(body: Center(child: Text('${s.error}'))),
  );
});

class _Shell extends ConsumerWidget {
  const _Shell(this.shell);
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final cartCount = ref.watch(cartProvider).length;
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (i) {
          if (i == 0 || i == 3) ref.invalidate(ordersProvider); // order status changes on the server
          shell.goBranch(i, initialLocation: i == shell.currentIndex);
        },
        destinations: [
          NavigationDestination(icon: const Icon(Icons.home_outlined), selectedIcon: const Icon(Icons.home), label: t.home),
          NavigationDestination(icon: const Icon(Icons.search), label: t.search),
          NavigationDestination(
            icon: Badge(isLabelVisible: cartCount > 0, label: Text('$cartCount'), child: const Icon(Icons.shopping_cart_outlined)),
            label: t.cart,
          ),
          NavigationDestination(icon: const Icon(Icons.receipt_long_outlined), selectedIcon: const Icon(Icons.receipt_long), label: t.orders),
          NavigationDestination(icon: const Icon(Icons.person_outline), selectedIcon: const Icon(Icons.person), label: t.profile),
        ],
      ),
    );
  }
}
