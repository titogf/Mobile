import 'package:flutter/material.dart';

import '../models/weather_data.dart';

class WeeklyTemperatureChart extends StatelessWidget {
  final List<DailyWeather> dailyWeather;

  const WeeklyTemperatureChart({super.key, required this.dailyWeather});

  @override
  Widget build(BuildContext context) {
    if (dailyWeather.isEmpty) {
      return const SizedBox(
        height: 190,
        child: Center(child: Text('No weekly forecast available.')),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 220,
          width: double.infinity,
          child: CustomPaint(
            painter: _WeeklyTemperatureChartPainter(dailyWeather),
          ),
        ),
        const SizedBox(height: 8),
        const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _ChartLegend(color: Colors.lightBlueAccent, label: 'Minimum'),
            SizedBox(width: 24),
            _ChartLegend(color: Color(0xFFFFB74D), label: 'Maximum'),
          ],
        ),
      ],
    );
  }
}

class _ChartLegend extends StatelessWidget {
  final Color color;
  final String label;

  const _ChartLegend({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 7),
        Text(label, style: const TextStyle(color: Colors.white70)),
      ],
    );
  }
}

class _WeeklyTemperatureChartPainter extends CustomPainter {
  final List<DailyWeather> dailyWeather;

  _WeeklyTemperatureChartPainter(this.dailyWeather);

  @override
  void paint(Canvas canvas, Size size) {
    const double left = 42;
    const double right = 12;
    const double top = 14;
    const double bottom = 36;
    final Rect chart = Rect.fromLTRB(
      left,
      top,
      size.width - right,
      size.height - bottom,
    );

    final List<double> minimums = dailyWeather
        .map((day) => double.tryParse(day.minTemperature) ?? 0)
        .toList();
    final List<double> maximums = dailyWeather
        .map((day) => double.tryParse(day.maxTemperature) ?? 0)
        .toList();
    final List<double> allTemperatures = [...minimums, ...maximums];
    double minimum = allTemperatures.reduce((a, b) => a < b ? a : b);
    double maximum = allTemperatures.reduce((a, b) => a > b ? a : b);
    final double spread = maximum - minimum;
    if (spread == 0) {
      minimum -= 1;
      maximum += 1;
    } else {
      minimum -= spread * 0.12;
      maximum += spread * 0.12;
    }
    final double range = maximum - minimum;

    final Paint gridPaint = Paint()
      ..color = Colors.white24
      ..strokeWidth = 1;
    for (int step = 0; step <= 3; step++) {
      final double fraction = step / 3;
      final double y = chart.top + chart.height * fraction;
      canvas.drawLine(Offset(chart.left, y), Offset(chart.right, y), gridPaint);

      final double value = maximum - range * fraction;
      final TextPainter label = _textPainter(
        '${value.round()}°',
        color: Colors.white70,
        fontSize: 11,
      )..layout();
      label.paint(canvas, Offset(0, y - label.height / 2));
    }

    final List<Offset> minimumPoints = _pointsFor(
      minimums,
      minimum,
      range,
      chart,
    );
    final List<Offset> maximumPoints = _pointsFor(
      maximums,
      minimum,
      range,
      chart,
    );
    _drawSeries(canvas, minimumPoints, Colors.lightBlueAccent);
    _drawSeries(canvas, maximumPoints, const Color(0xFFFFB74D));

    for (int index = 0; index < dailyWeather.length; index++) {
      final TextPainter label = _textPainter(
        _weekdayAbbreviation(dailyWeather[index].date),
        color: Colors.white70,
        fontSize: 10,
      )..layout();
      final double x = minimumPoints[index].dx - label.width / 2;
      label.paint(
        canvas,
        Offset(
          x.clamp(chart.left, chart.right - label.width).toDouble(),
          chart.bottom + 8,
        ),
      );
    }
  }

  List<Offset> _pointsFor(
    List<double> values,
    double minimum,
    double range,
    Rect chart,
  ) {
    return List<Offset>.generate(values.length, (index) {
      final double x = values.length == 1
          ? chart.center.dx
          : chart.left + chart.width * index / (values.length - 1);
      final double y =
          chart.bottom - (values[index] - minimum) / range * chart.height;
      return Offset(x, y);
    });
  }

  void _drawSeries(Canvas canvas, List<Offset> points, Color color) {
    if (points.isEmpty) return;

    final Path curve = Path()..moveTo(points.first.dx, points.first.dy);
    for (final Offset point in points.skip(1)) {
      curve.lineTo(point.dx, point.dy);
    }

    canvas.drawPath(
      curve,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    final Paint pointPaint = Paint()..color = color;
    for (final Offset point in points) {
      canvas.drawCircle(point, 4, pointPaint);
    }
  }

  String _weekdayAbbreviation(String date) {
    const List<String> weekdays = [
      'Mon',
      'Tue',
      'Wed',
      'Thu',
      'Fri',
      'Sat',
      'Sun',
    ];
    try {
      return weekdays[DateTime.parse(date).weekday - 1];
    } on FormatException {
      return date;
    }
  }

  TextPainter _textPainter(
    String text, {
    required Color color,
    required double fontSize,
  }) {
    return TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(color: color, fontSize: fontSize),
      ),
      textDirection: TextDirection.ltr,
    );
  }

  @override
  bool shouldRepaint(covariant _WeeklyTemperatureChartPainter oldDelegate) {
    return oldDelegate.dailyWeather != dailyWeather;
  }
}
