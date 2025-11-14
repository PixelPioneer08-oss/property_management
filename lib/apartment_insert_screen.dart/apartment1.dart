import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:visit/dashboard.dart'; // Adjust path to your DashboardScreen
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class ApartmentScreen extends StatefulWidget {
  const ApartmentScreen({super.key});

  @override
  State<ApartmentScreen> createState() => _ApartmentScreenState();
}

class _ApartmentScreenState extends State<ApartmentScreen> {
  final _formKey = GlobalKey<FormState>();

  String propertyType = 'Sale';
  String? selectedBHK;
  String? propertyFurnishing;
  String? propertyCondition;
  String? selectedPropertyStatus;
  String? selectedResaleAge;
  String? selectedCompletionDuration;
  String? nearMainRoad;
  String? propertyInLoan;
  Set<String> selectedFlatFacings = <String>{};
  Set<String> selectedBuildingFacings = <String>{};
  String? selectedFloor;
  String? roadHit;
  String? carParking;
  String? carParkingCount;
  String? municipalWater;
  String? gst;
  String? liftAvailable;
  String? apartmentsForRental;
  String? apartmentFloor;
  String? totalFloors;

  // Community Type (required)
  String? communityType; // "Gated Community" | "Apartment" | "Individual Floor"
  // Verified Property & RERA (Sale only in UI; for Rental we'll send defaults)
  String? verifiedProperty; // "Yes" | "No"
  String? reraApproval; // "Yes" | "No"
  final TextEditingController reraNoController = TextEditingController();
  final TextEditingController cityController = TextEditingController();

  // Priority (dropdown)
  String? priority; // "High Priority" | "Medium Priority" | "Low Priority"

  // Other charges toggles
  bool includeGstCharges = false;
  bool includeLabourenceCharges = false;
  bool includeRegistrationFee = false;
  bool includeCarpusFund = false;
  bool includeMaintenanceCharges = false;

  // Allow editing agent fields
  bool agentEditable = false;

  final TextEditingController sqFeetController = TextEditingController();
  final TextEditingController udsController = TextEditingController();
  final TextEditingController areatextController = TextEditingController();
  final TextEditingController mapLinkController = TextEditingController();
  final TextEditingController uploadLinkController = TextEditingController();
  final TextEditingController remarksController = TextEditingController();
  final TextEditingController builderNameController = TextEditingController();
  final TextEditingController supervisorNameController =
      TextEditingController();
  final TextEditingController supervisorPhoneController =
      TextEditingController();
  final TextEditingController totalFlatsController = TextEditingController();
  final TextEditingController agentNameController = TextEditingController();
  final TextEditingController agentPhoneController = TextEditingController();
  final TextEditingController bankNameController = TextEditingController();
  final TextEditingController loanAmountController = TextEditingController();
  final TextEditingController pricesqfeetController = TextEditingController();
  final TextEditingController price_for_flatController =
      TextEditingController();
  final TextEditingController totalnooffloorsController =
      TextEditingController();
  final TextEditingController floorsavailableController =
      TextEditingController();
  final TextEditingController totalflatsavailableController =
      TextEditingController();
  final TextEditingController ProjectnameController = TextEditingController();
  final TextEditingController kmsAwayController = TextEditingController();
  final TextEditingController ApartmentaddressController =
      TextEditingController();
  final TextEditingController carpetareaController = TextEditingController();
  final TextEditingController builtupareaController = TextEditingController();
  final TextEditingController securityDepositController =
      TextEditingController();
  final TextEditingController ownerNameController = TextEditingController();
  final TextEditingController ownerPhoneController = TextEditingController();
  final TextEditingController rentalDescriptionController =
      TextEditingController();
  final TextEditingController customBHKController = TextEditingController();
  final TextEditingController customFloorController = TextEditingController();

  // Other charges controllers
  final TextEditingController gstChargesController = TextEditingController();
  final TextEditingController labourenceChargesController =
      TextEditingController();
  final TextEditingController registrationFeeController =
      TextEditingController();
  final TextEditingController carpusFundController = TextEditingController();
  final TextEditingController maintenanceChargesController =
      TextEditingController();

  // User-entered carpet percentage
  final TextEditingController carpetPercentController = TextEditingController();

  List<TextEditingController> builderPhoneControllers = [
    TextEditingController()
  ];
  List<XFile>? _propertyImages = [];
  List<XFile>? _elevatedImages = [];
  List<XFile>? _floorPlanImages = [];
  bool isLoading = false;

  final List<String> bhkOptions = [
    '1 BHK',
    '2 BHK',
    '3 BHK',
    '4 BHK',
    '5 BHK',
    '5 BHK+'
  ];

  final List<String> facingOptions = [
    'East',
    'West',
    'North',
    'South',
    'North-East',
    'North-West',
    'South-East',
    'South-West',
  ];

  final List<String> floorOptions = ['1-5', '6-10', '11-15', '16-20', '20+'];

  final List<String> rentalFloorOptions = [
    'Ground',
    '1',
    '2',
    '3',
    '4',
    '5',
    '6-10',
    '11-15',
    '16-20',
    '20+'
  ];
  final List<String> totalFloorsOptions = [
    '1-5',
    '6-10',
    '11-15',
    '16-20',
    '20+'
  ];
  final List<String> apartmentsForRentalOptions = ['1', '2', '3', '4', '5+'];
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
  final List<String> conditionOptions = [
    'New',
    'Resale',
    'Rental',
    'Ready To Move',
    'Under Construction'
  ];
  final List<String> amenities = [
    'Home Theater',
    'Pooja Room',
    'Balcony',
    'Super Market',
    'Road-side balcony',
    'Gymnasium',
    'BedRooms',
    'Yoga/Meditation Area',
    'Air Conditioning',
    'Municipal Water',
    'Lift/Elevator',
    'Park',
    'Function Hall',
    'Generator',
    'Car Parking',
    'Saloon/Parlour',
    'Swimming Pool',
    'Garden/Walking track',
    'CCTV Surveillance',
  ];

  Map<String, bool> selectedAmenities = {};
  final ImagePicker _picker = ImagePicker();
  static const int _kMaxImageBytes = 5 * 1024 * 1024;

  @override
  void initState() {
    super.initState();
    for (var amenity in amenities) {
      selectedAmenities[amenity] = false;
    }

    // Auto-calc carpet area from built-up and user % (only for Sale)
    builtupareaController.addListener(_updateCarpetArea);
    carpetPercentController.text = '30';
    carpetPercentController.addListener(_updateCarpetArea);

    // Defaults for agent (can be edited with toggle)
    agentNameController.text = 'Mana Illuu';
    agentPhoneController.text = '8877668869';

    // Listen to apartment address changes to update map link
    ApartmentaddressController.addListener(_updateMapLinkFromAddress);
  }

  void _updateMapLinkFromAddress() {
    final address = ApartmentaddressController.text.trim();
    if (address.isNotEmpty) {
      // Create a Google Maps search URL from the address
      final encodedAddress = Uri.encodeComponent(address);
      final mapsUrl =
          'https://www.google.com/maps/search/?api=1&query=$encodedAddress';
      mapLinkController.text = mapsUrl;
    }
  }

  void _updateCarpetArea() {
    if (propertyType != 'Sale') {
      carpetareaController.clear();
      return;
    }

    final builtUpArea = double.tryParse(builtupareaController.text) ?? 0;
    final percentRaw = double.tryParse(carpetPercentController.text) ?? 0;

    if (builtUpArea <= 0 || percentRaw <= 0) {
      carpetareaController.clear();
      return;
    }

    final percent = percentRaw.clamp(0, 100);

    // CORRECTED FORMULA: Carpet Area = Built-up Area - (Built-up Area × Carpet Percentage)
    final carpetArea = builtUpArea * (1 - (percent / 100.0));

    carpetareaController.text = carpetArea.toStringAsFixed(2);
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
        final outPath = p.join(tempDir.path,
            'comp_${DateTime.now().millisecondsSinceEpoch}_$i.jpg');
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

  void _addBuilderPhone() {
    setState(() {
      builderPhoneControllers.add(TextEditingController());
    });
  }

  void _removeBuilderPhone(int index) {
    if (builderPhoneControllers.length > 1) {
      setState(() {
        builderPhoneControllers[index].dispose();
        builderPhoneControllers.removeAt(index);
      });
    }
  }

  Future<void> _pickPropertyImages() async {
    final pickedFiles = await _picker.pickMultiImage();
    setState(() => isLoading = true);
    final compressed = await _compressAllToUnder5MB(pickedFiles);
    setState(() {
      _propertyImages = compressed;
      isLoading = false;
    });
  }

  Future<void> _takePropertyPhoto() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.camera);
    if (pickedFile != null) {
      setState(() => isLoading = true);
      final compressed = await _compressToUnder5MB(pickedFile);
      setState(() {
        _propertyImages = _propertyImages ?? [];
        _propertyImages!.add(compressed);
        isLoading = false;
      });
    }
  }

  Future<void> _pickElevatedImages() async {
    final pickedFiles = await _picker.pickMultiImage();
    setState(() => isLoading = true);
    final compressed = await _compressAllToUnder5MB(pickedFiles);
    setState(() {
      _elevatedImages = compressed;
      isLoading = false;
    });
  }

  Future<void> _takeElevatedPhoto() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.camera);
    if (pickedFile != null) {
      setState(() => isLoading = true);
      final compressed = await _compressToUnder5MB(pickedFile);
      setState(() {
        _elevatedImages = _elevatedImages ?? [];
        _elevatedImages!.add(compressed);
        isLoading = false;
      });
    }
  }

  Future<void> _pickFloorPlanImages() async {
    final pickedFiles = await _picker.pickMultiImage();
    setState(() => isLoading = true);
    final compressed = await _compressAllToUnder5MB(pickedFiles);
    setState(() {
      _floorPlanImages = compressed;
      isLoading = false;
    });
  }

  Future<void> _takeFloorPlanPhoto() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.camera);
    if (pickedFile != null) {
      setState(() => isLoading = true);
      final compressed = await _compressToUnder5MB(pickedFile);
      setState(() {
        _floorPlanImages = _floorPlanImages ?? [];
        _floorPlanImages!.add(compressed);
        isLoading = false;
      });
    }
  }

  void _removePropertyImage(int index) {
    setState(() {
      _propertyImages?.removeAt(index);
      if (_propertyImages!.isEmpty) _propertyImages = [];
    });
  }

  void _removeElevatedImage(int index) {
    setState(() {
      _elevatedImages?.removeAt(index);
      if (_elevatedImages!.isEmpty) _elevatedImages = [];
    });
  }

  void _removeFloorPlanImage(int index) {
    setState(() {
      _floorPlanImages?.removeAt(index);
      if (_floorPlanImages!.isEmpty) _floorPlanImages = [];
    });
  }

  // Enhanced location picker that fills apartment address and map link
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
          // Fill apartment address field
          ApartmentaddressController.text = fullAddress;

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

  // Enhanced location field with address auto-fill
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
                          const BorderSide(color: Color(0xFF2E7D6B), width: 2),
                    ),
                    contentPadding: const EdgeInsets.all(16),
                    hintText: 'Enter City',
                    hintStyle: TextStyle(color: Colors.grey[500]),
                    prefixIcon: const Icon(Icons.location_city,
                        color: Color(0xFF2E7D6B)),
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
                    backgroundColor: const Color(0xFF2E7D6B),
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

  // Location section for Sale with address field and location button
  Widget _buildLocationSectionForSale() {
    return _buildFormCard(
      title: 'Location & Directions',
      icon: Icons.location_on_outlined,
      children: [
        _buildFacingSection('Flat Facing', selectedFlatFacings,
            (facing, isSelected) {
          setState(() {
            if (isSelected) {
              selectedFlatFacings.add(facing);
            } else {
              selectedFlatFacings.remove(facing);
            }
          });
        }, required: true),
        const SizedBox(height: 24),
        _buildFacingSection('Building Entrance Facing', selectedBuildingFacings,
            (facing, isSelected) {
          setState(() {
            if (isSelected) {
              selectedBuildingFacings.add(facing);
            } else {
              selectedBuildingFacings.remove(facing);
            }
          });
        }, required: true),
        const SizedBox(height: 24),
        _buildFloorSection(),
        const SizedBox(height: 24),

        // LOCATION BUTTON AND APARTMENT ADDRESS FIELD
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeading('Apartment Address'),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: ApartmentaddressController,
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
                        borderSide: const BorderSide(
                            color: Color(0xFF2E7D6B), width: 2),
                      ),
                      contentPadding: const EdgeInsets.all(16),
                      hintText: 'Full apartment address will be auto-filled...',
                      hintStyle: TextStyle(color: Colors.grey[500]),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 56,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : _pickCurrentLocation,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2E7D6B),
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
                                  style: TextStyle(
                                      color: Colors.white, fontSize: 10)),
                            ],
                          ),
                  ),
                ),
              ],
            ),
          ],
        ),

        const SizedBox(height: 16),
        _buildLocationField(), // This is the city field with location button
        const SizedBox(height: 24),
        _buildNearMainRoadSection(),
        _buildRoadHitSection(),
      ],
    );
  }

  // Location section for Rental with address field and location button
  Widget _buildLocationSectionForRental() {
    return _buildFormCard(
      title: 'Location & Address',
      icon: Icons.location_on_outlined,
      children: [
        _buildFacingSection('Flat Facing', selectedFlatFacings,
            (facing, isSelected) {
          setState(() {
            if (isSelected) {
              selectedFlatFacings.add(facing);
            } else {
              selectedFlatFacings.remove(facing);
            }
          });
        }, required: true),
        const SizedBox(height: 24),
        _buildFacingSection('Building Entrance Facing', selectedBuildingFacings,
            (facing, isSelected) {
          setState(() {
            if (isSelected) {
              selectedBuildingFacings.add(facing);
            } else {
              selectedBuildingFacings.remove(facing);
            }
          });
        }, required: true),
        const SizedBox(height: 24),

        // LOCATION BUTTON AND APARTMENT ADDRESS FIELD FOR RENTAL
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeading('Apartment Address'),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: ApartmentaddressController,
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
                        borderSide: const BorderSide(
                            color: Color(0xFF2E7D6B), width: 2),
                      ),
                      contentPadding: const EdgeInsets.all(16),
                      hintText: 'Full apartment address will be auto-filled...',
                      hintStyle: TextStyle(color: Colors.grey[500]),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 56,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : _pickCurrentLocation,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2E7D6B),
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
                                  style: TextStyle(
                                      color: Colors.white, fontSize: 10)),
                            ],
                          ),
                  ),
                ),
              ],
            ),
          ],
        ),

        const SizedBox(height: 16),
        _buildLocationField(), // This is the city field with location button
        const SizedBox(height: 24),
        _buildApartmentsForRentalSection(),
        const SizedBox(height: 24),
        _buildApartmentFloorSection(),
        const SizedBox(height: 24),
        _buildTotalFloorsSection(),
      ],
    );
  }

  Future<void> _submitForm() async {
    // --- Mandatory validations ---
    String? errorMsg;

    if (selectedBHK == null) {
      errorMsg = 'BHK Configuration: please enter it';
    } else if (communityType == null) {
      errorMsg =
          'Community Type: please select Gated Community or Apartment or Individual Floor';
    } else if (propertyType == 'Sale' && verifiedProperty == null) {
      errorMsg = 'Verified Property: please select Yes or No';
    } else if (propertyType == 'Sale' && reraApproval == null) {
      errorMsg = 'RERA Approval: please select Yes or No';
    } else if (propertyType == 'Sale' &&
        reraApproval == 'Yes' &&
        reraNoController.text.trim().isEmpty) {
      errorMsg = 'RERA No: please enter it';
    } else if (ProjectnameController.text.trim().isEmpty) {
      errorMsg = 'Property Name: please enter it';
    } else if (areatextController.text.trim().isEmpty) {
      errorMsg = 'Area/Location: please enter it';
    } else if (builtupareaController.text.trim().isEmpty) {
      errorMsg = 'Built-up Area: please enter it';
    } else if (propertyType == 'Sale' &&
        pricesqfeetController.text.trim().isEmpty) {
      errorMsg = 'Price Per Sq Feet: please enter it';
    } else if (selectedFlatFacings.isEmpty) {
      errorMsg = 'Flat Facing: please enter it';
    } else if (selectedBuildingFacings.isEmpty) {
      errorMsg = 'Building Entrance Facing: please enter it';
    } else if (priority == null) {
      errorMsg = 'Priority: please select it';
    }

    if (errorMsg != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorMsg), backgroundColor: Colors.red),
      );
      return;
    }

    // Validate custom BHK when "5 BHK+" chosen
    if (selectedBHK == '5 BHK+' &&
        (customBHKController.text.isEmpty ||
            int.tryParse(customBHKController.text) == null ||
            int.parse(customBHKController.text) <= 5)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Custom BHK: please enter it (greater than 5)'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      isLoading = true;
    });

    if (propertyType == 'Rental') {
      propertyCondition = 'Rental';
    }

    final bhkToSubmit = selectedBHK == '5 BHK+'
        ? '${customBHKController.text} BHK'
        : selectedBHK;

    final floorToSubmit =
        selectedFloor == '20+' && customFloorController.text.isNotEmpty
            ? '${customFloorController.text}+'
            : (selectedFloor ?? '');

    final Map<String, String> fields = {
      'property_type': 'apartments',
      'listing_type': propertyType.toLowerCase(),
      'bhk': bhkToSubmit?.toString() ?? '',
      'furnishing': propertyFurnishing?.toString() ?? '',
      'condition': propertyCondition?.toString() ?? '',
      'property_status': selectedPropertyStatus?.toString() ?? '',
      'resale_age': selectedResaleAge?.toString() ?? '',
      'completion_duration': selectedCompletionDuration?.toString() ?? '',
      'near_main_road': nearMainRoad == 'No' ? kmsAwayController.text : '',
      'road_hit': roadHit ?? '',
      'car_parking': carParking == 'Yes' ? (carParkingCount ?? '') : 'No',
      'property_in_loan':
          propertyInLoan == 'Yes' ? (propertyInLoan ?? '') : 'No',
      'lift_available': liftAvailable?.toString() ?? '',
      'square_feet': sqFeetController.text,
      'project_name': ProjectnameController.text,
      'apartment_address': ApartmentaddressController.text,
      'uds': udsController.text,
      'area': areatextController.text,
      'city': cityController.text,
      'mapLink': mapLinkController
          .text, // This will now contain the address-based map link
      'videoLink': uploadLinkController.text,
      'remarks': propertyType == 'Sale'
          ? remarksController.text
          : rentalDescriptionController.text,
      'builder_name': builderNameController.text,
      'builder_phones': builderPhoneControllers
          .map((controller) => controller.text)
          .where((phone) => phone.isNotEmpty)
          .join(','),
      'supervisor_name': supervisorNameController.text,
      'supervisor_phone': supervisorPhoneController.text,
      'total_flats': totalFlatsController.text,
      'carpet_area': carpetareaController.text,
      'builtup_area': builtupareaController.text,
      'total_no_of_floors': totalnooffloorsController.text,
      'floors_available': floorsavailableController.text,
      'total_flats_available': totalflatsavailableController.text,
      'agent_name': agentNameController.text,
      'agent_phone': agentPhoneController.text,
      'bank_name': bankNameController.text,
      'loan_amount': loanAmountController.text,
      'flatFacing': selectedFlatFacings.join(', '),
      'building_entrance_facing': selectedBuildingFacings.join(', '),
      'floor': floorToSubmit,
      'muncipal_water': municipalWater ?? '',
      'amenities': selectedAmenities.keys
          .where((key) => selectedAmenities[key] == true)
          .join(', '),
      'status': 'Active',
      'created_at': DateTime.now().toString(),
      'owner_name': ownerNameController.text,
      'owner_phone': ownerPhoneController.text,
      'apartments_for_rental': apartmentsForRental ?? '',
      'apartment_floor': apartmentFloor ?? '',
      'total_floors': totalFloors ?? '',

      // Community (both Sale & Rental)
      'community_type': communityType ?? '',

      // Priority (required)
      'priority': priority ?? '',
    };

    // ===== IMPORTANT: Satisfy backend for Rental =====
    // Send verified_property and rera_approval as 'No' for Rental
    if (propertyType == 'Sale') {
      fields['verified_property'] = verifiedProperty ?? 'No';
      fields['rera_approval'] = reraApproval ?? 'No';
      fields['rera_no'] = reraApproval == 'Yes' ? reraNoController.text : '';
    } else {
      fields['verified_property'] = 'No';
      fields['rera_approval'] = 'No';
      // Do NOT set rera_no for rental
    }

    if (propertyType == 'Sale') {
      fields['price_sq_feet'] = pricesqfeetController.text;
      fields['price_for_flat'] = price_for_flatController.text;

      if (includeGstCharges) fields['gst_charges'] = gstChargesController.text;
      if (includeLabourenceCharges) {
        fields['labourence_charges'] = labourenceChargesController.text;
      }
      if (includeRegistrationFee) {
        fields['registration_fee'] = registrationFeeController.text;
      }
      if (includeCarpusFund) fields['carpus_fund'] = carpusFundController.text;
      if (includeMaintenanceCharges) {
        fields['maintenance_charges'] = maintenanceChargesController.text;
      }
    } else {
      fields['price_for_flat'] = price_for_flatController.text;
      fields['security_deposit'] = securityDepositController.text;
    }

    // Strip empty-string fields to avoid ENUM/NOT NULL "data truncated" warnings
    fields.removeWhere((k, v) => v.trim().isEmpty);

    final uri = Uri.parse('https://manailluu.com/api/submit_property.php');
    final request = http.MultipartRequest('POST', uri)..fields.addAll(fields);

    if (_propertyImages != null && _propertyImages!.isNotEmpty) {
      for (var image in _propertyImages!) {
        request.files.add(
          await http.MultipartFile.fromPath('property_images[]', image.path),
        );
      }
    }

    if (_elevatedImages != null && _elevatedImages!.isNotEmpty) {
      for (var image in _elevatedImages!) {
        request.files.add(
          await http.MultipartFile.fromPath('elevated_images[]', image.path),
        );
      }
    }

    if (_floorPlanImages != null && _floorPlanImages!.isNotEmpty) {
      for (var image in _floorPlanImages!) {
        request.files.add(
          await http.MultipartFile.fromPath('floor_plan_images[]', image.path),
        );
      }
    }

    try {
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        if (body['status'] == 'success') {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Property details submitted successfully'),
              backgroundColor: Colors.green,
            ),
          );

          _formKey.currentState!.reset();
          setState(() {
            propertyType = 'Sale';
            selectedBHK = null;
            customBHKController.clear();
            propertyFurnishing = null;
            propertyCondition = null;
            selectedPropertyStatus = null;
            selectedResaleAge = null;
            selectedCompletionDuration = null;
            nearMainRoad = null;
            propertyInLoan = null;
            liftAvailable = null;
            selectedFlatFacings = <String>{};
            selectedBuildingFacings = <String>{};
            selectedFloor = null;
            customFloorController.clear();
            carParking = null;
            carParkingCount = null;
            municipalWater = null;
            apartmentsForRental = null;
            apartmentFloor = null;
            totalFloors = null;

            communityType = null;

            // Sale-only fields
            verifiedProperty = null;
            reraApproval = null;
            reraNoController.clear();

            priority = null;

            includeGstCharges = false;
            includeLabourenceCharges = false;
            includeRegistrationFee = false;
            includeCarpusFund = false;
            includeMaintenanceCharges = false;
            gstChargesController.clear();
            labourenceChargesController.clear();
            registrationFeeController.clear();
            carpusFundController.clear();
            maintenanceChargesController.clear();

            selectedAmenities.updateAll((key, value) => false);
            pricesqfeetController.clear();
            price_for_flatController.clear();
            securityDepositController.clear();
            totalnooffloorsController.clear();
            floorsavailableController.clear();
            totalflatsavailableController.clear();
            sqFeetController.clear();
            udsController.clear();
            areatextController.clear();
            mapLinkController.clear();
            uploadLinkController.clear();
            remarksController.clear();
            rentalDescriptionController.clear();
            builderNameController.clear();
            supervisorNameController.clear();
            supervisorPhoneController.clear();
            totalFlatsController.clear();
            bankNameController.clear();
            loanAmountController.clear();
            ownerNameController.clear();
            ownerPhoneController.clear();
            carpetareaController.clear();
            builtupareaController.clear();

            // Reset agent defaults and lock again
            agentEditable = false;
            agentNameController.text = 'Mana Illuu';
            agentPhoneController.text = '8877668869';

            // Keep default 30% for next entry
            carpetPercentController.text = '30';

            for (var controller in builderPhoneControllers) {
              controller.dispose();
            }
            builderPhoneControllers = [TextEditingController()];
            _propertyImages = [];
            _elevatedImages = [];
            _floorPlanImages = [];
          });

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const DashboardScreen()),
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
      } else {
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

  void calculatePriceOfsqfeet() {
    double builtUpArea = double.tryParse(builtupareaController.text) ?? 0;
    double priceForFlat = double.tryParse(price_for_flatController.text) ?? 0;
    if (builtUpArea > 0 && priceForFlat > 0) {
      double pricePerSqFeet = priceForFlat / builtUpArea;
      pricesqfeetController.text = pricePerSqFeet.toStringAsFixed(2);
    }
  }

  void calculatePrice_Of_Flat() {
    double builtUpArea = double.tryParse(builtupareaController.text) ?? 0;
    double pricePerSqFeet = double.tryParse(pricesqfeetController.text) ?? 0;
    if (builtUpArea > 0 && pricePerSqFeet > 0) {
      double totalPrice = builtUpArea * pricePerSqFeet;
      price_for_flatController.text = totalPrice.toStringAsFixed(2);
    }
  }

  String _getSelectedAmenitiesText() {
    final selectedCount = _getSelectedAmenitiesCount();
    if (selectedCount == 0) {
      return 'Select amenities';
    } else if (selectedCount == 1) {
      final selectedAmenity =
          selectedAmenities.entries.firstWhere((entry) => entry.value).key;
      return selectedAmenity;
    } else {
      return '$selectedCount amenities selected';
    }
  }

  int _getSelectedAmenitiesCount() {
    return selectedAmenities.values.where((value) => value).length;
  }

  List<String> get _selectedAmenitiesList => selectedAmenities.entries
      .where((e) => e.value)
      .map((e) => e.key)
      .toList();

  Widget _amenityChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(50),
        border: Border.all(color: Colors.grey[300]!),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          )
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_circle, size: 16, color: Color(0xFF2E7D6B)),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF374151),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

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

  // Generic dropdown builder (rounded pill style)
  Widget _buildDropdownField({
    required String label,
    required List<String> options,
    required String? value,
    required ValueChanged<String?> onChanged,
    bool requiredField = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _labelWithStar(label, required: requiredField),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue: value,
            icon: const Icon(Icons.keyboard_arrow_down),
            isExpanded: true,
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
                    const BorderSide(color: Color(0xFF2E7D6B), width: 2),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            ),
            items: options
                .map((e) => DropdownMenuItem<String>(
                      value: e,
                      child: Text(e),
                    ))
                .toList(),
            onChanged: onChanged,
            validator: (v) {
              if (requiredField && (v == null || v.isEmpty)) {
                return 'Please select $label';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  // Priority dropdown (required, with red star already via requiredField: true)
  Widget _buildPriorityDropdown() {
    return _buildDropdownField(
      label: 'Priority',
      options: const ['High Priority', 'Medium Priority', 'Low Priority'],
      value: priority,
      onChanged: (v) => setState(() => priority = v),
      requiredField: true,
    );
  }

  Widget _buildPropertyTypeToggle() {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            offset: const Offset(0, 2),
            blurRadius: 10,
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2E7D6B).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(50),
                  ),
                  child: const Icon(
                    Icons.toggle_on_outlined,
                    color: Color(0xFF2E7D6B),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Property Type',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1A1A1A),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(50),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          propertyType = 'Sale';
                          _updateCarpetArea();
                        });
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          color: propertyType == 'Sale'
                              ? const Color(0xFF2E7D6B)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(50),
                          boxShadow: propertyType == 'Sale'
                              ? [
                                  BoxShadow(
                                    color: const Color(0xFF2E7D6B)
                                        .withOpacity(0.3),
                                    offset: const Offset(0, 2),
                                    blurRadius: 4,
                                  ),
                                ]
                              : null,
                        ),
                        child: Text(
                          'Sale',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: propertyType == 'Sale'
                                ? Colors.white
                                : const Color(0xFF374151),
                            fontWeight: propertyType == 'Sale'
                                ? FontWeight.w600
                                : FontWeight.w500,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          propertyType = 'Rental';
                          // Clear sale-only fields when switching to rental
                          verifiedProperty = null;
                          reraApproval = null;
                          reraNoController.clear();
                          carpetareaController.clear();
                        });
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          color: propertyType == 'Rental'
                              ? const Color(0xFF2E7D6B)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(50),
                          boxShadow: propertyType == 'Rental'
                              ? [
                                  BoxShadow(
                                    color: const Color(0xFF2E7D6B)
                                        .withOpacity(0.3),
                                    offset: const Offset(0, 2),
                                    blurRadius: 4,
                                  ),
                                ]
                              : null,
                        ),
                        child: Text(
                          'Rental',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: propertyType == 'Rental'
                                ? Colors.white
                                : const Color(0xFF374151),
                            fontWeight: propertyType == 'Rental'
                                ? FontWeight.w600
                                : FontWeight.w500,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- BUILD ----------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Apartment Details',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF2E7D6B),
        elevation: 0,
        centerTitle: true,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildPropertyTypeToggle(),
              _buildFormCard(
                title: 'Basic Details',
                icon: Icons.home_outlined,
                children: [
                  _buildBHKSection(),
                  const SizedBox(height: 24),
                  _buildFurnishingSection(),
                  const SizedBox(height: 24),
                  _buildCommunityTypeSection(),
                  const SizedBox(height: 24),

                  // SHOW Verified/RERA ONLY FOR SALE (UI)
                  if (propertyType == 'Sale') ...[
                    _buildVerifiedPropertySection(),
                    const SizedBox(height: 24),
                    _buildReraApprovalSection(),
                    const SizedBox(height: 24),
                  ],

                  _buildPriorityDropdown(),
                  if (propertyType == 'Sale') ...[
                    const SizedBox(height: 24),
                    _buildPropertyConditionSection(),
                    const SizedBox(height: 24),
                    _buildPropertyStatusSection(),
                  ],
                ],
              ),
              const SizedBox(height: 20),
              _buildFormCard(
                title: 'Property Information',
                icon: Icons.info_outline,
                children: [
                  _buildTextField(
                    'Property Name',
                    ProjectnameController,
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Property Name: please enter it'
                        : null,
                    requiredField: true,
                  ),
                  _buildAreaSection(),
                  _buildTextField(
                    'Built-up Area (sq feet)',
                    builtupareaController,
                    inputType: TextInputType.number,
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Built-up Area: please enter it'
                        : null,
                    requiredField: true,
                  ),
                  if (propertyType == 'Sale') ...[
                    _buildTextField(
                      'Carpet % of Built-up',
                      carpetPercentController,
                      inputType: TextInputType.number,
                      validator: (v) {
                        if (propertyType == 'Sale') {
                          if (v == null || v.trim().isEmpty) {
                            return 'Please enter a percentage';
                          }
                          final n = double.tryParse(v);
                          if (n == null) return 'Enter a valid number';
                          if (n <= 0 || n > 100) {
                            return 'Enter a value between 1 and 100';
                          }
                        }
                        return null;
                      },
                      requiredField: true,
                    ),
                    _buildTextField(
                      'Carpet Area (sq feet)',
                      carpetareaController,
                      inputType: TextInputType.number,
                      readOnly: true,
                    ),
                    _buildTextField('UDS', udsController,
                        inputType: TextInputType.number),
                  ],
                ],
              ),
              const SizedBox(height: 20),
              if (propertyType == 'Sale') ...[
                _buildFormCard(
                  title: 'Pricing Details',
                  icon: Icons.attach_money,
                  children: [
                    _buildTextField(
                      'Price Per Sq Feet',
                      pricesqfeetController,
                      inputType: TextInputType.number,
                      validator: (v) => (propertyType == 'Sale' &&
                              (v == null || v.trim().isEmpty))
                          ? 'Price Per Sq Feet: please enter it'
                          : null,
                      requiredField: propertyType == 'Sale',
                    ),
                    _buildTextField('Total Price', price_for_flatController,
                        inputType: TextInputType.number),
                    const SizedBox(height: 24),
                    _buildOtherChargesSection(),
                  ],
                ),
                const SizedBox(height: 20),
                _buildLocationSectionForSale(), // UPDATED: Use the new location section
                const SizedBox(height: 20),
                _buildFormCard(
                  title: 'Media Upload',
                  icon: Icons.camera_alt_outlined,
                  children: [
                    _buildPhotoUploadSection(),
                  ],
                ),
                const SizedBox(height: 20),
                _buildFormCard(
                  title: 'Additional Features',
                  icon: Icons.star_outline,
                  children: [
                    _buildCarParkingSection(),
                    _buildLiftSection(),
                    _buildMunicipalWaterSection(),
                    _buildAmenitiesSection(),
                  ],
                ),
                const SizedBox(height: 20),
                _buildFormCard(
                  title: 'Building Information',
                  icon: Icons.business_outlined,
                  children: [
                    _buildTextField(
                        'Total Flats in Apartment', totalFlatsController,
                        inputType: TextInputType.number),
                    _buildTextField('Total Flats Available for Sale',
                        totalflatsavailableController,
                        inputType: TextInputType.number),
                    _buildTextField(
                        'Total Number of Floors', totalnooffloorsController,
                        inputType: TextInputType.number),
                    _buildTextField(
                        'Floors Available for Sale', floorsavailableController,
                        inputType: TextInputType.number),
                  ],
                ),
                const SizedBox(height: 20),
                _buildFormCard(
                  title: 'Contact Details',
                  icon: Icons.contacts_outlined,
                  children: [
                    _buildBuilderSection(),
                    _buildSupervisorSection(),
                    _buildAgentSection(),
                    _buildOwnerSection(),
                  ],
                ),
                const SizedBox(height: 20),
                _buildFormCard(
                  title: 'Financial Details',
                  icon: Icons.account_balance_outlined,
                  children: [
                    _buildLoanSection(),
                  ],
                ),
                const SizedBox(height: 20),
                _buildFormCard(
                  title: 'Additional Information',
                  icon: Icons.note_outlined,
                  children: [
                    _buildSquareTextField(
                        'Property Description (Optional)', remarksController,
                        maxLines: 4),
                  ],
                ),
              ] else ...[
                _buildLocationSectionForRental(), // UPDATED: Use the new location section
                const SizedBox(height: 20),
                _buildFormCard(
                  title: 'Parking & Rental Details',
                  icon: Icons.local_parking_outlined,
                  children: [
                    _buildCarParkingSection(),
                    _buildLiftSection(),
                    const SizedBox(height: 24),
                    _buildTextField('Monthly Rent', price_for_flatController,
                        inputType: TextInputType.number),
                    _buildTextField(
                        'Advance/Security Deposit', securityDepositController,
                        inputType: TextInputType.number),
                  ],
                ),
                const SizedBox(height: 20),
                _buildFormCard(
                  title: 'Property Photos',
                  icon: Icons.camera_alt_outlined,
                  children: [
                    _buildPhotoUploadSection(),
                  ],
                ),
                const SizedBox(height: 20),
                _buildFormCard(
                  title: 'Additional Information',
                  icon: Icons.note_outlined,
                  children: [
                    _buildSquareTextField('Rental Description (Optional)',
                        rentalDescriptionController,
                        maxLines: 4),
                  ],
                ),
                const SizedBox(height: 20),
                _buildFormCard(
                  title: 'Contact Details',
                  icon: Icons.contacts_outlined,
                  children: [
                    _buildBuilderSection(),
                    _buildSupervisorSection(),
                    _buildAgentSection(),
                    _buildOwnerSection(),
                  ],
                ),
              ],
              const SizedBox(height: 40),
              Center(
                child: Container(
                  width: double.infinity,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF2E7D6B), Color(0xFF3A9B8A)],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF2E7D6B).withOpacity(0.3),
                        offset: const Offset(0, 4),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed: isLoading ? null : _submitForm,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: isLoading
                        ? const SizedBox(
                            height: 24,
                            width: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : const Text(
                            'Submit Property Details',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFormCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            offset: const Offset(0, 2),
            blurRadius: 10,
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2E7D6B).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(50),
                  ),
                  child: Icon(
                    icon,
                    color: const Color(0xFF2E7D6B),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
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
            const SizedBox(height: 20),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeading(String title, {bool required = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: RichText(
        text: TextSpan(
          text: title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF2E7D6B),
          ),
          children: required
              ? const [
                  TextSpan(text: ' *', style: TextStyle(color: Colors.red)),
                ]
              : const [],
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
    bool readOnly = false,
    bool enabled = true,
    bool requiredField = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _labelWithStar(label, required: requiredField),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller,
            keyboardType: inputType,
            maxLines: maxLines ?? 1,
            maxLength: maxLength,
            readOnly: readOnly,
            enabled: enabled,
            decoration: InputDecoration(
              filled: true,
              fillColor: enabled ? Colors.grey[50] : Colors.grey[200],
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
                    const BorderSide(color: Color(0xFF2E7D6B), width: 2),
              ),
              disabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(50),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              contentPadding: const EdgeInsets.all(16),
              hintText: readOnly || !enabled ? '' : 'Enter $label',
              hintStyle: TextStyle(color: Colors.grey[500]),
              prefixIcon: label == 'Owner Phone' ||
                      label == 'Supervisor Phone' ||
                      label == 'Agent Phone'
                  ? const Icon(Icons.phone, color: Color(0xFF2E7D6B))
                  : null,
            ),
            validator: validator ??
                (requiredField
                    ? (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter $label';
                        }
                        if (label.contains('Phone') &&
                            !RegExp(r'^\+?\d{10,15}$').hasMatch(value)) {
                          return 'Please enter a valid phone number';
                        }
                        return null;
                      }
                    : null),
            onChanged: (text) {
              if (propertyType == 'Sale' &&
                  (label == 'Built-up Area (sq feet)' ||
                      label == 'Carpet % of Built-up')) {
                _updateCarpetArea();
              } else if (propertyType == 'Sale' &&
                  (label == 'Built-up Area (sq feet)' ||
                      label == 'Price Per Sq Feet')) {
                calculatePrice_Of_Flat();
              } else if (propertyType == 'Sale' && label == 'Total Price') {
                calculatePriceOfsqfeet();
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSquareTextField(
    String label,
    TextEditingController controller, {
    TextInputType inputType = TextInputType.text,
    int? maxLines,
    int? maxLength,
    String? Function(String?)? validator,
    bool requiredField = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _labelWithStar(label, required: requiredField),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller,
            keyboardType: inputType,
            maxLines: maxLines ?? 1,
            maxLength: maxLength,
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.grey[50],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide:
                    const BorderSide(color: Color(0xFF2E7D6B), width: 2),
              ),
              contentPadding: const EdgeInsets.all(16),
              hintText: 'Enter $label',
              hintStyle: TextStyle(color: Colors.grey[500]),
            ),
            validator: validator,
          ),
        ],
      ),
    );
  }

  Widget _buildTabOption(String option, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF2E7D6B) : Colors.transparent,
          borderRadius: BorderRadius.circular(50),
          border: Border.all(
            color: isSelected ? const Color(0xFF2E7D6B) : Colors.grey[300]!,
            width: 1.5,
          ),
        ),
        child: Text(
          option,
          style: TextStyle(
            color: isSelected ? Colors.white : const Color(0xFF374151),
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildMultiSelectTabOption(
      String option, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF2E7D6B) : Colors.transparent,
          borderRadius: BorderRadius.circular(50),
          border: Border.all(
            color: isSelected ? const Color(0xFF2E7D6B) : Colors.grey[300]!,
            width: 1.5,
          ),
        ),
        child: Text(
          option,
          style: TextStyle(
            color: isSelected ? Colors.white : const Color(0xFF374151),
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildBHKSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeading('BHK Configuration', required: true),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: bhkOptions.map((bhk) {
            final isSelected = selectedBHK == bhk;
            return _buildTabOption(
              bhk,
              isSelected,
              () {
                setState(() {
                  selectedBHK = isSelected ? null : bhk;
                  if (bhk != '5 BHK+') {
                    customBHKController.clear();
                  }
                });
              },
            );
          }).toList(),
        ),
        if (selectedBHK == '5 BHK+') ...[
          const SizedBox(height: 16),
          _buildTextField(
            'Custom BHK (e.g., 6, 7)',
            customBHKController,
            inputType: TextInputType.number,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Custom BHK: please enter it';
              }
              final numValue = int.tryParse(value);
              if (numValue == null || numValue <= 5) {
                return 'Please enter a number greater than 5';
              }
              return null;
            },
            requiredField: true,
          ),
        ],
      ],
    );
  }

  Widget _buildCommunityTypeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeading('Community Type', required: true),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: ['Gated Community', 'Apartment', 'Individual Floor']
              .map((option) {
            final isSelected = communityType == option;
            return _buildTabOption(
              option,
              isSelected,
              () {
                setState(() {
                  communityType = isSelected ? null : option;
                });
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildVerifiedPropertySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeading('Verified Property', required: true),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: ['Yes', 'No'].map((option) {
            final isSelected = verifiedProperty == option;
            return _buildTabOption(
              option,
              isSelected,
              () {
                setState(() {
                  verifiedProperty = isSelected ? null : option;
                });
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildReraApprovalSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeading('RERA Approval', required: true),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: ['Yes', 'No'].map((option) {
            final isSelected = reraApproval == option;
            return _buildTabOption(
              option,
              isSelected,
              () {
                setState(() {
                  reraApproval = isSelected ? null : option;
                  if (reraApproval == 'No') {
                    reraNoController.clear();
                  }
                });
              },
            );
          }).toList(),
        ),
        if (reraApproval == 'Yes') ...[
          const SizedBox(height: 16),
          _buildTextField(
            'RERA No',
            reraNoController,
            requiredField: true,
            validator: (v) {
              if (reraApproval == 'Yes') {
                if (v == null || v.trim().isEmpty) {
                  return 'RERA No: please enter it';
                }
              }
              return null;
            },
          ),
        ],
      ],
    );
  }

  Widget _buildFurnishingSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeading('Furnishing'),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: ['Full Finished', 'Semi Finished'].map((option) {
            final isSelected = propertyFurnishing == option;
            return _buildTabOption(
              option,
              isSelected,
              () {
                setState(() {
                  propertyFurnishing = isSelected ? null : option;
                });
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildPropertyConditionSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeading('Property Condition'),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: ['New', 'Resale'].map((condition) {
            final isSelected = propertyCondition == condition;
            return _buildTabOption(
              condition,
              isSelected,
              () {
                setState(() {
                  propertyCondition = isSelected ? null : condition;
                });
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
        if (propertyCondition == 'Resale') ..._buildResaleAgeSection(),
      ],
    );
  }

  Widget _buildPropertyStatusSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeading('Property Status'),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: ['Ready To Move', 'Under Construction', 'Prelaunch']
              .map((status) {
            final isSelected = selectedPropertyStatus == status;
            return _buildTabOption(
              status,
              isSelected,
              () {
                setState(() {
                  selectedPropertyStatus = isSelected ? null : status;
                });
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
        if (selectedPropertyStatus == 'Under Construction')
          ..._buildCompletionDurationSection(),
      ],
    );
  }

  List<Widget> _buildResaleAgeSection() {
    return [
      _buildSectionHeading('Resale Age'),
      Wrap(
        spacing: 12,
        runSpacing: 12,
        children: resaleAges.map((age) {
          final isSelected = selectedResaleAge == age;
          return _buildTabOption(
            age,
            isSelected,
            () {
              setState(() {
                selectedResaleAge = isSelected ? null : age;
              });
            },
          );
        }).toList(),
      ),
    ];
  }

  List<Widget> _buildCompletionDurationSection() {
    return [
      _buildSectionHeading('Completion Duration'),
      Wrap(
        spacing: 12,
        runSpacing: 12,
        children: completionDurations.map((duration) {
          final isSelected = selectedCompletionDuration == duration;
          return _buildTabOption(
            duration,
            isSelected,
            () {
              setState(() {
                selectedCompletionDuration = isSelected ? null : duration;
              });
            },
          );
        }).toList(),
      ),
    ];
  }

  Widget _buildAreaSection() {
    return _buildTextField(
      'Area/Location',
      areatextController,
      validator: (v) => (v == null || v.trim().isEmpty)
          ? 'Area/Location: please enter it'
          : null,
      requiredField: true,
    );
  }

  Widget _buildApartmentsForRentalSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeading('Apartments for Rental'),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: apartmentsForRentalOptions.map((option) {
            final isSelected = apartmentsForRental == option;
            return _buildTabOption(
              option,
              isSelected,
              () {
                setState(() {
                  apartmentsForRental = isSelected ? null : option;
                });
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildApartmentFloorSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeading('Apartment Floor'),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: rentalFloorOptions.map((floor) {
            final isSelected = apartmentFloor == floor;
            return _buildTabOption(
              floor,
              isSelected,
              () {
                setState(() {
                  apartmentFloor = isSelected ? null : floor;
                });
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildTotalFloorsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeading('Total Floors'),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: totalFloorsOptions.map((floor) {
            final isSelected = totalFloors == floor;
            return _buildTabOption(
              floor,
              isSelected,
              () {
                setState(() {
                  totalFloors = isSelected ? null : floor;
                });
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildFacingSection(
    String title,
    Set<String> selectedFacings,
    Function(String, bool) onChanged, {
    bool required = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeading(title, required: required),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: facingOptions.map((facing) {
            final isSelected = selectedFacings.contains(facing);
            return _buildMultiSelectTabOption(
              facing,
              isSelected,
              () {
                onChanged(facing, !isSelected);
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildFloorSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeading('Floor Range'),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: floorOptions.map((floor) {
            final isSelected = selectedFloor == floor;
            return _buildTabOption(
              floor,
              isSelected,
              () {
                setState(() {
                  selectedFloor = isSelected ? null : floor;
                  if (floor != '20+') {
                    customFloorController.clear();
                  }
                });
              },
            );
          }).toList(),
        ),
        if (selectedFloor == '20+') ...[
          const SizedBox(height: 16),
          _buildTextField(
            'Custom Floor (e.g., 21, 25)',
            customFloorController,
            inputType: TextInputType.number,
            validator: (value) {
              if (value == null || value.isEmpty) return null; // optional
              final n = int.tryParse(value);
              if (n == null || n <= 20) {
                return 'Please enter a number greater than 20';
              }
              return null;
            },
          ),
        ],
      ],
    );
  }

  Widget _buildNearMainRoadSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeading('Near Main Road'),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: ['Yes', 'No'].map((option) {
            final isSelected = nearMainRoad == option;
            return _buildTabOption(
              option,
              isSelected,
              () {
                setState(() {
                  nearMainRoad = isSelected ? null : option;
                });
              },
            );
          }).toList(),
        ),
        if (nearMainRoad == 'No') ...[
          const SizedBox(height: 16),
          _buildTextField(
            'Distance from Main Road (km)',
            kmsAwayController,
            inputType: TextInputType.number,
          ),
        ],
      ],
    );
  }

  Widget _buildRoadHitSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeading('Road Hit'),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: ['Yes', 'No'].map((option) {
            final isSelected = roadHit == option;
            return _buildTabOption(
              option,
              isSelected,
              () {
                setState(() {
                  roadHit = isSelected ? null : option;
                });
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildOtherChargesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeading('Other Charges'),
        _buildChargeField(
          label: 'Gst charges ( Extra )',
          isChecked: includeGstCharges,
          onChanged: (v) => setState(() => includeGstCharges = v),
          controller: gstChargesController,
          hint: 'Enter GST amount',
        ),
        _buildChargeField(
          label: 'Labour Cess charges',
          isChecked: includeLabourenceCharges,
          onChanged: (v) => setState(() => includeLabourenceCharges = v),
          controller: labourenceChargesController,
          hint: 'Enter labour/service charges',
        ),
        _buildChargeField(
          label: 'Registration Fee',
          isChecked: includeRegistrationFee,
          onChanged: (v) => setState(() => includeRegistrationFee = v),
          controller: registrationFeeController,
          hint: 'Enter registration fee',
        ),
        _buildChargeField(
          label: 'Corpus Fund',
          isChecked: includeCarpusFund,
          onChanged: (v) => setState(() => includeCarpusFund = v),
          controller: carpusFundController,
          hint: 'Enter corpus fund',
        ),
        _buildChargeField(
          label: 'Maintenance Charges',
          isChecked: includeMaintenanceCharges,
          onChanged: (v) => setState(() => includeMaintenanceCharges = v),
          controller: maintenanceChargesController,
          hint: 'Enter maintenance charges',
        ),
      ],
    );
  }

  Widget _buildChargeField({
    required String label,
    required bool isChecked,
    required ValueChanged<bool> onChanged,
    required TextEditingController controller,
    String? hint,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        children: [
          Row(
            children: [
              Switch(
                value: isChecked,
                activeThumbColor: const Color(0xFF2E7D6B),
                onChanged: onChanged,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF374151),
                  ),
                ),
              ),
            ],
          ),
          if (isChecked)
            _buildTextField(
              hint ?? label,
              controller,
              inputType: TextInputType.number,
            ),
        ],
      ),
    );
  }

  Widget _buildCarParkingSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeading('Car Parking'),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: ['Yes', 'No'].map((option) {
            final selected = carParking == option;
            return _buildTabOption(option, selected, () {
              setState(() {
                carParking = selected ? null : option;
                if (option == 'No') {
                  carParkingCount = null;
                }
              });
            });
          }).toList(),
        ),
        if (carParking == 'Yes') ...[
          const SizedBox(height: 16),
          _buildSectionHeading('Number of Parkings'),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: ['1', '2', '3+'].map((count) {
              final selected = carParkingCount == count;
              return _buildTabOption(count, selected, () {
                setState(() => carParkingCount = selected ? null : count);
              });
            }).toList(),
          ),
        ],
      ],
    );
  }

  Widget _buildLiftSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeading('Lift / Elevator'),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: ['Yes', 'No'].map((option) {
            final selected = liftAvailable == option;
            return _buildTabOption(option, selected, () {
              setState(() => liftAvailable = selected ? null : option);
            });
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildMunicipalWaterSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeading('Municipal Water'),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: ['Yes', 'No'].map((option) {
            final selected = municipalWater == option;
            return _buildTabOption(option, selected, () {
              setState(() => municipalWater = selected ? null : option);
            });
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildAmenitiesSection() {
    final selectedList = _selectedAmenitiesList;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeading('Amenities'),
        GestureDetector(
          onTap: _openAmenitiesPicker,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(50),
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: Row(
              children: [
                const Icon(Icons.checklist, color: Color(0xFF2E7D6B)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _getSelectedAmenitiesText(),
                    style: const TextStyle(
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF374151),
                    ),
                  ),
                ),
                const Icon(Icons.keyboard_arrow_down),
              ],
            ),
          ),
        ),
        if (selectedList.isNotEmpty) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: selectedList.map(_amenityChip).toList(),
          ),
        ],
      ],
    );
  }

  void _openAmenitiesPicker() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.75,
          minChildSize: 0.5,
          maxChildSize: 0.9,
          builder: (context, scrollController) {
            return StatefulBuilder(
              builder: (context, modalSetState) {
                return Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Column(
                    children: [
                      Container(
                        width: 40,
                        height: 5,
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(2.5),
                        ),
                      ),
                      const Text(
                        'Select Amenities',
                        style: TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 16),
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: ListView.builder(
                          controller: scrollController,
                          itemCount: amenities.length,
                          itemBuilder: (_, i) {
                            final item = amenities[i];
                            final checked = selectedAmenities[item] ?? false;

                            return CheckboxListTile(
                              value: checked,
                              activeColor: const Color(0xFF2E7D6B),
                              title: Text(item),
                              onChanged: (v) {
                                modalSetState(() {
                                  selectedAmenities[item] = v ?? false;
                                });
                                setState(() {});
                              },
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2E7D6B),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Done',
                              style: TextStyle(color: Colors.white)),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildBuilderSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeading('Builder / Promoter'),
        _buildTextField('Builder Name', builderNameController),
        const SizedBox(height: 8),
        ...List.generate(builderPhoneControllers.length, (index) {
          return Row(
            children: [
              Expanded(
                child: _buildTextField(
                  'Builder Phone ${index + 1}',
                  builderPhoneControllers[index],
                  inputType: TextInputType.phone,
                ),
              ),
              const SizedBox(width: 8),
              if (index == builderPhoneControllers.length - 1)
                IconButton(
                  icon: const Icon(Icons.add_circle_outline,
                      color: Color(0xFF2E7D6B)),
                  onPressed: _addBuilderPhone,
                ),
              if (builderPhoneControllers.length > 1)
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline,
                      color: Colors.red),
                  onPressed: () => _removeBuilderPhone(index),
                ),
            ],
          );
        }),
      ],
    );
  }

  Widget _buildSupervisorSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeading('Site Supervisor'),
        _buildTextField('Supervisor Name', supervisorNameController),
        _buildTextField('Supervisor Phone', supervisorPhoneController,
            inputType: TextInputType.phone),
      ],
    );
  }

  Widget _buildAgentSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _buildSectionHeading('Agent'),
            const Spacer(),
            Row(
              children: [
                const Text('Edit',
                    style: TextStyle(
                        color: Color(0xFF374151), fontWeight: FontWeight.w500)),
                Switch(
                  value: agentEditable,
                  activeThumbColor: const Color(0xFF2E7D6B),
                  onChanged: (v) => setState(() => agentEditable = v),
                ),
              ],
            )
          ],
        ),
        _buildTextField('Agent Name', agentNameController,
            enabled: agentEditable),
        _buildTextField(
          'Agent Phone',
          agentPhoneController,
          inputType: TextInputType.phone,
          enabled: agentEditable,
        ),
      ],
    );
  }

  Widget _buildOwnerSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeading(
            'Owner / Point of Contact'), // No required parameter
        _buildTextField(
          'Owner Name',
          ownerNameController,
          requiredField: false, // Made optional
        ),
        _buildTextField(
          'Owner Phone',
          ownerPhoneController,
          inputType: TextInputType.phone,
          requiredField: false, // Made optional
        ),
      ],
    );
  }

  Widget _buildLoanSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeading('Property in Loan'),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: ['Yes', 'No'].map((option) {
            final selected = propertyInLoan == option;
            return _buildTabOption(option, selected, () {
              setState(() {
                propertyInLoan = selected ? null : option;
                if (option == 'No') {
                  bankNameController.clear();
                  loanAmountController.clear();
                }
              });
            });
          }).toList(),
        ),
        if (propertyInLoan == 'Yes') ...[
          const SizedBox(height: 16),
          _buildTextField('Bank Name', bankNameController),
          _buildTextField('Loan Amount', loanAmountController,
              inputType: TextInputType.number),
        ],
      ],
    );
  }

  Widget _buildPhotoUploadSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeading('Property Photos'),
        _buildUploadRow(
          onPick: _pickPropertyImages,
          onCapture: _takePropertyPhoto,
          label: 'Add Property Photos',
        ),
        const SizedBox(height: 12),
        _buildImagePreviewGrid(
          files: _propertyImages ?? [],
          onRemove: _removePropertyImage,
        ),
        const SizedBox(height: 24),
        _buildSectionHeading('Elevation / Exterior Photos'),
        _buildUploadRow(
          onPick: _pickElevatedImages,
          onCapture: _takeElevatedPhoto,
          label: 'Add Elevation Photos',
        ),
        const SizedBox(height: 12),
        _buildImagePreviewGrid(
          files: _elevatedImages ?? [],
          onRemove: _removeElevatedImage,
        ),
        const SizedBox(height: 24),
        _buildSectionHeading('Floor Plan Photos'),
        _buildUploadRow(
          onPick: _pickFloorPlanImages,
          onCapture: _takeFloorPlanPhoto,
          label: 'Add Floor Plan Photos',
        ),
        const SizedBox(height: 12),
        _buildImagePreviewGrid(
          files: _floorPlanImages ?? [],
          onRemove: _removeFloorPlanImage,
        ),
        const SizedBox(height: 16),
        _buildTextField('Google Map Link (Optional)', mapLinkController),
        _buildTextField(
            'Video Walkthrough Link (Optional)', uploadLinkController),
      ],
    );
  }

  Widget _buildUploadRow({
    required VoidCallback onPick,
    required VoidCallback onCapture,
    required String label,
  }) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: isLoading ? null : onPick,
            icon: const Icon(Icons.photo_library_outlined),
            label: Text(label),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              side: BorderSide(color: Colors.grey[300]!),
              foregroundColor: const Color(0xFF374151),
            ),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 56,
          height: 48,
          child: ElevatedButton(
            onPressed: isLoading ? null : onCapture,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2E7D6B),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              padding: EdgeInsets.zero,
            ),
            child: const Icon(Icons.photo_camera_outlined, color: Colors.white),
          ),
        ),
      ],
    );
  }

  Widget _buildImagePreviewGrid({
    required List<XFile> files,
    required void Function(int index) onRemove,
  }) {
    if (files.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: Colors.grey[50],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: const Center(
          child: Text(
            'No images added yet',
            style: TextStyle(color: Color(0xFF6B7280)),
          ),
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: files.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemBuilder: (_, i) {
        final f = files[i];
        return Stack(
          fit: StackFit.expand,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.file(
                File(f.path),
                fit: BoxFit.cover,
              ),
            ),
            Positioned(
              right: 4,
              top: 4,
              child: InkWell(
                onTap: () => onRemove(i),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.55),
                    shape: BoxShape.circle,
                  ),
                  padding: const EdgeInsets.all(4),
                  child: const Icon(Icons.close, size: 16, color: Colors.white),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    // Remove the listener when disposing
    ApartmentaddressController.removeListener(_updateMapLinkFromAddress);

    // Basic controllers
    sqFeetController.dispose();
    udsController.dispose();
    areatextController.dispose();
    mapLinkController.dispose();
    uploadLinkController.dispose();
    remarksController.dispose();
    builderNameController.dispose();
    supervisorNameController.dispose();
    supervisorPhoneController.dispose();
    totalFlatsController.dispose();
    agentNameController.dispose();
    agentPhoneController.dispose();
    bankNameController.dispose();
    loanAmountController.dispose();
    pricesqfeetController.dispose();
    price_for_flatController.dispose();
    totalnooffloorsController.dispose();
    floorsavailableController.dispose();
    totalflatsavailableController.dispose();
    ProjectnameController.dispose();
    kmsAwayController.dispose();
    ApartmentaddressController.dispose();
    carpetareaController.dispose();
    builtupareaController.dispose();
    securityDepositController.dispose();
    ownerNameController.dispose();
    ownerPhoneController.dispose();
    rentalDescriptionController.dispose();
    customBHKController.dispose();
    customFloorController.dispose();

    // Other charges controllers
    gstChargesController.dispose();
    labourenceChargesController.dispose();
    registrationFeeController.dispose();
    carpusFundController.dispose();
    maintenanceChargesController.dispose();

    // RERA controller
    reraNoController.dispose();

    // Carpet percentage controller
    carpetPercentController.dispose();

    // City controller
    cityController.dispose();

    // Dynamic builder phone controllers
    for (final c in builderPhoneControllers) {
      c.dispose();
    }

    super.dispose();
  }
}
