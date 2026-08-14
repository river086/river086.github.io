enum LogKind { info, income, expense, warning, event, gameover }

class LogEntry {
  const LogEntry({required this.timestamp, required this.text, required this.kind});

  final int timestamp;
  final String text;
  final LogKind kind;
}
