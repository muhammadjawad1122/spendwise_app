import 'package:flutter/foundation.dart';
import '../models/report.dart';
import '../services/api_client.dart';
import '../services/stats_service.dart';
import '../utils/format.dart';

/// Data for the Reports tab: a 6-month chart, the selected month's totals,
/// and the top spending categories of that month.
class ReportsProvider extends ChangeNotifier {
  final StatsService _stats = StatsService();

  late DateTime _selected = _currentMonth();
  List<MonthBar> _bars = [];
  StatsSummary? _summary;
  List<CategoryStat> _categories = [];
  bool _loading = true;
  String? _error;
  int _requestId = 0;
  bool _disposed = false;

  static DateTime _currentMonth() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, 1);
  }

  DateTime get selected => _selected;
  List<MonthBar> get bars => _bars;
  StatsSummary? get summary => _summary;
  List<CategoryStat> get categories => _categories;
  bool get loading => _loading;
  String? get error => _error;
  bool get canGoNext => _selected.isBefore(_currentMonth());

  void clear() {
    _requestId++;
    _selected = _currentMonth();
    _bars = [];
    _summary = null;
    _categories = [];
    _error = null;
    _loading = true;
    _notify();
  }

  Future<void> previousMonth() async {
    _selected = DateTime(_selected.year, _selected.month - 1, 1);
    await load();
  }

  Future<void> nextMonth() async {
    if (!canGoNext) return;
    _selected = DateTime(_selected.year, _selected.month + 1, 1);
    await load();
  }

  Future<void> load({bool silent = false}) async {
    final id = ++_requestId;
    if (!silent) {
      _loading = true;
      _error = null;
      _notify();
    }
    final start = _selected;
    final end = DateTime(start.year, start.month + 1, 1)
        .subtract(const Duration(milliseconds: 1));
    final first = DateTime(start.year, start.month - 5, 1);
    final years = <int>{first.year, start.year}.toList();

    try {
      final r = await Future.wait<dynamic>([
        _stats.summary(from: start, to: end),
        _stats.byCategory(type: 'expense', from: start, to: end),
        ...years.map((y) => _stats.monthly(y)),
      ]);
      if (id != _requestId) return;

      final byYear = <int, List<MonthTotals>>{};
      for (int i = 0; i < years.length; i++) {
        byYear[years[i]] = r[2 + i] as List<MonthTotals>;
      }
      final bars = <MonthBar>[];
      for (int i = 0; i < 6; i++) {
        final d = DateTime(start.year, start.month - 5 + i, 1);
        final list = byYear[d.year];
        MonthTotals m = MonthTotals(d.month, 0, 0);
        if (list != null) {
          for (final x in list) {
            if (x.month == d.month) m = x;
          }
        }
        bars.add(MonthBar(shortMonth(d.month), m.income, m.expense));
      }

      _summary = r[0] as StatsSummary;
      _categories = r[1] as List<CategoryStat>;
      _bars = bars;
      _error = null;
    } on ApiException catch (e) {
      if (id != _requestId) return;
      _error = e.message;
    } catch (_) {
      if (id != _requestId) return;
      _error = 'Could not load the reports.';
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
