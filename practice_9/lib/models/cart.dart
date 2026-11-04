import 'package:flutter/foundation.dart';

import 'book.dart';

class Cart extends ChangeNotifier {
  final Map<Book, int> _qty = {};

  List<Book> get items => List.unmodifiable(_qty.keys);

  int get count => _qty.length;

  int qtyOf(Book b) => _qty[b] ?? 0;

  int get total {
    var sum = 0;
    _qty.forEach((book, qty) {
      sum += book.price * qty;
    });
    return sum;
  }

  bool add(Book b) {
    if (_qty.containsKey(b)) return false;
    _qty[b] = 1;
    notifyListeners();
    return true;
  }

  void remove(Book b) {
    _qty.remove(b);
    notifyListeners();
  }

  void increment(Book b) {
    if (!_qty.containsKey(b)) return;
    _qty[b] = _qty[b]! + 1;
    notifyListeners();
  }

  void decrement(Book b) {
    final current = _qty[b];
    if (current == null) return;
    if (current <= 1) {
      _qty.remove(b);
    } else {
      _qty[b] = current - 1;
    }
    notifyListeners();
  }

  void clear() {
    _qty.clear();
    notifyListeners();
  }
}