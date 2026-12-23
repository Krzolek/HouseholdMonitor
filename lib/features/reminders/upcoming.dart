import '../../data/database.dart';
import '../../domain/day.dart';
import '../../domain/schedule.dart';

class Reminder {
  const Reminder(this.at, this.doses);

  final DateTime at;
  final List<(Plan, Revision, DoseSlot)> doses;
}

/// Doses still to come, with those due at the same minute together.
List<Reminder> upcomingReminders(
  DateTime now,
  Iterable<Plan> plans,
  Iterable<DoseLog> logs, {
  int days = 14,
  int limit = 200,
}) {
  final recorded = {for (final l in logs) (l.planId, l.slotId, l.day)};
  final byTime = <DateTime, List<(Plan, Revision, DoseSlot)>>{};
  final today = Day.of(now);
  for (var i = 0; i < days; i++) {
    final day = today.addDays(i);
    for (final plan in plans) {
      for (final slot in plan.schedule.slotsOn(day, end: plan.endDate)) {
        final at = day.at(slot.minutes);
        if (!at.isAfter(now) || recorded.contains((plan.id, slot.id, day))) {
          continue;
        }
        byTime.putIfAbsent(at, () => []).add((
          plan,
          plan.schedule.on(day)!,
          slot,
        ));
      }
    }
  }
  final times = byTime.keys.toList()..sort();
  return [for (final at in times.take(limit)) Reminder(at, byTime[at]!)];
}
