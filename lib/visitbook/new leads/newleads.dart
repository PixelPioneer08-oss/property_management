import 'dart:convert';

import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:visit/dashboard.dart';

class NewLeadsScreen extends StatefulWidget {
  const NewLeadsScreen({super.key});

  @override
  State<NewLeadsScreen> createState() => _NewLeadsScreenState();
}

class _NewLeadsScreenState extends State<NewLeadsScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final TextEditingController _customerNameController = TextEditingController();
  final TextEditingController _placeController = TextEditingController();
  final TextEditingController _mobileNumberController = TextEditingController();
  final TextEditingController _whatsappNumberController =
      TextEditingController();
  final TextEditingController _priorityController = TextEditingController();
  final TextEditingController _professionController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _otherRequirementsController =
      TextEditingController();
  final TextEditingController _rentalIncomeController = TextEditingController();
  final TextEditingController _widthController = TextEditingController();
  final TextEditingController _depthController = TextEditingController();
  final TextEditingController _referenceController = TextEditingController();
  final TextEditingController _referencePhoneController =
      TextEditingController();
  final TextEditingController _minSqYardsController = TextEditingController();
  final TextEditingController _maxSqYardsController = TextEditingController();
  final TextEditingController _minFloorPriorityController =
      TextEditingController();
  final TextEditingController _maxFloorPriorityController =
      TextEditingController();
  final TextEditingController _minTotalFloorsController =
      TextEditingController();
  final TextEditingController _maxTotalFloorsController =
      TextEditingController();
  final TextEditingController _minSFTController = TextEditingController();
  final TextEditingController _maxSFTController = TextEditingController();

  // State variables
  String currentDate = DateFormat('dd-MM-yyyy').format(DateTime.now());
  bool _isWhatsappEdited = false;
  DateTime? _selectedVisitDate;
  TimeOfDay? _selectedVisitTime;

  final List<String> existingNumbers = ['9876543210', '9123456789'];

  List<String> selectedPropertyTypes = [];
  String? selectedBHK;
  String? propertyCondition;
  bool hasHomeTheatre = false;
  bool hasPoojaRoom = false;
  bool hasBalcony = false;
  String? selectedResaleAge;
  String? selectedCompletionDuration;
  String? selectedIndiviualHouseType;
  String? selectedFacing;
  String? selectedApprovalType;
  String? selectedNearToMainRoad;
  String? commercialType;
  String? rentalIncome;
  String? selectedHpMidLp;
  String? selectedBudget;
  String? selectedpriority;
  List<String> selectedPlotTypes = [];
  List<String> selectedPurposes = [];

  List<String>? _selectedProperties;

  // Constants
  static const List<String> propertyTypes = [
    'Apartment',
    'Group House',
    'Gated Community',
    'Individual House',
    'Open Plot',
    'Commercial Building'
  ];

  static const List<String> bhkOptions = [
    '1BHK',
    '2BHK',
    '3BHK',
    '4BHK',
    '5BHK',
    '5BHK+'
  ];

  static const List<String> prioritys = [
    'High Priority Buyer',
    'Medium Priority Buyer',
    'Low Priority Buyer'
  ];

  static const List<String> resaleAges = [
    '<1 year',
    '1-3 years',
    '3-5 years',
    '5+ years'
  ];

  static const List<String> completionDurations = [
    '3 Months',
    '6 Months',
    '1 Year',
    '2 Years',
    '3 Years'
  ];

  static const List<String> floorTypeOptions = [
    'Ground Floor',
    'G+1',
    'G+2',
    'G+3',
    'Duplex',
    'Triplex'
  ];

  static const List<String> facingOptions = [
    'E',
    'W',
    'N',
    'S',
    'EWN',
    'EN',
    'Any'
  ];

  static const List<String> budgetOptions = [
    '1-10 L',
    '10-15 L',
    '15-20 L',
    '20-25 L',
    '25-30 L',
    '30-40 L',
    '40-45 L',
    '45-50 L',
    '50-60 L',
    '60-65 L',
    '65-70 L',
    '70-75 L',
    '75-80 L',
    '80-85 L',
    '85-90 L',
    '90 L - 1 Cr',
    '1-1.10 Cr',
    '1.10-1.20 Cr',
    '1.20-1.30 Cr',
    '1.30-1.50 Cr',
    '1.50-2 Cr',
    '2-2.50 Cr',
    '2.50-3 Cr',
    '3-4 Cr',
    '4-5 Cr',
    '5-6 Cr',
    '6-7 Cr',
    '7-8 Cr',
    '8-10 Cr',
    '10-15 Cr',
    '15-20 Cr',
    '20-50 Cr',
    '50-100 Cr',
    '100+ Cr'
  ];

  static const List<String> approvalTypes = ['Approved', 'Non Approved', 'Any'];
  static const List<String> nearToMainRoadOptions = ['Yes', 'No'];
  static const List<String> plotTypeOptions = [
    'Residential',
    'Commercial',
    'Ventures'
  ];
  static const List<String> purposeOptions = [
    'For Residential Building construction ',
    'For Apartment Construction',
    'For Commercial Construction',
    'Investment purpose'
  ];

  // Color scheme
  static const Color primaryColor = Color(0xFF2196F3);
  static const Color surfaceColor = Color(0xFFF8F9FA);
  static const Color cardColor = Colors.white;
  static const Color borderColor = Color(0xFFE1E8ED);

  @override
  void initState() {
    super.initState();
    _mobileNumberController.addListener(_autoFillWhatsappNumber);
    _whatsappNumberController.addListener(_whatsappEditedListener);
  }

  @override
  void dispose() {
    _customerNameController.dispose();
    _placeController.dispose();
    _mobileNumberController.dispose();
    _whatsappNumberController.dispose();
    _priorityController.dispose();
    _professionController.dispose();
    _locationController.dispose();
    _otherRequirementsController.dispose();
    _rentalIncomeController.dispose();
    _widthController.dispose();
    _depthController.dispose();
    _referenceController.dispose();
    _referencePhoneController.dispose();
    _minSqYardsController.dispose();
    _maxSqYardsController.dispose();
    _minFloorPriorityController.dispose();
    _maxFloorPriorityController.dispose();
    _minTotalFloorsController.dispose();
    _maxTotalFloorsController.dispose();
    _minSFTController.dispose();
    _maxSFTController.dispose();
    super.dispose();
  }

  void _autoFillWhatsappNumber() {
    if (!_isWhatsappEdited) {
      _whatsappNumberController.text = _mobileNumberController.text;
    }
  }

  void _whatsappEditedListener() {
    _isWhatsappEdited =
        _whatsappNumberController.text != _mobileNumberController.text;
  }

  Future<void> _selectVisitDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2101),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(primary: primaryColor),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedVisitDate) {
      setState(() {
        _selectedVisitDate = picked;
      });
    }
  }

  Future<void> _selectVisitTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(primary: primaryColor),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedVisitTime) {
      setState(() {
        _selectedVisitTime = picked;
      });
    }
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      String? errorMessage = _validateAllFields();

      if (errorMessage == null) {
        await _sendLeadToApi();
        _showSuccessSnackBar('Lead submitted successfully');
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => DashboardScreen()),
        );
        _clearForm();
      } else {
        _showErrorSnackBar(errorMessage);
      }
    } else {
      _showErrorSnackBar('Please fill all the required fields');
    }
  }

  Future<void> _sendLeadToApi() async {
    // Debug print to verify budget is selected
    debugPrint('Selected Budget: $selectedBudget');

    Map<String, String> queryParams = {
      'properties_name': _selectedProperties?.join(',') ?? '',
      'customer_name': _customerNameController.text.trim(),
      'place': _placeController.text.trim(),
      'mobile_number': _mobileNumberController.text.trim(),
      'whatsapp_number': _whatsappNumberController.text.trim(),
      'priority': selectedpriority ?? "",
      'profession': _professionController.text.trim(),
      'visit_date': _selectedVisitDate != null
          ? DateFormat('yyyy-MM-dd').format(_selectedVisitDate!)
          : "",
      'visit_time':
          _selectedVisitTime != null ? _selectedVisitTime!.format(context) : "",
      'property_requirements': selectedPropertyTypes.join(','),
      'bhk': selectedBHK ?? "",
      'property_condition': propertyCondition ?? "",
      'min_sft': _minSFTController.text.trim(),
      'max_sft': _maxSFTController.text.trim(),
      'facing': selectedFacing ?? "",
      'minimum_floors': _minFloorPriorityController.text.trim(),
      'maximum_floors': _maxFloorPriorityController.text.trim(),
      'location': _locationController.text.trim(),
      // BUDGET PARAMETER - This is the important part
      'budget': selectedBudget ?? "",
      'near_to_main_road': selectedNearToMainRoad == 'Yes' ? "1" : "0",
      'other_requirements': _otherRequirementsController.text.trim(),
      'optional_features':
          'Home Theatre: $hasHomeTheatre, Pooja Room: $hasPoojaRoom, Balcony: $hasBalcony',
      'reference_name': _referenceController.text.trim(),
      'reference_phone_number': _referencePhoneController.text.trim(),
      'individual_house_type': selectedIndiviualHouseType ?? "",
      'min_sq_yards': _minSqYardsController.text.trim(),
      'max_sq_yards': _maxSqYardsController.text.trim(),
      'plot_type': selectedPlotTypes.join(','),
      'width': _widthController.text.trim(),
      'depth': _depthController.text.trim(),
      'approval_type': selectedApprovalType ?? "",
      'purpose': selectedPurposes.join(','),
      'commercial_type': commercialType ?? "",
      'rental_income': _rentalIncomeController.text.trim(),
    };

    String queryString = Uri(queryParameters: queryParams).query;

    try {
      final response = await http.get(
        Uri.parse('https://manailluu.com/api/new_leads.php?$queryString'),
      );

      if (response.statusCode == 200) {
        debugPrint('Lead submitted successfully: ${response.body}');
        debugPrint(
            'Budget sent to API: ${selectedBudget ?? "No budget selected"}');
      } else {
        debugPrint('Failed to submit lead. Status: ${response.statusCode}');
        debugPrint('Response: ${response.body}');
      }
    } catch (e) {
      debugPrint('Error submitting lead: $e');
    }
  }

  Future<List<String>> fetchPropertyNames(String? filter) async {
    try {
      String baseUrl =
          'https://manailluu.com/api/get_name_by_projecttype_api.php';
      String searchParam = filter ?? 'apartments';

      final response = await http.get(
        Uri.parse('$baseUrl?search=$searchParam'),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      debugPrint('API URL: $baseUrl?search=$searchParam');
      debugPrint('Response status: ${response.statusCode}');
      debugPrint('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);

        if (jsonData['status'] == 'success') {
          if (jsonData['data'] != null && jsonData['data'] is List) {
            List<String> properties = (jsonData['data'] as List<dynamic>)
                .map((item) => item?.toString().trim() ?? '')
                .where((item) => item.isNotEmpty)
                .toList();

            debugPrint('Properties fetched: ${properties.length}');
            return properties;
          } else {
            debugPrint('API data is null or not a list: ${jsonData['data']}');
            return [];
          }
        } else {
          debugPrint(
              'API returned error status: ${jsonData['message'] ?? 'Unknown error'}');
          return [];
        }
      } else {
        debugPrint(
            'HTTP Error: ${response.statusCode} - ${response.reasonPhrase}');
        return [];
      }
    } catch (e, stackTrace) {
      debugPrint('Error fetching properties: $e');
      debugPrint('Stack trace: $stackTrace');
      return [];
    }
  }

  String? _validateAllFields() {
    if (_customerNameController.text.trim().isEmpty) {
      return 'Customer name is required';
    }
    if (_placeController.text.trim().isEmpty) {
      return 'Place is required';
    }
    if (_mobileNumberController.text.trim().isEmpty ||
        !RegExp(r'^\d{10}$').hasMatch(_mobileNumberController.text.trim())) {
      return 'Valid mobile number is required';
    }
    if (_whatsappNumberController.text.trim().isEmpty ||
        !RegExp(r'^\d{10}$').hasMatch(_whatsappNumberController.text.trim())) {
      return 'Valid WhatsApp number is required';
    }
    // Optional: Make budget required
    // if (selectedBudget == null || selectedBudget!.isEmpty) {
    //   return 'Budget selection is required';
    // }
    return null;
  }

  void _clearForm() {
    _customerNameController.clear();
    _placeController.clear();
    _mobileNumberController.clear();
    _whatsappNumberController.clear();
    _priorityController.clear();
    _professionController.clear();
    _locationController.clear();
    _otherRequirementsController.clear();
    _rentalIncomeController.clear();
    _widthController.clear();
    _depthController.clear();
    _referenceController.clear();
    _referencePhoneController.clear();
    _minSqYardsController.clear();
    _maxSqYardsController.clear();
    _minFloorPriorityController.clear();
    _maxFloorPriorityController.clear();
    _minTotalFloorsController.clear();
    _maxTotalFloorsController.clear();
    _minSFTController.clear();
    _maxSFTController.clear();

    setState(() {
      selectedPropertyTypes = [];
      selectedBHK = null;
      propertyCondition = null;
      hasHomeTheatre = false;
      hasPoojaRoom = false;
      hasBalcony = false;
      selectedResaleAge = null;
      selectedCompletionDuration = null;
      selectedIndiviualHouseType = null;
      selectedFacing = null;
      selectedApprovalType = null;
      selectedNearToMainRoad = null;
      commercialType = null;
      rentalIncome = null;
      selectedHpMidLp = null;
      selectedBudget = null; // Clear budget
      selectedpriority = null;
      selectedPlotTypes = [];
      selectedPurposes = [];
      _selectedProperties = null;
      _isWhatsappEdited = false;
      _selectedVisitDate = null;
      _selectedVisitTime = null;
    });
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.red[400],
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.green[400],
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  Widget _buildCard({required Widget child, EdgeInsetsGeometry? padding}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: padding ?? const EdgeInsets.all(20),
        child: child,
      ),
    );
  }

  Widget _buildSectionTitle(String title, {IconData? icon}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, color: primaryColor, size: 20),
            const SizedBox(width: 8),
          ],
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1A1A1A),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    String? hint,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    bool required = false,
    int maxLines = 1,
    Widget? suffixIcon,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        validator: validator,
        style: const TextStyle(fontSize: 16),
        decoration: InputDecoration(
          labelText: required ? '$label *' : label,
          hintText: hint,
          suffixIcon: suffixIcon,
          labelStyle: TextStyle(
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: borderColor),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: borderColor),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: primaryColor, width: 2),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Colors.red[400]!),
          ),
          filled: true,
          fillColor: surfaceColor,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
      ),
    );
  }

  Widget _buildChoiceChips({
    required List<String> options,
    required String? selectedValue,
    required Function(String) onSelected,
    bool multiSelect = false,
    List<String>? selectedValues,
  }) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: options.map((option) {
        bool isSelected = multiSelect
            ? (selectedValues?.contains(option) ?? false)
            : selectedValue == option;

        return ChoiceChip(
          label: Text(
            option,
            style: TextStyle(
              color: isSelected ? Colors.white : const Color(0xFF374151),
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
          selected: isSelected,
          selectedColor: primaryColor,
          backgroundColor: Colors.grey[100],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(
              color: isSelected ? primaryColor : Colors.grey[300]!,
            ),
          ),
          onSelected: (_) => onSelected(option),
        );
      }).toList(),
    );
  }

  Widget _buildDropdown<T>({
    required T? value,
    required String hint,
    required List<T> items,
    required Function(T?) onChanged,
    String? Function(T?)? validator,
    bool required = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: DropdownButtonFormField<T>(
        initialValue: value,
        hint: Text(
          required ? '$hint *' : hint,
          style: TextStyle(color: Colors.grey[600]),
        ),
        items: items
            .map((item) => DropdownMenuItem(
                  value: item,
                  child: Text(item.toString()),
                ))
            .toList(),
        onChanged: onChanged,
        validator: validator,
        decoration: InputDecoration(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: borderColor),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: borderColor),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: primaryColor, width: 2),
          ),
          filled: true,
          fillColor: surfaceColor,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
      ),
    );
  }

  Widget _buildDateTimeSelector({
    required String label,
    required String displayText,
    required VoidCallback onTap,
    bool required = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: onTap,
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: required ? '$label *' : label,
            labelStyle: TextStyle(
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: borderColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: borderColor),
            ),
            filled: true,
            fillColor: surfaceColor,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            suffixIcon: const Icon(Icons.arrow_drop_down, color: primaryColor),
          ),
          child: Text(
            displayText,
            style: TextStyle(
              fontSize: 16,
              color: displayText.contains('Select')
                  ? Colors.grey[600]
                  : Colors.black87,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCheckboxTile({
    required String title,
    required bool value,
    required Function(bool?) onChanged,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borderColor),
      ),
      child: CheckboxListTile(
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        value: value,
        onChanged: onChanged,
        activeColor: primaryColor,
        checkColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      ),
    );
  }

  Widget _buildRangeFields({
    required String title,
    required TextEditingController minController,
    required TextEditingController maxController,
    required String minLabel,
    required String maxLabel,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(title),
        Row(
          children: [
            Expanded(
              child: _buildTextField(
                controller: minController,
                label: minLabel,
                keyboardType: keyboardType,
                validator: validator,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildTextField(
                controller: maxController,
                label: maxLabel,
                keyboardType: keyboardType,
                validator: validator,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPropertyRequirementsSection() {
    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Property Requirements', icon: Icons.home),
          _buildChoiceChips(
            options: propertyTypes,
            selectedValue: selectedPropertyTypes.isNotEmpty
                ? selectedPropertyTypes.first
                : null,
            onSelected: (type) {
              setState(() {
                selectedPropertyTypes.clear();
                selectedPropertyTypes.add(type);
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildBasicInfoSection() {
    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Basic Information', icon: Icons.person),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today, color: primaryColor, size: 16),
                const SizedBox(width: 8),
                Text(
                  'Date: $currentDate',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: primaryColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          DropdownSearch<String>.multiSelection(
            items: (String? filter, LoadProps? loadProps) async {
              return await fetchPropertyNames(filter);
            },
            popupProps: PopupPropsMultiSelection.menu(
              showSearchBox: true,
              constraints: BoxConstraints(maxHeight: 300),
              scrollbarProps: ScrollbarProps(
                thumbVisibility: true,
                trackVisibility: true,
                thickness: 6.0,
                radius: Radius.circular(3.0),
              ),
              showSelectedItems: true,
              itemBuilder: (context, item, isSelected, isHighlighted) {
                return Container(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  color: isHighlighted
                      ? const Color.fromARGB(255, 255, 255, 255)
                      : null,
                  child: Row(
                    children: [
                      Icon(
                        isSelected
                            ? Icons.check_box
                            : Icons.check_box_outline_blank,
                        color: isSelected ? Colors.blue : Colors.grey,
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          item,
                          style: TextStyle(
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
              containerBuilder: (context, popupWidget) {
                return Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8.0),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.white,
                        blurRadius: 8.0,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: popupWidget,
                );
              },
              searchFieldProps: TextFieldProps(
                decoration: InputDecoration(
                  hintText: "Search properties...",
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
              ),
            ),
            decoratorProps: DropDownDecoratorProps(
              decoration: InputDecoration(
                labelText: "Properties",
                border: OutlineInputBorder(),
                hintText: "Select properties",
              ),
            ),
            onChanged: (List<String> selectedItems) {
              setState(() {
                _selectedProperties = selectedItems;
              });
            },
            selectedItems: _selectedProperties ?? [],
          ),
          SizedBox(height: 16),
          _buildTextField(
            controller: _customerNameController,
            label: 'Customer Name',
            required: true,
            validator: (value) => value?.trim().isEmpty == true
                ? 'Customer name is required'
                : null,
          ),
          _buildTextField(
            controller: _placeController,
            label: 'Place',
            required: true,
            validator: (value) =>
                value?.trim().isEmpty == true ? 'Place is required' : null,
          ),
          _buildTextField(
            controller: _mobileNumberController,
            label: 'Mobile Number',
            keyboardType: TextInputType.phone,
            required: true,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Mobile number is required';
              } else if (!RegExp(r'^\d{10}$').hasMatch(value.trim())) {
                return 'Mobile number must be exactly 10 digits';
              } else if (existingNumbers.contains(value.trim())) {
                return 'This mobile number already exists';
              }
              return null;
            },
          ),
          _buildTextField(
            controller: _whatsappNumberController,
            label: 'WhatsApp Number',
            keyboardType: TextInputType.phone,
            required: true,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'WhatsApp number is required';
              } else if (!RegExp(r'^\d{10}$').hasMatch(value.trim())) {
                return 'WhatsApp number must be exactly 10 digits';
              } else if (existingNumbers.contains(value.trim())) {
                return 'This WhatsApp number already exists';
              }
              return null;
            },
          ),
          _buildDropdown<String>(
            value: selectedpriority,
            hint: 'Select Buyer Type',
            items: prioritys,
            onChanged: (value) => setState(() => selectedpriority = value),
          ),
          _buildTextField(
            controller: _professionController,
            label: 'Profession',
            hint: 'Enter profession (optional)',
          ),
        ],
      ),
    );
  }

  Widget _buildVisitScheduleSection() {
    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Visit Schedule', icon: Icons.schedule),
          _buildDateTimeSelector(
            label: 'Visit Date',
            displayText: _selectedVisitDate == null
                ? 'Select Date'
                : DateFormat('dd-MM-yyyy').format(_selectedVisitDate!),
            onTap: () => _selectVisitDate(context),
          ),
          _buildDateTimeSelector(
            label: 'Visit Time',
            displayText: _selectedVisitTime == null
                ? 'Select Time'
                : _selectedVisitTime!.format(context),
            onTap: () => _selectVisitTime(context),
          ),
        ],
      ),
    );
  }

  Widget _buildPropertyConditionSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Property Condition'),
        _buildChoiceChips(
          options: const [
            'New',
            'Resale',
            'Ready To Move',
            'Under Construction'
          ],
          selectedValue: propertyCondition,
          onSelected: (condition) =>
              setState(() => propertyCondition = condition),
        ),
        const SizedBox(height: 16),
        if (propertyCondition == 'Resale')
          _buildDropdown<String>(
            value: selectedResaleAge,
            hint: 'Select Age',
            items: resaleAges,
            onChanged: (value) => setState(() => selectedResaleAge = value),
          ),
        if (propertyCondition == 'Under Construction')
          _buildDropdown<String>(
            value: selectedCompletionDuration,
            hint: 'Completion Duration',
            items: completionDurations,
            onChanged: (value) =>
                setState(() => selectedCompletionDuration = value),
          ),
      ],
    );
  }

  Widget _buildCommonFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildRangeFields(
          title: 'SFT Range',
          minController: _minSFTController,
          maxController: _maxSFTController,
          minLabel: 'Min SFT',
          maxLabel: 'Max SFT',
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 16),
        _buildDropdown<String>(
          value: selectedBHK,
          hint: 'Select BHK',
          items: bhkOptions,
          onChanged: (value) => setState(() => selectedBHK = value),
        ),
        _buildDropdown<String>(
          value: selectedFacing,
          hint: 'Select Facing',
          items: facingOptions,
          onChanged: (value) => setState(() => selectedFacing = value),
        ),
        _buildRangeFields(
          title: 'Floor Priority',
          minController: _minFloorPriorityController,
          maxController: _maxFloorPriorityController,
          minLabel: 'Min Floor',
          maxLabel: 'Max Floor',
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 16),
        _buildRangeFields(
          title: 'Total Floors',
          minController: _minTotalFloorsController,
          maxController: _maxTotalFloorsController,
          minLabel: 'Min Total Floors',
          maxLabel: 'Max Total Floors',
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 16),
        _buildTextField(
          controller: _locationController,
          label: 'Location',
          hint: 'Enter preferred location',
        ),
        // BUDGET DROPDOWN - This is the main budget selection
        _buildDropdown<String>(
          value: selectedBudget,
          hint: 'Select Budget Range',
          items: budgetOptions,
          onChanged: (value) {
            setState(() {
              selectedBudget = value;
              debugPrint('Budget selected: $value'); // Debug print
            });
          },
          // Optional: Make budget required
          // required: true,
          // validator: (value) {
          //   if (value == null || value.isEmpty) {
          //     return 'Budget selection is required';
          //   }
          //   return null;
          // },
        ),
        _buildDropdown<String>(
          value: selectedNearToMainRoad,
          hint: 'Near to Main Road',
          items: nearToMainRoadOptions,
          onChanged: (value) => setState(() => selectedNearToMainRoad = value),
        ),
      ],
    );
  }

  Widget _buildOptionalFeaturesSection() {
    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Optional Features', icon: Icons.star),
          _buildCheckboxTile(
            title: 'Home Theatre',
            value: hasHomeTheatre,
            onChanged: (value) =>
                setState(() => hasHomeTheatre = value ?? false),
          ),
          _buildCheckboxTile(
            title: 'Pooja Room',
            value: hasPoojaRoom,
            onChanged: (value) => setState(() => hasPoojaRoom = value ?? false),
          ),
          _buildCheckboxTile(
            title: 'Balcony',
            value: hasBalcony,
            onChanged: (value) => setState(() => hasBalcony = value ?? false),
          ),
        ],
      ),
    );
  }

  Widget _buildIndividualHouseSection() {
    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Individual House Details', icon: Icons.house),
          _buildDropdown<String>(
            value: selectedIndiviualHouseType,
            hint: 'Select House Type',
            items: floorTypeOptions,
            onChanged: (value) =>
                setState(() => selectedIndiviualHouseType = value),
          ),
          // Budget dropdown for Individual House as well
          _buildDropdown<String>(
            value: selectedBudget,
            hint: 'Select Budget Range',
            items: budgetOptions,
            onChanged: (value) {
              setState(() {
                selectedBudget = value;
                debugPrint('Individual House Budget selected: $value');
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildOpenPlotSection() {
    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Open Plot Details', icon: Icons.landscape),
          _buildRangeFields(
            title: 'Square Yards Range',
            minController: _minSqYardsController,
            maxController: _maxSqYardsController,
            minLabel: 'Min Sq Yards',
            maxLabel: 'Max Sq Yards',
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 16),
          _buildSectionTitle('Plot Type'),
          _buildChoiceChips(
            options: plotTypeOptions,
            selectedValue: null,
            onSelected: (type) {
              setState(() {
                if (selectedPlotTypes.contains(type)) {
                  selectedPlotTypes.remove(type);
                } else {
                  selectedPlotTypes.add(type);
                }
              });
            },
            multiSelect: true,
            selectedValues: selectedPlotTypes,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildTextField(
                  controller: _widthController,
                  label: 'Width',
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildTextField(
                  controller: _depthController,
                  label: 'Depth',
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
          _buildDropdown<String>(
            value: selectedApprovalType,
            hint: 'Approval Type',
            items: approvalTypes,
            onChanged: (value) => setState(() => selectedApprovalType = value),
          ),
          _buildSectionTitle('Purpose'),
          _buildChoiceChips(
            options: purposeOptions,
            selectedValue: null,
            onSelected: (purpose) {
              setState(() {
                if (selectedPurposes.contains(purpose)) {
                  selectedPurposes.remove(purpose);
                } else {
                  selectedPurposes.add(purpose);
                }
              });
            },
            multiSelect: true,
            selectedValues: selectedPurposes,
          ),
          const SizedBox(height: 16),
          // Budget dropdown for Open Plot as well
          _buildDropdown<String>(
            value: selectedBudget,
            hint: 'Select Budget Range',
            items: budgetOptions,
            onChanged: (value) {
              setState(() {
                selectedBudget = value;
                debugPrint('Open Plot Budget selected: $value');
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCommercialBuildingSection() {
    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Commercial Building Details',
              icon: Icons.business),
          _buildTextField(
            controller: _rentalIncomeController,
            label: 'Rental Income',
            keyboardType: TextInputType.number,
            hint: 'Enter expected rental income',
          ),
          _buildDropdown<String>(
            value: commercialType,
            hint: 'Commercial Type',
            items: const [
              'Office Space',
              'Retail Shop',
              'Warehouse',
              'Restaurant Space'
            ],
            onChanged: (value) => setState(() => commercialType = value),
          ),
          // Budget dropdown for Commercial Building as well
          _buildDropdown<String>(
            value: selectedBudget,
            hint: 'Select Budget Range',
            items: budgetOptions,
            onChanged: (value) {
              setState(() {
                selectedBudget = value;
                debugPrint('Commercial Building Budget selected: $value');
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildReferenceSection() {
    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Reference Details', icon: Icons.person_pin),
          _buildTextField(
            controller: _referenceController,
            label: 'Reference Name',
            hint: 'Enter reference person name (optional)',
          ),
          _buildTextField(
            controller: _referencePhoneController,
            label: 'Reference Phone Number',
            keyboardType: TextInputType.phone,
            hint: 'Enter reference phone number (optional)',
            validator: (value) {
              if (value != null &&
                  value.trim().isNotEmpty &&
                  !RegExp(r'^\d{10}$').hasMatch(value.trim())) {
                return 'Phone number must be exactly 10 digits';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAdditionalRequirementsSection() {
    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Additional Requirements', icon: Icons.note),
          _buildTextField(
            controller: _otherRequirementsController,
            label: 'Other Requirements',
            hint: 'Enter any additional requirements or preferences',
            maxLines: 3,
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitButton() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: ElevatedButton(
        onPressed: _submitForm,
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 2,
        ),
        child: const Text(
          'Submit Lead',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: surfaceColor,
      appBar: AppBar(
        title: const Text(
          'New Lead',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        backgroundColor: primaryColor,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildBasicInfoSection(),
                _buildVisitScheduleSection(),
                _buildPropertyRequirementsSection(),

                // Conditional sections based on property type
                if (selectedPropertyTypes.contains('Apartment') ||
                    selectedPropertyTypes.contains('Group House') ||
                    selectedPropertyTypes.contains('Gated Community'))
                  _buildCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildPropertyConditionSection(),
                        const SizedBox(height: 16),
                        _buildCommonFields(),
                      ],
                    ),
                  ),

                if (selectedPropertyTypes.contains('Apartment') ||
                    selectedPropertyTypes.contains('Group House') ||
                    selectedPropertyTypes.contains('Gated Community'))
                  _buildOptionalFeaturesSection(),

                if (selectedPropertyTypes.contains('Individual House'))
                  _buildIndividualHouseSection(),

                if (selectedPropertyTypes.contains('Open Plot'))
                  _buildOpenPlotSection(),

                if (selectedPropertyTypes.contains('Commercial Building'))
                  _buildCommercialBuildingSection(),

                _buildReferenceSection(),
                _buildAdditionalRequirementsSection(),

                const SizedBox(height: 20),
                _buildSubmitButton(),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
