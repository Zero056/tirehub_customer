import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../domain/tire.dart';

class SearchQuery {
  const SearchQuery({this.width, this.aspectRatio, this.rim, this.brand, this.season, this.minPrice,
      this.maxPrice, this.inStock = false, this.text});
  final int? width, aspectRatio, rim;
  final String? brand, season, text;
  final double? minPrice, maxPrice;
  final bool inStock;

  int get filterCount => [width, aspectRatio, rim, brand, season, minPrice, maxPrice].nonNulls.length + (inStock ? 1 : 0);

  /// Wrap a value in a closure to change it; `() => null` clears it.
  SearchQuery copyWith({int? Function()? width, int? Function()? aspectRatio, int? Function()? rim,
          String? Function()? brand, String? Function()? season, double? Function()? minPrice,
          double? Function()? maxPrice, bool? inStock, String? Function()? text}) =>
      SearchQuery(
        width: width == null ? this.width : width(),
        aspectRatio: aspectRatio == null ? this.aspectRatio : aspectRatio(),
        rim: rim == null ? this.rim : rim(),
        brand: brand == null ? this.brand : brand(),
        season: season == null ? this.season : season(),
        minPrice: minPrice == null ? this.minPrice : minPrice(),
        maxPrice: maxPrice == null ? this.maxPrice : maxPrice(),
        inStock: inStock ?? this.inStock,
        text: text == null ? this.text : text(),
      );

  Map<String, dynamic> toQuery(int page) => {
        'width': width,
        'aspect_ratio': aspectRatio,
        'rim_diameter': rim,
        'brand': brand,
        'season': season,
        'min_price': minPrice,
        'max_price': maxPrice,
        'in_stock': inStock ? 1 : 0,
        'q': text,
        'page': page,
        'page_size': 20,
      };

  @override
  bool operator ==(Object other) => other is SearchQuery && other.toQuery(1).toString() == toQuery(1).toString();

  @override
  int get hashCode => toQuery(1).toString().hashCode;
}

class CatalogRepository {
  CatalogRepository(this._api);
  final ApiClient _api;

  Future<List<Tire>> search(SearchQuery q, {int page = 1}) async {
    final data = await _api.get<Map<String, dynamic>>('catalog.search', query: q.toQuery(page));
    return (data['items'] as List).map((e) => Tire.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<Tire>> featured() async {
    final data = await _api.get<List>('catalog.featured');
    return data.map((e) => Tire.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Tire> product(String sku) async =>
      Tire.fromJson(await _api.get<Map<String, dynamic>>('catalog.product', query: {'sku': sku}));

  Future<List<Map<String, dynamic>>> brands({bool popular = false}) async =>
      List<Map<String, dynamic>>.from(await _api.get<List>('catalog.brands', query: {'popular': popular ? 1 : 0}));

  Future<Map<String, dynamic>> filters() => _api.get<Map<String, dynamic>>('catalog.filters');
}

/// What the Search tab is showing. Other screens set it, then open the tab.
class SearchQueryController extends Notifier<SearchQuery> {
  @override
  SearchQuery build() => const SearchQuery();
  void set(SearchQuery query) => state = query;
}

final searchQueryProvider = NotifierProvider<SearchQueryController, SearchQuery>(SearchQueryController.new);

final catalogRepositoryProvider = Provider((ref) => CatalogRepository(ref.read(apiClientProvider)));

final featuredProvider = FutureProvider((ref) => ref.read(catalogRepositoryProvider).featured());
final popularBrandsProvider = FutureProvider((ref) => ref.read(catalogRepositoryProvider).brands(popular: true));
final filtersProvider = FutureProvider((ref) => ref.read(catalogRepositoryProvider).filters());
final productProvider = FutureProvider.family<Tire, String>((ref, sku) => ref.read(catalogRepositoryProvider).product(sku));
final searchProvider = FutureProvider.family<List<Tire>, SearchQuery>((ref, q) => ref.read(catalogRepositoryProvider).search(q));
