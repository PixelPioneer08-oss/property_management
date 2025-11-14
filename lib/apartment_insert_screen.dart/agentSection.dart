import 'package:flutter/material.dart';

class AgentSection extends StatelessWidget {
  final TextEditingController agentNameController;
  final TextEditingController agentPhoneController;

  const AgentSection({
    super.key,
    required this.agentNameController,
    required this.agentPhoneController,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeading('Agent Details'),
        _buildTextField('Agent Name', agentNameController),
        _buildTextField('Agent Phone', agentPhoneController,
            inputType: TextInputType.phone, maxLength: 10),
        const SizedBox(height: 20),
      ],
    );
  }

  // Helper method to create heading
  Widget _buildHeading(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    );
  }

  // Helper method to create text fields
  Widget _buildTextField(
    String label,
    TextEditingController controller, {
    TextInputType inputType = TextInputType.text,
    int? maxLines,
    int? maxLength,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: TextFormField(
        controller: controller,
        keyboardType: inputType,
        maxLines: maxLines ?? 1,
        maxLength: maxLength,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: validator,
      ),
    );
  }
}
