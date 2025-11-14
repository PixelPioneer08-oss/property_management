import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: CallbackReminderModal(leadId: null),
    );
  }
}

class CallbackReminderModal extends StatefulWidget {
  final int? leadId;
  const CallbackReminderModal({super.key, required this.leadId});

  @override
  _CallbackReminderModalState createState() => _CallbackReminderModalState();
}

class _CallbackReminderModalState extends State<CallbackReminderModal> {
  final TextEditingController _notesController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();
  String _selectedReason = 'Not Picked';

  @override
  Widget build(BuildContext context) {
    double screenHeight = MediaQuery.of(context).size.height;
    double screenWidth = MediaQuery.of(context).size.width;
    
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Background screen (optional, if you want a blur or dark background)
          GestureDetector(
            onTap: () => Navigator.pop(context), // Close the modal when tapping outside
            child: Container(
              color: Colors.black.withOpacity(0.4),
            ),
          ),
          // Modal with 50% screen height
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              height: screenHeight * 0.53,  // Modal takes up 50% height
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(12),
                  topRight: Radius.circular(12),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Close button inside the body of the modal
                    Align(
                      alignment: Alignment.topRight,
                      child: Container(
                        padding: const EdgeInsets.all(0.0),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,  // This makes it circular
                          color: Colors.black.withOpacity(0.6),  // Background color of the circle
                        ),
                        child: IconButton(
                          icon: Icon(Icons.close, color: Colors.white),
                          onPressed: () => Navigator.pop(context), // Close the modal
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Select date and time',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    Row(
                      children: [
                        TextButton(
                          onPressed: () {
                            _selectDate(context);
                          },
                          child: Text(
                            DateFormat('dd/MM/yy').format(_selectedDate),
                            style: TextStyle(color: Colors.teal),
                          ),
                        ),
                        const SizedBox(width: 8),
                        TextButton(
                          onPressed: () {
                            _selectTime(context);
                          },
                          child: Text(
                            _selectedTime.format(context),
                            style: TextStyle(color: Colors.teal),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const Text('Reason for Call Back'),
                    Wrap(
                      spacing: 10,
                      children: [
                        _buildReasonChip('Not Picked'),
                        _buildReasonChip('On Request'),
                        _buildReasonChip('Not Reachable'),
                        _buildReasonChip('Switched Off'),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const Text('Notes (if any)'),
                    TextField(
                      controller: _notesController,
                      decoration: InputDecoration(
                        hintText: 'Notes...',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Center(
                      child: ElevatedButton(
                        onPressed: () {
                          // Call the API when the user clicks on the button
                          _scheduleCallback();
                        },
                        child: const Text('Schedule now'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReasonChip(String reason) {
    return ChoiceChip(
      label: Text(reason),
      selected: _selectedReason == reason,
      onSelected: (selected) {
        setState(() {
          _selectedReason = reason;
        });
      },
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2023),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null && picked != _selectedTime) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  Future<void> _scheduleCallback() async {
    // Prepare the API URL with the data
    final String url =
        'https://manailluu.com/api/status_update_reason.php?lead_id=${widget.leadId}&visit_date=${DateFormat('dd-MM-yyyy').format(_selectedDate)}&visit_time=${_selectedTime.format(context)}&notes=${Uri.encodeComponent(_notesController.text)}&reason_for_not_interested=' '&reason_for_callback=${Uri.encodeComponent(_selectedReason)}&status=call%20back';

    try {
      final response = await http.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        // Successfully updated callback details
        final responseData = json.decode(response.body);
        if (responseData['status'] == 'success') {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Callback scheduled successfully")),
          );
          Navigator.pop(context);  // Close the modal after successful scheduling
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Failed to schedule callback")),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: Unable to connect to the server")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }
}
