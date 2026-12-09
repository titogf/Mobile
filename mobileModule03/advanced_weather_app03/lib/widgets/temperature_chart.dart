import 'package:flutter/material.dart';

import '../models/weather_data.dart';

class TemperatureChart extends StatelessWidget {
  final List<HourlyWeather> hourlyWeather;

  const TemperatureChart({super.key, required this.hourlyWeather});

  @override
  Widget build(BuildContext context) {
    if (hourlyWeather.isEmpty) {
      return const SizedBox(
        height: 190,
        child: Center(child: Text('No hourly forecast available.')),
      );
    }

    return SizedBox(
      height: 220,
      width: double.infinity,
      child: CustomPaint(painter: _TemperatureChartPainter(hourlyWeather)),
    );
  }
}

class _TemperatureChartPainter extends CustomPainter {
  final List<HourlyWeather> hourlyWeather;

  _TemperatureChartPainter(this.hourlyWeather);

  @override
  void paint(Canvas canvas, Size size) {
    final double left = 44;
    final double right = 12;
    final double top = 14;
    final double bottom = 34;
    final Rect chart = Rect.fromLTRB(
      left,
      top,
      size.width - right,
      size.height - bottom,
    );

    final List<double> temperatures = hourlyWeather
        .map((hour) => double.tryParse(hour.temperature) ?? 0)
        .toList();
    double minimum = temperatures.reduce((a, b) => a < b ? a : b);
    double maximum = temperatures.reduce((a, b) => a > b ? a : b);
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

    final List<Offset> points = List<Offset>.generate(temperatures.length, (
      index,
    ) {
      final double x = temperatures.length == 1
          ? chart.center.dx
          : chart.left + chart.width * index / (temperatures.length - 1);
      final double y =
          chart.bottom - (temperatures[index] - minimum) / range * chart.height;
      return Offset(x, y);
    });

    final Path curve = Path()..moveTo(points.first.dx, points.first.dy);
    for (final Offset point in points.skip(1)) {
      curve.lineTo(point.dx, point.dy);
    }

    final Path fill = Path.from(curve)
      ..lineTo(points.last.dx, chart.bottom)
      ..lineTo(points.first.dx, chart.bottom)
      ..close();
    canvas.drawPath(
      fill,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.lightBlueAccent.withValues(alpha: 0.30),
            Colors.lightBlueAccent.withValues(alpha: 0.02),
          ],
        ).createShader(chart),
    );

    canvas.drawPath(
      curve,
      Paint()
        ..color = Colors.lightBlueAccent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    final Paint pointPaint = Paint()..color = Colors.white;
    for (final Offset point in points) {
      canvas.drawCircle(point, 2.5, pointPaint);
    }

    final Set<int> labelIndices = {
      0,
      6,
      12,
      18,
      hourlyWeather.length - 1,
    }.where((index) => index >= 0 && index < hourlyWeather.length).toSet();

    for (final int index in labelIndices) {
      final TextPainter label = _textPainter(
        hourlyWeather[index].time,
        color: Colors.white70,
        fontSize: 10,
      )..layout();
      final double x = points[index].dx - label.width / 2;
      label.paint(
        canvas,
        Offset(
          x.clamp(chart.left, chart.right - label.width).toDouble(),
          chart.bottom + 8,
        ),
      );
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
  bool shouldRepaint(covariant _TemperatureChartPainter oldDelegate) {
    return oldDelegate.hourlyWeather != hourlyWeather;
  }
}
