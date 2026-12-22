import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common.dart';
import '../data/catalog_repository.dart';
import 'tire_card.dart';

class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  late final _text = TextEditingController(text: ref.read(searchQueryProvider).text ?? '');

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _set(SearchQuery q) => ref.read(searchQueryProvider.notifier).set(q);

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final q = ref.watch(searchQueryProvider);
    ref.listen(searchQueryProvider, (_, next) {
      if (_text.text.trim() != (next.text ?? '')) _text.text = next.text ?? '';
    });
    final results = ref.watch(searchProvider(q));
    void submit(String v) => _set(q.copyWith(text: () => v.trim().isEmpty ? null : v.trim()));
    void reset() => _set(const SearchQuery());

    final active = <(String, SearchQuery)>[
      if (q.width != null) ('${t.width} ${q.width}', q.copyWith(width: () => null)),
      if (q.aspectRatio != null) ('${t.aspectRatio} ${q.aspectRatio}', q.copyWith(aspectRatio: () => null)),
      if (q.rim != null) ('${t.rimDiameter} ${q.rim}', q.copyWith(rim: () => null)),
      if (q.brand != null) (q.brand!, q.copyWith(brand: () => null)),
      if (q.season != null) (context.label(q.season), q.copyWith(season: () => null)),
      if (q.minPrice != null) ('≥ ${q.minPrice!.round()}', q.copyWith(minPrice: () => null)),
      if (q.maxPrice != null) ('≤ ${q.maxPrice!.round()}', q.copyWith(maxPrice: () => null)),
    ];

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(children: [
              Expanded(
                child: TextField(
                  controller: _text,
                  textInputAction: TextInputAction.search,
                  onSubmitted: submit,
                  decoration: InputDecoration(
                    hintText: t.searchTires,
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: q.text == null
                        ? null
                        : IconButton(
                            tooltip: MaterialLocalizations.of(context).clearButtonTooltip,
                            icon: const Icon(Icons.close),
                            onPressed: () => submit(''),
                          ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Badge(
                isLabelVisible: q.filterCount > 0,
                label: Text('${q.filterCount}'),
                child: IconButton.filled(
                  tooltip: t.filters,
                  style: IconButton.styleFrom(
                    backgroundColor: Road.asphalt,
                    foregroundColor: Colors.white,
                    fixedSize: const Size.square(54),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  icon: const Icon(Icons.tune),
                  onPressed: () => _openFilters(q),
                ),
              ),
            ]),
          ),
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                for (final (label, without) in active)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: InputChip(label: Text(label), selected: true, showCheckmark: false, onPressed: () => _set(without), onDeleted: () => _set(without)),
                  ),
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: FilterChip(label: Text(t.inStockOnly), selected: q.inStock, onSelected: (v) => _set(q.copyWith(inStock: v))),
                ),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => ref.refresh(searchProvider(q).future),
              child: AsyncView(
                value: results,
                onRetry: () => ref.invalidate(searchProvider(q)),
                builder: (list) => list.isEmpty
                    ? ListView(children: [
                        const SizedBox(height: 40),
                        EmptyView(
                          message: t.noResults,
                          icon: Icons.search_off,
                          action: OutlinedButton(onPressed: reset, child: Text(t.clearFilters)),
                        ),
                      ])
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 16),
                        itemCount: list.length + 1,
                        itemBuilder: (_, i) => i == 0
                            ? Padding(
                                padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
                                child: Text(t.tireCount(list.length), style: context.text.bodySmall),
                              )
                            : TireCard(list[i - 1]),
                      ),
              ),
            ),
          ),
        ]),
      ),
    );
  }

  Future<void> _openFilters(SearchQuery q) async {
    final result = await showModalBottomSheet<SearchQuery>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      useRootNavigator: true,
      builder: (_) => _FilterSheet(initial: q),
    );
    if (result != null) _set(result);
  }
}

class _FilterSheet extends ConsumerStatefulWidget {
  const _FilterSheet({required this.initial});
  final SearchQuery initial;

  @override
  ConsumerState<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends ConsumerState<_FilterSheet> {
  late SearchQuery _q = widget.initial;
  late final _min = TextEditingController(text: widget.initial.minPrice?.round().toString() ?? '');
  late final _max = TextEditingController(text: widget.initial.maxPrice?.round().toString() ?? '');

  @override
  void dispose() {
    _min.dispose();
    _max.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    Widget group<T>(String title, List<T> options, T? value, ValueChanged<T?> onChanged) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(padding: const EdgeInsets.only(top: 18, bottom: 8), child: Text(title, style: context.text.titleSmall)),
            Wrap(spacing: 8, runSpacing: 4, children: [
              for (final o in options)
                ChoiceChip(
                  label: Text(context.label(o)),
                  showCheckmark: false,
                  selected: o == value,
                  onSelected: (on) => setState(() => onChanged(on ? o : null)),
                ),
            ]),
          ],
        );
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: AsyncView(
        value: ref.watch(filtersProvider),
        onRetry: () => ref.invalidate(filtersProvider),
        builder: (f) => Column(mainAxisSize: MainAxisSize.min, children: [
          Flexible(
            child: ListView(shrinkWrap: true, padding: const EdgeInsets.fromLTRB(20, 0, 20, 20), children: [
              Text(t.filters, style: context.text.titleLarge),
              group<int>(t.width, List<int>.from(f['widths']), _q.width, (v) => _q = _q.copyWith(width: () => v)),
              group<int>(t.aspectRatio, List<int>.from(f['aspect_ratios']), _q.aspectRatio, (v) => _q = _q.copyWith(aspectRatio: () => v)),
              group<int>(t.rimDiameter, List<int>.from(f['rim_diameters']), _q.rim, (v) => _q = _q.copyWith(rim: () => v)),
              group<String>(t.brand, List<String>.from(f['brands']), _q.brand, (v) => _q = _q.copyWith(brand: () => v)),
              group<String>(t.season, List<String>.from(f['seasons']), _q.season, (v) => _q = _q.copyWith(season: () => v)),
              const SizedBox(height: 20),
              Row(children: [
                Expanded(child: TextField(controller: _min, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: t.minPrice))),
                const SizedBox(width: 12),
                Expanded(child: TextField(controller: _max, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: t.maxPrice))),
              ]),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: _q.inStock,
                title: Text(t.inStockOnly),
                onChanged: (v) => setState(() => _q = _q.copyWith(inStock: v)),
              ),
            ]),
          ),
          BottomBar(
            child: Row(children: [
              TextButton(onPressed: () => Navigator.pop(context, SearchQuery(text: widget.initial.text)), child: Text(t.clearFilters)),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: () => Navigator.pop(
                    context,
                    _q.copyWith(minPrice: () => double.tryParse(_min.text), maxPrice: () => double.tryParse(_max.text)),
                  ),
                  child: Text(t.showResults),
                ),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}
