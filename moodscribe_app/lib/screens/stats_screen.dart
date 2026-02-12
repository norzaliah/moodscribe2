import 'package:flutter/material.dart';
import 'dart:ui' as ui;
import 'package:intl/intl.dart';
import '../models/entry.dart';

class StatsScreen extends StatelessWidget {
  final List<Entry> entries;

  const StatsScreen({super.key, required this.entries});

  // --- COLOR PALETTE HELPERS ---
  bool _isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;
  Color _bgColor(BuildContext context) =>
      _isDark(context) ? const Color(0xFF0B0C15) : const Color(0xFFF4F6F9);
  Color _surfaceColor(BuildContext context) =>
      _isDark(context) ? const Color(0xFF1F2235) : const Color(0xFFFFFFFF);
  Color _headingColor(BuildContext context) =>
      _isDark(context) ? const Color(0xFFFFFFFF) : const Color(0xFF0B0C15);
  Color _bodyColor(BuildContext context) =>
      _isDark(context) ? const Color(0xFFA0A0C0) : const Color(0xFF5C5E70);
  Color get _primaryColor => const Color(0xFFF72585);

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return Center(
        child: Text(
          "No entries yet",
          style: TextStyle(color: _bodyColor(context)),
        ),
      );
    }

    final moodCounts = <String, int>{};
    for (var e in entries) {
      moodCounts[e.mood] = (moodCounts[e.mood] ?? 0) + 1;
    }

    final sortedEntries = List<Entry>.from(entries)
      ..sort((a, b) => a.date.compareTo(b.date));

    final chartEntries = sortedEntries.length > 10
        ? sortedEntries.sublist(sortedEntries.length - 10)
        : sortedEntries;

    return Scaffold(
      backgroundColor: _bgColor(context),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Mood Insights",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: _headingColor(context),
                ),
              ),
              const SizedBox(height: 30),

              // CHART CONTAINER
              Container(
                height: 300,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: _surfaceColor(context),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Mood Flow (Last 10 Entries)",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: _headingColor(context),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Expanded(
                      child: CustomPaint(
                        size: Size.infinite,
                        painter: MoodChartPainter(
                          entries: chartEntries,
                          lineColor: _primaryColor,
                          gridColor: _bodyColor(context).withOpacity(0.2),
                          textColor: _bodyColor(context),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // MOOD COUNTS
              Text(
                "Breakdown",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: _headingColor(context),
                ),
              ),
              const SizedBox(height: 15),
              ...moodCounts.entries.map(
                (e) => _buildMoodBar(context, e.key, e.value, entries.length),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMoodBar(
    BuildContext context,
    String mood,
    int count,
    int total,
  ) {
    final pct = count / total;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        children: [
          SizedBox(
            width: 60,
            child: Text(
              mood.toUpperCase(),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12,
                color: _bodyColor(context),
              ),
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                Container(
                  height: 10,
                  decoration: BoxDecoration(
                    color: _surfaceColor(context),
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
                FractionallySizedBox(
                  widthFactor: pct,
                  child: Container(
                    height: 10,
                    decoration: BoxDecoration(
                      color: _getMoodColor(mood),
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            "${(pct * 100).toInt()}%",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: _headingColor(context),
            ),
          ),
        ],
      ),
    );
  }

  Color _getMoodColor(String mood) {
    switch (mood.toLowerCase()) {
      case 'happy':
        return const Color(0xFFFFD700);
      case 'sad':
        return const Color(0xFF4CC9F0);
      case 'angry':
        return const Color(0xFFFF453A);
      default:
        return const Color(0xFFA0A0C0);
    }
  }
}

class MoodChartPainter extends CustomPainter {
  final List<Entry> entries;
  final Color lineColor;
  final Color gridColor;
  final Color textColor;

  MoodChartPainter({
    required this.entries,
    required this.lineColor,
    required this.gridColor,
    required this.textColor,
  });

  int _getMoodValue(String mood) {
    switch (mood.toLowerCase()) {
      case 'happy':
        return 3;
      case 'neutral':
        return 2;
      case 'sad':
        return 1;
      case 'angry':
        return 0;
      default:
        return 1;
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = lineColor
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final dotPaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.fill;

    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;

    final textStyle = TextStyle(color: textColor, fontSize: 10);
    final textPainter = TextPainter(textDirection: ui.TextDirection.ltr);

    // Reserve space at bottom for dates
    final double bottomPadding = 20.0;
    final double chartHeight = size.height - bottomPadding;
    final double stepY = chartHeight / 3;

    // Draw Grid Lines (0, 1, 2, 3)
    for (int i = 0; i <= 3; i++) {
      final y = chartHeight - (i * stepY);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    if (entries.isEmpty) return;

    // Calculate Points
    final double stepX =
        size.width / (entries.length - 1 > 0 ? entries.length - 1 : 1);
    final path = Path();

    for (int i = 0; i < entries.length; i++) {
      final moodVal = _getMoodValue(entries[i].mood);
      final x = i * stepX;
      final y = chartHeight - (moodVal * stepY);

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }

      canvas.drawCircle(Offset(x, y), 4, dotPaint);

      if (entries.length <= 6 || i % 2 == 0) {
        textPainter.text = TextSpan(
          text: DateFormat('d/M').format(entries[i].date),
          style: textStyle,
        );
        textPainter.layout();
        textPainter.paint(
          canvas,
          Offset(x - textPainter.width / 2, chartHeight + 5),
        );
      }
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
