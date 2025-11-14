import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class UploadScreen extends StatefulWidget {
  const UploadScreen({super.key});

  @override
  State<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen> {
  final _formKey = GlobalKey<FormState>();

  DateTime selectedDate = DateTime.now();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _propertyIdController = TextEditingController();
  final TextEditingController _localityController = TextEditingController();
  final TextEditingController _budgetController = TextEditingController();

  String? selectedCategory;
  String? selectedBHK;
  String? selectedRequirementType;

  List<String> categories = [
    'Appartment',
    'Group House',
    'Gate Community',
    'Individual House',
    'Open Plot',
    'Commercial Building'
  ];

  List<String> bhkOptions = ['1BHK', '2BHK', '3BHK', '4BHK', '5BHK'];

  @override
  void initState() {
    super.initState();
    _dateController.text = DateFormat('dd-MM-yyyy').format(selectedDate);
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
        _dateController.text = DateFormat('dd-MM-yyyy').format(picked);
      });
    }
  }

  void _resetForm() {
    setState(() {
      _formKey.currentState?.reset();
      _dateController.text = DateFormat('dd-MM-yyyy').format(DateTime.now());
      _nameController.clear();
      _phoneController.clear();
      _propertyIdController.clear();
      _localityController.clear();
      _budgetController.clear();
      selectedCategory = null;
      selectedBHK = null;
      selectedRequirementType = null;
      selectedDate = DateTime.now();
    });
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      if (selectedRequirementType == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select one requirement type')),
        );
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Uploaded successfully')),
      );

      _resetForm();
    }
  }

  Widget _buildRequirementCheckbox(String label) {
    return RadioListTile<String>(
      title: Text(label),
      value: label,
      groupValue: selectedRequirementType,
      onChanged: (value) {
        setState(() {
          selectedRequirementType = value;
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Upload Leads'),
        backgroundColor: Colors.blueAccent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _dateController,
                readOnly: true,
                onTap: () => _selectDate(context),
                decoration: const InputDecoration(
                  labelText: 'Date *',
                  suffixIcon: Icon(Icons.calendar_today),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Name *',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value!.trim().isEmpty ? 'Name is required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone Number *',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Mobile number is required';
                  } else if (!RegExp(r'^\d{10}$').hasMatch(value.trim())) {
                    return 'Mobile number must be exactly 10 digits';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _propertyIdController,
                decoration: const InputDecoration(
                  labelText: 'Property ID *',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value!.trim().isEmpty ? 'Property ID is required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _localityController,
                decoration: const InputDecoration(
                  labelText: 'Locality *',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value!.trim().isEmpty ? 'Locality is required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _budgetController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Budget *',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value!.trim().isEmpty ? 'Budget is required' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'Category *',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value == null ? 'Category is required' : null,
                items: categories
                    .map((cat) => DropdownMenuItem(
                          value: cat,
                          child: Text(cat),
                        ))
                    .toList(),
                onChanged: (value) => setState(() {
                  selectedCategory = value;
                }),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: selectedBHK,
                decoration: const InputDecoration(
                  labelText: 'BHK *',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => value == null ? 'BHK is required' : null,
                items: bhkOptions
                    .map((bhk) => DropdownMenuItem(
                          value: bhk,
                          child: Text(bhk),
                        ))
                    .toList(),
                onChanged: (value) => setState(() {
                  selectedBHK = value;
                }),
              ),
              const SizedBox(height: 16),
              const Text('Requirement Type *'),
              _buildRequirementCheckbox('Hp'),
              _buildRequirementCheckbox('MID'),
              _buildRequirementCheckbox('Lp'),
              const SizedBox(height: 20),
              Center(
                child: ElevatedButton(
                  onPressed: _submitForm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[50],
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    minimumSize: const Size(150, 0),
                  ),
                  child: const Text('Upload', style: TextStyle(fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _dateController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _propertyIdController.dispose();
    _localityController.dispose();
    _budgetController.dispose();
    super.dispose();
  }
}
