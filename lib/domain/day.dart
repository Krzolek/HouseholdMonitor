/// A local calendar date without a time, so daylight saving cannot shift it.
class Day implements Comparable<Day> {
  Day(int year, int month, int day) : _utc = DateTime.utc(year, month, day);

  Day._(this._utc);

  factory Day.of(DateTime moment) {
    final local = moment.toLocal();
    return Day(local.year, local.month, local.day);
  }

  factory Day.parse(String iso) {
    final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(iso);
    if (match == null) throw FormatException('Not a date', iso);
    final day = Day(
      int.parse(match[1]!),
      int.parse(match[2]!),
      int.parse(match[3]!),
    );
    if (day.toString() != iso) throw FormatException('Not a date', iso);
    return day;
  }

  final DateTime _utc;

  int get year => _utc.year;
  int get month => _utc.month;
  int get day => _utc.day;

  /// Monday is 1 and Sunday is 7.
  int get weekday => _utc.weekday;

  Day addDays(int days) => Day._(_utc.add(Duration(days: days)));

  int daysSince(Day other) => _utc.difference(other._utc).inDays;

  /// The local moment [minutes] after midnight on the clock.
  DateTime at(int minutes) => DateTime(year, month, day, 0, minutes);

  bool operator <(Day other) => compareTo(other) < 0;
  bool operator <=(Day other) => compareTo(other) <= 0;
  bool operator >(Day other) => compareTo(other) > 0;
  bool operator >=(Day other) => compareTo(other) >= 0;

  @override
  int compareTo(Day other) => _utc.compareTo(other._utc);

  @override
  bool operator ==(Object other) => other is Day && other._utc == _utc;

  @override
  int get hashCode => _utc.hashCode;

  @override
  String toString() => _utc.toIso8601String().substring(0, 10);
}
