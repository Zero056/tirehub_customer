import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CartLine {
  const CartLine({required this.sku, required this.title, required this.qty});
  final String sku;
  final String title;
  final int qty;

  CartLine copyWith({int? qty}) => CartLine(sku: sku, title: title, qty: qty ?? this.qty);
  Map<String, dynamic> toJson() => {'sku': sku, 'title': title, 'qty': qty};
  factory CartLine.fromJson(Map<String, dynamic> j) => CartLine(sku: j['sku'], title: j['title'], qty: j['qty']);
}

/// The local cart only stores SKUs and quantities. Prices are always fetched from the server.
class CartController extends Notifier<List<CartLine>> {
  static const _key = 'cart_v1';

  @override
  List<CartLine> build() {
    _load();
    return const [];
  }

  Future<void> _load() async {
    try {
      final raw = (await SharedPreferences.getInstance()).getString(_key);
      if (raw != null) {
        state = (jsonDecode(raw) as List).map((e) => CartLine.fromJson(e as Map<String, dynamic>)).toList();
      }
    } catch (_) {}
  }

  Future<void> _persist() async {
    try {
      await (await SharedPreferences.getInstance()).setString(_key, jsonEncode(state.map((e) => e.toJson()).toList()));
    } catch (_) {}
  }

  void add(String sku, String title, {int qty = 4}) {
    final i = state.indexWhere((l) => l.sku == sku);
    state = i < 0
        ? [...state, CartLine(sku: sku, title: title, qty: qty)]
        : [for (final l in state) l.sku == sku ? l.copyWith(qty: (l.qty + qty).clamp(1, 20)) : l];
    _persist();
  }

  void setQty(String sku, int qty) {
    state = qty <= 0
        ? state.where((l) => l.sku != sku).toList()
        : [for (final l in state) l.sku == sku ? l.copyWith(qty: qty.clamp(1, 20)) : l];
    _persist();
  }

  void clear() {
    state = const [];
    _persist();
  }

  List<Map<String, dynamic>> get apiItems => [for (final l in state) {'item': l.sku, 'qty': l.qty}];
}

final cartProvider = NotifierProvider<CartController, List<CartLine>>(CartController.new);
