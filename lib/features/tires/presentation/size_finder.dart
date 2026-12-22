import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/tire_art.dart';
import '../data/catalog_repository.dart';

/// Pick one value from a short list. Returns null when dismissed.
Future<int?> pickNumber(BuildContext context, {required String title, required List<int> options, int? selected}) =>
    showModalBottomSheet<int>(
      context: context,
      useRootNavigator: true,
      builder: (c) => SafeArea(
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: c.text.titleLarge),
            const SizedBox(height: 16),
            Wrap(spacing: 10, runSpacing: 10, children: [
              for (final o in options)
                SizedBox(
                  width: 84,
                  height: 56,
                  child: o == selected
                      ? FilledButton(onPressed: () => Navigator.pop(c, o), child: Text('$o'))
                      : OutlinedButton(onPressed: () => Navigator.pop(c, o), child: Text('$o')),
                ),
            ]),
          ]),
        ),
      ),
    );

/// Tire size entry laid out the way the size is printed on a sidewall: 205 / 55 R 16.
/// Choosing one number moves straight on to the next missing one.
class SizeFinder extends ConsumerStatefulWidget {
  const SizeFinder({super.key});

  @override
  ConsumerState<SizeFinder> createState() => _SizeFinderState();
}

class _SizeFinderState extends ConsumerState<SizeFinder> {
  final _values = <int?>[null, null, null];

  Future<void> _pick(int start) async {
    final t = context.t;
    Map<String, dynamic>? f;
    if (!await guard(context, () async => f = await ref.read(filtersProvider.future))) {
      ref.invalidate(filtersProvider);
      return;
    }
    final titles = [t.width, t.aspectRatio, t.rimDiameter];
    const keys = ['widths', 'aspect_ratios', 'rim_diameters'];
    int? next = start;
    while (next != null) {
      final i = next;
      if (!mounted) return;
      final v = await pickNumber(context, title: titles[i], options: List<int>.from(f![keys[i]] as List), selected: _values[i]);
      if (v == null || !mounted) return;
      setState(() => _values[i] = v);
      final missing = _values.indexOf(null);
      next = missing < 0 ? null : missing;
    }
  }

  void _search() {
    ref.read(searchQueryProvider.notifier).set(SearchQuery(width: _values[0], aspectRatio: _values[1], rim: _values[2]));
    context.go('/search');
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    Widget slot(int i, String label) => Expanded(
          child: Semantics(
            button: true,
            label: '$label ${_values[i] ?? ''}',
            excludeSemantics: true,
            child: Material(
              color: Colors.white.withValues(alpha: .1),
              borderRadius: BorderRadius.circular(10),
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => _pick(i),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Column(children: [
                    Text(
                      _values[i]?.toString() ?? '–',
                      style: context.text.headlineMedium?.copyWith(color: _values[i] == null ? const Color(0xFF9FB0BC) : Road.lane),
                    ),
                    Text(label, maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: context.text.bodySmall?.copyWith(color: const Color(0xFFD3DCE2))),
                  ]),
                ),
              ),
            ),
          ),
        );
    Widget mark(String s) => SizedBox(
          width: 26,
          child: Text(s, textAlign: TextAlign.center, style: context.text.headlineSmall?.copyWith(color: Colors.white)),
        );
    return Card(
      color: Road.asphalt,
      child: Stack(children: [
        const PositionedDirectional(end: -56, top: -70, child: TireArt(size: 190, marking: '205/55R16 91V')),
        Padding(
          padding: const EdgeInsets.all(18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 116),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(t.findYourSize, style: context.text.headlineSmall?.copyWith(color: Colors.white)),
                const SizedBox(height: 4),
                Text(t.sizeHint, style: context.text.bodyMedium?.copyWith(color: const Color(0xFFD3DCE2))),
              ]),
            ),
            const SizedBox(height: 22),
            // A tire size is always read left to right, in Arabic too.
            Directionality(
              textDirection: TextDirection.ltr,
              child: Row(children: [
                slot(0, t.width),
                mark('/'),
                slot(1, t.aspectRatio),
                mark('R'),
                slot(2, t.rimDiameter),
              ]),
            ),
            const SizedBox(height: 14),
            FilledButton(
              onPressed: _values.every((v) => v == null) ? () => _pick(0) : _search,
              child: Text(t.findTires),
            ),
          ]),
        ),
      ]),
    );
  }
}
