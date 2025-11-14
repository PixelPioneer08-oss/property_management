import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:visit/Loginscreen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isEditingName = false;
  bool _isEditingEmail = false;
  bool _isEditingPhone = false;

  String _adminId = ''; // Store the admin_id here
  String _fullName = '';
  String _email = '';
  String _phone = '';
  String _profilePhoto = '';

  bool _isLoading = true;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadAdminId();
  }

  // Function to load admin_id from SharedPreferences
  Future<void> _loadAdminId() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _adminId = prefs.getString('adminId') ?? ''; // Retrieve admin_id
    });
    if (_adminId.isNotEmpty) {
      await _fetchProfileData();
    }
  }

  // Fetch profile data from API using admin_id
  Future<void> _fetchProfileData() async {
    final String url = 'https://manailluu.com/api/view_profile_by_id.php?admin_id=$_adminId';
    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);

        if (data['status'] == 'success') {
          setState(() {
            _fullName = data['data'][0]['admin_fullname'] ?? 'N/A';
            _email = data['data'][0]['admin_email'] ?? 'N/A';
            _phone = data['data'][0]['admin_mobile'] ?? 'N/A';
            _profilePhoto = data['data'][0]['admin_image'] ?? 'default.png';
            _nameController.text = _fullName;
            _emailController.text = _email;
            _phoneController.text = _phone;
            _isLoading = false;
          });
        } else {
          setState(() {
            _isLoading = false;
          });
          print('Error: ${data['message']}');
        }
      } else {
        setState(() {
          _isLoading = false;
        });
        print('Failed to load profile data');
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      print('Error: $e');
    }
  }

  void _toggleEdit(String field) {
    setState(() {
      if (field == "name") {
        _isEditingName = !_isEditingName;
      } else if (field == "email") {
        _isEditingEmail = !_isEditingEmail;
      } else if (field == "phone") {
        _isEditingPhone = !_isEditingPhone;
      }
    });
  }

  void _logout() {
    Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (context) => LoginScreen()));
  }

  Widget _buildEditableField(String label, TextEditingController controller,
      bool isEditing, String field) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            enabled: isEditing,
            decoration: InputDecoration(
              labelText: label,
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
            ),
          ),
        ),
        IconButton(
          icon: Icon(isEditing ? Icons.save : Icons.edit,
              color: isEditing ? Colors.green : Colors.blue),
          onPressed: () => _toggleEdit(field),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Profile"),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: const Color.fromARGB(255, 172, 169, 169),
                    backgroundImage: NetworkImage(
                        _profilePhoto.isEmpty
                            ? "assets/profile.jpg"
                            : _profilePhoto),
                  ),
                  const SizedBox(height: 20),
                  // Text(
                  //   'Admin ID: $_adminId', // Display admin ID
                  //   style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  // ),
                  const SizedBox(height: 20),
                  _buildEditableField(
                      "Full Name", _nameController, _isEditingName, "name"),
                  const SizedBox(height: 10),
                  _buildEditableField(
                      "Email", _emailController, _isEditingEmail, "email"),
                  const SizedBox(height: 10),
                  _buildEditableField(
                      "Phone Number", _phoneController, _isEditingPhone, "phone"),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _logout,
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                    child: const Text("Logout", style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
            ),
    );
  }
}
