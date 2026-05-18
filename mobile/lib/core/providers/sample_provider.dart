import 'package:flutter/material.dart';

import '../models/cart_summary.dart';
import '../repositories/sample_repository.dart';
class SampleProvider extends ChangeNotifier {
  final SampleRepository repository;

  CartSummary? _cart;
  bool _loading = false;
  SampleProvider({SampleRepository? repository}) : repository = repository ?? SampleRepository();
  CartSummary? get cart => _cart;
  bool get loading => _loading;
  int get cartCount => _cart?.count ?? 0;

  Future<void> loadCart() async {
    _loading = true;
    notifyListeners();
    try {
      _cart = await repository.fetchCartSummary();
    } catch (_) {
      // ignore errors for now — consumer can handle empty state
    }
    _loading = false;
    notifyListeners();
  }
}
