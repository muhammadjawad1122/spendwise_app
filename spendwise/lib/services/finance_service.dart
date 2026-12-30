import '../models/transaction.dart';
import 'api_client.dart';

/// One page of transactions plus the paging info from the backend.
class TransactionPage {
  final List<TransactionItem> items;
  final int page;
  final int pages;
  final int total;
  const TransactionPage(this.items, this.page, this.pages, this.total);
}

/// All calls for categories and transactions.
class FinanceService {
  final ApiClient _api = ApiClient.instance;

  Future<List<SpendCategory>> getCategories() async {
    final data = await _api.get('/api/categories');
    final list = (data as Map)['categories'] as List;
    return list
        .map((e) => SpendCategory.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<TransactionPage> getTransactions({
    int page = 1,
    int limit = 20,
    String? type,
    String? search,
    String? categoryId,
  }) async {
    final query = <String, String>{
      'page': '$page',
      'limit': '$limit',
      'type': ?type,
      'categoryId': ?categoryId,
      if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
    };
    final data = Map<String, dynamic>.from(
        await _api.get('/api/transactions', query: query) as Map);
    final items = (data['transactions'] as List)
        .map((e) =>
            TransactionItem.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    final pg = Map<String, dynamic>.from(data['pagination'] as Map);
    return TransactionPage(
      items,
      (pg['page'] as num).toInt(),
      (pg['pages'] as num).toInt(),
      (pg['total'] as num).toInt(),
    );
  }

  Future<void> createCategory({
    required String name,
    required bool isIncome,
    required String colorHex,
  }) async {
    await _api.post('/api/categories', body: {
      'name': name,
      'type': isIncome ? 'income' : 'expense',
      'color': colorHex,
    });
  }

  Future<void> updateCategory(
    String id, {
    required String name,
    required String colorHex,
  }) async {
    await _api.patch('/api/categories/$id',
        body: {'name': name, 'color': colorHex});
  }

  Future<void> deleteCategory(String id) async {
    await _api.delete('/api/categories/$id');
  }

  /// How many transactions use this category.
  Future<int> countTransactionsIn(String categoryId) async {
    final page = await getTransactions(limit: 1, categoryId: categoryId);
    return page.total;
  }

  Map<String, dynamic> _body(
      double amount, String categoryId, DateTime date, String note) {
    // use midday so the date never shifts across time zones
    final noon = DateTime(date.year, date.month, date.day, 12);
    return {
      'amount': amount,
      'categoryId': categoryId,
      'date': noon.toUtc().toIso8601String(),
      'note': note,
    };
  }

  Future<void> createTransaction({
    required double amount,
    required String categoryId,
    required DateTime date,
    String note = '',
  }) async {
    await _api.post('/api/transactions',
        body: _body(amount, categoryId, date, note));
  }

  Future<void> updateTransaction(
    String id, {
    required double amount,
    required String categoryId,
    required DateTime date,
    String note = '',
  }) async {
    await _api.patch('/api/transactions/$id',
        body: _body(amount, categoryId, date, note));
  }

  Future<void> deleteTransaction(String id) async {
    await _api.delete('/api/transactions/$id');
  }
}
