import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/entry.dart';

class CalendarScreen extends StatefulWidget {
  final List<Entry> entries;

  const CalendarScreen({super.key, required this.entries});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _focusedMonth = DateTime.now();
  DateTime? _selectedDay;
  String _selectedMoodFilter = 'all';

  // --- COLOR PALETTE HELPERS ---
  bool get _isDark => Theme.of(context).brightness == Brightness.dark;
  Color get _surfaceColor =>
      _isDark ? const Color(0xFF1F2235) : const Color(0xFFFFFFFF);
  Color get _headingColor =>
      _isDark ? const Color(0xFFFFFFFF) : const Color(0xFF0B0C15);
  Color get _bodyColor =>
      _isDark ? const Color(0xFFA0A0C0) : const Color(0xFF5C5E70);
  Color get _primaryColor => const Color(0xFFF72585);

  List<Entry> get _filteredEntries {
    if (_selectedMoodFilter == 'all') return widget.entries;
    return widget.entries
        .where((e) => e.mood.toLowerCase() == _selectedMoodFilter)
        .toList();
  }

  // --- MOOD COLORS ---
  Color _getMoodColor(String mood) {
    switch (mood.toLowerCase()) {
      case 'happy':
        return const Color(0xFFFFD700); // Gold
      case 'sad':
        return const Color(0xFF4CC9F0); // Cyan/Blue
      case 'angry':
        return const Color(0xFFFF453A); // Red
      case 'neutral':
        return const Color(0xFFA0A0C0); // Grey
      default:
        return _bodyColor.withOpacity(0.3);
    }
  }

  // --- CALENDAR LOGIC ---
  List<DateTime> _getDaysInMonth(DateTime month) {
    final lastDayOfMonth = DateTime(month.year, month.month + 1, 0);
    final daysInMonth = lastDayOfMonth.day;
    final firstDayOfMonth = DateTime(month.year, month.month, 1);
    final int weekdayOffset = firstDayOfMonth.weekday - 1;

    final List<DateTime> days = [];

    for (int i = 0; i < weekdayOffset; i++) {
      days.add(firstDayOfMonth.subtract(Duration(days: weekdayOffset - i)));
    }

    for (int i = 0; i < daysInMonth; i++) {
      days.add(DateTime(month.year, month.month, i + 1));
    }

    return days;
  }

  Entry? _getEntryForDay(DateTime day) {
    final normalizedDay = DateTime(day.year, day.month, day.day);

    try {
      return _filteredEntries.firstWhere((e) {
        final eDate = DateTime(e.date.year, e.date.month, e.date.day);
        return eDate.isAtSameMomentAs(normalizedDay);
      });
    } catch (e) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final days = _getDaysInMonth(_focusedMonth);
    final title = DateFormat('MMMM yyyy').format(_focusedMonth);

    return SafeArea(
      child: Column(
        children: [
          // HEADER
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: Icon(Icons.chevron_left, color: _headingColor),
                  onPressed: () {
                    setState(() {
                      _focusedMonth = DateTime(
                        _focusedMonth.year,
                        _focusedMonth.month - 1,
                      );
                    });
                  },
                ),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: _headingColor,
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.chevron_right, color: _headingColor),
                  onPressed: () {
                    setState(() {
                      _focusedMonth = DateTime(
                        _focusedMonth.year,
                        _focusedMonth.month + 1,
                      );
                    });
                  },
                ),
              ],
            ),
          ),

          // MOOD FILTER
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.only(bottom: 10, left: 20, right: 20),
            child: Row(
              children: ['all', 'happy', 'sad', 'angry', 'neutral'].map((mood) {
                final isSelected = _selectedMoodFilter == mood;
                Color chipColor;
                if (mood == 'all') {
                  chipColor = _primaryColor;
                } else {
                  chipColor = _getMoodColor(mood);
                }

                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedMoodFilter = mood),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected ? chipColor : _surfaceColor,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected
                              ? chipColor
                              : _bodyColor.withOpacity(0.3),
                        ),
                      ),
                      child: Text(
                        mood.toUpperCase(),
                        style: TextStyle(
                          color: isSelected
                              ? (mood == 'happy' ? Colors.black : Colors.white)
                              : _bodyColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          // DAYS OF WEEK
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']
                  .map(
                    (day) => Expanded(
                      child: Center(
                        child: Text(
                          day,
                          style: TextStyle(
                            color: _bodyColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: 10),

          // GRID
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
              ),
              itemCount: days.length,
              itemBuilder: (context, index) {
                final day = days[index];
                final isCurrentMonth = day.month == _focusedMonth.month;
                final entry = _getEntryForDay(day);
                final isToday =
                    DateTime.now().year == day.year &&
                    DateTime.now().month == day.month &&
                    DateTime.now().day == day.day;

                if (!isCurrentMonth) {
                  return const SizedBox(); // Hide padding days
                }

                return GestureDetector(
                  onTap: () {
                    setState(() => _selectedDay = day);
                    // Optional: Show details dialog or navigate
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: entry != null
                          ? _getMoodColor(entry.mood).withOpacity(0.2)
                          : _surfaceColor,
                      border: isToday
                          ? Border.all(color: _getMoodColor('happy'), width: 2)
                          : null,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '${day.day}',
                          style: TextStyle(
                            color: entry != null
                                ? _getMoodColor(entry.mood)
                                : _bodyColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (entry != null) ...[
                          const SizedBox(height: 4),
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: _getMoodColor(entry.mood),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // SELECTED DAY DETAILS (Optional Preview)
          if (_selectedDay != null) _buildSelectedDayDetails(),
        ],
      ),
    );
  }

  Widget _buildSelectedDayDetails() {
    final entry = _getEntryForDay(_selectedDay!);
    if (entry == null) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _surfaceColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 40,
            decoration: BoxDecoration(
              color: _getMoodColor(entry.mood),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.title,
                  style: TextStyle(
                    color: _headingColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  entry.content,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: _bodyColor, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
