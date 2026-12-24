import '../../data/database.dart';
import '../../domain/amount.dart';
import '../../domain/day.dart';
import '../../domain/schedule.dart';

/// How often a regular medicine was taken as planned.
class DoseCount {
  int planned = 0;
  int taken = 0;
  int skipped = 0;
  int get notRecorded => planned - taken - skipped;
}

/// A recorded dose worth reading about.
typedef DoseException = ({DoseLog log, Amount? planned});

/// One person's doses over a period.
class DoseSummary {
  DoseSummary._(this.regular, this.exceptions, this.onDemand);

  /// [plans] and [logs] are the person's own. Doses still to come do not count.
  factory DoseSummary.of(
    Iterable<Plan> plans,
    Iterable<DoseLog> logs, {
    required Day from,
    required Day to,
    required DateTime now,
  }) {
    final regular = <String, DoseCount>{};
    final exceptions = <DoseException>[];
    final onDemand = <DoseLog>[];
    final bySlot = <(String, String, Day), List<DoseLog>>{};
    for (final l in logs) {
      if (l.day < from || l.day > to) continue;
      if (l.slotId case final slot?) {
        bySlot.putIfAbsent((l.planId, slot, l.day), () => []).add(l);
      } else {
        onDemand.add(l);
      }
    }
    void count(String medicineId, List<DoseLog> found, Amount? planned) {
      final c = regular.putIfAbsent(medicineId, DoseCount.new)..planned += 1;
      if (found.isEmpty) return;
      // Two devices may have recorded the same dose.
      found.any((l) => l.status == DoseStatus.taken) ? c.taken++ : c.skipped++;
      for (final l in found) {
        final changed = planned != null && l.amount != planned;
        if (l.status == DoseStatus.skipped || changed || l.note.isNotEmpty) {
          exceptions.add((log: l, planned: changed ? planned : null));
        }
      }
    }

    final today = Day.of(now);
    for (final plan in plans) {
      var day = plan.schedule.start > from ? plan.schedule.start : from;
      for (; day <= to && day <= today; day = day.addDays(1)) {
        for (final slot in plan.schedule.slotsOn(day, end: plan.endDate)) {
          final found = bySlot.remove((plan.id, slot.id, day));
          if (found == null && day.at(slot.minutes).isAfter(now)) continue;
          // A changed unit makes the amounts impossible to compare.
          final sameUnit =
              found == null ||
              found.every((l) => l.unit == plan.schedule.on(day)!.unit);
          count(
            plan.medicineId,
            found ?? const [],
            sameUnit ? slot.amount : null,
          );
        }
      }
    }
    // Their plan was since removed or changed, but they did happen.
    for (final found in bySlot.values) {
      count(found.first.medicineId, found, null);
    }
    exceptions.sort((a, b) => a.log.moment.compareTo(b.log.moment));
    onDemand.sort((a, b) => a.moment.compareTo(b.moment));
    return DoseSummary._(regular, exceptions, onDemand);
  }

  /// By the medicine's id.
  final Map<String, DoseCount> regular;
  final List<DoseException> exceptions;
  final List<DoseLog> onDemand;
}
