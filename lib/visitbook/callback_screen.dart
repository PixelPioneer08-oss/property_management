import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

class CallBackScreen extends StatelessWidget {
  const CallBackScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Call Back'),
        backgroundColor: Colors.teal,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Clients to Call Back',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            // Call the fetchLeads function and display the leads
            Expanded(
              child: FutureBuilder<List<Lead>>(
                future: fetchLeads(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(child: Text('No leads to call back.'));
                  } else {
                    List<Lead> leads = snapshot.data!;
                    return ListView.builder(
                      itemCount: leads.length,
                      itemBuilder: (context, index) {
                        return _buildContactCard(context, leads[index]);
                      },
                    );
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper function to fetch leads from the API
  Future<List<Lead>> fetchLeads() async {
    final response = await http.get(Uri.parse('https://manailluu.com/api/view_leads.php?status=call%20back'));

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      List<Lead> leads = (data['data'] as List)
          .map((item) => Lead.fromJson(item))
          .toList();
      return leads;
    } else {
      throw Exception('Failed to load leads');
    }
  }

  // Widget to build individual contact card
  Widget _buildContactCard(BuildContext context, Lead lead) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16.0),
        title: Row(
          children: [
            Text(
              lead.customerName,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(lead.mobileNumber, style: const TextStyle(fontSize: 14)),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.phone, color: Colors.green),
              onPressed: () {
                _launchDialer(lead.mobileNumber);  // Call the method to launch the dialer
              },
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.mail, color: Colors.blue),
              onPressed: () {
                _launchEmail(lead.mobileNumber);  // Open email client (not implemented here)
              },
            ),
            const SizedBox(width: 8),
          ],
        ),
        onTap: () {
          // Navigate to contact detail screen on tap
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ContactDetailScreen(lead: lead),
            ),
          );
        },
      ),
    );
  }

  // Helper function to launch dialer
  Future<void> _launchDialer(String phoneNumber) async {
    final url = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      throw 'Could not launch $url';
    }
  }

  // Helper function to launch email client
  Future<void> _launchEmail(String email) async {
    final emailUri = Uri(scheme: 'mailto', path: email);
    if (await canLaunchUrl(emailUri)) {
      await launchUrl(emailUri);
    } else {
      throw 'Could not launch $emailUri';
    }
  }
}

class ContactDetailScreen extends StatelessWidget {
  final Lead lead;

  const ContactDetailScreen({required this.lead, super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Contact Details'),
        backgroundColor: Colors.teal,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Contact Info Header
            Row(
              children: [
                Text(
                  lead.customerName,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                // Action Icons for Call, Email
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.phone, color: Colors.green),
                      onPressed: () {
                        _launchDialer(lead.mobileNumber);  // Call the method to launch the dialer
                      },
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.mail, color: Colors.blue),
                      onPressed: () {
                        _launchEmail(lead.mobileNumber);  // Open email client (not implemented here)
                      },
                    ),
                    const SizedBox(width: 8),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            // Contact Details
            _buildDetailRow('Location:', lead.location),
            _buildDetailRow('Mobile No:', lead.mobileNumber),
            _buildDetailRow('City:', lead.city),
            _buildDetailRow('Budget:', lead.budget),
            _buildDetailRow('Property Type:', lead.propertyrequirements),
            const Divider(),
            const SizedBox(height: 20),                                                                                                                                                                                                                                                                 
            // Action Buttons (Interested, Call Back, Not Interested)
            // Row(
            //   children: [
            //     _buildActionButton('Interested', Colors.green),
            //     const SizedBox(width: 10),
            //     _buildActionButton('Call Back', Colors.blue),
            //     const SizedBox(width: 10),
            //     _buildActionButton('Not Interested', Colors.red),
            //   ],
            // ),
          ],
        ),
      ),
    );
  }

  // Helper widget for displaying contact details
  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Text(
            '$label ',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }

  // Helper method for action buttons
  Widget _buildActionButton(String label, Color color) {
    return ElevatedButton(
      onPressed: () {},
      style: ElevatedButton.styleFrom(backgroundColor: color),
      child: Text(label),
    );
  }

  // Helper function to launch dialer
  Future<void> _launchDialer(String phoneNumber) async {
    final url = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      throw 'Could not launch $url';
    }
  }

  // Helper function to launch email client
  Future<void> _launchEmail(String email) async {
    final emailUri = Uri(scheme: 'mailto', path: email);
    if (await canLaunchUrl(emailUri)) {
      await launchUrl(emailUri);
    } else {
      throw 'Could not launch $emailUri';
    }
  }
}

// Lead model class
class Lead {
  final int id;
  final String customerName;
  final String place;
  final String mobileNumber;
  final String visitDate;
  final String? visitTime;
  final String location;
  final String budget;
  final String propertyrequirements;
  final String city;

  Lead({
    required this.id,
    required this.customerName,
    required this.place,
    required this.mobileNumber,
    required this.visitDate,
    required this.location,
    required this.budget,
    required this.propertyrequirements,
    required this.city,
    this.visitTime,
  });

  factory Lead.fromJson(Map<String, dynamic> json) {
    return Lead(
      id: json['id'] ?? 0,
      customerName: json['customer_name'] ?? '',
      place: json['place'] ?? '',
      mobileNumber: json['mobile_number'] ?? '',
      visitDate: json['visit_date'] ?? '',
      visitTime: json['visit_time'],
      location: json['location'] ?? '',
      budget: json['budget'] ?? '',
      propertyrequirements: json['property_requirements'] ?? '',
      city: json['place'] ?? '',
    );
  }
}
