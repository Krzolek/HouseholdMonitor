/// Whether another on-demand dose would break a limit the user entered.
class OnDemandCheck {
  const OnDemandCheck({this.tooSoonUntil, this.limitReachedUntil});

  /// [taken] are earlier doses of the same medicine for the same person.
  factory OnDemandCheck.at(
    DateTime moment,
    Iterable<DateTime> taken, {
    int? minGapMinutes,
    int? maxPerDay,
  }) {
    // Also looks ahead, for a dose being filled in before one already recorded.
    DateTime? tooSoonUntil;
    if (minGapMinutes != null) {
      final gap = Duration(minutes: minGapMinutes);
      for (final other in taken) {
        if (moment.difference(other).abs() < gap) {
          final until = other.add(gap);
          if (tooSoonUntil == null || until.isAfter(tooSoonUntil)) {
            tooSoonUntil = until;
          }
        }
      }
    }
    DateTime? limitReachedUntil;
    if (maxPerDay != null) {
      const day = Duration(hours: 24);
      // Some 24-hour window containing [moment] must not exceed the limit.
      final near = [
        for (final t in taken)
          if (t.difference(moment).abs() < day) t,
      ]..sort();
      for (var i = 0; i + maxPerDay <= near.length; i++) {
        final first = near[i];
        final last = near[i + maxPerDay - 1];
        final start = first.isBefore(moment) ? first : moment;
        final end = last.isAfter(moment) ? last : moment;
        if (end.difference(start) < day) limitReachedUntil = first.add(day);
      }
    }
    return OnDemandCheck(
      tooSoonUntil: tooSoonUntil,
      limitReachedUntil: limitReachedUntil,
    );
  }

  final DateTime? tooSoonUntil;
  final DateTime? limitReachedUntil;

  bool get ok => tooSoonUntil == null && limitReachedUntil == null;
}
