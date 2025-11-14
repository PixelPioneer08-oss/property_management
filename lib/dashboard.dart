import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:visit/property_list_page.dart'; // ✅ Needed for PropertyListPage
import 'package:visit/visitbook/new%20leads/newleads.dart'; // ⚠️ If you rename the folder, update this path.
import 'package:visit/profile.dart';
import 'package:visit/propertymanagement.dart'; // Defines PropertyDashboard
import 'package:visit/uploadleads.dart';
import 'package:visit/visitbook/visitbook_detail/visitbook.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String adminId = '';
  String userName = 'Unknown';
  String userEmail = 'undefined';
  String userMobile = 'undefined';
  // Keep the raw string; we'll pick the right ImageProvider later.
  String userImage = 'assets/profile.jpg';

  @override
  void initState() {
    super.initState();
    fetchProfileData();
  }

  Future<void> fetchProfileData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      adminId = prefs.getString('admin_id') ?? '';

      if (adminId.isEmpty) return;

      final uri = Uri.parse(
        'https://manailluu.com/api/view_profile_by_id.php?admin_id=$adminId',
      );
      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);

        if ((data['status'] == 'success') &&
            data['data'] != null &&
            data['data'] is List &&
            (data['data'] as List).isNotEmpty) {
          final item = data['data'][0] as Map<String, dynamic>;
          setState(() {
            userName = (item['admin_fullname'] ?? 'Unknown').toString();
            userEmail = (item['admin_email'] ?? 'undefined').toString();
            userMobile = (item['admin_mobile'] ?? 'undefined').toString();
            final img = (item['admin_image'] ?? '').toString();
            userImage = img.isNotEmpty ? img : 'assets/profile.jpg';
          });
        } else {
          debugPrint("Profile response malformed or empty.");
        }
      } else {
        debugPrint("Failed to load profile data. Code: ${response.statusCode}");
      }
    } catch (e) {
      debugPrint("Error fetching profile data: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DashboardPage(
        userName: userName,
        userEmail: userEmail,
        userMobile: userMobile,
        userImage: userImage,
      ),
    );
  }
}

class DashboardPage extends StatelessWidget {
  final String userName;
  final String userEmail;
  final String userMobile;
  final String userImage;

  const DashboardPage({
    super.key,
    required this.userName,
    required this.userEmail,
    required this.userMobile,
    required this.userImage,
  });

  ImageProvider<Object> _avatarProvider(String pathOrUrl) {
    final lower = pathOrUrl.toLowerCase();
    final isNetwork =
        lower.startsWith('http://') || lower.startsWith('https://');
    if (isNetwork) return NetworkImage(pathOrUrl);
    return AssetImage(pathOrUrl);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          height: 230,
          decoration: const BoxDecoration(
            color: Colors.blueAccent,
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(30),
              bottomRight: Radius.circular(30),
            ),
          ),
        ),
        SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Property Management",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ProfileScreen(),
                          ),
                        );
                      },
                      child: CircleAvatar(
                        radius: 20,
                        backgroundImage: _avatarProvider(userImage),
                        onBackgroundImageError: (_, __) {
                          // Optional: handle errors / swap in a fallback
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                  ),
                  child: GridView.count(
                    shrinkWrap: true,
                    physics: const BouncingScrollPhysics(),
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.1,
                    children: [
                      DashboardItem(
                        title: 'Property Management',
                        image: 'assets/property.jpeg',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const PropertyDashboard(),
                            ),
                          );
                        },
                      ),
                      DashboardItem(
                        title: 'View',
                        image: 'assets/view.jpeg',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => PropertyListPage(
                                location: '',
                                minPrice: 0.0, // ✅ doubles, not ints
                                maxPrice: 500000.0,
                                minArea: 0.0,
                                maxArea: 10000.0,
                                selectedFurnishing: '',
                                selectedProjectStatus: '',
                                selectedListedBy: '',
                                selectedSorting: '',
                                selectedFlatFacings: const [],
                                selectedBuildingFacings: const [],
                                nearToMainRoad: false,
                                noRoadHit: false,
                                resale: false,
                                newProperty: false, builtupArea: '',
                              ),
                            ),
                          );
                        },
                      ),
                      DashboardItem(
                        title: 'Create Leads',
                        image:
                            'assets/new leads.jpeg', // ✅ rename file to avoid spaces & update pubspec
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const NewLeadsScreen(),
                            ),
                          );
                        },
                      ),
                      DashboardItem(
                        title: 'Visit Book',
                        image: 'assets/logs.jpg',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const Visitbook(),
                            ),
                          );
                        },
                      ),
                      DashboardItem(
                        title: 'Upload Leads',
                        image: 'assets/upload.jpeg',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const UploadScreen(),
                            ),
                          );
                        },
                      ),
                      DashboardItem(
                        title: 'Today Visit',
                        image: 'assets/visit.jpeg',
                        onTap: () {
                          // TODO: navigate to today's visits screen
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class DashboardItem extends StatelessWidget {
  final String title;
  final String image;
  final VoidCallback onTap;

  const DashboardItem({
    super.key,
    required this.title,
    required this.image,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        elevation: 4,
        shadowColor: Colors.black26,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            color: Colors.white,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                image,
                height: 50,
                errorBuilder: (_, __, ___) {
                  return const Icon(Icons.image_not_supported_outlined,
                      size: 40);
                },
              ),
              const SizedBox(height: 8),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
