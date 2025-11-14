import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';

class CalendarWithMarks extends StatefulWidget {
  final List<Map<String, String>> allEvents; // All events data

  const CalendarWithMarks({super.key, required this.allEvents});

  @override
  State<CalendarWithMarks> createState() => _CalendarWithMarksState();
}

class _CalendarWithMarksState extends State<CalendarWithMarks> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  // Create a map to store events by date
  final Map<DateTime, List<Map<String, String>>> _eventsByDate = {};

  @override
  void initState() {
    super.initState();
    _selectedDay = DateTime.now();
    _groupEventsByDate();
  }

  @override
  void didUpdateWidget(CalendarWithMarks oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Refresh events when widget updates
    if (widget.allEvents != oldWidget.allEvents) {
      _groupEventsByDate();
    }
  }

  // Group events by date for easy lookup
  void _groupEventsByDate() {
    _eventsByDate.clear();

    print('Grouping ${widget.allEvents.length} events'); // Debug print

    for (var event in widget.allEvents) {
      try {
        String? visitDateStr = event['visitdate'];
        if (visitDateStr == null || visitDateStr.isEmpty) {
          print('Skipping event with null/empty visitdate: $event');
          continue;
        }

        // Try different date formats
        DateTime? eventDate;
        List<String> dateFormats = [
          'yyyy-MM-dd',
          'dd-MM-yyyy',
          'MM/dd/yyyy',
          'dd/MM/yyyy',
          'yyyy/MM/dd',
        ];

        for (String format in dateFormats) {
          try {
            eventDate = DateFormat(format).parse(visitDateStr);
            break;
          } catch (e) {
            // Continue to next format
          }
        }

        if (eventDate == null) {
          print('Could not parse date: $visitDateStr');
          continue;
        }

        // Normalize to midnight for date comparison
        DateTime normalizedDate =
            DateTime(eventDate.year, eventDate.month, eventDate.day);

        if (_eventsByDate[normalizedDate] == null) {
          _eventsByDate[normalizedDate] = [];
        }
        _eventsByDate[normalizedDate]!.add(event);

        print('Added event for date: $normalizedDate'); // Debug print
      } catch (e) {
        print('Error processing event: $event, Error: $e');
      }
    }

    print('Total dates with events: ${_eventsByDate.length}'); // Debug print
    setState(() {}); // Trigger rebuild after grouping events
  }

  // Get events for a specific day
  List<Map<String, String>> _getEventsForDay(DateTime day) {
    DateTime normalizedDay = DateTime(day.year, day.month, day.day);
    List<Map<String, String>> events = _eventsByDate[normalizedDay] ?? [];
    return events;
  }

  // Check if a day has events (with leads)
  bool _hasLeadsOnDay(DateTime day) {
    DateTime normalizedDay = DateTime(day.year, day.month, day.day);
    bool hasLeads = _eventsByDate.containsKey(normalizedDay) &&
        _eventsByDate[normalizedDay]!.isNotEmpty;
    return hasLeads;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Calendar with Lead Marks'),
        backgroundColor: Colors.teal,
        actions: [
          // Debug button to show events count
          IconButton(
            icon: Icon(Icons.info),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text('Debug Info'),
                  content: Text('Total events: ${widget.allEvents.length}\n'
                      'Dates with events: ${_eventsByDate.length}\n'
                      'Events by date: ${_eventsByDate.keys.map((k) => '${DateFormat('yyyy-MM-dd').format(k)}: ${_eventsByDate[k]!.length}').join('\n')}'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text('OK'),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          TableCalendar<Map<String, String>>(
            firstDay: DateTime.utc(2020, 1, 1),
            lastDay: DateTime.utc(2030, 12, 31),
            focusedDay: _focusedDay,
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
            eventLoader: _getEventsForDay,
            calendarFormat: CalendarFormat.month,

            // Styling
            calendarStyle: CalendarStyle(
              // Style for days with events (mark red if lead is present)
              markerDecoration: BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
              ),
              markersMaxCount: 3,
              markerSize: 8.0,
              markerMargin: EdgeInsets.symmetric(horizontal: 0.5),

              // Today's styling
              todayDecoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.7),
                shape: BoxShape.circle,
              ),

              // Selected day styling
              selectedDecoration: BoxDecoration(
                color: Colors.teal,
                shape: BoxShape.circle,
              ),

              // Weekend styling
              weekendTextStyle: TextStyle(color: Colors.red[400]),

              // Default text style
              defaultTextStyle: TextStyle(color: Colors.black),
            ),

            // Header styling
            headerStyle: HeaderStyle(
              formatButtonVisible: false,
              titleCentered: true,
              titleTextStyle: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.teal,
              ),
              leftChevronIcon: Icon(Icons.chevron_left, color: Colors.teal),
              rightChevronIcon: Icon(Icons.chevron_right, color: Colors.teal),
            ),

            // Custom marker builder for more control
            calendarBuilders: CalendarBuilders<Map<String, String>>(
              markerBuilder: (context, day, events) {
                // Check if the day has leads using our helper function
                if (_hasLeadsOnDay(day)) {
                  final eventCount = events.length;

                  return Positioned(
                    bottom: 1,
                    child: Container(
                      margin: EdgeInsets.only(top: 4),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Always show the red dot
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                          ),
                          // Show count badge if more than 1 event
                          if (eventCount > 1) ...[
                            SizedBox(width: 2),
                            Container(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 4, vertical: 1),
                              decoration: BoxDecoration(
                                color: Colors.red,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '$eventCount',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 9,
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
                return null; // Return null instead of SizedBox for better performance
              },

              // Alternative: Custom day builder that adds background styling
              defaultBuilder: (context, day, focusedDay) {
                bool hasLeads = _hasLeadsOnDay(day);
                bool isToday = isSameDay(day, DateTime.now());
                bool isSelected = isSameDay(day, _selectedDay);

                // Don't override today or selected day styling
                if (isToday || isSelected) return null;

                if (hasLeads) {
                  return Container(
                    margin: EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                          color: Colors.red.withOpacity(0.3), width: 1),
                    ),
                    child: Center(
                      child: Text(
                        '${day.day}',
                        style: TextStyle(
                          color: Colors.red[700],
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                }
                return null;
              },
            ),

            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
              });

              // Navigate to event details if there are events
              List<Map<String, String>> eventsForDay =
                  _getEventsForDay(selectedDay);
              if (eventsForDay.isNotEmpty) {
                _showEventBottomSheet(selectedDay, eventsForDay);
              } else {
                // Show a message if no events found
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                        'No leads found for ${DateFormat('MMM d, yyyy').format(selectedDay)}'),
                    duration: Duration(seconds: 2),
                  ),
                );
              }
            },

            onPageChanged: (focusedDay) {
              setState(() {
                _focusedDay = focusedDay;
              });
            },
          ),

          // Legend
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: 8),
                    Text('Has Leads', style: TextStyle(fontSize: 14)),
                  ],
                ),
                SizedBox(width: 24),
                Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: Colors.teal,
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: 8),
                    Text('Selected', style: TextStyle(fontSize: 14)),
                  ],
                ),
                SizedBox(width: 24),
                Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: Colors.orange.withOpacity(0.7),
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: 8),
                    Text('Today', style: TextStyle(fontSize: 14)),
                  ],
                ),
              ],
            ),
          ),

          // Show events count for selected day
          if (_selectedDay != null)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: _getEventsForDay(_selectedDay!).isNotEmpty
                      ? Colors.red.withOpacity(0.1)
                      : Colors.grey.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: _getEventsForDay(_selectedDay!).isNotEmpty
                        ? Colors.red.withOpacity(0.3)
                        : Colors.grey.withOpacity(0.3),
                  ),
                ),
                child: Text(
                  'Events on ${DateFormat('MMM d, yyyy').format(_selectedDay!)}: ${_getEventsForDay(_selectedDay!).length}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: _getEventsForDay(_selectedDay!).isNotEmpty
                        ? Colors.red[700]
                        : Colors.grey[700],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _showEventBottomSheet(
      DateTime selectedDate, List<Map<String, String>> events) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => EventDetailScreen(
        events: events,
        selectedDate: selectedDate,
      ),
    );
  }
}

// Your existing EventDetailScreen (modified to work with bottom sheet)
class EventDetailScreen extends StatelessWidget {
  final List<Map<String, String>> events;
  final DateTime selectedDate;

  const EventDetailScreen(
      {super.key, required this.events, required this.selectedDate});

  @override
  Widget build(BuildContext context) {
    double screenHeight = MediaQuery.of(context).size.height;
    double containerHeight = screenHeight * 0.75;

    String formattedDate = DateFormat('MMMM yyyy').format(selectedDate);
    String formattedDay = DateFormat('EEE d').format(selectedDate);

    return Container(
      height: containerHeight,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Drag handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            SizedBox(height: 16),

            // Month and Year
            Center(
              child: Text(
                formattedDate,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.teal,
                ),
              ),
            ),
            // Day and Date
            Center(
              child: Text(
                formattedDay,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.teal,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Event count badge
            Center(
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.red.withOpacity(0.3)),
                ),
                child: Text(
                  '${events.length} Lead${events.length != 1 ? 's' : ''} Found',
                  style: TextStyle(
                    color: Colors.red[700],
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Display message if no events are found
            if (events.isEmpty)
              Center(
                child: Text(
                  'No events found for this date.',
                  style: TextStyle(fontSize: 18, color: Colors.grey),
                ),
              ),
            // If events are available, display them
            if (events.isNotEmpty)
              Expanded(
                child: ListView.builder(
                  itemCount: events.length,
                  itemBuilder: (context, index) {
                    return Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8.0),
                          child: GestureDetector(
                            onTap: () {
                              _navigateToContactDetail(context, events[index]);
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                    color: Colors.grey.withOpacity(0.3)),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Visit Date and Visit Time in a Column
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 12, vertical: 8),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          // Visit Date
                                          Text(
                                            events[index]['visitdate'] ?? 'N/A',
                                            style: TextStyle(
                                              color: Colors.grey,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          // Visit Time
                                          Text(
                                            events[index]['visittime'] ?? 'N/A',
                                            style: TextStyle(
                                              color: Colors.grey,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      width: 2,
                                      height: 50,
                                      color: Colors.red,
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          // Event Title
                                          Text(
                                            events[index]['title'] ??
                                                'No Title',
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.black87,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          // Event Type under the title
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 12, vertical: 8),
                                            child: Text(
                                              events[index]['eventType'] ??
                                                  'N/A',
                                              style: TextStyle(
                                                color: Colors.teal,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    // Add arrow icon
                                    Icon(
                                      Icons.arrow_forward_ios,
                                      size: 16,
                                      color: Colors.grey,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (index < events.length - 1)
                          Divider(
                            color: Colors.grey.withOpacity(0.3),
                            thickness: 1,
                            indent: 0,
                            endIndent: 0,
                          ),
                      ],
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _navigateToContactDetail(
      BuildContext context, Map<String, String> event) {
    String? leadId = event['lead_Id'];

    if (leadId != null && leadId.isNotEmpty) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ContactDetailScreen(leadId: leadId),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Lead ID not available for this event'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}

// Your existing ContactDetailScreen remains the same
class ContactDetailScreen extends StatelessWidget {
  final String leadId;

  const ContactDetailScreen({super.key, required this.leadId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Contact Details'),
        backgroundColor: Colors.teal,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.person,
              size: 80,
              color: Colors.teal,
            ),
            const SizedBox(height: 16),
            Text(
              'Contact Details',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.teal,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Lead ID: $leadId',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal,
                foregroundColor: Colors.white,
              ),
              child: Text('Back to Events'),
            ),
          ],
        ),
      ),
    );
  }
}
