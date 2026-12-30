import 'package:flutter/foundation.dart';
import '../models/transaction.dart';
import '../services/api_client.dart';
import '../services/finance_service.dart';

/// The transactions list with filter, search, paging, and save/delete.
class TransactionProvider extends ChangeNotifier {
  final FinanceService _service = FinanceService();
  final List<TransactionItem> _items = [];

  bool _loading = true; // true until the first load finishes
  bool _loadingMore = false;
  String? _error;
  int _page = 1;
  int _pages = 1;
  int _total = 0;
  String? _typeFilter; // null = all, otherwise 'income' or 'expense'
  String _search = '';
  int _requestId = 0; // ignore answers that arrive late
  bool _disposed = false;

  List<TransactionItem> get items => List.unmodifiable(_items);
  bool get loading => _loading;
  bool get loadingMore => _loadingMore;
  String? get error => _error;
  bool get hasMore => _page < _pages;
  int get total => _total;
  String? get typeFilter => _typeFilter;

  /// Forget everything (used on logout) and ignore any request still running.
  void clear() {
    _requestId++;
    _items.clear();
    _page = 1;
    _pages = 1;
    _total = 0;
    _typeFilter = null;
    _search = '';
    _error = null;
    _loading = true;
    _loadingMore = false;
    _notify();
  }

  /// Loads page 1 again. [silent] keeps the current list visible while loading.
  Future<void> load({bool silent = false}) async {
    final id = ++_requestId;
    if (!silent) {
      _loading = true;
      _error = null;
      _notify();
    }
    try {
      final r = await _service.getTransactions(
          page: 1, type: _typeFilter, search: _search);
      if (id != _requestId) return;
      _items
        ..clear()
        ..addAll(r.items);
      _page = r.page;
      _pages = r.pages;
      _total = r.total;
      _error = null;
    } on ApiException catch (e) {
      if (id != _requestId) return;
      _error = e.message;
    } catch (_) {
      if (id != _requestId) return;
      _error = 'Could not load transactions.';
    }
    _loading = false;
    _notify();
  }

  /// Loads the next page. Returns an error message or null.
  Future<String?> loadMore() async {
    if (_loadingMore || _loading || !hasMore) return null;
    _loadingMore = true;
    _notify();
    String? error;
    try {
      final r = await _service.getTransactions(
          page: _page + 1, type: _typeFilter, search: _search);
      _items.addAll(r.items);
      _page = r.page;
      _pages = r.pages;
      _total = r.total;
    } on ApiException catch (e) {
      error = e.message;
    } catch (_) {
      error = 'Could not load more transactions.';
    }
    _loadingMore = false;
    _notify();
    return error;
  }

  Future<void> setFilter(String? type) async {
    if (type == _typeFilter) return;
    _typeFilter = type;
    await load();
  }

  Future<void> setSearch(String query) async {
    if (query.trim() == _search) return;
    _search = query.trim();
    await load();
  }

  /// Creates (id == null) or updates a transaction. Returns an error or null.
  Future<String?> save({
    String? id,
    required double amount,
    required String categoryId,
    required DateTime date,
    required String note,
  }) async {
    try {
      if (id == null) {
        await _service.createTransaction(
            amount: amount, categoryId: categoryId, date: date, note: note);
      } else {
        await _service.updateTransaction(id,
            amount: amount, categoryId: categoryId, date: date, note: note);
      }
      await load(silent: true);
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Could not save the transaction.';
    }
  }

  /// Removes the row at once, then tells the server. Puts it back on failure.
  Future<String?> delete(TransactionItem item) async {
    final index = _items.indexWhere((t) => t.id == item.id);
    if (index >= 0) {
      _items.removeAt(index);
      _total--;
      _notify();
    }
    try {
      await _service.deleteTransaction(item.id);
      return null;
    } on ApiException catch (e) {
      _restore(index, item);
      return e.message;
    } catch (_) {
      _restore(index, item);
      return 'Could not delete the transaction.';
    }
  }

  void _restore(int index, TransactionItem item) {
    if (index < 0) return;
    _items.insert(index.clamp(0, _items.length).toInt(), item);
    _total++;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
