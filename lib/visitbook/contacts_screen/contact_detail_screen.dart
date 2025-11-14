import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart'; // Add this import for date formatting
import 'package:visit/visitbook/contacts_screen/callback_screen.dart';
import 'package:visit/visitbook/contacts_screen/contacts_screen.dart';
import 'package:visit/visitbook/contacts_screen/not_interested_screen.dart';

Future<void> _launchDialer(String phoneNumber) async {
  if (phoneNumber.isNotEmpty) {
    final url = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(url)) {
      await launchUrl(url); // Launch the dialer with the phone number
    } else {
      throw 'Could not launch $url'; // Show an error if the dialer cannot be opened
    }
  } else {
    throw 'Invalid phone number'; // Show error if the phone number is empty
  }
}

Future<void> _launchWhatsapp(String phoneNumber) async {
  final url = Uri.parse("https://wa.me/$phoneNumber"); // WhatsApp URL schema
  if (await canLaunchUrl(url)) {
    await launchUrl(url); // Open WhatsApp
  } else {
    throw 'Could not launch $url'; // Error handling if WhatsApp can't be opened
  }
}

// Helper function to launch email client
Future<void> _launchEmail(String email) async {
  final emailUri = Uri(scheme: 'mailto', path: email);
  if (await canLaunchUrl(emailUri)) {
    await launchUrl(
        emailUri); // Launch the email client with the provided email
  } else {
    throw 'Could not launch $emailUri'; // Show an error if the email client cannot be opened
  }
}

class ContactDetailScreen extends StatefulWidget {
  final Lead lead;

  const ContactDetailScreen({required this.lead, super.key});

  @override
  State<ContactDetailScreen> createState() => _ContactDetailScreenState();
}

class _ContactDetailScreenState extends State<ContactDetailScreen> {
  bool _isExpanded = false;
  DateTime? selectedDate;
  TimeOfDay? selectedTime;

  Future<void> _updateLeadStatus(String status, BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    final leadId = prefs.getString('lead_id') ??
        ''; // Retrieve lead_id from SharedPreferences

    if (leadId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lead ID not found')),
      );
      return;
    }

    final String url =
        'https://manailluu.com/api/update_leads.php?lead_id=$leadId&status=$status';
    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        if (data['status'] == 'success') {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Lead status updated to $status")),
          );
          // Navigate back to the ContactsScreen after successful update
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
                builder: (context) =>
                    const ContactsScreen()), // Replace with ContactsScreen
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Failed to update status")),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to update status")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error updating status: $e")),
      );
    }
  }

  void _handleActionButtonTap(String label, String status, BuildContext context,
      {String? navigateTo}) {
    if (navigateTo == 'callback') {
      Navigator.push(
        context,
        MaterialPageRoute(
            builder: (context) =>
                CallbackReminderModal(leadId: widget.lead.id)),
      );
    } else if (navigateTo == 'not interested') {
      Navigator.push(
        context,
        MaterialPageRoute(
            builder: (context) =>
                MarkNotInterestedScreen(leadId: widget.lead.id)),
      );
    } else {
      _updateLeadStatus(status, context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Contact Details'),
        backgroundColor: const Color.fromARGB(255, 53, 185, 202),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Customer name and action icons
              Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.lead.customerName,
                      style: const TextStyle(
                        fontSize: 22,
                        color: Color.fromARGB(255, 53, 185, 202),
                        fontWeight: FontWeight.bold,
                      ),
                      softWrap: true, // allow wrapping
                      maxLines: 4, // up to 2 lines (adjust as needed)
                      overflow: TextOverflow.visible, // show all wrapped text
                    ),
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.phone, color: Colors.green),
                        onPressed: () {
                          _launchDialer(widget.lead.mobileNumber);
                        },
                        visualDensity: VisualDensity.compact,
                      ),
                      const SizedBox(
                        height: 24,
                        width: 1,
                        child: VerticalDivider(
                          thickness: 1,
                          color: Colors.grey,
                          width: 1,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.mail, color: Colors.blue),
                        onPressed: () {
                          _launchEmail(widget.lead.mobileNumber);
                        },
                        visualDensity: VisualDensity.compact,
                      ),
                      const SizedBox(
                        height: 24,
                        width: 1,
                        child: VerticalDivider(
                          thickness: 1,
                          color: Colors.grey,
                          width: 1,
                        ),
                      ),
                      IconButton(
                        icon: const FaIcon(
                          FontAwesomeIcons.whatsapp,
                          size: 30,
                          color: Colors.green,
                        ),
                        onPressed: () {
                          _launchWhatsapp(widget.lead.mobileNumber);
                        },
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Expandable details container
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                padding: const EdgeInsets.all(16),
                margin: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 8,
                      spreadRadius: 2,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header without expand/collapse button
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        'Contact Information',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.cyan,
                        ),
                      ),
                    ),

                    // Always visible basic info
                    _buildDetailRow('Mobile No:', widget.lead.mobileNumber),
                    _buildDetailRow('Location:', widget.lead.place),
                    _buildDetailRow('State:', 'Andhra Pradesh'),
                    _buildDetailRow('City:', widget.lead.city),
                    _buildDetailRow('Budget:', widget.lead.budget),
                    _buildDetailRow(
                        'Property Type:', widget.lead.propertyrequirements),
                    _buildDetailRow('Visit Date:', widget.lead.visitDate),

                    // Expandable content
                    AnimatedCrossFade(
                      duration: const Duration(milliseconds: 300),
                      crossFadeState: _isExpanded
                          ? CrossFadeState.showSecond
                          : CrossFadeState.showFirst,
                      firstChild: const SizedBox.shrink(),
                      secondChild: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Divider(height: 20, thickness: 1),
                          //add expandable data here
                        ],
                      ),
                    ),

                    // Bottom expand/collapse button
                    InkWell(
                      onTap: () {
                        setState(() {
                          _isExpanded = !_isExpanded;
                        });
                      },
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: AnimatedRotation(
                            turns: _isExpanded ? 0.5 : 0,
                            duration: const Duration(milliseconds: 300),
                            child: Icon(
                              Icons.keyboard_double_arrow_down_rounded,
                              color: const Color.fromARGB(255, 53, 185, 202),
                              size: 28,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Schedule Visit container with date and time pickers
              Container(
                padding: const EdgeInsets.all(16),
                margin: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 8,
                      spreadRadius: 2,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Schedule Visit date & Time',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.cyan,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Date Picker Section
                    Row(
                      children: [
                        const Text(
                          'Select Date: ',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey,
                          ),
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: () async {
                              final DateTime? picked = await showDatePicker(
                                context: context,
                                initialDate: selectedDate ?? DateTime.now(),
                                firstDate: DateTime.now(),
                                lastDate: DateTime.now()
                                    .add(const Duration(days: 365)),
                                builder: (context, child) {
                                  return Theme(
                                    data: Theme.of(context).copyWith(
                                      colorScheme: const ColorScheme.light(
                                        primary: Colors.cyan,
                                      ),
                                    ),
                                    child: child!,
                                  );
                                },
                              );
                              if (picked != null) {
                                setState(() {
                                  selectedDate = picked;
                                });
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 12),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey.shade300),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    selectedDate != null
                                        ? DateFormat('dd/MM/yyyy')
                                            .format(selectedDate!)
                                        : 'Select Date',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                      color: selectedDate != null
                                          ? Colors.black87
                                          : Colors.grey.shade600,
                                    ),
                                  ),
                                  const Icon(Icons.calendar_today,
                                      size: 20, color: Colors.cyan),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Time Picker Section
                    Row(
                      children: [
                        const Text(
                          'Select Time: ',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey,
                          ),
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: () async {
                              final TimeOfDay? picked = await showTimePicker(
                                context: context,
                                initialTime: selectedTime ?? TimeOfDay.now(),
                                builder: (context, child) {
                                  return Theme(
                                    data: Theme.of(context).copyWith(
                                      colorScheme: const ColorScheme.light(
                                        primary: Colors.cyan,
                                      ),
                                    ),
                                    child: child!,
                                  );
                                },
                              );
                              if (picked != null) {
                                setState(() {
                                  selectedTime = picked;
                                });
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 12),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey.shade300),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    selectedTime != null
                                        ? selectedTime!.format(context)
                                        : 'Select Time',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                      color: selectedTime != null
                                          ? Colors.black87
                                          : Colors.grey.shade600,
                                    ),
                                  ),
                                  const Icon(Icons.access_time,
                                      size: 20, color: Colors.cyan),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Center(
                      child: ElevatedButton(
                        onPressed: () {
                          // Call the API when the user clicks on the button
                          // _scheduleCallback();
                        },
                        child: const Text('Save'),
                      ),
                    ),
                  ],
                ),
              ),

              // Add some bottom padding to account for the fixed bottom navigation
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              spreadRadius: 0,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildBottomActionButton(
                  'Not Interested',
                  Colors.red,
                  'not interested',
                  context,
                  Icons.cancel,
                  navigateTo: 'not interested',
                ),
                _buildBottomActionButton(
                  'Call Back',
                  Colors.blue,
                  'call back',
                  context,
                  Icons.phone_callback,
                  navigateTo: 'callback',
                ),
                _buildBottomActionButton(
                  'Interested',
                  Colors.green,
                  'interested',
                  context,
                  Icons.check_circle,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.grey,
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.black87,
                fontWeight: FontWeight.w500,
              ),
              softWrap: true,
              overflow: TextOverflow.visible,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActionButton(String label, Color color, String status,
      BuildContext context, IconData icon,
      {String? navigateTo}) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6.0),
        child: InkWell(
          onTap: () => _handleActionButtonTap(label, status, context,
              navigateTo: navigateTo),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: color.withOpacity(0.1),
              border: Border.all(color: color.withOpacity(0.3)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  color: color,
                  size: 24,
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
