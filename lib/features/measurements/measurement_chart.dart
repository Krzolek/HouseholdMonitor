import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/database.dart';
import '../../domain/body.dart';
import '../../domain/day.dart';
import '../../providers.dart';
import '../shared/format.dart';
import '../shared/widgets.dart';

/// One or two lines that share a unit.
class ChartData {
  const ChartData(this.name, this.unit, this.decimals, this.series);

  final String name;
  final String unit;
  final int decimals;
  final List<({String name, List<Point> points})> series;
}

/// What can be drawn for [member], in the order it is tracked.
List<ChartData> chartsFor(
  BuildContext context,
  Member member,
  List<Reading> readings,
) {
  final l10n = context.l10n;
  final tracked = member.tracked;
  const pressure = {MeasurementType.systolic, MeasurementType.diastolic};
  ChartData one(MeasurementType t) => ChartData(
    context.measurementName(t),
    t.unit,
    t.decimals,
    [(name: context.measurementName(t), points: history(readings, t))],
  );
  final both = tracked.containsAll(pressure);
  return [
    for (final t in MeasurementType.values)
      if (tracked.contains(t) && !(both && pressure.contains(t))) one(t),
    if (both)
      ChartData(l10n.bloodPressure, 'mmHg', 0, [
        for (final t in pressure)
          (name: context.measurementName(t), points: history(readings, t)),
      ]),
    ChartData(l10n.bmi, '', 1, [
      (name: l10n.bmi, points: bmiHistory(readings, birth: member.birthDate)),
    ]),
    if (tracked.containsAll({MeasurementType.waist, MeasurementType.hip}))
      ChartData(l10n.waistHip, '', 2, [
        (name: l10n.waistHip, points: waistToHipHistory(readings)),
      ]),
  ].where((c) => c.series.any((s) => s.points.isNotEmpty)).toList();
}

enum _Range { threeMonths, year, all }

class MeasurementChart extends ConsumerStatefulWidget {
  const MeasurementChart({
    super.key,
    required this.member,
    required this.readings,
  });

  final Member member;
  final List<Reading> readings;

  @override
  ConsumerState<MeasurementChart> createState() => _MeasurementChartState();
}

class _MeasurementChartState extends ConsumerState<MeasurementChart> {
  String? _chosen;
  _Range _range = _Range.year;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final charts = chartsFor(context, widget.member, widget.readings);
    if (charts.isEmpty) return const SizedBox.shrink();
    final chart = charts.firstWhere(
      (c) => c.name == _chosen,
      orElse: () => charts.first,
    );
    final today = ref.watch(todayProvider);
    final from = switch (_range) {
      _Range.threeMonths => Day(today.year, today.month - 3, today.day),
      _Range.year => Day(today.year - 1, today.month, today.day),
      _Range.all => null,
    };
    final shown = ChartData(chart.name, chart.unit, chart.decimals, [
      for (final s in chart.series)
        (
          name: s.name,
          points: [
            for (final p in s.points)
              if (from == null || Day.of(p.at) >= from) p,
          ],
        ),
    ]);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(l10n.overTime),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final c in charts)
              ChoiceChip(
                label: Text(c.name),
                selected: c.name == chart.name,
                onSelected: (_) => setState(() => _chosen = c.name),
              ),
          ],
        ),
        const SizedBox(height: 8),
        SegmentedButton<_Range>(
          showSelectedIcon: false,
          segments: [
            for (final (range, text) in [
              (_Range.threeMonths, l10n.range3Months),
              (_Range.year, l10n.range1Year),
              (_Range.all, l10n.rangeAll),
            ])
              ButtonSegment(value: range, label: Text(text)),
          ],
          selected: {_range},
          onSelectionChanged: (s) => setState(() => _range = s.single),
        ),
        const SizedBox(height: 12),
        if (shown.series.every((s) => s.points.isEmpty))
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(l10n.noneInRange, textAlign: TextAlign.center),
          )
        else
          LineChart(shown, key: ValueKey((shown.name, _range))),
      ],
    );
  }
}

/// Lines over time. Touching or pointing at it shows the nearest values.
class LineChart extends StatefulWidget {
  const LineChart(this.data, {super.key});

  final ChartData data;

  /// Checked for colour blindness and contrast on the app's backgrounds.
  static List<Color> colors(Brightness brightness) =>
      brightness == Brightness.light
      ? const [Color(0xFF257DE0), Color(0xFFF47230)]
      : const [Color(0xFF338CED), Color(0xFFE76624)];

  @override
  State<LineChart> createState() => _LineChartState();
}

class _LineChartState extends State<LineChart> {
  /// Null shows the newest.
  DateTime? _at;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final data = widget.data;
    final moments = {
      for (final s in data.series)
        for (final p in s.points) p.at,
    }.toList()..sort();
    final at = moments.contains(_at) ? _at! : moments.last;
    final colors = LineChart.colors(theme.brightness);
    String text(double value) =>
        '${context.numberText(value, data.decimals)} ${data.unit}'.trimRight();
    final values = [
      for (final s in data.series) ...[for (final p in s.points) p.value],
    ];
    final ticks = axisTicks(
      values.reduce((a, b) => a < b ? a : b),
      values.reduce((a, b) => a > b ? a : b),
    );
    final step = ticks[1] - ticks[0];
    final tickDecimals = step >= 1
        ? 0
        : step >= 0.1
        ? 1
        : 2;
    final first = moments.first;
    final last = moments.last;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(context.momentText(at), style: theme.textTheme.bodySmall),
        Wrap(
          spacing: 16,
          children: [
            for (final (i, s) in data.series.indexed)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    margin: const EdgeInsets.only(right: 6),
                    decoration: BoxDecoration(
                      color: colors[i],
                      shape: BoxShape.circle,
                    ),
                  ),
                  Flexible(
                    child: Text(
                      '${s.name}: '
                      '${switch (s.points.where((p) => p.at == at).lastOrNull) {
                        null => '–',
                        final p => text(p.value),
                      }}',
                      style: theme.textTheme.titleSmall,
                    ),
                  ),
                ],
              ),
          ],
        ),
        const SizedBox(height: 8),
        Semantics(
          label: context.l10n.chartSummary(
            data.name,
            moments.length,
            context.dateText(Day.of(first)),
            context.dateText(Day.of(last)),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final painter = _ChartPainter(
                data: data,
                colors: colors,
                surface: theme.colorScheme.surface,
                grid: theme.colorScheme.outlineVariant,
                labels: theme.textTheme.labelSmall!.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                scaler: MediaQuery.textScalerOf(context),
                ticks: [
                  for (final t in ticks)
                    (t, context.numberText(t, tickDecimals)),
                ],
                dates: [
                  context.dateText(Day.of(first)),
                  if (Day.of(first) != Day.of(last))
                    context.dateText(Day.of(last)),
                ],
                first: first,
                last: last,
                at: at,
              );
              final size = Size(constraints.maxWidth, 220);
              void look(Offset position) {
                final nearest = painter.nearest(position.dx, size, moments);
                if (nearest != _at) setState(() => _at = nearest);
              }

              return MouseRegion(
                onHover: (e) => look(e.localPosition),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (d) => look(d.localPosition),
                  onHorizontalDragUpdate: (d) => look(d.localPosition),
                  child: CustomPaint(size: size, painter: painter),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ChartPainter extends CustomPainter {
  _ChartPainter({
    required this.data,
    required this.colors,
    required this.surface,
    required this.grid,
    required this.labels,
    required this.scaler,
    required this.ticks,
    required this.dates,
    required this.first,
    required this.last,
    required this.at,
  });

  final ChartData data;
  final List<Color> colors;
  final Color surface;
  final Color grid;
  final TextStyle labels;
  final TextScaler scaler;
  final List<(double, String)> ticks;
  final List<String> dates;
  final DateTime first;
  final DateTime last;
  final DateTime at;

  TextPainter _text(String text) => TextPainter(
    text: TextSpan(text: text, style: labels),
    textDirection: TextDirection.ltr,
    textScaler: scaler,
  )..layout();

  late final _tickTexts = [for (final (_, text) in ticks) _text(text)];
  late final _dateTexts = [for (final text in dates) _text(text)];

  Rect _plot(Size size) => Rect.fromLTRB(
    _tickTexts.map((t) => t.width).reduce((a, b) => a > b ? a : b) + 14,
    _tickTexts.first.height / 2,
    size.width - 8,
    size.height - _dateTexts.first.height - 8,
  );

  double _x(DateTime moment, Rect plot) {
    final span = last.difference(first).inMinutes;
    return span == 0
        ? plot.center.dx
        : plot.left + plot.width * moment.difference(first).inMinutes / span;
  }

  double _y(double value, Rect plot) {
    final (low, high) = (ticks.first.$1, ticks.last.$1);
    return plot.bottom - plot.height * (value - low) / (high - low);
  }

  DateTime nearest(double x, Size size, List<DateTime> moments) {
    final plot = _plot(size);
    return moments.reduce(
      (a, b) => (_x(a, plot) - x).abs() <= (_x(b, plot) - x).abs() ? a : b,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final plot = _plot(size);
    final hairline = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (final (i, (value, _)) in ticks.indexed) {
      final y = _y(value, plot);
      canvas.drawLine(Offset(plot.left, y), Offset(plot.right, y), hairline);
      final text = _tickTexts[i];
      text.paint(
        canvas,
        Offset(plot.left - 8 - text.width, y - text.height / 2),
      );
    }
    final dateTop = plot.bottom + 8;
    if (_dateTexts.length == 1) {
      final text = _dateTexts.single;
      text.paint(canvas, Offset(plot.center.dx - text.width / 2, dateTop));
    } else {
      _dateTexts.first.paint(canvas, Offset(plot.left, dateTop));
      _dateTexts.last.paint(
        canvas,
        Offset(plot.right - _dateTexts.last.width, dateTop),
      );
    }
    final x = _x(at, plot);
    canvas.drawLine(
      Offset(x, plot.top),
      Offset(x, plot.bottom),
      Paint()
        ..color = labels.color!
        ..strokeWidth = 1,
    );
    void dot(Offset centre, Color color, double radius) {
      canvas.drawCircle(centre, radius + 2, Paint()..color = surface);
      canvas.drawCircle(centre, radius, Paint()..color = color);
    }

    for (final (i, s) in data.series.indexed) {
      final places = [
        for (final p in s.points) Offset(_x(p.at, plot), _y(p.value, plot)),
      ];
      if (places.isEmpty) continue;
      final path = Path()..moveTo(places.first.dx, places.first.dy);
      for (final p in places.skip(1)) {
        path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = colors[i]
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      );
      // With many values the dots would hide the line.
      if (places.length <= plot.width / 16) {
        for (final p in places) {
          dot(p, colors[i], 4);
        }
      }
      for (final (j, p) in s.points.indexed) {
        if (p.at == at) dot(places[j], colors[i], 6);
      }
    }
  }

  @override
  bool shouldRepaint(_ChartPainter old) => true;
}
