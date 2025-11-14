import 'package:flutter/material.dart';

class VisitorIdentificationScreen extends StatefulWidget {
  const VisitorIdentificationScreen({super.key});

  @override
  _VisitorIdentificationScreenState createState() =>
      _VisitorIdentificationScreenState();
}

class _VisitorIdentificationScreenState
    extends State<VisitorIdentificationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _idController = TextEditingController();

  List<Map<String, String>> visitors = [];

  void _checkInVisitor() {
    if (_formKey.currentState!.validate()) {
      setState(() {
        visitors.insert(0, {
          'name': _nameController.text,
          'phone': _phoneController.text,
          'id':
              _idController.text.isEmpty
                  ? DateTime.now().millisecondsSinceEpoch.toString()
                  : _idController.text,
        });
      });

      _nameController.clear();
      _phoneController.clear();
      _idController.clear();

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Visitor Checked In!')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Visitor Identification')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Form(
              key: _formKey,
              child: Column(
                children: [
                  _buildTextField(_nameController, 'Full Name', Icons.person),
                  const SizedBox(height: 10),
                  _buildTextField(
                    _phoneController,
                    'Phone Number',
                    Icons.phone,
                  ),
                  const SizedBox(height: 10),
                  _buildTextField(
                    _idController,
                    'Visitor ID (Optional)',
                    Icons.badge,
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _checkInVisitor,
                    child: const Text('Check-In'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Expanded(child: _buildVisitorList()),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon,
  ) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: const OutlineInputBorder(),
      ),
      validator: (value) => value!.isEmpty ? '$label is required' : null,
    );
  }

  Widget _buildVisitorList() {
    return visitors.isEmpty
        ? const Center(child: Text('No visitors yet.'))
        : ListView.builder(
          itemCount: visitors.length,
          itemBuilder: (context, index) {
            return ListTile(
              leading: const Icon(Icons.person),
              title: Text(visitors[index]['name']!),
              subtitle: Text('Phone: ${visitors[index]['phone']}'),
            );
          },
        );
  }
}
