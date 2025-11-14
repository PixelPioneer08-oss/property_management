import 'package:flutter/material.dart';
import 'package:http_parser/src/media_type.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class EditPropertyPage extends StatefulWidget {
  final String propertyId;

  const EditPropertyPage({super.key, required this.propertyId});

  @override
  _EditPropertyPageState createState() => _EditPropertyPageState();
}

class _EditPropertyPageState extends State<EditPropertyPage> {
  final _formKey = GlobalKey<FormState>();

  // Common fields
  final TextEditingController _areaController = TextEditingController();
  final TextEditingController _ownerNameController = TextEditingController();
  final TextEditingController _ownerPhoneController = TextEditingController();
  final TextEditingController _conditionController = TextEditingController();
  final TextEditingController _mapLinkController = TextEditingController();
  final TextEditingController _videoLinkController = TextEditingController();
  final TextEditingController _remarksController = TextEditingController();
  final TextEditingController _flatFacingController = TextEditingController();
  final TextEditingController _userIdController = TextEditingController();

  // Apartment specific fields
  final TextEditingController _bhkController = TextEditingController();
  final TextEditingController _furnishingController = TextEditingController();
  final TextEditingController _communityTypeController =
      TextEditingController();
  final TextEditingController _verifiedPropertyController =
      TextEditingController();
  final TextEditingController _reraApprovalController = TextEditingController();
  final TextEditingController _reraNoController = TextEditingController();
  final TextEditingController _priorityController = TextEditingController();
  final TextEditingController _resaleAgeController = TextEditingController();
  final TextEditingController _completionDurationController =
      TextEditingController();
  final TextEditingController _nearMainRoadController = TextEditingController();
  final TextEditingController _propertyInLoanController =
      TextEditingController();
  final TextEditingController _squareFeetController = TextEditingController();
  final TextEditingController _udsController = TextEditingController();
  final TextEditingController _builderNameController = TextEditingController();
  final TextEditingController _builderPhoneController = TextEditingController();
  final TextEditingController _builderPhonesController =
      TextEditingController();
  final TextEditingController _supervisorNameController =
      TextEditingController();
  final TextEditingController _supervisorPhoneController =
      TextEditingController();
  final TextEditingController _totalFlatsController = TextEditingController();
  final TextEditingController _agentNameController = TextEditingController();
  final TextEditingController _agentPhoneController = TextEditingController();
  final TextEditingController _gstChargesController = TextEditingController();
  final TextEditingController _labourenceChargesController =
      TextEditingController();
  final TextEditingController _registrationFeeController =
      TextEditingController();
  final TextEditingController _carpusFundController = TextEditingController();
  final TextEditingController _maintenanceChargesController =
      TextEditingController();
  final TextEditingController _bankNameController = TextEditingController();
  final TextEditingController _loanAmountController = TextEditingController();
  final TextEditingController _buildingFacingController =
      TextEditingController();
  final TextEditingController _buildingEntranceFacingController =
      TextEditingController();
  final TextEditingController _floorController = TextEditingController();
  final TextEditingController _priceSqFeetController = TextEditingController();
  final TextEditingController _priceForFlatController = TextEditingController();
  final TextEditingController _totalNoOfFloorsController =
      TextEditingController();
  final TextEditingController _totalFloorsController = TextEditingController();
  final TextEditingController _floorsAvailableController =
      TextEditingController();
  final TextEditingController _totalFlatsAvailableController =
      TextEditingController();
  final TextEditingController _carParkingController = TextEditingController();
  final TextEditingController _carParkingCountController =
      TextEditingController();
  final TextEditingController _projectNameController = TextEditingController();
  final TextEditingController _apartmentAddressController =
      TextEditingController();
  final TextEditingController _apartmentFloorController =
      TextEditingController();
  final TextEditingController _roadHitController = TextEditingController();
  final TextEditingController _muncipalWaterController =
      TextEditingController();
  final TextEditingController _gstController = TextEditingController();
  final TextEditingController _carpetAreaController = TextEditingController();
  final TextEditingController _builtupAreaController = TextEditingController();

  String _propertyType = 'apartments';
  String _status = 'Active';
  List<XFile>? _imageFiles = [];
  List<String> _existingImages = [];
  List<String> _amenities = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchPropertyData();
  }

  Future<void> _fetchPropertyData() async {
    try {
      final response = await http.get(
        Uri.parse(
            'https://manailluu.com/api/view_property_by_id_api.php?id=${widget.propertyId}'),
        headers: {'Accept': 'application/json'},
      );

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        if (decoded is Map &&
            decoded['status'] == 'success' &&
            decoded['data'] is Map) {
          final data = decoded['data'];
          setState(() {
            _propertyType = data['property_type']?.toString() ?? 'apartments';
            _areaController.text = data['area']?.toString() ?? '';
            _ownerNameController.text = data['owner_name']?.toString() ?? '';
            _ownerPhoneController.text = data['owner_phone']?.toString() ?? '';
            _conditionController.text = data['condition']?.toString() ?? '';
            _mapLinkController.text = data['mapLink']?.toString() ?? '';
            _videoLinkController.text = data['videoLink']?.toString() ?? '';
            _remarksController.text = data['remarks']?.toString() ?? '';
            _flatFacingController.text = data['flatFacing']?.toString() ?? '';
            _userIdController.text = data['user_id']?.toString() ?? '';
            _status = data['status']?.toString() ?? 'Active';

            _bhkController.text = data['bhk']?.toString() ?? '';
            _furnishingController.text = data['furnishing']?.toString() ?? '';
            _communityTypeController.text =
                data['community_type']?.toString() ?? '';
            _verifiedPropertyController.text =
                data['verified_property']?.toString() ?? '';
            _reraApprovalController.text =
                data['rera_approval']?.toString() ?? '';
            _reraNoController.text = data['rera_no']?.toString() ?? '';
            _priorityController.text = data['priority']?.toString() ?? '';
            _resaleAgeController.text = data['resale_age']?.toString() ?? '';
            _completionDurationController.text =
                data['completion_duration']?.toString() ?? '';
            _nearMainRoadController.text =
                data['near_main_road']?.toString() ?? '';
            _propertyInLoanController.text =
                data['property_in_loan']?.toString() ?? '';
            _squareFeetController.text = data['square_feet']?.toString() ?? '';
            _udsController.text = data['uds']?.toString() ?? '';
            _builderNameController.text =
                data['builder_name']?.toString() ?? '';
            _builderPhoneController.text =
                data['builder_phone']?.toString() ?? '';
            _builderPhonesController.text =
                data['builder_phones']?.toString() ?? '';
            _supervisorNameController.text =
                data['supervisor_name']?.toString() ?? '';
            _supervisorPhoneController.text =
                data['supervisor_phone']?.toString() ?? '';
            _totalFlatsController.text = data['total_flats']?.toString() ?? '';
            _agentNameController.text = data['agent_name']?.toString() ?? '';
            _agentPhoneController.text = data['agent_phone']?.toString() ?? '';
            _gstChargesController.text = data['gst_charges']?.toString() ?? '';
            _labourenceChargesController.text =
                data['labourence_charges']?.toString() ?? '';
            _registrationFeeController.text =
                data['registration_fee']?.toString() ?? '';
            _carpusFundController.text = data['carpus_fund']?.toString() ?? '';
            _maintenanceChargesController.text =
                data['maintenance_charges']?.toString() ?? '';
            _bankNameController.text = data['bank_name']?.toString() ?? '';
            _loanAmountController.text = data['loan_amount']?.toString() ?? '';
            _buildingFacingController.text =
                data['building_facing']?.toString() ?? '';
            _buildingEntranceFacingController.text =
                data['building_entrance_facing']?.toString() ?? '';
            _floorController.text = data['floor']?.toString() ?? '';
            _priceSqFeetController.text =
                data['price_sq_feet']?.toString() ?? '';
            _priceForFlatController.text =
                data['price_for_flat']?.toString() ?? '';
            _totalNoOfFloorsController.text =
                data['total_no_of_floors']?.toString() ?? '';
            _totalFloorsController.text =
                data['total_floors']?.toString() ?? '';
            _floorsAvailableController.text =
                data['floors_available']?.toString() ?? '';
            _totalFlatsAvailableController.text =
                data['total_flats_available']?.toString() ?? '';
            _carParkingController.text = data['car_parking']?.toString() ?? '';
            _carParkingCountController.text =
                data['car_parking_count']?.toString() ?? '';
            _projectNameController.text =
                data['project_name']?.toString() ?? '';
            _apartmentAddressController.text =
                data['apartment_address']?.toString() ?? '';
            _apartmentFloorController.text =
                data['apartment_floor']?.toString() ?? '';
            _roadHitController.text = data['road_hit']?.toString() ?? '';
            _muncipalWaterController.text =
                data['muncipal_water']?.toString() ?? '';
            _gstController.text = data['gst']?.toString() ?? '';
            _carpetAreaController.text = data['carpet_area']?.toString() ?? '';
            _builtupAreaController.text =
                data['builtup_area']?.toString() ?? '';

            if (data['amenities'] != null &&
                data['amenities'].toString().isNotEmpty) {
              try {
                final amenitiesList = json.decode(data['amenities']);
                if (amenitiesList is List) {
                  _amenities = List<String>.from(amenitiesList);
                }
              } catch (_) {
                _amenities = [];
              }
            }

            if (data['images'] != null) {
              if (data['images'] is List) {
                _existingImages = List<String>.from(data['images']);
              } else if (data['images'] is String &&
                  data['images'].toString().isNotEmpty) {
                try {
                  final imageList = json.decode(data['images']);
                  if (imageList is List) {
                    _existingImages = List<String>.from(imageList);
                  }
                } catch (_) {
                  _existingImages = data['images']
                      .toString()
                      .split(',')
                      .map((e) => e.trim())
                      .toList();
                }
              }
            }

            _isLoading = false;
          });
        } else {
          throw Exception('Invalid API response');
        }
      } else {
        throw Exception('Failed to load property data');
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showDialog('Error', 'Failed to load property data: $e');
    }
  }

  Future<void> _pickImages() async {
    final picker = ImagePicker();
    final List<XFile> pickedFiles = await picker.pickMultiImage();
    setState(() {
      _imageFiles = [...(_imageFiles ?? []), ...pickedFiles];
    });
  }

  void _removeExistingImage(int index) {
    setState(() {
      _existingImages.removeAt(index);
    });
  }

  void _removeNewImage(int index) {
    setState(() {
      _imageFiles!.removeAt(index);
    });
  }

  Future<void> _updateProperty() async {
    if (_formKey.currentState?.validate() ?? false) {
      // Validate property_type and status
      if (_propertyType.isEmpty) {
        _showDialog('Error', 'Please select a valid property type.');
        return;
      }

      if (_status.isEmpty) {
        _showDialog('Error', 'Please select a valid status.');
        return;
      }

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return AlertDialog(
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(color: Colors.blue[700]),
                SizedBox(height: 16),
                Text('Updating property...', style: TextStyle(fontSize: 16)),
              ],
            ),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          );
        },
      );

      try {
        var request = http.MultipartRequest(
          'POST',
          Uri.parse('https://manailluu.com/api/edit_property_api.php'),
        );

        request.fields['property_id'] = widget.propertyId;
        request.fields['area'] = _areaController.text;
        request.fields['owner_name'] = _ownerNameController.text;
        request.fields['owner_phone'] = _ownerPhoneController.text;
        request.fields['condition'] = _conditionController.text;
        request.fields['mapLink'] = _mapLinkController.text;
        request.fields['videoLink'] = _videoLinkController.text;
        request.fields['remarks'] = _remarksController.text;
        request.fields['flatFacing'] = _flatFacingController.text;
        request.fields['user_id'] = _userIdController.text;

        // Add property_type and status to request fields
        request.fields['property_type'] = _propertyType;
        request.fields['status'] = _status;

        // Add additional fields for apartment details if the property type is apartments
        if (_propertyType == 'apartments') {
          request.fields['bhk'] = _bhkController.text;
          // Add other apartment-related fields similarly...
        }

        // Handle amenities
        request.fields['amenities'] = json.encode(_amenities);

        List<String> imageFilenames = _existingImages.map((img) {
          if (img.startsWith('http://') || img.startsWith('https://')) {
            return img.split('/').last;
          }
          return img;
        }).toList();
        request.fields['existing_images'] = json.encode(imageFilenames);

        // Add new images if any
        if (_imageFiles != null && _imageFiles!.isNotEmpty) {
          for (var imageFile in _imageFiles!) {
            request.files.add(await http.MultipartFile.fromPath(
              'project_photos[]',
              imageFile.path,
              contentType: MediaType('image', 'jpeg'),
            ));
          }
        }

        var response = await request.send();
        final responseData = await response.stream.bytesToString();

        Navigator.of(context).pop();

        if (response.statusCode == 200) {
          try {
            final responseJson = json.decode(responseData);
            if (responseJson['status'] == 'success') {
              _showSuccessDialog('Success', 'Property updated successfully!');
            } else {
              _showDialog('Error',
                  responseJson['message'] ?? 'Failed to update property');
            }
          } catch (e) {
            _showDialog('Error', 'Invalid response from server: $responseData');
          }
        } else {
          _showDialog('Error',
              'Failed to update property. Status code: ${response.statusCode}');
        }
      } catch (e) {
        if (Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
        }
        _showDialog('Error', 'An error occurred: $e');
      }
    }
  }

  void _showDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(Icons.error_outline, color: Colors.red[600]),
              SizedBox(width: 8),
              Text(title, style: TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
          content: SingleChildScrollView(
            child: Text(message, style: TextStyle(fontSize: 16)),
          ),
          actions: <Widget>[
            TextButton(
              child: Text('OK', style: TextStyle(color: Colors.blue[700])),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          backgroundColor: Colors.white,
          elevation: 8,
        );
      },
    );
  }

  void _showSuccessDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.green[600]),
              SizedBox(width: 8),
              Text(title, style: TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
          content: Text(message, style: TextStyle(fontSize: 16)),
          actions: <Widget>[
            TextButton(
              child: Text('OK', style: TextStyle(color: Colors.blue[700])),
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).pop(true);
              },
            ),
          ],
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          backgroundColor: Colors.white,
          elevation: 8,
        );
      },
    );
  }

  @override
  void dispose() {
    _areaController.dispose();
    _ownerNameController.dispose();
    _ownerPhoneController.dispose();
    _conditionController.dispose();
    _mapLinkController.dispose();
    _videoLinkController.dispose();
    _remarksController.dispose();
    _flatFacingController.dispose();
    _userIdController.dispose();
    _bhkController.dispose();
    _furnishingController.dispose();
    _communityTypeController.dispose();
    _verifiedPropertyController.dispose();
    _reraApprovalController.dispose();
    _reraNoController.dispose();
    _priorityController.dispose();
    _resaleAgeController.dispose();
    _completionDurationController.dispose();
    _nearMainRoadController.dispose();
    _propertyInLoanController.dispose();
    _squareFeetController.dispose();
    _udsController.dispose();
    _builderNameController.dispose();
    _builderPhoneController.dispose();
    _builderPhonesController.dispose();
    _supervisorNameController.dispose();
    _supervisorPhoneController.dispose();
    _totalFlatsController.dispose();
    _agentNameController.dispose();
    _agentPhoneController.dispose();
    _gstChargesController.dispose();
    _labourenceChargesController.dispose();
    _registrationFeeController.dispose();
    _carpusFundController.dispose();
    _maintenanceChargesController.dispose();
    _bankNameController.dispose();
    _loanAmountController.dispose();
    _buildingFacingController.dispose();
    _buildingEntranceFacingController.dispose();
    _floorController.dispose();
    _priceSqFeetController.dispose();
    _priceForFlatController.dispose();
    _totalNoOfFloorsController.dispose();
    _totalFloorsController.dispose();
    _floorsAvailableController.dispose();
    _totalFlatsAvailableController.dispose();
    _carParkingController.dispose();
    _carParkingCountController.dispose();
    _projectNameController.dispose();
    _apartmentAddressController.dispose();
    _apartmentFloorController.dispose();
    _roadHitController.dispose();
    _muncipalWaterController.dispose();
    _gstController.dispose();
    _carpetAreaController.dispose();
    _builtupAreaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).copyWith(
      primaryColor: Colors.blue[700],
      scaffoldBackgroundColor: Colors.grey[50],
      cardTheme: CardThemeData(
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        margin: EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        clipBehavior: Clip.antiAlias,
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.blue[700]!, width: 2),
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        labelStyle: TextStyle(color: Colors.grey[600], fontSize: 16),
        floatingLabelBehavior: FloatingLabelBehavior.auto,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue[700],
          foregroundColor: Colors.white,
          padding: EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 4,
          textStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
    );

    return Theme(
      data: theme,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            'Edit Property #${widget.propertyId}',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          backgroundColor: Colors.blue[700],
          elevation: 2,
          flexibleSpace: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.blue[800]!, Colors.blue[600]!],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          actions: [
            IconButton(
              icon: Icon(Icons.save, color: Colors.white),
              onPressed: _updateProperty,
              tooltip: 'Save Changes',
            ),
          ],
        ),
        body: _isLoading
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: Colors.blue[700]),
                    SizedBox(height: 16),
                    Text(
                      'Loading property data...',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              )
            : Padding(
                padding: const EdgeInsets.all(16.0),
                child: Form(
                  key: _formKey,
                  child: ListView(
                    children: [
                      // Basic Information
                      _buildSection(
                        title: 'Basic Information',
                        children: [
                          _buildTextField(
                            controller: _areaController,
                            label: 'Area',
                            icon: Icons.map,
                            validator: (value) =>
                                value!.isEmpty ? 'Please enter area' : null,
                          ),
                          _buildTextField(
                            controller: _ownerNameController,
                            label: 'Owner Name',
                            icon: Icons.person,
                            validator: (value) => value!.isEmpty
                                ? 'Please enter owner name'
                                : null,
                          ),
                          _buildTextField(
                            controller: _ownerPhoneController,
                            label: 'Owner Phone',
                            icon: Icons.phone,
                            keyboardType: TextInputType.phone,
                            validator: (value) => value!.isEmpty
                                ? 'Please enter owner phone'
                                : null,
                          ),
                          _buildTextField(
                            controller: _conditionController,
                            label: 'Condition',
                            icon: Icons.info,
                          ),
                          _buildTextField(
                            controller: _flatFacingController,
                            label: 'Flat Facing',
                            icon: Icons.explore,
                          ),
                          _buildTextField(
                            controller: _mapLinkController,
                            label: 'Map Link',
                            icon: Icons.location_on,
                          ),
                          _buildTextField(
                            controller: _videoLinkController,
                            label: 'Video Link',
                            icon: Icons.video_library,
                          ),
                          _buildTextField(
                            controller: _remarksController,
                            label: 'Remarks',
                            icon: Icons.description,
                            maxLines: 3,
                          ),
                          _buildTextField(
                            controller: _userIdController,
                            label: 'User ID',
                            icon: Icons.account_circle,
                          ),
                        ],
                      ),

                      // Apartment Details (Conditional)
                      if (_propertyType == 'apartments')
                        _buildSection(
                          title: 'Apartment Details',
                          children: [
                            _buildTextField(
                              controller: _bhkController,
                              label: 'BHK',
                              icon: Icons.bed,
                            ),
                            _buildTextField(
                              controller: _furnishingController,
                              label: 'Furnishing',
                              icon: Icons.chair,
                            ),
                            _buildTextField(
                              controller: _projectNameController,
                              label: 'Project Name',
                              icon: Icons.business,
                            ),
                            _buildTextField(
                              controller: _apartmentAddressController,
                              label: 'Apartment Address',
                              icon: Icons.location_city,
                              maxLines: 2,
                            ),
                            _buildTextField(
                              controller: _squareFeetController,
                              label: 'Square Feet',
                              icon: Icons.square_foot,
                              keyboardType: TextInputType.number,
                            ),
                            _buildTextField(
                              controller: _carpetAreaController,
                              label: 'Carpet Area',
                              icon: Icons.aspect_ratio,
                              keyboardType: TextInputType.number,
                            ),
                            _buildTextField(
                              controller: _builtupAreaController,
                              label: 'Built-up Area',
                              icon: Icons.area_chart,
                              keyboardType: TextInputType.number,
                            ),
                            _buildTextField(
                              controller: _floorController,
                              label: 'Floor',
                              icon: Icons.layers,
                            ),
                            _buildTextField(
                              controller: _totalFloorsController,
                              label: 'Total Floors',
                              icon: Icons.apartment,
                              keyboardType: TextInputType.number,
                            ),
                            _buildTextField(
                              controller: _priceForFlatController,
                              label: 'Price for Flat',
                              icon: Icons.attach_money,
                              keyboardType: TextInputType.number,
                            ),
                            _buildTextField(
                              controller: _priceSqFeetController,
                              label: 'Price per Sq. Feet',
                              icon: Icons.payment,
                              keyboardType: TextInputType.number,
                            ),
                            _buildTextField(
                              controller: _carParkingController,
                              label: 'Car Parking',
                              icon: Icons.local_parking,
                            ),
                            _buildTextField(
                              controller: _carParkingCountController,
                              label: 'Car Parking Count',
                              icon: Icons.confirmation_number,
                              keyboardType: TextInputType.number,
                            ),
                            _buildTextField(
                              controller: _buildingFacingController,
                              label: 'Building Facing',
                              icon: Icons.navigation,
                            ),
                            _buildTextField(
                              controller: _buildingEntranceFacingController,
                              label: 'Building Entrance Facing',
                              icon: Icons.meeting_room,
                            ),
                            _buildTextField(
                              controller: _communityTypeController,
                              label: 'Community Type',
                              icon: Icons.apartment,
                            ),
                            _buildTextField(
                              controller: _verifiedPropertyController,
                              label: 'Verified Property',
                              icon: Icons.verified,
                            ),
                            _buildTextField(
                              controller: _reraApprovalController,
                              label: 'RERA Approval',
                              icon: Icons.approval,
                            ),
                            _buildTextField(
                              controller: _reraNoController,
                              label: 'RERA Number',
                              icon: Icons.numbers,
                            ),
                            _buildTextField(
                              controller: _resaleAgeController,
                              label: 'Resale Age',
                              icon: Icons.access_time,
                            ),
                            _buildTextField(
                              controller: _completionDurationController,
                              label: 'Completion Duration',
                              icon: Icons.schedule,
                            ),
                            _buildTextField(
                              controller: _nearMainRoadController,
                              label: 'Near Main Road',
                              icon: Icons.aod,
                            ),
                            _buildTextField(
                              controller: _roadHitController,
                              label: 'Road Hit',
                              icon: Icons.directions,
                            ),
                            _buildTextField(
                              controller: _propertyInLoanController,
                              label: 'Property in Loan',
                              icon: Icons.account_balance,
                            ),
                            _buildTextField(
                              controller: _bankNameController,
                              label: 'Bank Name',
                              icon: Icons.account_balance_wallet,
                            ),
                            _buildTextField(
                              controller: _loanAmountController,
                              label: 'Loan Amount',
                              icon: Icons.money,
                              keyboardType: TextInputType.number,
                            ),
                            _buildTextField(
                              controller: _udsController,
                              label: 'UDS',
                              icon: Icons.dashboard,
                            ),
                            _buildTextField(
                              controller: _muncipalWaterController,
                              label: 'Municipal Water',
                              icon: Icons.water_drop,
                            ),
                            _buildTextField(
                              controller: _gstController,
                              label: 'GST',
                              icon: Icons.receipt,
                            ),
                            _buildTextField(
                              controller: _gstChargesController,
                              label: 'GST Charges',
                              icon: Icons.receipt_long,
                              keyboardType: TextInputType.number,
                            ),
                            _buildTextField(
                              controller: _registrationFeeController,
                              label: 'Registration Fee',
                              icon: Icons.app_registration,
                              keyboardType: TextInputType.number,
                            ),
                            _buildTextField(
                              controller: _maintenanceChargesController,
                              label: 'Maintenance Charges',
                              icon: Icons.build,
                              keyboardType: TextInputType.number,
                            ),
                            _buildTextField(
                              controller: _carpusFundController,
                              label: 'Corpus Fund',
                              icon: Icons.savings,
                              keyboardType: TextInputType.number,
                            ),
                            _buildTextField(
                              controller: _labourenceChargesController,
                              label: 'Labour Charges',
                              icon: Icons.construction,
                              keyboardType: TextInputType.number,
                            ),
                            _buildTextField(
                              controller: _priorityController,
                              label: 'Priority',
                              icon: Icons.priority_high,
                            ),
                            _buildTextField(
                              controller: _totalFlatsController,
                              label: 'Total Flats',
                              icon: Icons.home_work,
                              keyboardType: TextInputType.number,
                            ),
                            _buildTextField(
                              controller: _totalFlatsAvailableController,
                              label: 'Total Flats Available',
                              icon: Icons.holiday_village,
                              keyboardType: TextInputType.number,
                            ),
                            _buildTextField(
                              controller: _floorsAvailableController,
                              label: 'Floors Available',
                              icon: Icons.foundation,
                            ),
                            _buildTextField(
                              controller: _totalNoOfFloorsController,
                              label: 'Total Number of Floors',
                              icon: Icons.stairs,
                              keyboardType: TextInputType.number,
                            ),
                            _buildTextField(
                              controller: _apartmentFloorController,
                              label: 'Apartment Floor',
                              icon: Icons.domain,
                            ),
                          ],
                        ),

                      // Builder & Agent Information
                      _buildSection(
                        title: 'Builder & Agent Information',
                        children: [
                          _buildTextField(
                            controller: _builderNameController,
                            label: 'Builder Name',
                            icon: Icons.engineering,
                          ),
                          _buildTextField(
                            controller: _builderPhoneController,
                            label: 'Builder Phone',
                            icon: Icons.phone_in_talk,
                            keyboardType: TextInputType.phone,
                          ),
                          _buildTextField(
                            controller: _builderPhonesController,
                            label: 'Builder Phones (Multiple)',
                            icon: Icons.contacts,
                          ),
                          _buildTextField(
                            controller: _supervisorNameController,
                            label: 'Supervisor Name',
                            icon: Icons.supervised_user_circle,
                          ),
                          _buildTextField(
                            controller: _supervisorPhoneController,
                            label: 'Supervisor Phone',
                            icon: Icons.phone_callback,
                            keyboardType: TextInputType.phone,
                          ),
                          _buildTextField(
                            controller: _agentNameController,
                            label: 'Agent Name',
                            icon: Icons.support_agent,
                          ),
                          _buildTextField(
                            controller: _agentPhoneController,
                            label: 'Agent Phone',
                            icon: Icons.phone_forwarded,
                            keyboardType: TextInputType.phone,
                          ),
                        ],
                      ),

                      // Images Section
                      _buildSection(
                        title: 'Property Images',
                        children: [
                          if (_existingImages.isNotEmpty) ...[
                            Text(
                              'Existing Images',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: Colors.blue[700],
                              ),
                            ),
                            SizedBox(height: 12),
                            GridView.builder(
                              shrinkWrap: true,
                              physics: NeverScrollableScrollPhysics(),
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount:
                                    MediaQuery.of(context).size.width > 600
                                        ? 4
                                        : 2,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                childAspectRatio: 1,
                              ),
                              itemCount: _existingImages.length,
                              itemBuilder: (context, index) {
                                return Stack(
                                  children: [
                                    Container(
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                            color: Colors.grey[300]!),
                                        borderRadius: BorderRadius.circular(12),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black12,
                                            blurRadius: 6,
                                            offset: Offset(0, 3),
                                          ),
                                        ],
                                      ),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(12),
                                        child: Image.network(
                                          _existingImages[index]
                                                  .startsWith('http')
                                              ? _existingImages[index]
                                              : 'https://manailluu.com/api/uploads/${_existingImages[index]}',
                                          fit: BoxFit.cover,
                                          errorBuilder:
                                              (context, error, stackTrace) {
                                            return Center(
                                                child: Icon(Icons.error,
                                                    color: Colors.red[600]));
                                          },
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      top: 8,
                                      right: 8,
                                      child: GestureDetector(
                                        onTap: () =>
                                            _removeExistingImage(index),
                                        child: Container(
                                          padding: EdgeInsets.all(4),
                                          decoration: BoxDecoration(
                                            color: Colors.red[600],
                                            shape: BoxShape.circle,
                                          ),
                                          child: Icon(
                                            Icons.close,
                                            color: Colors.white,
                                            size: 20,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                            SizedBox(height: 16),
                          ],
                          if (_imageFiles != null &&
                              _imageFiles!.isNotEmpty) ...[
                            Text(
                              'New Images',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: Colors.blue[700],
                              ),
                            ),
                            SizedBox(height: 12),
                            GridView.builder(
                              shrinkWrap: true,
                              physics: NeverScrollableScrollPhysics(),
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount:
                                    MediaQuery.of(context).size.width > 600
                                        ? 4
                                        : 2,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                childAspectRatio: 1,
                              ),
                              itemCount: _imageFiles!.length,
                              itemBuilder: (context, index) {
                                return Stack(
                                  children: [
                                    Container(
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                            color: Colors.grey[300]!),
                                        borderRadius: BorderRadius.circular(12),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black12,
                                            blurRadius: 6,
                                            offset: Offset(0, 3),
                                          ),
                                        ],
                                      ),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(12),
                                        child: Image.file(
                                          File(_imageFiles![index].path),
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      top: 8,
                                      right: 8,
                                      child: GestureDetector(
                                        onTap: () => _removeNewImage(index),
                                        child: Container(
                                          padding: EdgeInsets.all(4),
                                          decoration: BoxDecoration(
                                            color: Colors.red[600],
                                            shape: BoxShape.circle,
                                          ),
                                          child: Icon(
                                            Icons.close,
                                            color: Colors.white,
                                            size: 20,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                            SizedBox(height: 16),
                          ],
                          ElevatedButton.icon(
                            onPressed: _pickImages,
                            icon: Icon(Icons.add_photo_alternate),
                            label: Text('Add Images'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.symmetric(
                                  horizontal: 24, vertical: 12),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                              elevation: 0,
                              shadowColor: Colors.transparent,
                              minimumSize: Size(double.infinity, 50),
                              textStyle: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.w600),
                            ).copyWith(
                              backgroundColor:
                                  WidgetStateProperty.resolveWith((states) {
                                if (states.contains(WidgetState.pressed)) {
                                  return Colors.blue[900];
                                }
                                return Colors.blue[700];
                              }),
                            ),
                          ),
                        ],
                      ),

                      // Amenities Section
                      _buildSection(
                        title: 'Amenities',
                        children: [
                          TextFormField(
                            decoration: InputDecoration(
                              labelText: 'Add Amenity',
                              prefixIcon: Icon(Icons.add_circle_outline,
                                  color: Colors.blue[700]),
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12)),
                            ),
                            onFieldSubmitted: (value) {
                              if (value.isNotEmpty) {
                                setState(() {
                                  _amenities.add(value.trim());
                                });
                                // Clear the text field after adding
                                _formKey.currentState?.reset();
                              }
                            },
                          ),
                          SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: _amenities.map((amenity) {
                              return Chip(
                                label: Text(
                                  amenity,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.blue[700],
                                  ),
                                ),
                                backgroundColor: Colors.blue[50],
                                elevation: 2,
                                padding: EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 8),
                                deleteIcon: Icon(Icons.close,
                                    size: 18, color: Colors.red[600]),
                                onDeleted: () {
                                  setState(() {
                                    _amenities.remove(amenity);
                                  });
                                },
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                  side: BorderSide(color: Colors.blue[100]!),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),

                      // Update Button
                      SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: _updateProperty,
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          elevation: 4,
                          minimumSize: Size(double.infinity, 56),
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Colors.green[600]!, Colors.green[400]!],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: EdgeInsets.symmetric(vertical: 16),
                          alignment: Alignment.center,
                          child: Text(
                            'Update Property',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildSection(
      {required String title, required List<Widget> children}) {
    return Card(
      child: ExpansionTile(
        title: Text(
          title,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Colors.blue[700],
          ),
        ),
        initiallyExpanded: true,
        childrenPadding: EdgeInsets.all(16),
        tilePadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        children: children
            .map((child) => Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: child,
                ))
            .toList(),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.blue[700]),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator,
      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
    );
  }
}
