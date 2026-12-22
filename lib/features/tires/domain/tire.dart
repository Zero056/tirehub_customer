/// Tire as returned by the catalog API (display data only – binding prices come from a quote).
class Tire {
  Tire(this.raw);
  final Map<String, dynamic> raw;

  factory Tire.fromJson(Map<String, dynamic> json) => Tire(json);

  String get sku => raw['sku'] ?? '';
  String get brand => raw['brand'] ?? '';
  String get model => raw['model_name'] ?? '';
  String get size => raw['size'] ?? '';
  String get season => raw['season'] ?? '';
  int? get loadIndex => raw['load_index'];
  String? get speedRating => raw['speed_rating'];
  String? get origin => raw['country_of_origin'];
  String? get image => raw['image'];
  List<String> get images => [for (final i in (raw['images'] as List? ?? const [])) '$i'];
  double? get price => (raw['price'] as num?)?.toDouble();
  String? get currency => raw['currency'];
  bool get available => raw['available'] == true;
  int? get deliveryDays => raw['delivery_estimate_days'] ?? raw['lead_days'];
  Map<String, dynamic>? get warranty => raw['warranty'] as Map<String, dynamic>?;
  /// Size plus load/speed rating, as printed on the sidewall.
  String get marking => '$size ${loadIndex ?? ''}${speedRating ?? ''}'.trim();
  String get title => '$brand $model';
}
