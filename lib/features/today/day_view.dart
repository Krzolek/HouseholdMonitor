import '../../data/database.dart';
import '../../domain/day.dart';
import '../../domain/schedule.dart';

enum DayPart {
  morning,
  midday,
  evening;

  static DayPart of(int minutes) => minutes < 11 * 60
      ? morning
      : minutes < 16 * 60
      ? midday
      : evening;
}

/// A scheduled dose and what was recorded for it.
class DueDose {
  const DueDose(this.plan, this.revision, this.slot, this.logs);

  final Plan plan;
  final Revision revision;
  final DoseSlot slot;

  /// Normally at most one. Two or more means that two devices recorded the
  /// same dose before they synced.
  final List<DoseLog> logs;

  DoseLog? get log => logs.lastOrNull;
  bool get pending => logs.isEmpty;
  bool get recordedTwice =>
      logs.where((l) => l.status == DoseStatus.taken).length > 1;
}

class OnDemandPlan {
  const OnDemandPlan(this.plan, this.revision, this.logs);

  final Plan plan;
  final Revision revision;
  final List<DoseLog> logs;
}

/// Everything to show for one person on one day.
class DayView {
  const DayView(this.due, this.onDemand, this.other);

  factory DayView.build(
    Day day,
    String memberId,
    Iterable<Plan> plans,
    Iterable<DoseLog> logs,
  ) {
    final rest = [
      for (final l in logs)
        if (l.memberId == memberId) l,
    ];
    List<DoseLog> claim(bool Function(DoseLog) matches) {
      final found = rest.where(matches).toList();
      rest.removeWhere(matches);
      return found;
    }

    final due = <DueDose>[];
    final onDemand = <OnDemandPlan>[];
    for (final plan in plans) {
      if (plan.memberId != memberId) continue;
      final end = plan.endDate;
      final revision = plan.schedule.on(day);
      if (revision == null || (end != null && day > end)) continue;
      if (revision.onDemand) {
        onDemand.add(
          OnDemandPlan(
            plan,
            revision,
            claim((l) => l.planId == plan.id && l.slotId == null),
          ),
        );
      }
      for (final slot in plan.schedule.slotsOn(day, end: end)) {
        due.add(
          DueDose(
            plan,
            revision,
            slot,
            claim((l) => l.planId == plan.id && l.slotId == slot.id),
          ),
        );
      }
    }
    due.sort((a, b) => a.slot.minutes.compareTo(b.slot.minutes));
    return DayView(due, onDemand, rest);
  }

  final List<DueDose> due;
  final List<OnDemandPlan> onDemand;

  /// Records whose plan was since removed or changed.
  final List<DoseLog> other;

  int get done => due.where((d) => !d.pending).length;
  bool get isEmpty => due.isEmpty && onDemand.isEmpty && other.isEmpty;

  List<DueDose> pendingIn(DayPart part) => [
    for (final d in due)
      if (d.pending && DayPart.of(d.slot.minutes) == part) d,
  ];
}
