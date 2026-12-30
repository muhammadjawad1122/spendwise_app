import 'package:flutter/foundation.dart';
import '../models/transaction.dart';
import '../services/api_client.dart';
import '../services/finance_service.dart';

/// The user's categories (14 defaults created at registration + custom ones).
class CategoryProvider extends ChangeNotifier {
  final FinanceService _service = FinanceService();
  List<SpendCategory> _all = [];
  bool _loading = true; // true until the first load finishes
  String? _error;
  bool _disposed = false;

  bool get loading => _loading;
  String? get error => _error;
  List<SpendCategory> get all => _all;

  List<SpendCategory> byType(bool income) =>
      _all.where((c) => c.isIncome == income).toList();

  /// Forget everything (used on logout).
  void clear() {
    _all = [];
    _error = null;
    _loading = true;
    _notify();
  }

  Future<void> load({bool silent = false}) async {
    if (!silent) {
      _loading = true;
      _error = null;
      _notify();
    }
    try {
      _all = await _service.getCategories();
      _error = null;
    } on ApiException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Could not load categories.';
    }
    _loading = false;
    _notify();
  }

  /// Each of these returns an error message, or null on success.
  Future<String?> create({
    required String name,
    required bool isIncome,
    required String colorHex,
  }) async {
    try {
      await _service.createCategory(
          name: name, isIncome: isIncome, colorHex: colorHex);
      await load(silent: true);
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Could not create the category.';
    }
  }

  Future<String?> update(
    String id, {
    required String name,
    required String colorHex,
  }) async {
    try {
      await _service.updateCategory(id, name: name, colorHex: colorHex);
      await load(silent: true);
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Could not update the category.';
    }
  }

  /// Refuses to delete a category that still has transactions.
  Future<String?> delete(SpendCategory category) async {
    try {
      final used = await _service.countTransactionsIn(category.id);
      if (used > 0) {
        return '$used transaction${used == 1 ? '' : 's'} use "${category.name}". '
            'Move or delete them first.';
      }
      await _service.deleteCategory(category.id);
      await load(silent: true);
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Could not delete the category.';
    }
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
