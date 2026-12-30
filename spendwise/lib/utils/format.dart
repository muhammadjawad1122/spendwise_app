import 'money.dart';

/// Formats an amount in the user's currency, e.g. "Rs 12,000".
String formatRs(num value) => Money.format(value);

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
];

/// Returns "Today", "Yesterday" or a short date like "20 Nov".
String dayLabel(DateTime date, DateTime today) {
  final a = DateTime(date.year, date.month, date.day);
  final b = DateTime(today.year, today.month, today.day);
  final diff = b.difference(a).inDays;
  if (diff == 0) return 'Today';
  if (diff == 1) return 'Yesterday';
  return '${date.day} ${_months[date.month - 1]}';
}

/// Returns a full date like "25 Nov 2026".
String formatDate(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';

const _fullMonths = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December'
];

/// "November 2026"
String monthYear(DateTime d) => '${_fullMonths[d.month - 1]} ${d.year}';

/// "Nov" (month is 1 to 12)
String shortMonth(int month) => _months[month - 1];
