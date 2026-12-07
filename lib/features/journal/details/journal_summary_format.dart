String journalElapsed(Duration? duration) {
  if (duration == null) return '—';
  final s = duration.inSeconds;
  return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
}

String journalMetricNumber(num n) =>
    n.toStringAsFixed(n == n.round() ? 0 : 1).replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');
String journalEditorDate(DateTime raw, {bool weekday = true, bool monthFirst = false}) {
  final d = raw.toLocal();
  const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  final day = monthFirst ? '${months[d.month - 1]} ${d.day}' : '${d.day} ${months[d.month - 1]}';
  return "${weekday ? '${days[d.weekday - 1]}, ' : ''}$day";
}
