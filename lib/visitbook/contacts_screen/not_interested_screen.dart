import 'dart:convert';
import 'package:flutter/material.dart';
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
      home: MarkNotInterestedScreen(leadId: null),
    );
  }
}

class MarkNotInterestedScreen extends StatefulWidget {
  final int? leadId;
  const MarkNotInterestedScreen({super.key,required this.leadId});

  @override
  _MarkNotInterestedScreenState createState() =>
      _MarkNotInterestedScreenState();
}

class _MarkNotInterestedScreenState extends State<MarkNotInterestedScreen> {
  final TextEditingController _notesController = TextEditingController();
  String _selectedReason = '';
  
  Future<void> _markNotInterested() async {
    final String url =
        'https://manailluu.com/api/status_update_reason.php?lead_id=${widget.leadId}&notes=${Uri.encodeComponent(_notesController.text)}&reason_for_not_interested=${Uri.encodeComponent(_selectedReason)}&&reason_for_callback=' '&status=not%20interested';

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        // Successfully updated callback details
        final responseData = json.decode(response.body);
        if (responseData['status'] == 'success') {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Marked as Not Interested successfully")),
          );
          Navigator.pop(context);  // Close the modal after successful scheduling
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Failed to mark as Not Interested")),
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

  @override
  Widget build(BuildContext context) {
    double screenHeight = MediaQuery.of(context).size.height;
    double screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      // No background color set here to keep it transparent
      body: Stack(
        children: [
          // Transparent background
          Positioned.fill(
            child: Container(
              color: Colors.grey.shade400, // Ensure the background is transparent
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              height: screenHeight * 0.49,  // 40% height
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
                      'Reason for Not Interested',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 10,
                      children: [
                        _buildReasonChip('Low Budget'),
                        _buildReasonChip('Not A Property Seeker'),
                        _buildReasonChip('Location Mismatch'),
                        _buildReasonChip('DND'),
                        _buildReasonChip('Broker Lead'),
                        _buildReasonChip('Invalid Number'),
                        _buildReasonChip('Other'),
                      ],
                    ),
                    const SizedBox(height: 10),
                    const Text('Notes (if any)'),
                    TextField(
                      controller: _notesController,
                      decoration: InputDecoration(
                        hintText: 'Enter notes...',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Center(
                      child: ElevatedButton(
                        onPressed: _markNotInterested,  // Call API when button is clicked
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red, // Button color
                        ),
                        child: const Text('Mark Not Interested'),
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
}
