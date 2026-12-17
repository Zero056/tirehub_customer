import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/common.dart';
import '../data/catalog_repository.dart';
import 'tire_card.dart';

class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key, this.initialBrand});
  final String? initialBrand;

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  late SearchQuery _q = SearchQuery(brand: widget.initialBrand);
  final _text = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final results = ref.watch(searchProvider(_q));
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _text,
          decoration: InputDecoration(hintText: t.search, border: InputBorder.none),
          textInputAction: TextInputAction.search,
          onSubmitted: (v) => setState(() => _q = _copy(text: v.trim().isEmpty ? null : v.trim())),
        ),
        actions: [IconButton(icon: const Icon(Icons.tune), onPressed: _openFilters)],
      ),
      body: AsyncView(
        value: results,
        onRetry: () => ref.invalidate(searchProvider(_q)),
        builder: (list) => list.isEmpty
            ? EmptyView(message: t.noResults, icon: Icons.search_off)
            : ListView(children: [for (final tire in list) TireCard(tire)]),
      ),
    );
  }

  SearchQuery _copy({int? width, int? aspectRatio, int? rim, String? brand, String? season, double? minPrice,
          double? maxPrice, bool? inStock, String? text, bool reset = false}) =>
      SearchQuery(
        width: reset ? width : width ?? _q.width,
        aspectRatio: reset ? aspectRatio : aspectRatio ?? _q.aspectRatio,
        rim: reset ? rim : rim ?? _q.rim,
        brand: reset ? brand : brand ?? _q.brand,
        season: reset ? season : season ?? _q.season,
        minPrice: reset ? minPrice : minPrice ?? _q.minPrice,
        maxPrice: reset ? maxPrice : maxPrice ?? _q.maxPrice,
        inStock: inStock ?? _q.inStock,
        text: text ?? _q.text,
      );

  Future<void> _openFilters() async {
    final result = await showModalBottomSheet<SearchQuery>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _FilterSheet(initial: _q),
    );
    if (result != null) setState(() => _q = result);
  }
}

class _FilterSheet extends ConsumerStatefulWidget {
  const _FilterSheet({required this.initial});
  final SearchQuery initial;

  @override
  ConsumerState<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends ConsumerState<_FilterSheet> {
  late int? width = widget.initial.width, aspect = widget.initial.aspectRatio, rim = widget.initial.rim;
  late String? brand = widget.initial.brand, season = widget.initial.season;
  late bool inStock = widget.initial.inStock;
  late final minC = TextEditingController(text: widget.initial.minPrice?.toString() ?? '');
  late final maxC = TextEditingController(text: widget.initial.maxPrice?.toString() ?? '');

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final filters = ref.watch(filtersProvider);
    Widget drop<T>(String label, T? value, List<T> options, ValueChanged<T?> onChanged) => DropdownButtonFormField<T?>(
          initialValue: value,
          decoration: InputDecoration(labelText: label),
          items: [
            DropdownMenuItem<T?>(value: null, child: Text(t.any)),
            for (final o in options) DropdownMenuItem<T?>(value: o, child: Text('$o')),
          ],
          onChanged: onChanged,
        );
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.viewInsetsOf(context).bottom + 16),
      child: AsyncView(
        value: filters,
        builder: (f) => Column(mainAxisSize: MainAxisSize.min, children: [
          Row(children: [
            Expanded(child: drop<int>(t.width, width, List<int>.from(f['widths']), (v) => setState(() => width = v))),
            const SizedBox(width: 8),
            Expanded(child: drop<int>(t.aspectRatio, aspect, List<int>.from(f['aspect_ratios']), (v) => setState(() => aspect = v))),
            const SizedBox(width: 8),
            Expanded(child: drop<int>(t.rimDiameter, rim, List<int>.from(f['rim_diameters']), (v) => setState(() => rim = v))),
          ]),
          drop<String>(t.brand, brand, List<String>.from(f['brands']), (v) => setState(() => brand = v)),
          drop<String>(t.season, season, List<String>.from(f['seasons']), (v) => setState(() => season = v)),
          Row(children: [
            Expanded(child: TextField(controller: minC, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: t.minPrice))),
            const SizedBox(width: 8),
            Expanded(child: TextField(controller: maxC, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: t.maxPrice))),
          ]),
          SwitchListTile(value: inStock, title: Text(t.inStockOnly), onChanged: (v) => setState(() => inStock = v)),
          FilledButton(
            onPressed: () => Navigator.pop(
              context,
              SearchQuery(
                width: width, aspectRatio: aspect, rim: rim, brand: brand, season: season, inStock: inStock,
                minPrice: double.tryParse(minC.text), maxPrice: double.tryParse(maxC.text), text: widget.initial.text,
              ),
            ),
            child: Text(t.apply),
          ),
        ]),
      ),
    );
  }
}
