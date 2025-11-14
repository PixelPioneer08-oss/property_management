import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

class CalendarWidget extends StatelessWidget {
  final Function(DateTime) onDaySelected;
  final Map<DateTime, List<Map<String, String>>> eventsByDate;

  const CalendarWidget({
    super.key,
    required this.onDaySelected,
    required this.eventsByDate,
  });

  // Helper function to normalize DateTime to remove time component
  DateTime _normalizeDate(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  // Helper function to check if the day has events (leads)
  bool _hasLeadsOnDay(DateTime day) {
    DateTime normalizedDay = _normalizeDate(day);
    return eventsByDate.containsKey(normalizedDay) &&
        eventsByDate[normalizedDay]!.isNotEmpty;
  }

  // Helper function to get events for a specific day
  List<Map<String, String>> _getEventsForDay(DateTime day) {
    DateTime normalizedDay = _normalizeDate(day);
    return eventsByDate[normalizedDay] ?? [];
  }

  @override
  Widget build(BuildContext context) {
    return TableCalendar<Map<String, String>>(
      focusedDay: DateTime.now(),
      firstDay: DateTime.utc(2020, 01, 01),
      lastDay: DateTime.utc(2030, 12, 31),
      calendarFormat: CalendarFormat.month,

      // Header Styling
      headerStyle: const HeaderStyle(
        titleTextStyle: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        formatButtonVisible: false,
        leftChevronVisible: true,
        rightChevronVisible: true,
        titleCentered: true,
      ),

      // Calendar Style
      calendarStyle: const CalendarStyle(
        todayTextStyle: TextStyle(color: Colors.white),
        todayDecoration: BoxDecoration(
          color: Colors.teal,
          shape: BoxShape.circle,
        ),
        weekendTextStyle: TextStyle(color: Colors.black),
        // Ensure markers are visible
        markersMaxCount: 1,
        markerDecoration: BoxDecoration(
          color: Colors.red,
          shape: BoxShape.circle,
        ),
      ),

      // Days of Week Styling
      daysOfWeekStyle: const DaysOfWeekStyle(
        weekdayStyle: TextStyle(color: Colors.black),
        weekendStyle: TextStyle(color: Colors.black),
      ),

      // Event loader for the selected day
      eventLoader: _getEventsForDay,

      // Custom marker for days with leads
      calendarBuilders: CalendarBuilders<Map<String, String>>(
        markerBuilder: (context, day, events) {
          if (_hasLeadsOnDay(day)) {
            final eventCount = events.length;

            return Positioned(
              bottom: 1,
              child: Container(
                margin: const EdgeInsets.only(top: 5),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                    ),
                    if (eventCount > 1) ...[
                      const SizedBox(width: 2),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 4, vertical: 1),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '$eventCount',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          }
          return const SizedBox.shrink();
        },

        // Alternative: Use the default marker with custom styling
        defaultBuilder: (context, day, focusedDay) {
          if (_hasLeadsOnDay(day)) {
            return Container(
              margin: const EdgeInsets.all(4.0),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: day.isSameDate(DateTime.now())
                    ? Colors.teal
                    : Colors.transparent,
                shape: BoxShape.circle,
                border: _hasLeadsOnDay(day)
                    ? Border.all(color: Colors.red, width: 2)
                    : null,
              ),
              child: Text(
                '${day.day}',
                style: TextStyle(
                  color: day.isSameDate(DateTime.now())
                      ? Colors.white
                      : Colors.black,
                ),
              ),
            );
          }
          return null;
        },
      ),

      // On Day Selected
      onDaySelected: (selectedDay, focusedDay) {
        onDaySelected(selectedDay);
      },
    );
  }
}

// Extension to check if two dates are the same (ignoring time)
extension DateTimeExtension on DateTime {
  bool isSameDate(DateTime other) {
    return year == other.year && month == other.month && day == other.day;
  }
}
