import 'amount.dart';
import 'day.dart';

enum MedicineKind { medicine, supplement }

enum DoseStatus { taken, skipped }

enum DoseUnit {
  tablet,
  capsule,
  ml,
  teaspoon,
  tablespoon,
  drop,
  sachet,
  puff,
  ampoule,
  suppository,
  mg,
  g,
  mcg,
  iu,
  piece,
}

enum Recurrence { daily, weekdays, interval }

/// One time of day and how much to take then.
class DoseSlot {
  const DoseSlot({
    required this.id,
    required this.minutes,
    required this.amount,
  });

  factory DoseSlot.fromJson(Map<String, dynamic> json) => DoseSlot(
    id: json['id'] as String,
    minutes: json['minutes'] as int,
    amount: Amount.parse(json['amount'] as String),
  );

  final String id;

  /// Minutes after midnight, local time.
  final int minutes;
  final Amount amount;

  Map<String, dynamic> toJson() => {
    'id': id,
    'minutes': minutes,
    'amount': '$amount',
  };
}

/// How a medicine is taken from [from] until the next revision.
class Revision {
  const Revision({
    required this.from,
    Day? anchor,
    required this.unit,
    this.onDemand = false,
    this.recurrence = Recurrence.daily,
    this.weekdays = const {},
    this.intervalDays = 1,
    this.slots = const [],
    this.onDemandAmount = Amount.one,
    this.minGapMinutes,
    this.maxPerDay,
    this.instructions = '',
  }) : anchor = anchor ?? from;

  factory Revision.fromJson(Map<String, dynamic> json) => Revision(
    from: Day.parse(json['from'] as String),
    anchor: Day.parse(json['anchor'] as String),
    unit: DoseUnit.values.byName(json['unit'] as String),
    onDemand: json['onDemand'] as bool,
    recurrence: Recurrence.values.byName(json['recurrence'] as String),
    weekdays: (json['weekdays'] as List).cast<int>().toSet(),
    intervalDays: json['intervalDays'] as int,
    slots: [
      for (final slot in json['slots'] as List)
        DoseSlot.fromJson(slot as Map<String, dynamic>),
    ],
    onDemandAmount: Amount.parse(json['onDemandAmount'] as String),
    minGapMinutes: json['minGapMinutes'] as int?,
    maxPerDay: json['maxPerDay'] as int?,
    instructions: json['instructions'] as String,
  );

  final Day from;

  /// The first day of an every-N-days cycle. Kept when a plan is edited, so
  /// that changing the dose does not move the days it is due.
  final Day anchor;
  final DoseUnit unit;
  final bool onDemand;
  final Recurrence recurrence;
  final Set<int> weekdays;
  final int intervalDays;
  final List<DoseSlot> slots;
  final Amount onDemandAmount;
  final int? minGapMinutes;

  /// Most doses in any 24 hours.
  final int? maxPerDay;
  final String instructions;

  Map<String, dynamic> toJson() => {
    'from': '$from',
    'anchor': '$anchor',
    'unit': unit.name,
    'onDemand': onDemand,
    'recurrence': recurrence.name,
    'weekdays': weekdays.toList()..sort(),
    'intervalDays': intervalDays,
    'slots': [for (final slot in slots) slot.toJson()],
    'onDemandAmount': '$onDemandAmount',
    'minGapMinutes': minGapMinutes,
    'maxPerDay': maxPerDay,
    'instructions': instructions,
  };
}

/// The dated revisions of one plan. Editing never changes earlier days.
class Schedule {
  Schedule(List<Revision> revisions)
    : revisions = List.unmodifiable(
        [...revisions]..sort((a, b) => a.from.compareTo(b.from)),
      ) {
    if (revisions.isEmpty) throw ArgumentError('A schedule needs a revision');
  }

  factory Schedule.fromJson(List<dynamic> json) => Schedule([
    for (final r in json) Revision.fromJson(r as Map<String, dynamic>),
  ]);

  final List<Revision> revisions;

  Day get start => revisions.first.from;

  Revision get latest => revisions.last;

  Revision? on(Day day) => revisions.where((r) => r.from <= day).lastOrNull;

  /// Replaces whatever applied from [next]'s first day onwards.
  Schedule revise(Revision next) =>
      Schedule([...revisions.where((r) => r.from < next.from), next]);

  /// The doses due on [day], earliest first.
  List<DoseSlot> slotsOn(Day day, {Day? end}) {
    final revision = on(day);
    if (revision == null || revision.onDemand) return const [];
    if (end != null && day > end) return const [];
    final due = switch (revision.recurrence) {
      Recurrence.daily => true,
      Recurrence.weekdays => revision.weekdays.contains(day.weekday),
      Recurrence.interval =>
        day.daysSince(revision.anchor) % revision.intervalDays == 0,
    };
    if (!due) return const [];
    return [...revision.slots]..sort((a, b) => a.minutes.compareTo(b.minutes));
  }

  List<dynamic> toJson() => [for (final r in revisions) r.toJson()];
}
