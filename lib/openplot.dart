import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:visit/dashboard.dart'; // Adjust the path to your DashboardScreen

// NEW: imports for image compression
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class OpenPlotScreen extends StatefulWidget {
  const OpenPlotScreen({super.key});

  @override
  State<OpenPlotScreen> createState() => _OpenPlotScreenState();
}

class _OpenPlotScreenState extends State<OpenPlotScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  String? selectedSaleType = 'Sale'; // Default to Sale
  String? selectedVentureType;
  String? selectedApprovalType;
  String? selectedFacing;
  String? selectedUnit = 'Square Yards'; // Default unit
  String? selectedDevelopmentFor;
  String? selectedOwnerType;

  final TextEditingController sqYardsController = TextEditingController();
  final TextEditingController sqFeetController = TextEditingController();
  final TextEditingController acresController = TextEditingController();
  final TextEditingController northMeasurementController =
      TextEditingController();
  final TextEditingController southMeasurementController =
      TextEditingController();
  final TextEditingController eastMeasurementController =
      TextEditingController();
  final TextEditingController westMeasurementController =
      TextEditingController();
  final TextEditingController areaController = TextEditingController();
  final TextEditingController mapLinkController = TextEditingController();
  final TextEditingController distanceToMainRoadController =
      TextEditingController();
  final TextEditingController uploadLinkController = TextEditingController();
  final TextEditingController ownerNameController = TextEditingController();
  final TextEditingController ownerPhoneController = TextEditingController();
  final TextEditingController referanceNameController = TextEditingController();
  final TextEditingController referancePhoneController =
      TextEditingController();
  final TextEditingController remarksController = TextEditingController();
  final TextEditingController pricePerSqYardController =
      TextEditingController();
  final TextEditingController totalPriceController = TextEditingController();
  final TextEditingController builderRatioController = TextEditingController();
  final TextEditingController landOwnerRatioController =
      TextEditingController();
  final TextEditingController advanceExpectationController =
      TextEditingController();
  final TextEditingController builderNameController = TextEditingController();
  final TextEditingController builderPhoneController = TextEditingController();
  final TextEditingController agentNameController = TextEditingController();
  final TextEditingController agentPhoneController = TextEditingController();
  final TextEditingController otherSpecificationsController =
      TextEditingController();
  // ADDED: City controller for location field
  final TextEditingController cityController = TextEditingController();
  // ADDED: House address controller
  final TextEditingController houseAddressController = TextEditingController();

  final List<String> ventureTypeOptions = [
    'Residential',
    'Commercial',
    'Semi Commercial',
    'Ventures'
  ];
  final List<String> approvalTypeOptions = ['Approved', 'Non Approved'];
  final List<String> facingOptions = ['North', 'South', 'East', 'West'];
  final List<String> unitOptions = ['Square Yards', 'Square Feet', 'Acres'];
  final List<String> developmentForOptions = [
    'Apartment',
    'Layout',
    'Commercial Building',
    'Others'
  ];

  Map<String, bool> measurementFacing = {
    'North': false,
    'South': false,
    'East': false,
    'West': false,
  };

  // Image handling
  List<XFile>? _propertyImages = [];
  final ImagePicker _picker = ImagePicker();
  bool isLoading = false;

  // -------- NEW: compression helpers (same behavior as other screens) --------
  static const int _kMaxImageBytes = 5 * 1024 * 1024;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(initialIndex: 0, length: 3, vsync: this);
    _tabController.addListener(_handleTabSelection);

    // ADDED: Listen to house address changes to update map link
    houseAddressController.addListener(_updateMapLinkFromAddress);
  }

  // ADDED: Method to update map link from house address
  void _updateMapLinkFromAddress() {
    final address = houseAddressController.text.trim();
    if (address.isNotEmpty) {
      // Create a Google Maps search URL from the address
      final encodedAddress = Uri.encodeComponent(address);
      final mapsUrl =
          'https://www.google.com/maps/search/?api=1&query=$encodedAddress';
      mapLinkController.text = mapsUrl;
    }
  }

  Future<File> _compressToUnder5MB(File file) async {
    try {
      final originalLen = await file.length();
      if (originalLen <= _kMaxImageBytes) return file;

      final tempDir = await getTemporaryDirectory();
      const CompressFormat outFormat = CompressFormat.jpeg;
      int quality = 90;
      File current = file;

      for (int i = 0; i < 8; i++) {
        final outPath = p.join(
          tempDir.path,
          'openplot_${DateTime.now().millisecondsSinceEpoch}_$i.jpg',
        );

        final compressedBytes = await FlutterImageCompress.compressWithFile(
          current.path,
          quality: quality,
          format: outFormat,
          keepExif: false,
        );

        if (compressedBytes == null) break;

        final outFile = File(outPath);
        await outFile.writeAsBytes(compressedBytes, flush: true);
        final len = await outFile.length();
        if (len <= _kMaxImageBytes) return outFile;

        current = outFile;
        quality = (quality * 0.85).round();
        if (quality < 40) quality = 40; // keep decent floor
      }
      return current;
    } catch (_) {
      // If compression fails, return original
      return file;
    }
  }

  Future<List<XFile>> _compressAllXFilesToUnder5MB(List<XFile> xfiles) async {
    final files = xfiles.map((x) => File(x.path)).toList();
    final compressed = await Future.wait(files.map(_compressToUnder5MB));
    return compressed.map((f) => XFile(f.path)).toList();
  }

  // ENHANCED: Location functionality that fills both city, house address and map link
  Future<void> _pickCurrentLocation() async {
    try {
      setState(() => isLoading = true);

      // Check and request location permissions
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Location permission denied'),
              backgroundColor: Colors.red,
            ),
          );
          return;
        }
      }
      if (permission == LocationPermission.deniedForever) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Location permissions are permanently denied'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      // Get current position
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      // Reverse geocode to get full address
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        Placemark placemark = placemarks.first;

        // Build full address
        String fullAddress = _buildFullAddress(placemark);
        String? city = placemark.locality?.isNotEmpty == true
            ? placemark.locality
            : placemark.subAdministrativeArea;

        // Create Google Maps URL from coordinates
        final mapsUrl =
            'https://www.google.com/maps?q=${position.latitude},${position.longitude}';

        setState(() {
          // Fill house address field
          houseAddressController.text = fullAddress;

          // Fill map link field with coordinates-based URL
          mapLinkController.text = mapsUrl;

          // Fill city field
          if (city != null && city.isNotEmpty) {
            cityController.text = city;
          }
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Location set: ${placemark.street ?? fullAddress}'),
            backgroundColor: successColor,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not determine address from location'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error fetching location: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  // Helper method to build full address from placemark
  String _buildFullAddress(Placemark placemark) {
    List<String> addressParts = [];

    if (placemark.street != null && placemark.street!.isNotEmpty) {
      addressParts.add(placemark.street!);
    }
    if (placemark.subLocality != null && placemark.subLocality!.isNotEmpty) {
      addressParts.add(placemark.subLocality!);
    }
    if (placemark.locality != null && placemark.locality!.isNotEmpty) {
      addressParts.add(placemark.locality!);
    }
    if (placemark.administrativeArea != null &&
        placemark.administrativeArea!.isNotEmpty) {
      addressParts.add(placemark.administrativeArea!);
    }
    if (placemark.postalCode != null && placemark.postalCode!.isNotEmpty) {
      addressParts.add(placemark.postalCode!);
    }
    if (placemark.country != null && placemark.country!.isNotEmpty) {
      addressParts.add(placemark.country!);
    }

    return addressParts.join(', ');
  }

  // ADDED: Location field widget
  Widget _buildLocationField() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _labelWithStar('City', required: true),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: cityController,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.grey[50],
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(50),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(50),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(50),
                      borderSide:
                          const BorderSide(color: primaryColor, width: 2),
                    ),
                    contentPadding: const EdgeInsets.all(16),
                    hintText: 'Enter City',
                    hintStyle: TextStyle(color: Colors.grey[500]),
                    prefixIcon:
                        const Icon(Icons.location_city, color: primaryColor),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'City: please enter it';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: 56,
                height: 48,
                child: ElevatedButton(
                  onPressed: isLoading ? null : _pickCurrentLocation,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: EdgeInsets.zero,
                  ),
                  child: isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.my_location, color: Colors.white),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ADDED: House Address field with location button
  Widget _buildHouseAddressWithLocation() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _labelWithStar('Plot Address', required: true),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: houseAddressController,
                maxLines: 2,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.grey[50],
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
                    borderSide: const BorderSide(color: primaryColor, width: 2),
                  ),
                  contentPadding: const EdgeInsets.all(16),
                  hintText: 'Full plot address will be auto-filled...',
                  hintStyle: TextStyle(color: Colors.grey[500]),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Plot Address: please enter it';
                  }
                  return null;
                },
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: 56,
              height: 56,
              child: ElevatedButton(
                onPressed: isLoading ? null : _pickCurrentLocation,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: EdgeInsets.zero,
                ),
                child: isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.my_location,
                              color: Colors.white, size: 20),
                          SizedBox(height: 2),
                          Text('Get',
                              style:
                                  TextStyle(color: Colors.white, fontSize: 10)),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ADDED: Label with star helper method
  Widget _labelWithStar(String text, {bool required = false}) {
    return RichText(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: Color(0xFF374151),
        ),
        children: required
            ? const [
                TextSpan(text: ' *', style: TextStyle(color: Colors.red)),
              ]
            : const [],
      ),
    );
  }
  // --------------------------------------------------------------------------

  // Color scheme
  static const primaryColor = Color(0xFF2563EB);
  static const accentColor = Color(0xFF1E40AF);
  static const successColor = Color(0xFF10B981);
  static const textColor = Color(0xFF334155);
  static const lightGray = Color(0xFFF8FAFC);

  // Tab controller
  late TabController _tabController;

  // Image picking methods
  Future<void> _pickPropertyImages() async {
    try {
      final remaining = 5 - (_propertyImages?.length ?? 0);
      if (remaining <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Maximum 5 images allowed'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      final pickedFiles = await _picker.pickMultiImage();
      if (pickedFiles.isEmpty) return;

      setState(() => isLoading = true);

      // Only take up to remaining slots, then compress all to <= 5MB
      final limited = pickedFiles.take(remaining).toList();
      final compressed = await _compressAllXFilesToUnder5MB(limited);

      setState(() {
        _propertyImages = [...?_propertyImages, ...compressed];
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${compressed.length} image(s) added'),
          backgroundColor: successColor,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error selecting images: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _takePropertyPhoto() async {
    try {
      if ((_propertyImages?.length ?? 0) >= 5) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Maximum 5 images allowed'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      final pickedFile = await _picker.pickImage(source: ImageSource.camera);
      if (pickedFile == null) return;

      setState(() => isLoading = true);

      // Compress camera image
      final compressedFile = await _compressToUnder5MB(File(pickedFile.path));
      final xCompressed = XFile(compressedFile.path);

      setState(() {
        _propertyImages?.add(xCompressed);
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Image added'),
          backgroundColor: successColor,
        ),
      );
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error taking photo: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _removePropertyImage(int index) {
    setState(() {
      _propertyImages?.removeAt(index);
    });
  }

  // Price calculation methods
  void calculateTotalPrice() {
    double size = 0;
    if (selectedUnit == 'Square Yards') {
      size = double.tryParse(sqYardsController.text) ?? 0;
    } else if (selectedUnit == 'Square Feet') {
      size = (double.tryParse(sqFeetController.text) ?? 0) /
          9; // Convert to sq yards
    } else if (selectedUnit == 'Acres') {
      size = (double.tryParse(acresController.text) ?? 0) *
          4840; // Convert to sq yards
    }
    double pricePerSqYard = double.tryParse(pricePerSqYardController.text) ?? 0;
    if (size > 0 && pricePerSqYard > 0) {
      double totalPrice = size * pricePerSqYard;
      totalPriceController.text = totalPrice.toStringAsFixed(2);
    }
  }

  void calculatePricePerSqYard() {
    double size = 0;
    if (selectedUnit == 'Square Yards') {
      size = double.tryParse(sqYardsController.text) ?? 0;
    } else if (selectedUnit == 'Square Feet') {
      size = (double.tryParse(sqFeetController.text) ?? 0) /
          9; // Convert to sq yards
    } else if (selectedUnit == 'Acres') {
      size = (double.tryParse(acresController.text) ?? 0) *
          4840; // Convert to sq yards
    }
    double totalPrice = double.tryParse(totalPriceController.text) ?? 0;
    if (size > 0 && totalPrice > 0) {
      double pricePerSqYard = totalPrice / size;
      pricePerSqYardController.text = pricePerSqYard.toStringAsFixed(2);
    }
  }

  Future<void> _submitForm() async {
    // --- MANDATORY VALIDATIONS ---
    String? errorMsg;

    if (selectedVentureType == null) {
      errorMsg = 'Venture Type: please select it';
    } else if (selectedApprovalType == null) {
      errorMsg = 'Approval Status: please select it';
    } else if (pricePerSqYardController.text.trim().isEmpty) {
      errorMsg = 'Price Per Sq Yard: please enter it';
    } else if (totalPriceController.text.trim().isEmpty) {
      errorMsg = 'Total Price: please enter it';
    } else if (cityController.text.trim().isEmpty) {
      errorMsg = 'City: please enter it';
    } else if (houseAddressController.text.trim().isEmpty) {
      errorMsg = 'Plot Address: please enter it';
    }

    if (errorMsg != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorMsg), backgroundColor: Colors.red),
      );
      return;
    }

    if (!_formKey.currentState!.validate()) {
      print("Form is not valid!");
      return;
    }

    setState(() {
      isLoading = true;
    });

    // Convert size to square yards for backend consistency
    double sizeInSqYards = 0;
    if (selectedUnit == 'Square Yards') {
      sizeInSqYards = double.tryParse(sqYardsController.text) ?? 0;
    } else if (selectedUnit == 'Square Feet') {
      sizeInSqYards = (double.tryParse(sqFeetController.text) ?? 0) / 9;
    } else if (selectedUnit == 'Acres') {
      sizeInSqYards = (double.tryParse(acresController.text) ?? 0) * 4840;
    }

    // Map form fields to database columns
    final Map<String, String> fields = {
      'property_type': 'open_plot',
      'condition': selectedSaleType?.toString() ?? '',
      'sq_yard': sizeInSqYards.toStringAsFixed(2),
      'area': areaController.text,
      // ADDED: City field
      'city': cityController.text,
      // ADDED: House address field
      'house_address': houseAddressController.text,
      'owner_name': ownerNameController.text,
      'owner_phone': ownerPhoneController.text,
      'status': 'Active',
      'created_at': DateTime.now().toIso8601String(),
    };

    if (selectedSaleType != 'Development') {
      fields.addAll({
        'venture_type': selectedVentureType?.toString() ?? '',
        'approval_type': selectedApprovalType?.toString() ?? '',
        'flatFacing': selectedFacing?.toString() ?? '',
        'mnorth': northMeasurementController.text,
        'msouth': southMeasurementController.text,
        'meast': eastMeasurementController.text,
        'mwest': westMeasurementController.text,
        'mapLink': mapLinkController
            .text, // This will now contain the address-based map link
        'distance_to_mainroad': distanceToMainRoadController.text,
        'videoLink': uploadLinkController.text,
        'referance_name': referanceNameController.text,
        'referance_phone': referancePhoneController.text,
        'remarks': remarksController.text,
        'price': pricePerSqYardController.text,
        'price_for_flat': totalPriceController.text,
      });
    } else {
      if (selectedDevelopmentFor == null || selectedOwnerType == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please select Development For and Owner Type'),
            backgroundColor: Colors.red,
          ),
        );
        setState(() => isLoading = false);
        return;
      }
      // Store Development-specific fields in remarks as JSON
      final developmentDetails = {
        'development_for': selectedDevelopmentFor!,
        'owner_type': selectedOwnerType!,
        'builder_ratio': builderRatioController.text,
        'land_owner_ratio': landOwnerRatioController.text,
        'advance_expectation': advanceExpectationController.text,
      };
      fields.addAll({
        'remarks': jsonEncode(developmentDetails),
        'builder_name': builderNameController.text,
        'builder_phone': builderPhoneController.text,
        'agent_name': agentNameController.text,
        'agent_phone': agentPhoneController.text,
      });
    }

    final uri = Uri.parse('https://manailluu.com/api/submit_property.php');
    final request = http.MultipartRequest('POST', uri)..fields.addAll(fields);

    // Add property images (if any) — already compressed to <= 5MB at selection
    if (_propertyImages != null && _propertyImages!.isNotEmpty) {
      for (var image in _propertyImages!) {
        try {
          request.files.add(await http.MultipartFile.fromPath(
              'property_images[]', image.path));
        } catch (e) {
          print('Error adding image: $e');
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Error adding one or more images'),
              backgroundColor: Colors.red,
            ),
          );
          setState(() => isLoading = false);
          return;
        }
      }
    }

    try {
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        try {
          final body = json.decode(response.body);
          if (body['status'] == 'success') {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.white),
                    SizedBox(width: 8),
                    Text('Open plot details submitted successfully'),
                  ],
                ),
                backgroundColor: successColor,
                behavior: SnackBarBehavior.floating,
              ),
            );

            _resetForm();

            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => DashboardScreen()),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content:
                    Text('Error: ${body['message'] ?? 'submitting property'}'),
                backgroundColor: Colors.red,
              ),
            );
          }
        } catch (e) {
          print('JSON decode error: $e');
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Invalid server response: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Server error: ${response.statusCode}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      print('Exception during form-data POST: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Network error while submitting property'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  Widget _buildSectionCard({required Widget child}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  // UPDATED: Section header with optional red asterisk
  Widget _buildSectionHeader(String title, IconData icon,
      {bool required = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: primaryColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: RichText(
              text: TextSpan(
                text: title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                ),
                children: required
                    ? const [
                        TextSpan(
                            text: ' *', style: TextStyle(color: Colors.red)),
                      ]
                    : const [],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller, {
    TextInputType inputType = TextInputType.text,
    int? maxLines,
    int? maxLength,
    String? Function(String?)? validator,
    IconData? prefixIcon,
    String? suffixText,
    bool requiredField = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        keyboardType: inputType,
        maxLines: maxLines ?? 1,
        maxLength: maxLength,
        style: const TextStyle(fontSize: 16, color: textColor),
        decoration: InputDecoration(
          labelText: label,
          labelStyle:
              TextStyle(color: textColor.withOpacity(0.7), fontSize: 14),
          prefixIcon: prefixIcon != null
              ? Icon(prefixIcon, color: primaryColor, size: 20)
              : null,
          suffixText: suffixText,
          suffixStyle: TextStyle(color: textColor.withOpacity(0.6)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: primaryColor, width: 2),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.red),
          ),
          filled: true,
          fillColor: lightGray,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
        validator: requiredField
            ? (value) => value!.isEmpty ? 'Please enter $label' : null
            : validator,
        onChanged: (text) {
          if (label == 'Square Yards' ||
              label == 'Square Feet' ||
              label == 'Acres' ||
              label == 'Price Per Sq Yard') {
            calculateTotalPrice();
          } else if (label == 'Total Price') {
            calculatePricePerSqYard();
          }
        },
      ),
    );
  }

  Widget _buildTabOption(
    String title,
    String value,
    String? selectedValue,
    Function(String) onChanged,
  ) {
    final isSelected = selectedValue == value;
    return GestureDetector(
      onTap: () => onChanged(value),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8, right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? primaryColor : Colors.white,
          borderRadius: BorderRadius.circular(50),
          border: Border.all(
            color: isSelected ? primaryColor : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: primaryColor.withOpacity(0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          title,
          style: TextStyle(
            color: isSelected ? Colors.white : textColor,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            fontSize: 15,
          ),
        ),
      ),
    );
  }

  Widget _buildRadioOption(
    String title,
    String value,
    String? selectedValue,
    Function(String?) onChanged,
  ) {
    final isSelected = selectedValue == value;
    return GestureDetector(
      onTap: () => onChanged(value),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8, right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? primaryColor.withOpacity(0.1) : Colors.white,
          borderRadius: BorderRadius.circular(50),
          border: Border.all(
            color: isSelected ? primaryColor : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? primaryColor : Colors.transparent,
                border: Border.all(
                  color: isSelected ? primaryColor : Colors.grey.shade400,
                  width: 2,
                ),
              ),
              child: isSelected
                  ? Container(
                      margin: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 8),
            Text(
              title,
              style: TextStyle(
                color: isSelected ? primaryColor : textColor,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePreview(List<XFile> images, Function(int) onRemove) {
    return SizedBox(
      height: 100,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: images.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Stack(
              children: [
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.file(
                      File(images[index].path),
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const Center(
                          child: Icon(Icons.error, color: Colors.red),
                        );
                      },
                    ),
                  ),
                ),
                Positioned(
                  top: 4,
                  right: 4,
                  child: GestureDetector(
                    onTap: () => onRemove(index),
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _resetForm() {
    _formKey.currentState!.reset();
    setState(() {
      selectedSaleType = 'Sale';
      selectedVentureType = null;
      selectedApprovalType = null;
      selectedFacing = null;
      selectedUnit = 'Square Yards';
      selectedDevelopmentFor = null;
      selectedOwnerType = null;
      measurementFacing.updateAll((key, value) => false);
      sqYardsController.clear();
      sqFeetController.clear();
      acresController.clear();
      northMeasurementController.clear();
      southMeasurementController.clear();
      eastMeasurementController.clear();
      westMeasurementController.clear();
      areaController.clear();
      mapLinkController.clear();
      distanceToMainRoadController.clear();
      uploadLinkController.clear();
      ownerNameController.clear();
      ownerPhoneController.clear();
      referanceNameController.clear();
      referancePhoneController.clear();
      remarksController.clear();
      pricePerSqYardController.clear();
      totalPriceController.clear();
      builderRatioController.clear();
      landOwnerRatioController.clear();
      advanceExpectationController.clear();
      builderNameController.clear();
      builderPhoneController.clear();
      agentNameController.clear();
      agentPhoneController.clear();
      otherSpecificationsController.clear();
      // ADDED: Clear city controller
      cityController.clear();
      // ADDED: Clear house address controller
      houseAddressController.clear();
      _propertyImages = [];
    });
  }

  void _handleTabSelection() {
    if (_tabController.indexIsChanging) return;
    setState(() {
      switch (_tabController.index) {
        case 0:
          selectedSaleType = 'Sale';
          break;
        case 1:
          selectedSaleType = 'Rental';
          break;
        case 2:
          selectedSaleType = 'Development';
          break;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightGray,
      appBar: AppBar(
        title: const Text(
          'Open Plot Details',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(text: 'Sale'),
            Tab(text: 'Rental'),
            Tab(text: 'Development'),
          ],
        ),
      ),
      body: Stack(
        children: [
          Form(
            key: _formKey,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: selectedSaleType == 'Development'
                    ? _buildDevelopmentSections()
                    : _buildNonDevelopmentSections(),
              ),
            ),
          ),
          if (isLoading)
            Container(
              color: Colors.black.withOpacity(0.35),
              child: const Center(
                child: CircularProgressIndicator(),
              ),
            ),
        ],
      ),
    );
  }

  List<Widget> _buildNonDevelopmentSections() {
    return [
      _buildVentureTypeSection(),
      _buildApprovalTypeSection(),
      _buildBasicDetailsSection(),
      _buildPricingSection(),
      _buildFacingSection(),
      _buildMeasurementSection(),
      _buildLocationSection(),
      _buildMediaSection(),
      _buildContactSection(),
      _buildFinancialSection(),
      const SizedBox(height: 32),
      _buildSubmitButton(),
      const SizedBox(height: 20),
    ];
  }

  List<Widget> _buildDevelopmentSections() {
    return [
      _buildLocationSectionDev(),
      _buildSiteAreaSection(),
      _buildDevelopmentProposalRatioSection(),
      _buildDevelopmentForSection(),
      _buildOwnerTypeSection(),
      _buildAdvanceExpectationSection(),
      _buildOwnerDetailsSection(),
      _buildBuilderDetailsSection(),
      _buildAgentDetailsSection(),
      _buildOtherSpecificationsSection(),
      _buildMediaSection(),
      const SizedBox(height: 32),
      _buildSubmitButton(),
      const SizedBox(height: 20),
    ];
  }

  Widget _buildLocationSectionDev() {
    return _buildSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('Location', Icons.location_city,
              required: true), // ADDED: required asterisk
          _buildAreaSection(),
          // ADDED: House address field
          const SizedBox(height: 16),
          _buildHouseAddressWithLocation(),
          // ADDED: Location field below house address
          const SizedBox(height: 16),
          _buildLocationField(),
        ],
      ),
    );
  }

  Widget _buildSiteAreaSection() {
    return _buildSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('Site Area', Icons.square_foot),
          const Text(
            'Select Unit',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            children: unitOptions
                .map((unit) => _buildTabOption(
                      unit,
                      unit,
                      selectedUnit,
                      (value) => setState(() {
                        selectedUnit = value;
                        sqYardsController.clear();
                        sqFeetController.clear();
                        acresController.clear();
                      }),
                    ))
                .toList(),
          ),
          const SizedBox(height: 16),
          if (selectedUnit == 'Square Yards')
            _buildTextField(
              'Square Yards',
              sqYardsController,
              inputType: TextInputType.number,
              prefixIcon: Icons.square_foot,
              suffixText: 'sq. yards',
            ),
          if (selectedUnit == 'Square Feet')
            _buildTextField(
              'Square Feet',
              sqFeetController,
              inputType: TextInputType.number,
              prefixIcon: Icons.square_foot,
              suffixText: 'sq. feet',
            ),
          if (selectedUnit == 'Acres')
            _buildTextField(
              'Acres',
              acresController,
              inputType: TextInputType.number,
              prefixIcon: Icons.square_foot,
              suffixText: 'acres',
            ),
        ],
      ),
    );
  }

  Widget _buildDevelopmentProposalRatioSection() {
    return _buildSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('Development Proposal Ratio', Icons.balance),
          _buildTextField(
            'Builder Ratio',
            builderRatioController,
            inputType: TextInputType.number,
          ),
          _buildTextField(
            'Land Owner Ratio',
            landOwnerRatioController,
            inputType: TextInputType.number,
          ),
        ],
      ),
    );
  }

  Widget _buildDevelopmentForSection() {
    return _buildSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('Development For', Icons.build),
          Wrap(
            children: developmentForOptions
                .map((type) => _buildTabOption(
                      type,
                      type,
                      selectedDevelopmentFor,
                      (value) => setState(() => selectedDevelopmentFor = value),
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildOwnerTypeSection() {
    return _buildSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('Owner Type', Icons.people),
          Wrap(
            children: ['Single', 'Multiple']
                .map((type) => _buildRadioOption(
                      type,
                      type,
                      selectedOwnerType,
                      (value) => setState(() => selectedOwnerType = value),
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildAdvanceExpectationSection() {
    return _buildSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('Advance Expectation', Icons.money),
          _buildTextField(
            'Advance Expectation',
            advanceExpectationController,
            inputType: TextInputType.number,
            prefixIcon: Icons.currency_rupee,
          ),
        ],
      ),
    );
  }

  Widget _buildOwnerDetailsSection() {
    return _buildSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('Owner Details', Icons.person),
          _buildTextField(
            'Owner Name',
            ownerNameController,
            prefixIcon: Icons.person,
          ),
          _buildTextField(
            'Owner Phone Number',
            ownerPhoneController,
            inputType: TextInputType.phone,
            maxLength: 10,
            prefixIcon: Icons.phone,
          ),
        ],
      ),
    );
  }

  Widget _buildBuilderDetailsSection() {
    return _buildSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('Builder Details', Icons.engineering),
          _buildTextField(
            'Builder Name',
            builderNameController,
            prefixIcon: Icons.person,
          ),
          _buildTextField(
            'Builder Phone Number',
            builderPhoneController,
            inputType: TextInputType.phone,
            maxLength: 10,
            prefixIcon: Icons.phone,
          ),
        ],
      ),
    );
  }

  Widget _buildAgentDetailsSection() {
    return _buildSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('Agent Details', Icons.support_agent),
          _buildTextField(
            'Agent Name',
            agentNameController,
            prefixIcon: Icons.person,
          ),
          _buildTextField(
            'Agent Phone Number',
            agentPhoneController,
            inputType: TextInputType.phone,
            maxLength: 10,
            prefixIcon: Icons.phone,
          ),
        ],
      ),
    );
  }

  Widget _buildOtherSpecificationsSection() {
    return _buildSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('Other Specifications', Icons.notes),
          _buildTextField(
            'Other Specifications',
            otherSpecificationsController,
            maxLines: 3,
            prefixIcon: Icons.note_add,
          ),
        ],
      ),
    );
  }

  Widget _buildVentureTypeSection() {
    return _buildSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('Venture Type', Icons.business,
              required: true), // ADDED: required asterisk
          Wrap(
            children: ventureTypeOptions
                .map((type) => _buildTabOption(
                      type,
                      type,
                      selectedVentureType,
                      (value) => setState(() => selectedVentureType = value),
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildApprovalTypeSection() {
    return _buildSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('Approval Status', Icons.verified,
              required: true), // ADDED: required asterisk
          Wrap(
            children: approvalTypeOptions
                .map((type) => _buildTabOption(
                      type,
                      type,
                      selectedApprovalType,
                      (value) => setState(() => selectedApprovalType = value),
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildBasicDetailsSection() {
    return _buildSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('Basic Details', Icons.info_outline),
          const Text(
            'Select Unit',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            children: unitOptions
                .map((unit) => _buildTabOption(
                      unit,
                      unit,
                      selectedUnit,
                      (value) => setState(() {
                        selectedUnit = value;
                        sqYardsController.clear();
                        sqFeetController.clear();
                        acresController.clear();
                        calculateTotalPrice();
                      }),
                    ))
                .toList(),
          ),
          const SizedBox(height: 16),
          if (selectedUnit == 'Square Yards')
            _buildTextField(
              'Square Yards',
              sqYardsController,
              inputType: TextInputType.number,
              prefixIcon: Icons.square_foot,
              suffixText: 'sq. yards',
            ),
          if (selectedUnit == 'Square Feet')
            _buildTextField(
              'Square Feet',
              sqFeetController,
              inputType: TextInputType.number,
              prefixIcon: Icons.square_foot,
              suffixText: 'sq. feet',
            ),
          if (selectedUnit == 'Acres')
            _buildTextField(
              'Acres',
              acresController,
              inputType: TextInputType.number,
              prefixIcon: Icons.square_foot,
              suffixText: 'acres',
            ),
          _buildAreaSection(),
          // ADDED: House address field
          const SizedBox(height: 16),
          _buildHouseAddressWithLocation(),
          // ADDED: Location field below house address
          const SizedBox(height: 16),
          _buildLocationField(),
        ],
      ),
    );
  }

  Widget _buildPricingSection() {
    return _buildSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('Pricing Details', Icons.attach_money,
              required: true), // ADDED: required asterisk
          _buildTextField(
            'Price Per Sq Yard',
            pricePerSqYardController,
            inputType: TextInputType.number,
            prefixIcon: Icons.currency_rupee,
            requiredField: true,
          ),
          _buildTextField(
            'Total Price',
            totalPriceController,
            inputType: TextInputType.number,
            prefixIcon: Icons.currency_rupee,
            requiredField: true,
          ),
        ],
      ),
    );
  }

  Widget _buildFacingSection() {
    return _buildSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('Property Facing', Icons.explore),
          Wrap(
            children: facingOptions
                .map((facing) => _buildRadioOption(
                      facing,
                      facing,
                      selectedFacing,
                      (value) => setState(() => selectedFacing = value),
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildMeasurementSection() {
    return _buildSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('Measurements', Icons.straighten),
          ...measurementFacing.keys.map((facing) {
            return Column(
              children: [
                _buildTabOption(
                  facing,
                  facing,
                  measurementFacing[facing]! ? facing : null,
                  (value) => setState(() => measurementFacing[facing] = true),
                ),
                if (measurementFacing[facing]!)
                  _buildTextField(
                    '$facing Measurement',
                    facing == 'North'
                        ? northMeasurementController
                        : facing == 'South'
                            ? southMeasurementController
                            : facing == 'East'
                                ? eastMeasurementController
                                : westMeasurementController,
                    inputType: TextInputType.number,
                    prefixIcon: Icons.straighten,
                    suffixText: 'ft',
                  ),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildLocationSection() {
    return _buildSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('Location Details', Icons.location_on),
          _buildTextField(
            'Google Map Link',
            mapLinkController,
            prefixIcon: Icons.map,
          ),
          _buildTextField(
            'Distance to Main Road',
            distanceToMainRoadController,
            inputType: TextInputType.number,
            prefixIcon: Icons.route,
            suffixText: 'km',
          ),
        ],
      ),
    );
  }

  Widget _buildMediaSection() {
    return _buildSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('Media Upload', Icons.photo_library),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ElevatedButton.icon(
                  onPressed: isLoading ? null : _pickPropertyImages,
                  icon: const Icon(Icons.photo_library, size: 20),
                  label: const Text('Gallery'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: isLoading ? null : _takePropertyPhoto,
                  icon: const Icon(Icons.camera_alt, size: 20),
                  label: const Text('Camera'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey[600],
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                  ),
                ),
              ],
            ),
          ),
          if (_propertyImages != null && _propertyImages!.isNotEmpty) ...[
            const SizedBox(height: 16),
            _buildImagePreview(_propertyImages!, _removePropertyImage),
          ],
          const SizedBox(height: 16),
          _buildTextField(
            'Video Upload Link',
            uploadLinkController,
            prefixIcon: Icons.video_library,
          ),
        ],
      ),
    );
  }

  Widget _buildContactSection() {
    return _buildSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('Contact Information', Icons.contacts),
          const Text(
            'Owner Details',
            style: TextStyle(
                fontSize: 16, fontWeight: FontWeight.w600, color: textColor),
          ),
          const SizedBox(height: 12),
          _buildTextField(
            'Owner Name',
            ownerNameController,
            prefixIcon: Icons.person,
          ),
          _buildTextField(
            'Owner Phone Number',
            ownerPhoneController,
            inputType: TextInputType.phone,
            maxLength: 10,
            prefixIcon: Icons.phone,
          ),
          const SizedBox(height: 16),
          const Text(
            'Reference Details',
            style: TextStyle(
                fontSize: 16, fontWeight: FontWeight.w600, color: textColor),
          ),
          const SizedBox(height: 12),
          _buildTextField(
            'Reference Name',
            referanceNameController,
            prefixIcon: Icons.person_outline,
          ),
          _buildTextField(
            'Reference Phone Number',
            referancePhoneController,
            inputType: TextInputType.phone,
            maxLength: 10,
            prefixIcon: Icons.phone_outlined,
          ),
          _buildTextField(
            'Additional Remarks',
            remarksController,
            maxLines: 3,
            prefixIcon: Icons.note_add,
          ),
        ],
      ),
    );
  }

  Widget _buildFinancialSection() {
    return _buildSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('Financial Information', Icons.account_balance),
          const SizedBox(height: 16),
          const Text(
            'Bank Loan Facility Available?',
            style: TextStyle(
                fontSize: 16, fontWeight: FontWeight.w600, color: textColor),
          ),
        ],
      ),
    );
  }

  Widget _buildAreaSection() {
    return Autocomplete<String>(
      optionsBuilder: (TextEditingValue textEditingValue) {
        if (textEditingValue.text.isEmpty) {
          return const Iterable<String>.empty();
        }
        final List<String> areas = ['Area1', 'Area2', 'Area3', 'Area4'];
        return areas.where(
          (area) =>
              area.toLowerCase().contains(textEditingValue.text.toLowerCase()),
        );
      },
      onSelected: (String selection) {
        areaController.text = selection;
      },
      fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
        areaController.text = controller.text;
        return TextFormField(
          controller: controller,
          focusNode: focusNode,
          style: const TextStyle(fontSize: 16, color: textColor),
          decoration: InputDecoration(
            labelText: 'Area',
            labelStyle:
                TextStyle(color: textColor.withOpacity(0.7), fontSize: 14),
            prefixIcon:
                const Icon(Icons.location_city, color: primaryColor, size: 20),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: primaryColor, width: 2),
            ),
            filled: true,
            fillColor: lightGray,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        );
      },
    );
  }

  Widget _buildSubmitButton() {
    return Container(
      width: double.infinity,
      height: 56,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [primaryColor, accentColor],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: isLoading ? null : _submitForm,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        child: isLoading
            ? const SizedBox(
                height: 24,
                width: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.send, color: Colors.white),
                  SizedBox(width: 8),
                  Text(
                    'Submit Details',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  @override
  void dispose() {
    // Remove the listener when disposing
    houseAddressController.removeListener(_updateMapLinkFromAddress);

    sqYardsController.dispose();
    sqFeetController.dispose();
    acresController.dispose();
    northMeasurementController.dispose();
    southMeasurementController.dispose();
    eastMeasurementController.dispose();
    westMeasurementController.dispose();
    areaController.dispose();
    mapLinkController.dispose();
    distanceToMainRoadController.dispose();
    uploadLinkController.dispose();
    ownerNameController.dispose();
    ownerPhoneController.dispose();
    referanceNameController.dispose();
    referancePhoneController.dispose();
    remarksController.dispose();
    pricePerSqYardController.dispose();
    totalPriceController.dispose();
    builderRatioController.dispose();
    landOwnerRatioController.dispose();
    advanceExpectationController.dispose();
    builderNameController.dispose();
    builderPhoneController.dispose();
    agentNameController.dispose();
    agentPhoneController.dispose();
    otherSpecificationsController.dispose();
    // ADDED: Dispose city controller
    cityController.dispose();
    // ADDED: Dispose house address controller
    houseAddressController.dispose();
    _tabController.dispose();
    super.dispose();
  }
}
