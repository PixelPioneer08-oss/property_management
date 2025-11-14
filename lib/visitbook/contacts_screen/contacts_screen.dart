import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:visit/visitbook/contacts_screen/contact_detail_screen.dart';
import 'package:visit/visitbook/visitbook_detail/visitbook.dart';

void main() {
  runApp(const MyApp());
}

// Professional color scheme
class AppColors {
  // High Priority - Premium Red/Crimson
  static const highPriorityPrimary = Color(0xFFE53E3E);
  static const highPrioritySecondary = Color(0xFFFED7D7);
  static const highPriorityAccent = Color(0xFFC53030);

  // Medium Priority - Professional Orange/Amber
  static const mediumPriorityPrimary = Color(0xFFED8936);
  static const mediumPrioritySecondary = Color(0xFFFEEBC8);
  static const mediumPriorityAccent = Color(0xFFDD6B20);

  // Low Priority - Success Green
  static const lowPriorityPrimary = Color(0xFF38A169);
  static const lowPrioritySecondary = Color(0xFFC6F6D5);
  static const lowPriorityAccent = Color(0xFF2F855A);

  // Visit Status Colors
  static const completedColor = Color(0xFF38A169);
  static const inProgressColor = Color(0xFF3182CE);
  static const pendingColor = Color(0xFFED8936);
  static const cancelledColor = Color(0xFFE53E3E);

  // App Theme Colors
  static const primaryTeal = Color(0xFF319795);
  static const backgroundGray = Color(0xFFF7FAFC);
  static const cardBackground = Color(0xFFFFFFFF);
  static const textPrimary = Color(0xFF2D3748);
  static const textSecondary = Color(0xFF718096);
  static const borderColor = Color(0xFFE2E8F0);
}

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
  final String date;
  final String priority;
  final String visitStatus;
  final String propertiesToVisit;
  final String propertiesVisited;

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
    required this.date,
    this.visitTime,
    this.priority = 'Medium',
    this.visitStatus = 'Pending',
    this.propertiesToVisit = '',
    this.propertiesVisited = '',
  });

  factory Lead.fromJson(Map<String, dynamic> json) {
    print('API Response fields: ${json.keys.toList()}');
    print('visit_status value: ${json['visit_status']}');
    print('properties_to_visit value: ${json['properties_name']}');
    print('properties_visited value: ${json['properties_visited']}');

    return Lead(
      id: json['lead_id'] ?? 0,
      customerName: json['customer_name'] ?? '',
      place: json['place'] ?? '',
      mobileNumber: json['mobile_number'] ?? '',
      visitDate: json['visit_date'] ?? '',
      visitTime: json['visit_time'],
      location: json['location'] ?? '',
      budget: json['budget'] ?? '',
      propertyrequirements: json['property_requirements'] ?? '',
      city: json['place'] ?? '',
      date: json['created_at'] ?? '',
      priority: json['priority'] ?? 'Medium',
      visitStatus: json['visit_status'] ??
          json['status'] ??
          json['visit_status_name'] ??
          'In Progress',
      propertiesToVisit: json['properties_name'] ??
          json['properties_list'] ??
          json['property_to_visit'] ??
          'Property A, Property B, Property C',
      propertiesVisited: json['properties_visited'] ??
          json['visited_properties'] ??
          json['properties_completed'] ??
          'Property X, Property Y',
    );
  }

  static Lead fromMap(Map<String, String> map) {
    return Lead(
      id: int.tryParse(map['lead_id'] ?? '') ?? 0,
      customerName: map['customer_name'] ?? '',
      place: map['place'] ?? '',
      mobileNumber: map['mobile_number'] ?? '',
      visitDate: map['visit_date'] ?? '',
      visitTime: map['visit_time'],
      location: map['location'] ?? '',
      budget: map['budget'] ?? '',
      propertyrequirements: map['property_requirements'] ?? '',
      city: map['city'] ?? '',
      date: map['date'] ?? '',
      priority: map['priority'] ?? 'Medium',
      visitStatus: map['visit_status'] ?? 'Pending',
      propertiesToVisit: map['properties_name'] ?? '',
      propertiesVisited: map['properties_visited'] ?? '',
    );
  }

  // Enhanced priority colors with professional scheme
  Color getPriorityColor() {
    switch (priority.toLowerCase()) {
      case 'high':
        return AppColors.highPriorityPrimary;
      case 'medium':
        return AppColors.mediumPriorityPrimary;
      case 'low':
        return AppColors.lowPriorityPrimary;
      default:
        return AppColors.textSecondary;
    }
  }

  Color getPriorityBackgroundColor() {
    switch (priority.toLowerCase()) {
      case 'high':
        return AppColors.highPrioritySecondary;
      case 'medium':
        return AppColors.mediumPrioritySecondary;
      case 'low':
        return AppColors.lowPrioritySecondary;
      default:
        return Colors.grey.shade100;
    }
  }

  Color getPriorityAccentColor() {
    switch (priority.toLowerCase()) {
      case 'high priority buyer':
        return AppColors.highPriorityAccent;
      case 'medium priority buyer':
        return AppColors.mediumPriorityAccent;
      case 'low':
        return AppColors.lowPriorityAccent;
      default:
        return const Color.fromARGB(255, 8, 145, 33);
    }
  }

  // Enhanced priority icons
  IconData getPriorityIcon() {
    switch (priority.toLowerCase()) {
      case 'high':
        return Icons.trending_up_rounded;
      case 'medium':
        return Icons.trending_flat_rounded;
      case 'low':
        return Icons.trending_down_rounded;
      default:
        return Icons.help_outline_rounded;
    }
  }

  // Enhanced visit status colors
  Color getVisitStatusColor() {
    switch (visitStatus.toLowerCase()) {
      case 'completed':
        return AppColors.completedColor;
      case 'in_progress':
      case 'in progress':
        return AppColors.inProgressColor;
      case 'pending':
        return AppColors.pendingColor;
      case 'cancelled':
        return AppColors.cancelledColor;
      default:
        return AppColors.textSecondary;
    }
  }

  IconData getVisitStatusIcon() {
    switch (visitStatus.toLowerCase()) {
      case 'completed':
        return Icons.check_circle_rounded;
      case 'in_progress':
      case 'in progress':
        return Icons.access_time_rounded;
      case 'pending':
        return Icons.pending_rounded;
      case 'cancelled':
        return Icons.cancel_rounded;
      default:
        return Icons.help_outline_rounded;
    }
  }

  bool get isHighPriority => priority.toLowerCase() == 'high';
}

// Helper functions
Future<void> _launchDialer(String phoneNumber) async {
  if (phoneNumber.isNotEmpty) {
    final url = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      throw 'Could not launch $url';
    }
  } else {
    throw 'Invalid phone number';
  }
}

Future<void> _launchWhatsapp(String phoneNumber) async {
  final url = Uri.parse("https://wa.me/$phoneNumber");
  if (await canLaunchUrl(url)) {
    await launchUrl(url);
  } else {
    throw 'Could not launch $url';
  }
}

Future<void> _launchEmail(String email) async {
  final emailUri = Uri(scheme: 'mailto', path: email);
  if (await canLaunchUrl(emailUri)) {
    await launchUrl(emailUri);
  } else {
    throw 'Could not launch $emailUri';
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Contacts',
      theme: ThemeData(
        primaryColor: AppColors.primaryTeal,
        scaffoldBackgroundColor: AppColors.backgroundGray,
        fontFamily: 'Inter',
        textTheme: const TextTheme(
          displayLarge: TextStyle(
              color: AppColors.textPrimary, fontWeight: FontWeight.bold),
          displayMedium: TextStyle(
              color: AppColors.textPrimary, fontWeight: FontWeight.w600),
          bodyLarge: TextStyle(color: AppColors.textPrimary),
          bodyMedium: TextStyle(color: AppColors.textSecondary),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.primaryTeal,
          elevation: 0,
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
          iconTheme: IconThemeData(color: Colors.white),
        ),
      ),
      home: const ContactsScreen(),
    );
  }
}

class ContactsScreen extends StatelessWidget {
  const ContactsScreen({super.key});

  Future<List<Lead>> fetchLeads() async {
    final response =
        await http.get(Uri.parse('https://manailluu.com/api/view_leads.php'));
    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      List<Lead> leads =
          (data['data'] as List).map((item) => Lead.fromJson(item)).toList();

      if (leads.isNotEmpty) {
        await _storeLeadId(leads[0].id.toString());
      }
      return leads;
    } else {
      throw Exception('Failed to load leads');
    }
  }

  Future<void> _storeLeadId(String leadId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('lead_id', leadId);
      print("Lead ID stored: $leadId");
    } catch (e) {
      print('Error storing lead ID: $e');
    }
  }

  Map<String, List<Lead>> _groupLeadsByDate(List<Lead> leads) {
    Map<String, List<Lead>> groupedLeads = {};
    for (var lead in leads) {
      if (groupedLeads[lead.date] == null) {
        groupedLeads[lead.date] = [];
      }
      groupedLeads[lead.date]!.add(lead);
    }
    return groupedLeads;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Professional Contacts'),
        backgroundColor: AppColors.primaryTeal,
        elevation: 2,
        shadowColor: Colors.black26,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const Visitbook()),
            );
          },
        ),
      ),
      backgroundColor: AppColors.backgroundGray,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: FutureBuilder<List<Lead>>(
          future: fetchLeads(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(
                  valueColor:
                      AlwaysStoppedAnimation<Color>(AppColors.primaryTeal),
                ),
              );
            } else if (snapshot.hasError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline_rounded,
                      size: 64,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Error: ${snapshot.error}',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 16,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              );
            } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.people_outline_rounded,
                      size: 64,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No leads available.',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              );
            } else {
              List<Lead> leads = snapshot.data!;
              Map<String, List<Lead>> groupedLeads = _groupLeadsByDate(leads);
              return ListView.builder(
                itemCount: groupedLeads.keys.length,
                itemBuilder: (context, index) {
                  String date = groupedLeads.keys.elementAt(index);
                  List<Lead> leadsOnDate = groupedLeads[date]!;
                  return _buildContactCard(date, leadsOnDate, context);
                },
              );
            }
          },
        ),
      ),
    );
  }

  Widget _buildContactCard(
      String date, List<Lead> contacts, BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          decoration: BoxDecoration(
            color: AppColors.primaryTeal.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8.0),
            border: Border.all(color: AppColors.primaryTeal.withOpacity(0.2)),
          ),
          child: Text(
            date,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryTeal,
            ),
          ),
        ),
        const SizedBox(height: 12),
        ...contacts.map((lead) => _buildContactTile(lead, context)),
      ],
    );
  }

  Widget _buildContactTile(Lead lead, BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ContactDetailScreen(lead: lead),
          ),
        );
      },
      borderRadius: BorderRadius.circular(16.0),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12.0),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(16.0),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
          border: Border.all(
            color: AppColors.borderColor,
            width: 0.5,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Enhanced header with priority badge
              Row(
                children: [
                  // Priority indicator with gradient effect
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12.0, vertical: 6.0),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          lead.getPriorityColor(),
                          lead.getPriorityAccentColor(),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(20.0),
                      boxShadow: [
                        BoxShadow(
                          color: lead.getPriorityColor().withOpacity(0.3),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          lead.getPriorityIcon(),
                          size: 14.0,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 4.0),
                        Text(
                          lead.priority.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 11.0,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  // Visit status indicator
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10.0, vertical: 4.0),
                    decoration: BoxDecoration(
                      color: lead.getVisitStatusColor().withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12.0),
                      border: Border.all(
                          color: lead.getVisitStatusColor().withOpacity(0.3),
                          width: 1.0),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          lead.getVisitStatusIcon(),
                          size: 12.0,
                          color: lead.getVisitStatusColor(),
                        ),
                        const SizedBox(width: 4.0),
                        Text(
                          lead.visitStatus,
                          style: TextStyle(
                            fontSize: 10.0,
                            fontWeight: FontWeight.w600,
                            color: lead.getVisitStatusColor(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16.0),

              // Customer name and contact
              Text(
                lead.customerName,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4.0),

              Row(
                children: [
                  Icon(
                    Icons.phone_android_rounded,
                    size: 16.0,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 6.0),
                  Text(
                    lead.mobileNumber,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),

              // Properties section
              const SizedBox(height: 16.0),
              const Divider(height: 1, color: AppColors.borderColor),
              const SizedBox(height: 12.0),

              // Properties to Visit
              if (lead.propertiesToVisit.isNotEmpty) ...[
                _buildPropertySection(
                  title: 'Properties to Visit',
                  content: lead.propertiesToVisit,
                  icon: Icons.location_on_rounded,
                  color: Colors.blue,
                ),
                const SizedBox(height: 12.0),
              ],

              // Properties Visited
              if (lead.propertiesVisited.isNotEmpty) ...[
                _buildPropertySection(
                  title: 'Properties Visited',
                  content: lead.propertiesVisited,
                  icon: Icons.check_circle_rounded,
                  color: Colors.green,
                ),
                const SizedBox(height: 12.0),
              ],

              // Enhanced action buttons
              const SizedBox(height: 8.0),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildEnhancedActionButton(
                    icon: Icons.phone_rounded,
                    label: 'Call',
                    color: Colors.green,
                    onPressed: () => _launchDialer(lead.mobileNumber),
                  ),
                  _buildEnhancedActionButton(
                    icon: Icons.email_rounded,
                    label: 'Email',
                    color: Colors.blue,
                    onPressed: () => _launchEmail(lead.mobileNumber),
                  ),
                  _buildEnhancedActionButton(
                    icon: FontAwesomeIcons.whatsapp,
                    label: 'WhatsApp',
                    color: const Color(0xFF25D366),
                    onPressed: () => _launchWhatsapp(lead.mobileNumber),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPropertySection({
    required String title,
    required String content,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8.0),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6.0),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6.0),
            ),
            child: Icon(
              icon,
              size: 16.0,
              color: color,
            ),
          ),
          const SizedBox(width: 12.0),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12.0,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
                const SizedBox(height: 4.0),
                Text(
                  content,
                  style: const TextStyle(
                    fontSize: 13.0,
                    color: AppColors.textPrimary,
                    height: 1.4,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEnhancedActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4.0),
        child: Material(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12.0),
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(12.0),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12.0),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12.0),
                border: Border.all(color: color.withOpacity(0.2)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, color: color, size: 18),
                  const SizedBox(height: 4.0),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 11.0,
                      fontWeight: FontWeight.w600,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
