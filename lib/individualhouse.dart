// ignore_for_file: non_constant_identifier_names

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:visit/dashboard.dart'; // Update with your actual path

// NEW: imports for compression
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class IndividualHouseScreen extends StatefulWidget {
  const IndividualHouseScreen({super.key});

  @override
  State<IndividualHouseScreen> createState() => _IndividualHouseScreenState();
}

class _IndividualHouseScreenState extends State<IndividualHouseScreen> {
  final _formKey = GlobalKey<FormState>();

  String? selectedHouseType;
  String? propertyCondition;
  String? selectedPropertyStatus;
  String? selectedResaleAge;
  String? selectedCompletionDuration;
  String? nearMainRoad;
  String? propertyInLoan;
  String? selectedFacing;
  String? selectedBuildingFacing;
  String? selectedPentHouseType;
  String? selectedGroundFloorFeature;
  String? selectedFirstFloorFeature;
  String? selectedSecondFloorFeature;
  String? roadHit;
  String? carParking;
  String? carParkingCount;
  String? municipalWater;
  String? gst;
  String? liftAvailable;

  final TextEditingController sqYardsController = TextEditingController();
  final TextEditingController sqFeetController = TextEditingController();
  final TextEditingController northMeasurementController =
      TextEditingController();
  final TextEditingController southMeasurementController =
      TextEditingController();
  final TextEditingController eastMeasurementController =
      TextEditingController();
  final TextEditingController westMeasurementController =
      TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController pricePerSqFeetController =
      TextEditingController();
  final TextEditingController areaController = TextEditingController();
  final TextEditingController mapLinkController = TextEditingController();
  final TextEditingController uploadLinkController = TextEditingController();
  final TextEditingController remarksController = TextEditingController();
  final TextEditingController builderNameController = TextEditingController();
  final TextEditingController supervisorNameController =
      TextEditingController();
  final TextEditingController supervisorPhoneController =
      TextEditingController();
  final TextEditingController totalFlatsController = TextEditingController();
  final TextEditingController totalFloorsController = TextEditingController();
  final TextEditingController agentNameController = TextEditingController();
  final TextEditingController agentPhoneController = TextEditingController();
  final TextEditingController bankNameController = TextEditingController();
  final TextEditingController loanAmountController = TextEditingController();
  final TextEditingController kmsAwayController = TextEditingController();
  final TextEditingController houseAddressController = TextEditingController();
  final TextEditingController ownerNameController = TextEditingController();
  final TextEditingController ownerPhoneController = TextEditingController();
  // ADDED: City controller for location field
  final TextEditingController cityController = TextEditingController();

  // Multiple builder phone numbers
  List<TextEditingController> builderPhoneControllers = [
    TextEditingController()
  ];

  // Different image types
  List<XFile>? _propertyImages = [];
  List<XFile>? _elevatedImages = [];
  List<XFile>? _floorPlanImages = [];

  bool isLoading = false;

  final List<String> houseTypeOptions = [
    'Ground',
    'G+1',
    'G+2',
    'G+3',
    'Duplex',
    'Triplex',
    'Duplex-Villa GC',
    'Triplex-Villa GC'
  ];
  final List<String> facingOptions = ['North', 'South', 'East', 'West'];
  final List<String> resaleAges = [
    '0-1 years',
    '1-5 years',
    '5-10 years',
    '10-20 years',
    '20+ years'
  ];
  final List<String> completionDurations = [
    '0-6 months',
    '6-12 months',
    '1-2 years',
    '2+ years'
  ];
  final List<String> conditionOptions = ['New', 'Resale'];
  final List<String> amenities = [
    'Home Theater',
    'Pooja Room',
    'Balcony',
    'Modular kitchen',
    'Shink',
    'Attached Bathrooms',
    'BedRooms',
    'Hall',
    'Air Conditioning',
    'Municipal Water',
    'Lift/Elevator',
    'Generator',
    'Car Parking',
    'Swimming Pool',
    'Garden/Open Space',
    'CCTV Surveillance',
  ];
  final List<String> groundFloorFeatures = [
    'Hall',
    'Kitchen',
    'Pooja Room',
    'Bedroom',
    'Attached Bathrooms',
    'Car Parking',
    'Balcony',
  ];
  final List<String> upperFloorFeatures = [
    'Hall',
    'Kitchen',
    'Pooja Room',
    'Bedroom',
    'Attached Bathrooms',
    'Balcony',
  ];
  final List<String> pentHouseOptions = ['1BHK', '2BHK'];

  Map<String, bool> selectedAmenities = {};
  Map<String, bool> measurementFacing = {
    'North': false,
    'South': false,
    'East': false,
    'West': false,
  };

  final ImagePicker _picker = ImagePicker();

  // ---------- NEW: compression helpers (same behavior as your ApartmentScreen) ----------
  static const int _kMaxImageBytes = 5 * 1024 * 1024;

  @override
  void initState() {
    super.initState();
    for (var amenity in amenities) {
      selectedAmenities[amenity] = false;
    }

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

  Future<XFile> _compressToUnder5MB(XFile file) async {
    try {
      final originalLen = await file.length();
      if (originalLen <= _kMaxImageBytes) return file;

      final tempDir = await getTemporaryDirectory();
      const CompressFormat outFormat = CompressFormat.jpeg;
      int quality = 90;
      XFile current = file;

      for (int i = 0; i < 8; i++) {
        final outPath = p.join(
          tempDir.path,
          'comp_${DateTime.now().millisecondsSinceEpoch}_$i.jpg',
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
        final outX = XFile(outFile.path);
        final len = await outX.length();
        if (len <= _kMaxImageBytes) return outX;

        current = outX;
        quality = (quality * 0.85).round();
        if (quality < 40) quality = 40;
      }
      return current;
    } catch (_) {
      return file;
    }
  }

  Future<List<XFile>> _compressAllToUnder5MB(List<XFile> files) async {
    return Future.wait(files.map(_compressToUnder5MB));
  }

  // ENHANCED: Location functionality that fills house address and map link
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
            backgroundColor: Colors.green,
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

  // ENHANCED: Location field widget with address auto-fill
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
                          const BorderSide(color: Color(0xFF2E7D32), width: 2),
                    ),
                    contentPadding: const EdgeInsets.all(16),
                    hintText: 'Enter City',
                    hintStyle: TextStyle(color: Colors.grey[500]),
                    prefixIcon: const Icon(Icons.location_city,
                        color: Color(0xFF2E7D32)),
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
                    backgroundColor: const Color(0xFF2E7D32),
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
        _labelWithStar('House Address', required: true),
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
                    borderSide:
                        const BorderSide(color: Color(0xFF2E7D32), width: 2),
                  ),
                  contentPadding: const EdgeInsets.all(16),
                  hintText: 'Full house address will be auto-filled...',
                  hintStyle: TextStyle(color: Colors.grey[500]),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'House Address: please enter it';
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
                  backgroundColor: const Color(0xFF2E7D32),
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
  // ----------------------------------------------------------------------

  @override
  void dispose() {
    // Remove the listener when disposing
    houseAddressController.removeListener(_updateMapLinkFromAddress);

    // Dispose all controllers
    sqYardsController.dispose();
    sqFeetController.dispose();
    northMeasurementController.dispose();
    southMeasurementController.dispose();
    eastMeasurementController.dispose();
    westMeasurementController.dispose();
    priceController.dispose();
    pricePerSqFeetController.dispose();
    areaController.dispose();
    mapLinkController.dispose();
    uploadLinkController.dispose();
    remarksController.dispose();
    builderNameController.dispose();
    supervisorNameController.dispose();
    supervisorPhoneController.dispose();
    totalFlatsController.dispose();
    totalFloorsController.dispose();
    agentNameController.dispose();
    agentPhoneController.dispose();
    bankNameController.dispose();
    loanAmountController.dispose();
    kmsAwayController.dispose();
    houseAddressController.dispose();
    ownerNameController.dispose();
    ownerPhoneController.dispose();
    // ADDED: Dispose city controller
    cityController.dispose();

    for (var controller in builderPhoneControllers) {
      controller.dispose();
    }

    super.dispose();
  }

  // Custom themed colors
  static const Color primaryColor = Color(0xFF2E7D32);
  static const Color accentColor = Color(0xFF81C784);
  static const Color backgroundColor = Color(0xFFF8F9FA);
  static const Color cardColor = Colors.white;
  static const Color textColor = Color(0xFF2C3E50);
  static const Color lightTextColor = Color(0xFF607D8B);

  // Method to add new builder phone field
  void _addBuilderPhone() {
    setState(() {
      builderPhoneControllers.add(TextEditingController());
    });
  }

  // Method to remove builder phone field
  void _removeBuilderPhone(int index) {
    if (builderPhoneControllers.length > 1) {
      setState(() {
        builderPhoneControllers[index].dispose();
        builderPhoneControllers.removeAt(index);
      });
    }
  }

  // -------------------- Image picking methods (UPDATED: now with compression) --------------------

  // Property images
  Future<void> _pickPropertyImages() async {
    final pickedFiles = await _picker.pickMultiImage();
    if (pickedFiles.isEmpty) return;
    setState(() => isLoading = true);
    final compressed = await _compressAllToUnder5MB(pickedFiles);
    setState(() {
      _propertyImages = compressed;
      isLoading = false;
    });
  }

  Future<void> _takePropertyPhoto() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.camera);
    if (pickedFile == null) return;
    setState(() => isLoading = true);
    final compressed = await _compressToUnder5MB(pickedFile);
    setState(() {
      _propertyImages ??= [];
      _propertyImages!.add(compressed);
      isLoading = false;
    });
  }

  // Elevated images
  Future<void> _pickElevatedImages() async {
    final pickedFiles = await _picker.pickMultiImage();
    if (pickedFiles.isEmpty) return;
    setState(() => isLoading = true);
    final compressed = await _compressAllToUnder5MB(pickedFiles);
    setState(() {
      _elevatedImages = compressed;
      isLoading = false;
    });
  }

  Future<void> _takeElevatedPhoto() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.camera);
    if (pickedFile == null) return;
    setState(() => isLoading = true);
    final compressed = await _compressToUnder5MB(pickedFile);
    setState(() {
      _elevatedImages ??= [];
      _elevatedImages!.add(compressed);
      isLoading = false;
    });
  }

  // Floor plan images
  Future<void> _pickFloorPlanImages() async {
    final pickedFiles = await _picker.pickMultiImage();
    if (pickedFiles.isEmpty) return;
    setState(() => isLoading = true);
    final compressed = await _compressAllToUnder5MB(pickedFiles);
    setState(() {
      _floorPlanImages = compressed;
      isLoading = false;
    });
  }

  Future<void> _takeFloorPlanPhoto() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.camera);
    if (pickedFile == null) return;
    setState(() => isLoading = true);
    final compressed = await _compressToUnder5MB(pickedFile);
    setState(() {
      _floorPlanImages ??= [];
      _floorPlanImages!.add(compressed);
      isLoading = false;
    });
  }

  // Remove image methods
  void _removePropertyImage(int index) {
    setState(() {
      _propertyImages?.removeAt(index);
    });
  }

  void _removeElevatedImage(int index) {
    setState(() {
      _elevatedImages?.removeAt(index);
    });
  }

  void _removeFloorPlanImage(int index) {
    setState(() {
      _floorPlanImages?.removeAt(index);
    });
  }

  // Calculate price per sq feet
  void calculatePricePerSqFeet() {
    double sqFeet = double.tryParse(sqFeetController.text) ?? 0;
    double price = double.tryParse(priceController.text) ?? 0;
    if (sqFeet > 0 && price > 0) {
      double pricePerSqFeet = price / sqFeet;
      pricePerSqFeetController.text = pricePerSqFeet.toStringAsFixed(2);
    }
  }

  void calculateTotalPrice() {
    double sqFeet = double.tryParse(sqFeetController.text) ?? 0;
    double pricePerSqFeet = double.tryParse(pricePerSqFeetController.text) ?? 0;
    if (sqFeet > 0 && pricePerSqFeet > 0) {
      double totalPrice = sqFeet * pricePerSqFeet;
      priceController.text = totalPrice.toStringAsFixed(2);
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill all required fields'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    // FIXED: Prepare measurements according to API structure
    String measurements = '';
    if (measurementFacing['North']! &&
        northMeasurementController.text.isNotEmpty) {
      measurements += 'North: ${northMeasurementController.text}ft, ';
    }
    if (measurementFacing['South']! &&
        southMeasurementController.text.isNotEmpty) {
      measurements += 'South: ${southMeasurementController.text}ft, ';
    }
    if (measurementFacing['East']! &&
        eastMeasurementController.text.isNotEmpty) {
      measurements += 'East: ${eastMeasurementController.text}ft, ';
    }
    if (measurementFacing['West']! &&
        westMeasurementController.text.isNotEmpty) {
      measurements += 'West: ${westMeasurementController.text}ft';
    }
    measurements = measurements.trim().replaceAll(RegExp(r',\s*$'), '');

    // FIXED: Map fields according to API structure for individual house type
    final Map<String, String> fields = {
      'property_type': 'individual',
      'listing_type': 'sale',

      // Individual house specific fields
      'individual_house_type': selectedHouseType?.toString() ?? '',
      'condition': propertyCondition?.toString() ?? '',
      'sq_yard': sqYardsController.text,
      'square_feet': sqFeetController.text,

      // Measurement fields - FIXED to match API structure
      'mnorth':
          measurementFacing['North']! ? northMeasurementController.text : '',
      'msouth':
          measurementFacing['South']! ? southMeasurementController.text : '',
      'meast': measurementFacing['East']! ? eastMeasurementController.text : '',
      'mwest': measurementFacing['West']! ? westMeasurementController.text : '',

      // Facing and location
      'flatFacing': selectedFacing?.toString() ?? '',
      'building_facing': selectedBuildingFacing?.toString() ?? '',
      'near_main_road': nearMainRoad ?? '',

      // Property features
      'road_hit': roadHit ?? '',
      'car_parking': carParking ?? '',
      'property_in_loan': propertyInLoan ?? '',

      // Location details - FIXED: Added required area field
      'area': areaController.text,
      'city': cityController.text,
      'mapLink': mapLinkController.text,
      'videoLink': uploadLinkController.text,
      'remarks': remarksController.text,

      // Contact details
      'owner_name': ownerNameController.text,
      'owner_phone': ownerPhoneController.text,
      'builder_name': builderNameController.text,
      'builder_phones': builderPhoneControllers
          .map((controller) => controller.text)
          .where((phone) => phone.isNotEmpty)
          .join(','),
      'supervisor_name': supervisorNameController.text,
      'supervisor_phone': supervisorPhoneController.text,
      'agent_name': agentNameController.text,
      'agent_phone': agentPhoneController.text,

      // Property details
      'total_flats': totalFlatsController.text,
      'total_floors': totalFloorsController.text,
      'bank_name': bankNameController.text,
      'loan_amount': loanAmountController.text,

      // Pricing
      'price': priceController.text,
      'price_sq_feet': pricePerSqFeetController.text,

      // Additional features
      'amenities': selectedAmenities.entries
          .where((entry) => entry.value == true)
          .map((entry) => entry.key)
          .join(', '),

      // Status and timestamps
      'status': 'Active',
      'created_at': DateTime.now().toString(),
    };

    final uri = Uri.parse('https://manailluu.com/api/submit_property.php');
    final request = http.MultipartRequest('POST', uri)..fields.addAll(fields);

    // FIXED: Combine all images into property_images array for API
    List<XFile> allPropertyImages = [];
    if (_propertyImages != null && _propertyImages!.isNotEmpty) {
      allPropertyImages.addAll(_propertyImages!);
    }
    if (_elevatedImages != null && _elevatedImages!.isNotEmpty) {
      allPropertyImages.addAll(_elevatedImages!);
    }
    if (_floorPlanImages != null && _floorPlanImages!.isNotEmpty) {
      allPropertyImages.addAll(_floorPlanImages!);
    }

    // Add all images as property_images[]
    if (allPropertyImages.isNotEmpty) {
      for (var image in allPropertyImages) {
        request.files.add(
            await http.MultipartFile.fromPath('property_images[]', image.path));
      }
    }

    try {
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        if (body['status'] == 'success') {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Property details submitted successfully'),
              backgroundColor: Colors.green,
            ),
          );

          // Reset form and controllers
          _formKey.currentState!.reset();
          setState(() {
            selectedHouseType = null;
            propertyCondition = null;
            selectedPropertyStatus = null;
            selectedResaleAge = null;
            selectedCompletionDuration = null;
            nearMainRoad = null;
            propertyInLoan = null;
            liftAvailable = null;
            selectedFacing = null;
            selectedBuildingFacing = null;
            selectedPentHouseType = null;
            selectedGroundFloorFeature = null;
            selectedFirstFloorFeature = null;
            selectedSecondFloorFeature = null;
            roadHit = null;
            carParking = null;
            carParkingCount = null;
            municipalWater = null;
            gst = null;
            measurementFacing.updateAll((key, value) => false);
            selectedAmenities.updateAll((key, value) => false);

            // Clear all controllers
            sqYardsController.clear();
            sqFeetController.clear();
            northMeasurementController.clear();
            southMeasurementController.clear();
            eastMeasurementController.clear();
            westMeasurementController.clear();
            priceController.clear();
            pricePerSqFeetController.clear();
            areaController.clear();
            mapLinkController.clear();
            uploadLinkController.clear();
            remarksController.clear();
            builderNameController.clear();
            supervisorNameController.clear();
            supervisorPhoneController.clear();
            totalFlatsController.clear();
            totalFloorsController.clear();
            agentNameController.clear();
            agentPhoneController.clear();
            bankNameController.clear();
            loanAmountController.clear();
            kmsAwayController.clear();
            houseAddressController.clear();
            ownerNameController.clear();
            ownerPhoneController.clear();
            // ADDED: Clear city controller
            cityController.clear();

            // Reset builder phones to single field
            for (var controller in builderPhoneControllers) {
              controller.dispose();
            }
            builderPhoneControllers = [TextEditingController()];

            // Reset image lists
            _propertyImages = [];
            _elevatedImages = [];
            _floorPlanImages = [];
          });

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => DashboardScreen()),
          );
        } else {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content:
                  Text('Error: ${body['message'] ?? 'submitting property'}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Server error: ${response.statusCode}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      // ignore: avoid_print
      print('Exception during form-data POST: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Network error while submitting property'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  Widget _buildSectionCard({required Widget child}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 2,
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildHeading(String title, {IconData? icon}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, color: primaryColor, size: 24),
            const SizedBox(width: 8),
          ],
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomCheckbox({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(right: 12, bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? primaryColor : Colors.transparent,
          border: Border.all(
            color: isSelected ? primaryColor : Colors.grey.shade300,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(25),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : textColor,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildCustomRadio({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(right: 12, bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? primaryColor : Colors.transparent,
          border: Border.all(
            color: isSelected ? primaryColor : Colors.grey.shade300,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(25),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : textColor,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            fontSize: 14,
          ),
        ),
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
          labelStyle: TextStyle(color: lightTextColor, fontSize: 16),
          prefixIcon:
              prefixIcon != null ? Icon(prefixIcon, color: primaryColor) : null,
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
            borderSide: const BorderSide(color: Colors.red, width: 2),
          ),
          filled: true,
          fillColor: Colors.grey.shade50,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
        validator: validator,
        onChanged: (text) {
          if (label == 'Square Feet' || label == 'Price Per Sq Feet') {
            calculateTotalPrice();
          } else if (label == 'Price') {
            calculatePricePerSqFeet();
          }
        },
      ),
    );
  }

  Widget _buildDropdown<T>({
    required String label,
    required T? value,
    required List<T> items,
    required void Function(T?) onChanged,
    String? Function(T?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: DropdownButtonFormField<T>(
        initialValue: value,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: lightTextColor, fontSize: 16),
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
          fillColor: Colors.grey.shade50,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
        items: items
            .map((item) => DropdownMenuItem<T>(
                  value: item,
                  child: Text(item.toString(),
                      style: const TextStyle(color: textColor)),
                ))
            .toList(),
        onChanged: onChanged,
        validator: validator,
      ),
    );
  }

  // Helper method to build image preview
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
                      padding: const EdgeInsets.all(4),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text(
          'Individual House Details',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        backgroundColor: primaryColor,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Stack(
        children: [
          Form(
            key: _formKey,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHouseTypeSection(),
                  _buildPropertyConditionSection(),
                  _buildPropertyStatusSection(),
                  _buildMeasurementSection(),
                  _buildFacingSection(),
                  _buildPricingSection(),
                  _buildAreaSection(),
                  _buildLocationSection(),
                  _buildPhotoUploadSection(),
                  _buildAdditionalFeaturesSection(),
                  _buildContactSection(),
                  _buildLoanSection(),
                  _buildFloorSection(),
                  _buildAmenitiesSection(),
                  const SizedBox(height: 30),
                  _buildSubmitButton(),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
          if (isLoading)
            Container(
              color: Colors.black.withOpacity(0.5),
              child: const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHouseTypeSection() {
    return _buildSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeading('House Type', icon: Icons.home),
          Wrap(
            children: houseTypeOptions
                .map((type) => _buildCustomCheckbox(
                      label: type,
                      isSelected: selectedHouseType == type,
                      onTap: () => setState(() => selectedHouseType =
                          selectedHouseType == type ? null : type),
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildPropertyConditionSection() {
    return _buildSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeading('Property Condition', icon: Icons.verified),
          Wrap(
            children: conditionOptions
                .map((condition) => _buildCustomCheckbox(
                      label: condition,
                      isSelected: propertyCondition == condition,
                      onTap: () => setState(() => propertyCondition =
                          propertyCondition == condition ? null : condition),
                    ))
                .toList(),
          ),
          const SizedBox(height: 16),
          if (propertyCondition == 'Resale')
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Resale Age',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: textColor)),
                const SizedBox(height: 8),
                Wrap(
                  children: resaleAges
                      .map((age) => _buildCustomCheckbox(
                            label: age,
                            isSelected: selectedResaleAge == age,
                            onTap: () =>
                                setState(() => selectedResaleAge = age),
                          ))
                      .toList(),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildPropertyStatusSection() {
    return _buildSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeading('Property Status', icon: Icons.home_work),
          Wrap(
            children: ['Ready To Move', 'Under Construction', 'Prelaunch']
                .map((status) => _buildCustomCheckbox(
                      label: status,
                      isSelected: selectedPropertyStatus == status,
                      onTap: () => setState(() => selectedPropertyStatus =
                          selectedPropertyStatus == status ? null : status),
                    ))
                .toList(),
          ),
          const SizedBox(height: 16),
          if (selectedPropertyStatus == 'Under Construction')
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Completion Duration',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: textColor)),
                const SizedBox(height: 8),
                Wrap(
                  children: completionDurations
                      .map((duration) => _buildCustomCheckbox(
                            label: duration,
                            isSelected: selectedCompletionDuration == duration,
                            onTap: () => setState(
                                () => selectedCompletionDuration = duration),
                          ))
                      .toList(),
                ),
              ],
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
          _buildHeading('Measurements', icon: Icons.straighten),
          _buildTextField('Square Yards', sqYardsController,
              inputType: TextInputType.number,
              prefixIcon: Icons.square_foot,
              validator: (value) =>
                  value!.isEmpty ? 'Please enter square yards' : null),
          _buildTextField('Square Feet', sqFeetController,
              inputType: TextInputType.number,
              prefixIcon: Icons.square_foot,
              validator: (value) =>
                  value!.isEmpty ? 'Please enter square feet' : null),
          const SizedBox(height: 8),
          Text('Plot Measurements',
              style: TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w600, color: textColor)),
          const SizedBox(height: 12),
          Wrap(
            children: measurementFacing.keys
                .map((facing) => Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildCustomCheckbox(
                          label: facing,
                          isSelected: measurementFacing[facing]!,
                          onTap: () => setState(() =>
                              measurementFacing[facing] =
                                  !measurementFacing[facing]!),
                        ),
                        if (measurementFacing[facing]!)
                          Padding(
                            padding: const EdgeInsets.only(left: 16, bottom: 8),
                            child: SizedBox(
                              width: 150,
                              child: _buildTextField(
                                '$facing (ft)',
                                facing == 'North'
                                    ? northMeasurementController
                                    : facing == 'South'
                                        ? southMeasurementController
                                        : facing == 'East'
                                            ? eastMeasurementController
                                            : westMeasurementController,
                                inputType: TextInputType.number,
                                validator: (value) =>
                                    value!.isEmpty ? 'Required' : null,
                              ),
                            ),
                          ),
                      ],
                    ))
                .toList(),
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
          _buildHeading('Facing Direction', icon: Icons.navigation),
          Text('Property Facing',
              style: TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w600, color: textColor)),
          const SizedBox(height: 8),
          Wrap(
            children: facingOptions
                .map((facing) => _buildCustomRadio(
                      label: facing,
                      isSelected: selectedFacing == facing,
                      onTap: () => setState(() => selectedFacing = facing),
                    ))
                .toList(),
          ),
          const SizedBox(height: 16),
          Text('Building Facing',
              style: TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w600, color: textColor)),
          const SizedBox(height: 8),
          Wrap(
            children: facingOptions
                .map((facing) => _buildCustomRadio(
                      label: facing,
                      isSelected: selectedBuildingFacing == facing,
                      onTap: () =>
                          setState(() => selectedBuildingFacing = facing),
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildPricingSection() {
    return _buildSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeading('Pricing Details', icon: Icons.attach_money),
          _buildTextField('Price Per Sq Feet', pricePerSqFeetController,
              inputType: TextInputType.number,
              prefixIcon: Icons.currency_rupee),
          _buildTextField('Total Price', priceController,
              inputType: TextInputType.number,
              prefixIcon: Icons.currency_rupee,
              validator: (value) =>
                  value!.isEmpty ? 'Please enter price' : null),
        ],
      ),
    );
  }

  Widget _buildAreaSection() {
    return _buildSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeading('Location', icon: Icons.location_on),
          Autocomplete<String>(
            optionsBuilder: (TextEditingValue textEditingValue) {
              if (textEditingValue.text.isEmpty) {
                return const Iterable<String>.empty();
              }
              final List<String> areas = ['Area1', 'Area2', 'Area3', 'Area4'];
              return areas.where((area) => area
                  .toLowerCase()
                  .contains(textEditingValue.text.toLowerCase()));
            },
            onSelected: (String selection) {
              areaController.text = selection;
            },
            fieldViewBuilder:
                (context, controller, focusNode, onFieldSubmitted) {
              areaController.text = controller.text;
              return TextFormField(
                controller: controller,
                focusNode: focusNode,
                style: const TextStyle(fontSize: 16, color: textColor),
                decoration: InputDecoration(
                  labelText: 'Area',
                  labelStyle: TextStyle(color: lightTextColor, fontSize: 16),
                  prefixIcon:
                      const Icon(Icons.location_city, color: primaryColor),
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
                  fillColor: Colors.grey.shade50,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                ),
                validator: (value) =>
                    value!.isEmpty ? 'Area is required' : null,
              );
            },
          ),
          const SizedBox(height: 16),
          // UPDATED: Use the new house address with location button
          _buildHouseAddressWithLocation(),
          const SizedBox(height: 16),
          // UPDATED: Location field below house address
          _buildLocationField(),
          const SizedBox(height: 16),
          Text('Near to Main Road',
              style: TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w600, color: textColor)),
          const SizedBox(height: 8),
          Row(
            children: [
              _buildCustomRadio(
                label: 'Yes',
                isSelected: nearMainRoad == 'Yes',
                onTap: () => setState(() => nearMainRoad = 'Yes'),
              ),
              _buildCustomRadio(
                label: 'No',
                isSelected: nearMainRoad == 'No',
                onTap: () => setState(() => nearMainRoad = 'No'),
              ),
            ],
          ),
          if (nearMainRoad == 'No') ...[
            const SizedBox(height: 16),
            _buildTextField('Distance from Main Road (km)', kmsAwayController,
                inputType: TextInputType.number),
          ],
          const SizedBox(height: 16),
          Text('Road Hit',
              style: TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w600, color: textColor)),
          const SizedBox(height: 8),
          Row(
            children: [
              _buildCustomRadio(
                label: 'Yes',
                isSelected: roadHit == 'Yes',
                onTap: () => setState(() => roadHit = 'Yes'),
              ),
              _buildCustomRadio(
                label: 'No',
                isSelected: roadHit == 'No',
                onTap: () => setState(() => roadHit = 'No'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLocationSection() {
    return _buildSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeading('Additional Information', icon: Icons.info_outline),
          _buildTextField('Google Map Link', mapLinkController,
              prefixIcon: Icons.map),
          _buildTextField('Upload Video Link', uploadLinkController,
              prefixIcon: Icons.video_library),
          _buildTextField('Remarks', remarksController,
              maxLines: 3, prefixIcon: Icons.note),
        ],
      ),
    );
  }

  Widget _buildPhotoUploadSection() {
    return _buildSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeading('Media Upload', icon: Icons.camera_alt_outlined),

          // Property Images Section
          Text('Property Photos',
              style: TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w600, color: textColor)),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _pickPropertyImages,
                  icon: const Icon(Icons.photo_library, size: 20),
                  label: const Text('Gallery'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _takePropertyPhoto,
                  icon: const Icon(Icons.camera_alt, size: 20),
                  label: const Text('Camera'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey[600],
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
          if (_propertyImages != null && _propertyImages!.isNotEmpty) ...[
            const SizedBox(height: 16),
            _buildImagePreview(_propertyImages!, _removePropertyImage),
          ],

          const SizedBox(height: 24),

          // Elevated Images Section
          Text('Elevated View Photos',
              style: TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w600, color: textColor)),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _pickElevatedImages,
                  icon: const Icon(Icons.photo_library, size: 20),
                  label: const Text('Gallery'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF8B5CF6),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _takeElevatedPhoto,
                  icon: const Icon(Icons.camera_alt, size: 20),
                  label: const Text('Camera'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7C3AED),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
          if (_elevatedImages != null && _elevatedImages!.isNotEmpty) ...[
            const SizedBox(height: 16),
            _buildImagePreview(_elevatedImages!, _removeElevatedImage),
          ],

          const SizedBox(height: 24),

          // Floor Plan Images Section
          Text('Floor Plan Photos',
              style: TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w600, color: textColor)),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _pickFloorPlanImages,
                  icon: const Icon(Icons.photo_library, size: 20),
                  label: const Text('Gallery'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFEF4444),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _takeFloorPlanPhoto,
                  icon: const Icon(Icons.camera_alt, size: 20),
                  label: const Text('Camera'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFDC2626),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
          if (_floorPlanImages != null && _floorPlanImages!.isNotEmpty) ...[
            const SizedBox(height: 16),
            _buildImagePreview(_floorPlanImages!, _removeFloorPlanImage),
          ],
        ],
      ),
    );
  }

  Widget _buildAdditionalFeaturesSection() {
    return _buildSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeading('Additional Features', icon: Icons.star_outline),
          _buildCarParkingSection(),
          _buildLiftSection(),
          _buildMunicipalWaterSection(),
          _buildGSTSection(),
        ],
      ),
    );
  }

  Widget _buildCarParkingSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Car Parking',
            style: TextStyle(
                fontSize: 16, fontWeight: FontWeight.w600, color: textColor)),
        const SizedBox(height: 8),
        Row(
          children: [
            _buildCustomRadio(
              label: 'Yes',
              isSelected: carParking == 'Yes',
              onTap: () => setState(() => carParking = 'Yes'),
            ),
            _buildCustomRadio(
              label: 'No',
              isSelected: carParking == 'No',
              onTap: () {
                setState(() {
                  carParking = 'No';
                  carParkingCount = null;
                });
              },
            ),
          ],
        ),
        if (carParking == 'Yes') ...[
          const SizedBox(height: 16),
          Text('Number of Car Parks',
              style: TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w600, color: textColor)),
          const SizedBox(height: 8),
          Wrap(
            children: ['1', '2', '3', '4+']
                .map((count) => _buildCustomCheckbox(
                      label: count,
                      isSelected: carParkingCount == count,
                      onTap: () => setState(() => carParkingCount = count),
                    ))
                .toList(),
          ),
        ],
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildLiftSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Lift/Elevator',
            style: TextStyle(
                fontSize: 16, fontWeight: FontWeight.w600, color: textColor)),
        const SizedBox(height: 8),
        Row(
          children: [
            _buildCustomRadio(
              label: 'Yes',
              isSelected: liftAvailable == 'Yes',
              onTap: () => setState(() => liftAvailable = 'Yes'),
            ),
            _buildCustomRadio(
              label: 'No',
              isSelected: liftAvailable == 'No',
              onTap: () => setState(() => liftAvailable = 'No'),
            ),
          ],
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildMunicipalWaterSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Municipal Water',
            style: TextStyle(
                fontSize: 16, fontWeight: FontWeight.w600, color: textColor)),
        const SizedBox(height: 8),
        Row(
          children: [
            _buildCustomRadio(
              label: 'Available',
              isSelected: municipalWater == 'Available',
              onTap: () => setState(() => municipalWater = 'Available'),
            ),
            _buildCustomRadio(
              label: 'Not Available',
              isSelected: municipalWater == 'Not Available',
              onTap: () => setState(() => municipalWater = 'Not Available'),
            ),
          ],
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildGSTSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('GST',
            style: TextStyle(
                fontSize: 16, fontWeight: FontWeight.w600, color: textColor)),
        const SizedBox(height: 8),
        Row(
          children: [
            _buildCustomRadio(
              label: 'Included',
              isSelected: gst == 'Included',
              onTap: () => setState(() => gst = 'Included'),
            ),
            _buildCustomRadio(
              label: 'Extra',
              isSelected: gst == 'Extra',
              onTap: () => setState(() => gst = 'Extra'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildContactSection() {
    return _buildSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeading('Contact Details', icon: Icons.contact_phone),
          Text('Owner Details',
              style: TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w600, color: textColor)),
          const SizedBox(height: 8),
          _buildTextField('Owner Name', ownerNameController,
              prefixIcon: Icons.person),
          _buildTextField('Owner Phone', ownerPhoneController,
              inputType: TextInputType.phone,
              prefixIcon: Icons.phone,
              maxLength: 10),
          const SizedBox(height: 16),
          Text('Builder Details',
              style: TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w600, color: textColor)),
          const SizedBox(height: 8),
          _buildTextField('Builder Name', builderNameController,
              prefixIcon: Icons.person),
          // Multiple builder phone numbers section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Builder Phone Numbers',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: textColor,
                ),
              ),
              IconButton(
                onPressed: _addBuilderPhone,
                icon: const Icon(
                  Icons.add_circle,
                  color: primaryColor,
                ),
                tooltip: 'Add phone number',
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...builderPhoneControllers.asMap().entries.map((entry) {
            int index = entry.key;
            TextEditingController controller = entry.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: controller,
                      keyboardType: TextInputType.phone,
                      maxLength: 10,
                      style: const TextStyle(fontSize: 16, color: textColor),
                      decoration: InputDecoration(
                        labelText: 'Builder Phone ${index + 1}',
                        labelStyle:
                            TextStyle(color: lightTextColor, fontSize: 16),
                        prefixIcon:
                            const Icon(Icons.phone, color: primaryColor),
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
                          borderSide:
                              const BorderSide(color: primaryColor, width: 2),
                        ),
                        filled: true,
                        fillColor: Colors.grey.shade50,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 16),
                      ),
                    ),
                  ),
                  if (builderPhoneControllers.length > 1)
                    IconButton(
                      onPressed: () => _removeBuilderPhone(index),
                      icon: const Icon(
                        Icons.remove_circle,
                        color: Colors.red,
                      ),
                      tooltip: 'Remove phone number',
                    ),
                ],
              ),
            );
          }),
          const SizedBox(height: 16),
          Text('Supervisor Details',
              style: TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w600, color: textColor)),
          const SizedBox(height: 8),
          _buildTextField('Supervisor Name', supervisorNameController,
              prefixIcon: Icons.person),
          _buildTextField('Supervisor Phone', supervisorPhoneController,
              inputType: TextInputType.phone,
              prefixIcon: Icons.phone,
              maxLength: 10),
          const SizedBox(height: 16),
          Text('Agent Details',
              style: TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w600, color: textColor)),
          const SizedBox(height: 8),
          _buildTextField('Agent Name', agentNameController,
              prefixIcon: Icons.person),
          _buildTextField('Agent Phone', agentPhoneController,
              inputType: TextInputType.phone,
              prefixIcon: Icons.phone,
              maxLength: 10),
        ],
      ),
    );
  }

  Widget _buildAmenitiesSection() {
    return _buildSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeading('Amenities', icon: Icons.settings),
          Wrap(
            children: amenities
                .map((amenity) => _buildCustomCheckbox(
                      label: amenity,
                      isSelected: selectedAmenities[amenity] ?? false,
                      onTap: () => setState(() => selectedAmenities[amenity] =
                          !(selectedAmenities[amenity] ?? false)),
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildLoanSection() {
    return _buildSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeading('Loan Details', icon: Icons.credit_card),
          Text('Property in Loan',
              style: TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w600, color: textColor)),
          const SizedBox(height: 8),
          Row(
            children: [
              _buildCustomRadio(
                label: 'Yes',
                isSelected: propertyInLoan == 'Yes',
                onTap: () => setState(() => propertyInLoan = 'Yes'),
              ),
              _buildCustomRadio(
                label: 'No',
                isSelected: propertyInLoan == 'No',
                onTap: () => setState(() => propertyInLoan = 'No'),
              ),
            ],
          ),
          if (propertyInLoan == 'Yes') ...[
            const SizedBox(height: 16),
            _buildTextField('Bank Name', bankNameController,
                prefixIcon: Icons.account_balance),
            _buildTextField('Loan Amount', loanAmountController,
                inputType: TextInputType.number, prefixIcon: Icons.money),
          ],
        ],
      ),
    );
  }

  Widget _buildFloorSection() {
    return _buildSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeading('Floor Features', icon: Icons.layers),
          Text('Total Floors in Building',
              style: TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w600, color: textColor)),
          const SizedBox(height: 8),
          _buildTextField('Total Floors', totalFloorsController,
              inputType: TextInputType.number, prefixIcon: Icons.layers),
        ],
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: isLoading ? null : _submitForm,
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 4,
          disabledBackgroundColor: Colors.grey[400],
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
            : const Text(
                'Submit Property',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }
}
