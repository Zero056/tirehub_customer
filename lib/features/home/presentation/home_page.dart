import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/config/app_config.dart';
import '../../../core/config/env.dart';
import '../../../core/widgets/common.dart';
import '../../orders/data/orders_repository.dart';
import '../../tires/data/catalog_repository.dart';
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
              color: Theme.of(context).colorScheme.secondaryContainer,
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
          blocks.add(_Heading(title(s, t.activeOffers)!));
          blocks.add(const _Promotions());
        case 'Brands':
          blocks.add(_Heading(title(s, t.popularBrands)!));
          blocks.add(const _Brands());
        case 'Featured':
          blocks.add(_Heading(title(s, t.featured)!));
          blocks.add(const _Featured());
      }
    }

    return Scaffold(
      appBar: AppBar(title: Text(t.appTitle), actions: [
        IconButton(icon: const Icon(Icons.support_agent), onPressed: () => context.push('/support')),
        IconButton(icon: const Icon(Icons.notifications_outlined), onPressed: () => context.push('/notifications')),
      ]),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(appConfigProvider);
          ref.invalidate(promotionsProvider);
          ref.invalidate(featuredProvider);
          ref.invalidate(popularBrandsProvider);
        },
        child: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: SearchBar(hintText: t.search, leading: const Icon(Icons.search), onTap: () => context.go('/search')),
          ),
          ...blocks,
        ]),
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
        child: Text(text, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
      );
}

class _Banner extends StatelessWidget {
  const _Banner(this.b, this.lang);
  final Map<String, dynamic> b;
  final String lang;

  void _open(BuildContext context) {
    final value = '${b['link_value'] ?? ''}';
    switch (b['link_type']) {
      case 'Product':
        context.push('/product/${Uri.encodeComponent(value)}');
      case 'Brand':
        context.go('/search?brand=${Uri.encodeComponent(value)}');
      case 'Search':
        context.go('/search');
      case 'Promotion':
        context.push('/promotions');
      case 'URL':
        if (value.startsWith('https://')) launchUrl(Uri.parse(value), mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = (lang == 'ar' ? (b['title_ar'] ?? b['title']) : b['title']) ?? '';
    return Card(
      clipBehavior: Clip.antiAlias,
      color: scheme.primaryContainer,
      child: InkWell(
        onTap: () => _open(context),
        child: Stack(fit: StackFit.expand, children: [
          if (b['image'] != null)
            Image.network(Env.imageUrl('${b['image']}'), fit: BoxFit.cover, errorBuilder: (_, _, _) => const SizedBox()),
          Align(
            alignment: AlignmentDirectional.bottomStart,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              color: Colors.black.withValues(alpha: .35),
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
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(children: [
        for (final (icon, label, type) in all)
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => type == 'Return' ? context.go('/orders') : context.push('/services/new?type=$type'),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(children: [Icon(icon, size: 32), const SizedBox(height: 4), Text(label, textAlign: TextAlign.center)]),
              ),
            ),
          ),
      ]),
    );
  }
}

class _Promotions extends ConsumerWidget {
  const _Promotions();

  @override
  Widget build(BuildContext context, WidgetRef ref) => SizedBox(
        height: 92,
        child: ref.watch(promotionsProvider).maybeWhen(
              data: (list) => ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  for (final p in list)
                    SizedBox(
                      width: 240,
                      child: Card(
                        child: ListTile(
                          leading: const Icon(Icons.local_offer),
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
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  for (final b in list)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: ActionChip(
                        label: Text('${b['name']}'),
                        onPressed: () => context.go('/search?brand=${Uri.encodeComponent('${b['name']}')}'),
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
