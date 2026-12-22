import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/config/app_config.dart';
import '../../../core/config/env.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common.dart';
import '../../orders/data/orders_repository.dart';
import '../../orders/presentation/order_progress.dart';
import '../../profile/data/profile_repository.dart';
import '../../tires/data/catalog_repository.dart';
import '../../tires/presentation/size_finder.dart';
import '../../tires/presentation/tire_card.dart';

/// Home screen. Which blocks appear, their order, titles, banners and the announcement are all
/// controlled from the desk "Customer App Control" page.
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final lang = Localizations.localeOf(context).languageCode;
    final config = ref.watch(appConfigProvider).value ?? AppConfig.fallback;

    String? title(Map<String, dynamic> s, String fallback) {
      final v = lang == 'ar' ? (s['title_ar'] ?? s['title']) : s['title'];
      return (v is String && v.isNotEmpty) ? v : fallback;
    }

    final blocks = <Widget>[];
    for (final s in config.sections) {
      switch (s['section']) {
        case 'Announcement':
          final text = config.announcement(lang);
          if (text != null) {
            blocks.add(Card(
              margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              color: context.colors.primaryContainer,
              child: ListTile(leading: const Icon(Icons.campaign_outlined), title: Text(text)),
            ));
          }
        case 'Banners':
          if (config.banners.isNotEmpty) {
            blocks.add(Padding(
              padding: const EdgeInsets.only(top: 12),
              child: SizedBox(
                height: 160,
                child: PageView(
                  controller: PageController(viewportFraction: .9),
                  children: [for (final b in config.banners) _Banner(b, lang)],
                ),
              ),
            ));
          }
        case 'Services':
          blocks.add(_Heading(title(s, t.serviceShortcuts)!));
          blocks.add(_Services(enabled: config.services));
        case 'Promotions':
          // An empty "offers" heading helps nobody.
          if ((ref.watch(promotionsProvider).value ?? const []).isNotEmpty) {
            blocks.add(_Heading(title(s, t.activeOffers)!));
            blocks.add(const _Promotions());
          }
        case 'Brands':
          blocks.add(_Heading(title(s, t.popularBrands)!));
          blocks.add(const _Brands());
        case 'Featured':
          blocks.add(_Heading(title(s, t.featured)!, onSeeAll: () {
            ref.read(searchQueryProvider.notifier).set(const SearchQuery());
            context.go('/search');
          }));
          blocks.add(const _Featured());
      }
    }

    final unread = (ref.watch(notificationsProvider).value ?? const []).where((n) => n['is_read'] != 1).length;
    return Scaffold(
      appBar: AppBar(
        title: Text(t.appTitle, style: context.text.headlineSmall),
        actions: [
          IconButton(tooltip: t.support, icon: const Icon(Icons.support_agent), onPressed: () => context.push('/support')),
          IconButton(
            tooltip: t.notifications,
            icon: Badge(isLabelVisible: unread > 0, label: Text('$unread'), child: const Icon(Icons.notifications_outlined)),
            onPressed: () => context.push('/notifications'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(promotionsProvider);
          ref.invalidate(featuredProvider);
          ref.invalidate(popularBrandsProvider);
          ref.invalidate(notificationsProvider);
          ref.invalidate(ordersProvider);
          ref.invalidate(appConfigProvider);
          await ref.read(appConfigProvider.future);
        },
        child: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
          const Padding(padding: EdgeInsets.fromLTRB(16, 4, 16, 0), child: SizeFinder()),
          const _CurrentOrder(),
          ...blocks,
        ]),
      ),
    );
  }
}

/// The newest order still on its way, so its progress is one glance (and one tap) away.
class _CurrentOrder extends ConsumerWidget {
  const _CurrentOrder();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final open = (ref.watch(ordersProvider('current')).value ?? const <Map<String, dynamic>>[])
        .where((o) => o['status'] != 'Delivered')
        .toList();
    if (open.isEmpty) return const SizedBox.shrink();
    // A delivery already on the road matters more than a newer unpaid order.
    final o = open.firstWhere((o) => o['status'] == 'Out for Delivery', orElse: () => open.first);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _Heading(context.t.currentOrder, onSeeAll: open.length > 1 ? () => context.go('/orders') : null),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Card(
          child: InkWell(
            onTap: () => context.push('/orders/${o['name']}'),
            child: Padding(padding: const EdgeInsets.all(14), child: OrderProgress(order: o)),
          ),
        ),
      ),
    ]);
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text, {this.onSeeAll});
  final String text;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 18, 8, 2),
        child: SizedBox(
          height: 48,
          child: Row(children: [
            Expanded(child: Text(text, style: context.text.titleMedium)),
            if (onSeeAll != null) TextButton(onPressed: onSeeAll, child: Text(context.t.seeAll)),
          ]),
        ),
      );
}

class _Banner extends ConsumerWidget {
  const _Banner(this.b, this.lang);
  final Map<String, dynamic> b;
  final String lang;

  void _open(BuildContext context, WidgetRef ref) {
    final value = '${b['link_value'] ?? ''}';
    switch (b['link_type']) {
      case 'Product':
        context.push('/product/${Uri.encodeComponent(value)}');
      case 'Brand':
        ref.read(searchQueryProvider.notifier).set(SearchQuery(brand: value));
        context.go('/search');
      case 'Search':
        context.go('/search');
      case 'Promotion':
        context.push('/promotions');
      case 'URL':
        if (value.startsWith('https://')) launchUrl(Uri.parse(value), mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = (lang == 'ar' ? (b['title_ar'] ?? b['title']) : b['title']) ?? '';
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      color: Road.asphalt,
      child: InkWell(
        onTap: () => _open(context, ref),
        child: Stack(fit: StackFit.expand, children: [
          if (b['image'] != null)
            Image.network(Env.imageUrl('${b['image']}'), fit: BoxFit.cover, errorBuilder: (_, _, _) => const SizedBox()),
          Align(
            alignment: AlignmentDirectional.bottomStart,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              color: Colors.black.withValues(alpha: .55),
              child: Text('$text', style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white)),
            ),
          ),
        ]),
      ),
    );
  }
}

class _Services extends StatelessWidget {
  const _Services({required this.enabled});
  final List<String> enabled;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final all = [
      (Icons.build_circle_outlined, t.installation, 'Installation'),
      (Icons.handyman_outlined, t.repair, 'Repair'),
      (Icons.swap_horiz, t.replacement, 'Replacement'),
      (Icons.assignment_return_outlined, t.tireReturn, 'Return'),
    ].where((s) => enabled.contains(s.$3));
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Card(
        child: IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            for (final (icon, label, type) in all)
              Expanded(
                child: InkWell(
                  onTap: () => type == 'Return' ? context.go('/orders') : context.push('/services/new?type=$type'),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 4),
                    child: Column(children: [
                      Icon(icon, size: 30, color: context.colors.primary),
                      const SizedBox(height: 8),
                      Text(label, textAlign: TextAlign.center, style: context.text.bodySmall?.copyWith(fontWeight: FontWeight.w700, color: context.colors.onSurface)),
                    ]),
                  ),
                ),
              ),
          ]),
        ),
      ),
    );
  }
}

class _Promotions extends ConsumerWidget {
  const _Promotions();

  @override
  Widget build(BuildContext context, WidgetRef ref) => SizedBox(
        height: 96,
        child: ref.watch(promotionsProvider).maybeWhen(
              data: (list) => ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  for (final p in list)
                    Container(
                      width: 270,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      child: Card(
                        child: ListTile(
                          leading: Icon(Icons.local_offer, color: context.colors.tertiary),
                          title: Text('${p['title']}', maxLines: 1, overflow: TextOverflow.ellipsis),
                          subtitle: Text('${p['description'] ?? ''}', maxLines: 2, overflow: TextOverflow.ellipsis),
                          onTap: () => context.push('/promotions'),
                        ),
                      ),
                    ),
                ],
              ),
              orElse: () => const SizedBox.shrink(),
            ),
      );
}

class _Brands extends ConsumerWidget {
  const _Brands();

  @override
  Widget build(BuildContext context, WidgetRef ref) => SizedBox(
        height: 48,
        child: ref.watch(popularBrandsProvider).maybeWhen(
              data: (list) => ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  for (final b in list)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: ActionChip(
                        label: Text('${b['name']}'),
                        onPressed: () {
                          ref.read(searchQueryProvider.notifier).set(SearchQuery(brand: '${b['name']}'));
                          context.go('/search');
                        },
                      ),
                    ),
                ],
              ),
              orElse: () => const SizedBox.shrink(),
            ),
      );
}

class _Featured extends ConsumerWidget {
  const _Featured();

  @override
  Widget build(BuildContext context, WidgetRef ref) => AsyncView(
        value: ref.watch(featuredProvider),
        onRetry: () => ref.invalidate(featuredProvider),
        builder: (list) => Column(children: [for (final tire in list) TireCard(tire)]),
      );
}
