import 'package:intl/intl.dart';

final _grouped = NumberFormat('#,##0');

String money(double n, {bool sign = false}) {
  final rounded = n.round();
  final abs = rounded.abs();
  final signStr = rounded < 0 ? '-' : (sign ? '+' : '');
  return '$signStr\$${_grouped.format(abs)}';
}

String moneyShort(double n) {
  final abs = n.abs();
  final sign = n < 0 ? '-' : '';
  if (abs >= 1000000) return '$sign\$${(abs / 1000000).toStringAsFixed(1)}M';
  if (abs >= 10000) return '$sign\$${(abs / 1000).round()}K';
  if (abs >= 1000) return '$sign\$${(abs / 1000).toStringAsFixed(1)}K';
  return '$sign\$${abs.round()}';
}

const _monthNames = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

String monthLabel(int year, int month) => '${_monthNames[month - 1]} $year';

String pct(double n) => '${(n * 100).toStringAsFixed(1)}%';
