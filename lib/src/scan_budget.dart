/// Keeps an app inside Android's limit of five scan starts in 30 seconds. A
/// sixth is not refused with an error: it simply finds nothing.
class ScanBudget {
  ScanBudget({DateTime Function()? now}) : _now = now ?? DateTime.now;

  static const int maxStarts = 5;

  /// A little over the 30 seconds Android counts.
  static const Duration window = Duration(seconds: 31);

  final DateTime Function() _now;
  final List<DateTime> _starts = [];

  void record(int starts) {
    _starts.addAll(List.filled(starts, _now()));
    if (_starts.length > maxStarts) {
      _starts.removeRange(0, _starts.length - maxStarts);
    }
  }

  /// How long to wait before [starts] more scans are allowed.
  Duration delayFor(int starts) {
    final tooMany = _starts.length + starts - maxStarts;
    if (tooMany <= 0) return Duration.zero;
    final wait = _starts[tooMany - 1].add(window).difference(_now());
    return wait.isNegative ? Duration.zero : wait;
  }
}
