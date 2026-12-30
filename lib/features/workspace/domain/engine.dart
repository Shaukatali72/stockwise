import 'record.dart';

Set<String> _tokens(String text) => text
    .split(RegExp(r'[,;\n]'))
    .map((s) => s.trim().toLowerCase())
    .where((s) => s.isNotEmpty)
    .toSet();
WorkspaceRecord applyAction(
  WorkspaceRecord record,
  String action,
  String input,
) {
  if (action == 'advance') {
    const stages = ['Assigned', 'In transit', 'Delivered'];
    final index = stages.indexOf(record.status);
    if (index < 0 || index == stages.length - 1) {
      throw const FormatException('Shipment is already delivered.');
    }
    return record.update(status: stages[index + 1], value: record.value);
  }
  if (action == 'match' || action == 'evaluate') {
    final expected = _tokens(record.detail);
    final supplied = _tokens(input);
    if (expected.isEmpty || supplied.isEmpty) {
      throw const FormatException('Enter a comma-separated list.');
    }
    final score =
        expected.intersection(supplied).length * 100 ~/ expected.length;
    return record.update(
      status: action == 'match'
          ? 'Matched'
          : score == 100
          ? 'Passed'
          : 'Needs review',
      value: score,
    );
  }
  final numeric = input.trim();
  final n = RegExp(r'^[+-]?[0-9]+$').hasMatch(numeric)
      ? int.tryParse(numeric)
      : null;
  if (n == null) throw const FormatException('Enter a whole number.');
  switch (action) {
    case 'stock':
      final total = record.value + n;
      if (n.abs() > 100000 || total < 0 || total > 100000) {
        throw const FormatException('Stock must remain between 0 and 100,000.');
      }
      return record.update(
        status: total < 15 ? 'Low stock' : 'In stock',
        value: total,
      );
    case 'check':
      if (n < 0 || n > 60000) {
        throw const FormatException('Latency must be between 0 and 60,000 ms.');
      }
      return record.update(status: n > 500 ? 'Incident' : 'Healthy', value: n);
    case 'payment':
      if (n <= 0 || n > record.value) {
        throw const FormatException(
          'Payment must be positive and no greater than the balance.',
        );
      }
      final total = record.value - n;
      return record.update(status: total == 0 ? 'Paid' : 'Due', value: total);
    default:
      throw const FormatException('Unsupported action.');
  }
}
