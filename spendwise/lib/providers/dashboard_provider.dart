import 'package:flutter/foundation.dart';
import '../models/report.dart';
import '../models/transaction.dart';
import '../services/api_client.dart';
import '../services/finance_service.dart';
import '../services/stats_service.dart';

/// Everything the Dashboard shows (this month's numbers + all-time balance).
class DashboardProvider extends ChangeNotifier {
  final StatsService _stats = StatsService();
  final FinanceService _finance = FinanceService();

  StatsSummary? _allTime;
  StatsSummary? _month;
  List<CategoryShare> _shares = [];
  List<TransactionItem> _recent = [];
  bool _loading = true;
  String? _error;
  int _requestId = 0;
  bool _disposed = false;

  StatsSummary? get allTime => _allTime;
  StatsSummary? get month => _month;
  List<CategoryShare> get shares => _shares;
  List<TransactionItem> get recent => _recent;
  bool get loading => _loading;
  String? get error => _error;

  void clear() {
    _requestId++;
    _allTime = null;
    _month = null;
    _shares = [];
    _recent = [];
    _error = null;
    _loading = true;
    _notify();
  }

  Future<void> load({bool silent = false}) async {
    final id = ++_requestId;
    if (!silent) {
      _loading = true;
      _error = null;
      _notify();
    }
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, 1);
    final end = DateTime(now.year, now.month + 1, 1)
        .subtract(const Duration(milliseconds: 1));
    try {
      final r = await Future.wait<dynamic>([
        _stats.summary(),
        _stats.summary(from: start, to: end),
        _stats.byCategory(type: 'expense', from: start, to: end),
        _finance.getTransactions(limit: 5),
      ]);
      if (id != _requestId) return;
      _allTime = r[0] as StatsSummary;
      _month = r[1] as StatsSummary;
      _shares = buildShares(r[2] as List<CategoryStat>);
      _recent = (r[3] as TransactionPage).items;
      _error = null;
    } on ApiException catch (e) {
      if (id != _requestId) return;
      _error = e.message;
    } catch (_) {
      if (id != _requestId) return;
      _error = 'Could not load the dashboard.';
    }
    _loading = false;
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
