import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

class Appointment {
  final String person;
  final String time;
  final String purpose;
  final DateTime date;
  String status;

  Appointment({
    required this.person,
    required this.time,
    required this.purpose,
    required this.date,
    this.status = 'Pending',
  });
}

class DailyAppointmentScreen extends StatefulWidget {
  const DailyAppointmentScreen({super.key});

  @override
  _DailyAppointmentScreenState createState() => _DailyAppointmentScreenState();
}

class _DailyAppointmentScreenState extends State<DailyAppointmentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _personController = TextEditingController();
  final _timeController = TextEditingController();
  final _purposeController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  DateTime _focusedDate = DateTime.now();
  final List<Appointment> _appointments = [];
  bool _showTwoWeeks = false;

  @override
  void dispose() {
    _personController.dispose();
    _timeController.dispose();
    _purposeController.dispose();
    super.dispose();
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _appointments.add(Appointment(
          person: _personController.text,
          time: _timeController.text,
          purpose: _purposeController.text,
          date: DateTime(
            _selectedDate.year,
            _selectedDate.month,
            _selectedDate.day,
          ),
        ));
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Appointment saved successfully')),
      );
      _personController.clear();
      _timeController.clear();
      _purposeController.clear();
    }
  }

  void _updateStatus(Appointment appointment, String? newStatus) {
    if (newStatus != null) {
      setState(() {
        appointment.status = newStatus;
      });
    }
  }

  List<Appointment> _getAppointmentsForDate(DateTime date) {
    return _appointments.where((appointment) {
      return appointment.date.year == date.year &&
          appointment.date.month == date.month &&
          appointment.date.day == date.day;
    }).toList();
  }

  List<Appointment> _getAppointmentsForTwoWeeks() {
    final now = DateTime.now();
    final twoWeeksLater = now.add(const Duration(days: 14));
    return _appointments.where((appointment) {
      return appointment.date.isAfter(now.subtract(const Duration(days: 1))) &&
          appointment.date.isBefore(twoWeeksLater.add(const Duration(days: 1)));
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Appointment'),
        backgroundColor: Colors.blue,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TableCalendar(
                firstDay: DateTime.utc(2020, 1, 1),
                lastDay: DateTime.utc(2030, 12, 31),
                focusedDay: _focusedDate,
                selectedDayPredicate: (day) => isSameDay(_selectedDate, day),
                onDaySelected: (selectedDay, focusedDay) {
                  setState(() {
                    _selectedDate = selectedDay;
                    _focusedDate = focusedDay;
                    _showTwoWeeks = false; // Reset to daily view
                  });
                },
                eventLoader: _getAppointmentsForDate,
                calendarStyle: const CalendarStyle(
                  todayDecoration: BoxDecoration(
                    color: Colors.blue,
                    shape: BoxShape.circle,
                  ),
                  selectedDecoration: BoxDecoration(
                    color: Colors.blue,
                    shape: BoxShape.circle,
                  ),
                  markerDecoration: BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              const SizedBox(height: 16.0),
              Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Add Appointment for ${DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day).toString().split(' ')[0]}',
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8.0),
                    TextFormField(
                      controller: _personController,
                      decoration: const InputDecoration(
                        labelText: 'Person to Meet',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter a person\'s name';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16.0),
                    TextFormField(
                      controller: _timeController,
                      decoration: const InputDecoration(
                        labelText: 'Time',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter a time';
                        }
                        return null;
                      },
                      readOnly: true, // Prevent manual editing
                      onTap: () async {
                        TimeOfDay? pickedTime = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay.now(),
                        );
                        if (pickedTime != null) {
                          _timeController.text = pickedTime.format(context);
                        }
                      },
                    ),
                    const SizedBox(height: 16.0),
                    TextFormField(
                      controller: _purposeController,
                      decoration: const InputDecoration(
                        labelText: 'Purpose',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 3,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter the purpose';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24.0),
                    Center(
                      child: ElevatedButton(
                        onPressed: _submitForm,
                        child: const Text('Save Appointment'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24.0),
              Wrap(
                spacing: 8.0,
                runSpacing: 8.0,
                alignment: WrapAlignment.spaceBetween,
                children: [
                  Text(
                    _showTwoWeeks
                        ? 'Appointments for Next Two Weeks'
                        : 'Visitor Follow-up for ${DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day).toString().split(' ')[0]}',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.blue, width: 2.0),
                          borderRadius: BorderRadius.circular(8.0),
                          color: Colors.blue.withOpacity(0.1),
                        ),
                        child: TextButton(
                          onPressed: () {
                            setState(() {
                              _showTwoWeeks = false;
                            });
                          },
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16.0, vertical: 8.0),
                            foregroundColor: Colors.blue,
                          ),
                          child: const Text(
                            'Show Daily',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8.0),
                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.blue, width: 2.0),
                          borderRadius: BorderRadius.circular(8.0),
                          color: Colors.blue.withOpacity(0.1),
                        ),
                        child: TextButton(
                          onPressed: () {
                            setState(() {
                              _showTwoWeeks = true;
                            });
                          },
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16.0, vertical: 8.0),
                            foregroundColor: Colors.blue,
                          ),
                          child: const Text(
                            'Show Two Weeks',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8.0),
              if (_showTwoWeeks)
                ..._getAppointmentsForTwoWeeks().map((appointment) {
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Date: ${appointment.date.toString().split(' ')[0]}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text('Person: ${appointment.person}',
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4.0),
                          Text('Time: ${appointment.time}'),
                          const SizedBox(height: 4.0),
                          Text('Purpose: ${appointment.purpose}'),
                          const SizedBox(height: 8.0),
                          Row(
                            children: [
                              const Text('Status: '),
                              DropdownButton<String>(
                                value: appointment.status,
                                items: ['Pending', 'Completed', 'Cancelled']
                                    .map((String status) {
                                  return DropdownMenuItem<String>(
                                    value: status,
                                    child: Text(status),
                                  );
                                }).toList(),
                                onChanged: (newStatus) =>
                                    _updateStatus(appointment, newStatus),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                })
              else
                ..._getAppointmentsForDate(_selectedDate).map((appointment) {
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Person: ${appointment.person}',
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4.0),
                          Text('Time: ${appointment.time}'),
                          const SizedBox(height: 4.0),
                          Text('Purpose: ${appointment.purpose}'),
                          const SizedBox(height: 8.0),
                          Row(
                            children: [
                              const Text('Status: '),
                              DropdownButton<String>(
                                value: appointment.status,
                                items: ['Pending', 'Completed', 'Cancelled']
                                    .map((String status) {
                                  return DropdownMenuItem<String>(
                                    value: status,
                                    child: Text(status),
                                  );
                                }).toList(),
                                onChanged: (newStatus) =>
                                    _updateStatus(appointment, newStatus),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              if (!_showTwoWeeks &&
                  _getAppointmentsForDate(_selectedDate).isEmpty)
                const Text('No appointments for this date.'),
              if (_showTwoWeeks && _getAppointmentsForTwoWeeks().isEmpty)
                const Text('No appointments in the next two weeks.'),
            ],
          ),
        ),
      ),
    );
  }
}
