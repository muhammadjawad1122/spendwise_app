import '../models/report.dart';
import '../models/transaction.dart';
import 'api_client.dart';

double _num(dynamic v) => (v as num?)?.toDouble() ?? 0;

/// Calls the /api/stats endpoints.
class StatsService {
  final ApiClient _api = ApiClient.instance;

  String _iso(DateTime d) => d.toUtc().toIso8601String();

  Map<String, String> _range(DateTime? from, DateTime? to) => {
        if (from != null) 'from': _iso(from),
        if (to != null) 'to': _iso(to),
      };

  Future<StatsSummary> summary({DateTime? from, DateTime? to}) async {
    final data = Map<String, dynamic>.from(await _api.get('/api/stats/summary',
        query: _range(from, to)) as Map);
    return StatsSummary(_num(data['incomeTotal']), _num(data['expenseTotal']),
        _num(data['balance']));
  }

  Future<List<CategoryStat>> byCategory({
    String? type,
    DateTime? from,
    DateTime? to,
  }) async {
    final query = _range(from, to);
    if (type != null) query['type'] = type;
    final data = Map<String, dynamic>.from(
        await _api.get('/api/stats/by-category', query: query) as Map);
    return (data['data'] as List).map((e) {
      final m = Map<String, dynamic>.from(e as Map);
      return CategoryStat(
        (m['name'] ?? 'Unknown').toString(),
        colorFromHex(m['color']),
        _num(m['total']),
      );
    }).toList();
  }

  Future<List<MonthTotals>> monthly(int year) async {
    final data = Map<String, dynamic>.from(await _api
        .get('/api/stats/monthly', query: {'year': '$year'}) as Map);
    return (data['months'] as List).map((e) {
      final m = Map<String, dynamic>.from(e as Map);
      return MonthTotals(
          (m['month'] as num).toInt(), _num(m['income']), _num(m['expense']));
    }).toList();
  }
}
