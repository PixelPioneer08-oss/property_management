import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'dart:convert';

// NEW: imports for compression
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

// NEW: imports for location
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:permission_handler/permission_handler.dart';

class CommercialBuildingScreen extends StatefulWidget {
  const CommercialBuildingScreen({super.key});

  @override
  State<CommercialBuildingScreen> createState() =>
      _CommercialBuildingScreenState();
}

class _CommercialBuildingScreenState extends State<CommercialBuildingScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  // NEW: simple loading flag for compression / long ops
  bool isLoading = false;

  // NEW: location loading flag
  bool isGettingLocation = false;

  // Form state variables
  String? propertyCondition;
  String? selectedResaleAge;
  String? selectedCompletionDuration;
  String? selectedMainRoad;
  String? selectedBuildingType;
  String? selectedSaleType;
  String? selectedFacing;
  String? bankLoanFacility;
  String propertyType = 'Sale';

  // NEW: Location variables
  String currentAddress = '';
  double currentLatitude = 0.0;
  double currentLongitude = 0.0;
  String selectedLocation = '';
  String currentCity = ''; // NEW: City variable

  // Controllers for Sale
  final TextEditingController sqYardsController = TextEditingController();
  final TextEditingController sqFeetController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController floorsAvailableController =
      TextEditingController();
  final TextEditingController rentalIncomeController = TextEditingController();
  final TextEditingController leaseYearsController = TextEditingController();
  final TextEditingController areaController = TextEditingController();
  final TextEditingController mapLinkController = TextEditingController();
  final TextEditingController uploadLinkController = TextEditingController();
  final TextEditingController ownerNameController = TextEditingController();
  final TextEditingController ownerNumberController = TextEditingController();
  final TextEditingController referenceNameController = TextEditingController();
  final TextEditingController referenceNumberController =
      TextEditingController();
  final TextEditingController remarksController = TextEditingController();
  final TextEditingController bankNameController = TextEditingController();
  final TextEditingController loanAmountController = TextEditingController();

  // Controllers for Rental
  final TextEditingController rentPerSqFtController = TextEditingController();
  final TextEditingController totalRentController = TextEditingController();
  final TextEditingController advanceAmountController = TextEditingController();

  // NEW: Location search controller
  final TextEditingController locationSearchController =
      TextEditingController();

  // NEW: City controller
  final TextEditingController cityController = TextEditingController();

  // List to store selected images
  List<File> _selectedImages = [];

  // Options lists
  final List<String> resaleAges = [
    '0-1 years',
    '1-5 years',
    '5-10 years',
    '10+ years'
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
    'Ready To Move',
    'Under Construction'
  ];
  final List<String> facingOptions = ['North', 'South', 'East', 'West'];
  final List<String> saleTypeOptions = [
    'Floor Wise Sale',
    'Complete Building',
    'Shop'
  ];
  final List<String> buildingTypeOptions = [
    'Ground',
    'G+1',
    'G+2',
    'G+3',
    'Duplex',
    'Triplex',
    'Duplex-Villa GC',
    'Triplex-Villa GC'
  ];

  // Image picker instance
  final ImagePicker _picker = ImagePicker();

  // ---------- NEW: compression helpers (same behavior as other screens) ----------
  static const int _kMaxImageBytes = 5 * 1024 * 1024;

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
          'cbuild_${DateTime.now().millisecondsSinceEpoch}_$i.jpg',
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
        if (quality < 40) quality = 40; // don't go too low
      }
      return current;
    } catch (_) {
      // If anything goes wrong, just return original file
      return file;
    }
  }

  Future<List<File>> _compressAllToUnder5MB(List<File> files) async {
    return Future.wait(files.map(_compressToUnder5MB));
  }

  // ---------- NEW: Location Methods ----------
  Future<void> _getCurrentLocation() async {
    setState(() {
      isGettingLocation = true;
    });

    try {
      // Check location permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Location permissions are denied'),
              backgroundColor: Colors.orange,
            ),
          );
          setState(() => isGettingLocation = false);
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
                'Location permissions are permanently denied. Please enable them in app settings.'),
            backgroundColor: Colors.orange,
            action: SnackBarAction(
              label: 'Settings',
              onPressed: () => openAppSettings(),
            ),
          ),
        );
        setState(() => isGettingLocation = false);
        return;
      }

      // Get current position
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      // Get address from coordinates
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        Placemark placemark = placemarks.first;
        String address = _formatAddress(placemark);
        String city = _getCityFromPlacemark(placemark); // NEW: Extract city

        setState(() {
          currentLatitude = position.latitude;
          currentLongitude = position.longitude;
          currentAddress = address;
          currentCity = city; // NEW: Set city
          selectedLocation = address;
          areaController.text = address;
          cityController.text = city; // NEW: Auto-fill city field
          mapLinkController.text =
              'https://maps.google.com/?q=${position.latitude},${position.longitude}';
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Location found: $address'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error getting location: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        isGettingLocation = false;
      });
    }
  }

  String _formatAddress(Placemark placemark) {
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

    return addressParts.join(', ');
  }

  // NEW: Method to extract city from placemark
  String _getCityFromPlacemark(Placemark placemark) {
    // Try to get city from locality, then subAdministrativeArea, then administrativeArea
    if (placemark.locality != null && placemark.locality!.isNotEmpty) {
      return placemark.locality!;
    } else if (placemark.subAdministrativeArea != null &&
        placemark.subAdministrativeArea!.isNotEmpty) {
      return placemark.subAdministrativeArea!;
    } else if (placemark.administrativeArea != null &&
        placemark.administrativeArea!.isNotEmpty) {
      return placemark.administrativeArea!;
    }
    return 'Unknown City';
  }

  void _searchLocation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Search Location'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: locationSearchController,
              decoration: const InputDecoration(
                hintText: 'Enter location name...',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                if (locationSearchController.text.isNotEmpty) {
                  setState(() {
                    selectedLocation = locationSearchController.text;
                    areaController.text = locationSearchController.text;
                  });
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                          'Location set to: ${locationSearchController.text}'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              },
              child: const Text('Set Location'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  void _useCurrentLocation() {
    if (currentAddress.isNotEmpty) {
      setState(() {
        selectedLocation = currentAddress;
        areaController.text = currentAddress;
        cityController.text =
            currentCity; // NEW: Also set city when using current location
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Using current location: $currentAddress'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please get current location first'),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }
  // ---------------------------------------------------------------------------

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    sqYardsController.dispose();
    sqFeetController.dispose();
    priceController.dispose();
    floorsAvailableController.dispose();
    rentalIncomeController.dispose();
    leaseYearsController.dispose();
    areaController.dispose();
    mapLinkController.dispose();
    uploadLinkController.dispose();
    ownerNameController.dispose();
    ownerNumberController.dispose();
    referenceNameController.dispose();
    referenceNumberController.dispose();
    remarksController.dispose();
    bankNameController.dispose();
    loanAmountController.dispose();
    rentPerSqFtController.dispose();
    totalRentController.dispose();
    advanceAmountController.dispose();
    locationSearchController.dispose();
    cityController.dispose(); // NEW: Dispose city controller
    super.dispose();
  }

  Future<void> _pickImages() async {
    try {
      final List<XFile> images = await _picker.pickMultiImage(
        maxWidth: 1024,
        maxHeight: 1024,
      );
      if (images.isNotEmpty) {
        setState(() => isLoading = true);

        // Convert to File, then compress each to <= 5MB
        final picked = images.map((x) => File(x.path)).toList();
        final compressed = await _compressAllToUnder5MB(picked);

        setState(() {
          _selectedImages = compressed;
          isLoading = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${compressed.length} image(s) selected'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No images selected'),
            backgroundColor: Colors.orange,
          ),
        );
      }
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

  // Custom theme colors
  static const Color primaryColor = Color(0xFF2E7D9A);
  static const Color backgroundColor = Color(0xFFF8FAFB);
  static const Color cardColor = Colors.white;
  static const Color textColor = Color(0xFF2D3748);
  static const Color subtitleColor = Color(0xFF718096);

  Widget _buildSectionCard(
      {required String title, required Widget child, IconData? icon}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (icon != null) ...[
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(icon, color: primaryColor, size: 20),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: textColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }

  Widget _buildCustomTextField({
    required String label,
    required TextEditingController controller,
    String? hint,
    TextInputType inputType = TextInputType.text,
    int maxLines = 1,
    int? maxLength,
    String? Function(String?)? validator,
    Widget? prefixIcon,
    Widget? suffixIcon,
    List<TextInputFormatter>? inputFormatters,
    bool requiredField = false, // NEW: Added requiredField parameter
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: textColor,
                ),
              ),
              if (requiredField) ...[
                const SizedBox(width: 4),
                const Text(
                  '*',
                  style: TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller,
            keyboardType: inputType,
            maxLines: maxLines,
            maxLength: maxLength,
            inputFormatters: inputFormatters,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(color: subtitleColor.withOpacity(0.7)),
              prefixIcon: prefixIcon,
              suffixIcon: suffixIcon,
              filled: true,
              fillColor: backgroundColor,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade200),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: primaryColor, width: 2),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Colors.red, width: 1),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            ),
            validator: validator,
          ),
        ],
      ),
    );
  }

  // NEW: Location section widget with City field
  Widget _buildLocationSection() {
    return _buildSectionCard(
      title: 'Location Information',
      icon: Icons.location_on,
      child: Column(
        children: [
          // Current Location Display
          if (currentAddress.isNotEmpty) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.green[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.green.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.gps_fixed, color: Colors.green, size: 16),
                      SizedBox(width: 8),
                      Text(
                        'Current Location',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    currentAddress,
                    style: const TextStyle(fontSize: 14),
                  ),
                  if (currentCity.isNotEmpty) ...[
                    Text(
                      'City: $currentCity',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                  Text(
                    'Lat: ${currentLatitude.toStringAsFixed(6)}, Lng: ${currentLongitude.toStringAsFixed(6)}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Location Buttons
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: isGettingLocation ? null : _getCurrentLocation,
                  icon: const Icon(Icons.gps_fixed, size: 18),
                  label: isGettingLocation
                      ? const SizedBox(
                          height: 16,
                          width: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Get Current Location'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _searchLocation,
                  icon: const Icon(Icons.search, size: 18),
                  label: const Text('Search Location'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    side: BorderSide(color: primaryColor),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Selected Location Display
          if (selectedLocation.isNotEmpty) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: primaryColor.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.check_circle, color: primaryColor, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Selected: $selectedLocation',
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          // NEW: City field (auto-filled from location)
          _buildCustomTextField(
            label: 'City',
            controller: cityController,
            hint: 'City will be auto-filled from location',
            prefixIcon: const Icon(Icons.location_city, color: primaryColor),
          ),

          // Area field (auto-filled from location)
          _buildCustomTextField(
            label: 'Area/Location',
            controller: areaController,
            hint: 'Area will be auto-filled from location selection',
            prefixIcon: const Icon(Icons.place, color: primaryColor),
          ),

          // Map Link field (auto-filled from current location)
          _buildCustomTextField(
            label: 'Google Map Link',
            controller: mapLinkController,
            hint: 'Map link will be auto-generated from current location',
            prefixIcon: const Icon(Icons.map, color: primaryColor),
          ),
        ],
      ),
    );
  }

  Widget _buildRadioGroup({
    required String title,
    required List<String> options,
    required String? selectedValue,
    required Function(String?) onChanged,
    bool horizontal = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: textColor,
          ),
        ),
        const SizedBox(height: 12),
        horizontal
            ? Wrap(
                spacing: 8,
                runSpacing: 8,
                children: options
                    .map((option) =>
                        _buildRadioChip(option, selectedValue, onChanged))
                    .toList(),
              )
            : Column(
                children: options
                    .map((option) =>
                        _buildRadioTile(option, selectedValue, onChanged))
                    .toList(),
              ),
      ],
    );
  }

  Widget _buildRadioChip(
      String value, String? selectedValue, Function(String?) onChanged) {
    final isSelected = selectedValue == value;
    return GestureDetector(
      onTap: () => onChanged(value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? primaryColor : backgroundColor,
          borderRadius: BorderRadius.circular(25),
          border: Border.all(
            color: isSelected ? primaryColor : Colors.grey.shade300,
            width: 1,
          ),
        ),
        child: Text(
          value,
          style: TextStyle(
            color: isSelected ? Colors.white : textColor,
            fontWeight: isSelected ? FontWeight.w500 : FontWeight.normal,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildRadioTile(
      String value, String? selectedValue, Function(String?) onChanged) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: () => onChanged(value),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: selectedValue == value
                ? primaryColor.withOpacity(0.1)
                : backgroundColor,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color:
                  selectedValue == value ? primaryColor : Colors.grey.shade300,
            ),
          ),
          child: Row(
            children: [
              Radio<String>(
                value: value,
                groupValue: selectedValue,
                onChanged: onChanged,
                activeColor: primaryColor,
              ),
              Expanded(
                child: Text(
                  value,
                  style: TextStyle(
                    color: selectedValue == value ? primaryColor : textColor,
                    fontWeight: selectedValue == value
                        ? FontWeight.w500
                        : FontWeight.normal,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCheckboxGroup({
    required String title,
    required List<String> options,
    required String? selectedValue,
    required Function(String?) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: textColor,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: options.map((option) {
            final isSelected = selectedValue == option;
            return GestureDetector(
              onTap: () => onChanged(isSelected ? null : option),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? primaryColor : backgroundColor,
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(
                    color: isSelected ? primaryColor : Colors.grey.shade300,
                  ),
                ),
                child: Text(
                  option,
                  style: TextStyle(
                    color: isSelected ? Colors.white : textColor,
                    fontWeight:
                        isSelected ? FontWeight.w500 : FontWeight.normal,
                    fontSize: 13,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildDropdown({
    required String label,
    required String? value,
    required List<String> items,
    required Function(String?) onChanged,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: textColor,
            ),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue: value,
            decoration: InputDecoration(
              filled: true,
              fillColor: backgroundColor,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade200),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: primaryColor, width: 2),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            ),
            items: items.map((item) {
              return DropdownMenuItem<String>(
                value: item,
                child: Text(item),
              );
            }).toList(),
            onChanged: onChanged,
            validator: validator,
          ),
        ],
      ),
    );
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      const String apiUrl = 'https://manailluu.com/api/submit_property.php';
      var request = http.MultipartRequest('POST', Uri.parse(apiUrl));

      Map<String, String> formData = {
        'property_type': 'commercial',
        'location_type': selectedMainRoad ?? '',
        'condition':
            propertyType == 'Rental' ? 'Rental' : (propertyCondition ?? ''),
        'square_feet': sqFeetController.text,
        'sq_yard': sqYardsController.text,
        'price': priceController.text,
        'rental_income': rentalIncomeController.text,
        'total_floors_available': floorsAvailableController.text.isNotEmpty
            ? floorsAvailableController.text
            : '0',
        'lease_years': leaseYearsController.text,
        'owner_name': ownerNameController.text,
        'owner_phone': ownerNumberController.text,
        'reference_name': referenceNameController.text,
        'reference_phone': referenceNumberController.text,
        'bank_loan_facility': bankLoanFacility ?? '',
        'area': areaController.text,
        'mapLink': mapLinkController.text,
        'videoLink': uploadLinkController.text,
        'remarks': remarksController.text,
        'flatFacing': selectedFacing ?? '',
        'user_id': '1', // Replace with actual user ID
        'status': 'Active',
        'created_at': DateTime.now().toIso8601String(),
        // NEW: Add location data
        'latitude': currentLatitude.toString(),
        'longitude': currentLongitude.toString(),
        'full_address': selectedLocation.isNotEmpty
            ? selectedLocation
            : areaController.text,
        'city': cityController.text, // NEW: Add city to form data
      };

      if (propertyType == 'Rental') {
        formData.addAll({
          'price_for_flat': totalRentController.text,
          'rent_per_sq_feet': rentPerSqFtController.text,
          'advance_amount': advanceAmountController.text,
        });
      } else {
        formData.addAll({
          'resale_age': selectedResaleAge ?? '',
          'completion_duration': selectedCompletionDuration ?? '',
          'sale_type': selectedSaleType ?? '',
          'building_type': selectedBuildingType ?? '',
          'bank_name': bankNameController.text,
          'loan_amount': loanAmountController.text,
        });
      }

      formData.forEach((key, value) {
        if (value.isNotEmpty) {
          request.fields[key] = value;
        }
      });

      // NOTE: images are already compressed to <= 5 MB when picked
      for (var image in _selectedImages) {
        var imageFile = await http.MultipartFile.fromPath(
          'property_images[]',
          image.path,
          filename: image.path.split('/').last,
        );
        request.files.add(imageFile);
      }

      try {
        final response = await request.send();
        final responseBody = await response.stream.bytesToString();
        final jsonResponse = jsonDecode(responseBody);

        if (response.statusCode == 200 && jsonResponse['status'] == 'success') {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: const [
                  Icon(Icons.check_circle, color: Colors.white),
                  SizedBox(width: 12),
                  Text('Details submitted successfully!'),
                ],
              ),
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
          );
          _resetForm();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(jsonResponse['message'] ??
                  'Failed to submit: ${response.statusCode}'),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error submitting data: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    }
  }

  void _resetForm() {
    _formKey.currentState!.reset();
    setState(() {
      selectedMainRoad = null;
      propertyCondition = null;
      selectedResaleAge = null;
      selectedCompletionDuration = null;
      selectedSaleType = null;
      selectedBuildingType = null;
      selectedFacing = null;
      bankLoanFacility = null;
      propertyType = 'Sale';
      _selectedImages = [];
      // NEW: Reset location data
      currentAddress = '';
      currentLatitude = 0.0;
      currentLongitude = 0.0;
      selectedLocation = '';
      currentCity = ''; // NEW: Reset city
    });

    for (var controller in [
      sqYardsController,
      sqFeetController,
      priceController,
      floorsAvailableController,
      rentalIncomeController,
      leaseYearsController,
      areaController,
      mapLinkController,
      uploadLinkController,
      ownerNameController,
      ownerNumberController,
      referenceNameController,
      referenceNumberController,
      remarksController,
      bankNameController,
      loanAmountController,
      rentPerSqFtController,
      totalRentController,
      advanceAmountController,
      locationSearchController,
      cityController, // NEW: Reset city controller
    ]) {
      controller.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text(
          'Commercial Building Details',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.light,
      ),
      body: Stack(
        children: [
          FadeTransition(
            opacity: _fadeAnimation,
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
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
                                  propertyCondition = null; // Reset for Sale
                                });
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 16),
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
                                  propertyCondition =
                                      'Rental'; // Set for Rental
                                });
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 16),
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
                    const SizedBox(height: 20),

                    // NEW: Location Section (appears for both Sale and Rental)
                    _buildLocationSection(),

                    if (propertyType == 'Sale') ...[
                      _buildSectionCard(
                        title: 'Location Type',
                        icon: Icons.location_on,
                        child: _buildRadioGroup(
                          title: 'Select location type',
                          options: ['Only Main Road', 'Semi Commercial'],
                          selectedValue: selectedMainRoad,
                          onChanged: (value) =>
                              setState(() => selectedMainRoad = value),
                        ),
                      ),
                      _buildSectionCard(
                        title: 'Property Condition',
                        icon: Icons.home_work,
                        child: Column(
                          children: [
                            _buildCheckboxGroup(
                              title: 'Select property condition',
                              options: conditionOptions,
                              selectedValue: propertyCondition,
                              onChanged: (value) =>
                                  setState(() => propertyCondition = value),
                            ),
                            if (propertyCondition == 'Resale') ...[
                              const SizedBox(height: 16),
                              _buildDropdown(
                                label: 'Property Age',
                                value: selectedResaleAge,
                                items: resaleAges,
                                onChanged: (value) =>
                                    setState(() => selectedResaleAge = value),
                              ),
                            ],
                            if (propertyCondition == 'Under Construction') ...[
                              const SizedBox(height: 16),
                              _buildDropdown(
                                label: 'Completion Duration',
                                value: selectedCompletionDuration,
                                items: completionDurations,
                                onChanged: (value) => setState(
                                    () => selectedCompletionDuration = value),
                              ),
                            ],
                          ],
                        ),
                      ),
                      _buildSectionCard(
                        title: 'Sale Information',
                        icon: Icons.sell,
                        child: Column(
                          children: [
                            _buildRadioGroup(
                              title: 'Sale Type',
                              options: saleTypeOptions,
                              selectedValue: selectedSaleType,
                              onChanged: (value) =>
                                  setState(() => selectedSaleType = value),
                              horizontal: false,
                            ),
                            if (selectedSaleType == 'Complete Building') ...[
                              const SizedBox(height: 16),
                              _buildRadioGroup(
                                title: 'Building Type',
                                options: buildingTypeOptions,
                                selectedValue: selectedBuildingType,
                                onChanged: (value) => setState(
                                    () => selectedBuildingType = value),
                              ),
                            ],
                          ],
                        ),
                      ),
                      _buildSectionCard(
                        title: 'Property Details',
                        icon: Icons.straighten,
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: _buildCustomTextField(
                                    label: 'Square Yards',
                                    controller: sqYardsController,
                                    hint: 'Enter sq yards',
                                    inputType: TextInputType.number,
                                    prefixIcon: const Icon(Icons.square_foot,
                                        color: primaryColor),
                                    validator: (value) => value!.isEmpty
                                        ? 'Required field'
                                        : null,
                                    requiredField: true, // MARKED AS REQUIRED
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: _buildCustomTextField(
                                    label: 'Square Feet',
                                    controller: sqFeetController,
                                    hint: 'Enter sq feet',
                                    inputType: TextInputType.number,
                                    prefixIcon: const Icon(Icons.straighten,
                                        color: primaryColor),
                                    validator: (value) => value!.isEmpty
                                        ? 'Required field'
                                        : null,
                                    requiredField: true, // MARKED AS REQUIRED
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            _buildCustomTextField(
                              label: 'Price',
                              controller: priceController,
                              hint: 'Enter price in ₹',
                              inputType: TextInputType.number,
                              prefixIcon: const Icon(Icons.currency_rupee,
                                  color: primaryColor),
                              validator: (value) =>
                                  value!.isEmpty ? 'Required field' : null,
                              requiredField: true, // MARKED AS REQUIRED
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly
                              ],
                            ),
                            _buildCustomTextField(
                              label: 'Floors Available',
                              controller: floorsAvailableController,
                              hint: 'Number of floors',
                              inputType: TextInputType.number,
                              prefixIcon:
                                  const Icon(Icons.layers, color: primaryColor),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Required field';
                                }
                                if (int.tryParse(value) == null) {
                                  return 'Enter a valid number';
                                }
                                return null;
                              },
                              requiredField: true, // MARKED AS REQUIRED
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly
                              ],
                            ),
                          ],
                        ),
                      ),
                      _buildSectionCard(
                        title: 'Direction & Rental',
                        icon: Icons.explore,
                        child: Column(
                          children: [
                            _buildRadioGroup(
                              title: 'Property Facing',
                              options: facingOptions,
                              selectedValue: selectedFacing,
                              onChanged: (value) =>
                                  setState(() => selectedFacing = value),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: _buildCustomTextField(
                                    label: 'Rental Income',
                                    controller: rentalIncomeController,
                                    hint: 'Monthly income',
                                    inputType: TextInputType.number,
                                    prefixIcon: const Icon(Icons.payments,
                                        color: primaryColor),
                                    validator: (value) => value!.isEmpty
                                        ? 'Required field'
                                        : null,
                                    requiredField: true, // MARKED AS REQUIRED
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: _buildCustomTextField(
                                    label: 'Lease Years',
                                    controller: leaseYearsController,
                                    hint: 'Years',
                                    inputType: TextInputType.number,
                                    prefixIcon: const Icon(Icons.schedule,
                                        color: primaryColor),
                                    validator: (value) => value!.isEmpty
                                        ? 'Required field'
                                        : null,
                                    requiredField: true, // MARKED AS REQUIRED
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      _buildSectionCard(
                        title: 'Media',
                        icon: Icons.photo_library,
                        child: Column(
                          children: [
                            _buildCustomTextField(
                              label: 'Video Link',
                              controller: uploadLinkController,
                              hint: 'Property video link (optional)',
                              prefixIcon: const Icon(Icons.video_library,
                                  color: primaryColor),
                            ),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: backgroundColor,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.grey.shade200),
                              ),
                              child: Column(
                                children: [
                                  const Icon(Icons.cloud_upload,
                                      color: primaryColor, size: 40),
                                  const SizedBox(height: 8),
                                  const Text('Upload Property Photos'),
                                  const SizedBox(height: 8),
                                  ElevatedButton.icon(
                                    onPressed: isLoading ? null : _pickImages,
                                    icon: const Icon(Icons.photo_library),
                                    label: const Text('Select Photos'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: primaryColor,
                                      foregroundColor: Colors.white,
                                    ),
                                  ),
                                  if (_selectedImages.isNotEmpty) ...[
                                    const SizedBox(height: 12),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 8,
                                      children: _selectedImages.map((image) {
                                        return Stack(
                                          children: [
                                            ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              child: Image.file(
                                                image,
                                                width: 80,
                                                height: 80,
                                                fit: BoxFit.cover,
                                              ),
                                            ),
                                            Positioned(
                                              right: 0,
                                              top: 0,
                                              child: GestureDetector(
                                                onTap: () {
                                                  setState(() {
                                                    _selectedImages
                                                        .remove(image);
                                                  });
                                                },
                                                child: Container(
                                                  decoration:
                                                      const BoxDecoration(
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
                                        );
                                      }).toList(),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      _buildSectionCard(
                        title: 'Contact Information',
                        icon: Icons.contacts,
                        child: Column(
                          children: [
                            _buildCustomTextField(
                              label: 'Owner Name',
                              controller: ownerNameController,
                              hint: 'Property owner name',
                              prefixIcon:
                                  const Icon(Icons.person, color: primaryColor),
                            ),
                            _buildCustomTextField(
                              label: 'Owner Phone',
                              controller: ownerNumberController,
                              hint: '10-digit mobile number',
                              inputType: TextInputType.phone,
                              maxLength: 10,
                              prefixIcon:
                                  const Icon(Icons.phone, color: primaryColor),
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly
                              ],
                            ),
                            _buildCustomTextField(
                              label: 'Reference Name',
                              controller: referenceNameController,
                              hint: 'Reference person name',
                              prefixIcon: const Icon(Icons.person_outline,
                                  color: primaryColor),
                            ),
                            _buildCustomTextField(
                              label: 'Reference Phone',
                              controller: referenceNumberController,
                              hint: '10-digit mobile number',
                              inputType: TextInputType.phone,
                              maxLength: 10,
                              prefixIcon: const Icon(Icons.phone_outlined,
                                  color: primaryColor),
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly
                              ],
                            ),
                          ],
                        ),
                      ),
                      _buildSectionCard(
                        title: 'Bank Loan Facility',
                        icon: Icons.account_balance,
                        child: Column(
                          children: [
                            _buildRadioGroup(
                              title: 'Bank loan available?',
                              options: ['Yes', 'No'],
                              selectedValue: bankLoanFacility,
                              onChanged: (value) =>
                                  setState(() => bankLoanFacility = value),
                            ),
                            if (bankLoanFacility == 'Yes') ...[
                              const SizedBox(height: 16),
                              _buildCustomTextField(
                                label: 'Bank Name',
                                controller: bankNameController,
                                hint: 'Enter bank name',
                                prefixIcon: const Icon(Icons.account_balance,
                                    color: primaryColor),
                              ),
                              _buildCustomTextField(
                                label: 'Loan Amount',
                                controller: loanAmountController,
                                hint: 'Available loan amount',
                                inputType: TextInputType.number,
                                prefixIcon: const Icon(Icons.money,
                                    color: primaryColor),
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ] else ...[
                      _buildSectionCard(
                        title: 'Property Details',
                        icon: Icons.straighten,
                        child: Column(
                          children: [
                            _buildCustomTextField(
                              label: 'Square Feet',
                              controller: sqFeetController,
                              hint: 'Enter square feet',
                              inputType: TextInputType.number,
                              prefixIcon: const Icon(Icons.straighten,
                                  color: primaryColor),
                              validator: (value) =>
                                  value!.isEmpty ? 'Required field' : null,
                              requiredField: true, // MARKED AS REQUIRED
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly
                              ],
                            ),
                            _buildCustomTextField(
                              label: 'Floor',
                              controller: floorsAvailableController,
                              hint: 'Number of floors',
                              inputType: TextInputType.number,
                              prefixIcon:
                                  const Icon(Icons.layers, color: primaryColor),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Required field';
                                }
                                if (int.tryParse(value) == null) {
                                  return 'Enter a valid number';
                                }
                                return null;
                              },
                              requiredField: true, // MARKED AS REQUIRED
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly
                              ],
                            ),
                          ],
                        ),
                      ),
                      _buildSectionCard(
                        title: 'Rental Information',
                        icon: Icons.payments,
                        child: Column(
                          children: [
                            _buildCustomTextField(
                              label: 'Rent Per Square Feet',
                              controller: rentPerSqFtController,
                              hint: 'Rent per sq ft in ₹',
                              inputType: TextInputType.number,
                              prefixIcon: const Icon(Icons.currency_rupee,
                                  color: primaryColor),
                              validator: (value) =>
                                  value!.isEmpty ? 'Required field' : null,
                              requiredField: true, // MARKED AS REQUIRED
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly
                              ],
                            ),
                            _buildCustomTextField(
                              label: 'Total Rent Per Month',
                              controller: totalRentController,
                              hint: 'Total monthly rent in ₹',
                              inputType: TextInputType.number,
                              prefixIcon: const Icon(Icons.payments,
                                  color: primaryColor),
                              validator: (value) =>
                                  value!.isEmpty ? 'Required field' : null,
                              requiredField: true, // MARKED AS REQUIRED
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly
                              ],
                            ),
                            _buildCustomTextField(
                              label: 'Lease How Many Years',
                              controller: leaseYearsController,
                              hint: 'Number of years',
                              inputType: TextInputType.number,
                              prefixIcon: const Icon(Icons.schedule,
                                  color: primaryColor),
                              validator: (value) =>
                                  value!.isEmpty ? 'Required field' : null,
                              requiredField: true, // MARKED AS REQUIRED
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly
                              ],
                            ),
                            _buildCustomTextField(
                              label: 'Advance Amount',
                              controller: advanceAmountController,
                              hint: 'Advance amount in ₹',
                              inputType: TextInputType.number,
                              prefixIcon:
                                  const Icon(Icons.money, color: primaryColor),
                              validator: (value) =>
                                  value!.isEmpty ? 'Required field' : null,
                              requiredField: true, // MARKED AS REQUIRED
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly
                              ],
                            ),
                          ],
                        ),
                      ),
                      _buildSectionCard(
                        title: 'Media',
                        icon: Icons.photo_library,
                        child: Column(
                          children: [
                            _buildCustomTextField(
                              label: 'Video Link',
                              controller: uploadLinkController,
                              hint: 'Property video link (optional)',
                              prefixIcon: const Icon(Icons.video_library,
                                  color: primaryColor),
                            ),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: backgroundColor,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.grey.shade200),
                              ),
                              child: Column(
                                children: [
                                  const Icon(Icons.cloud_upload,
                                      color: primaryColor, size: 40),
                                  const SizedBox(height: 8),
                                  const Text('Upload Property Photos'),
                                  const SizedBox(height: 8),
                                  ElevatedButton.icon(
                                    onPressed: isLoading ? null : _pickImages,
                                    icon: const Icon(Icons.photo_library),
                                    label: const Text('Select Photos'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: primaryColor,
                                      foregroundColor: Colors.white,
                                    ),
                                  ),
                                  if (_selectedImages.isNotEmpty) ...[
                                    const SizedBox(height: 12),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 8,
                                      children: _selectedImages.map((image) {
                                        return Stack(
                                          children: [
                                            ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              child: Image.file(
                                                image,
                                                width: 80,
                                                height: 80,
                                                fit: BoxFit.cover,
                                              ),
                                            ),
                                            Positioned(
                                              right: 0,
                                              top: 0,
                                              child: GestureDetector(
                                                onTap: () {
                                                  setState(() {
                                                    _selectedImages
                                                        .remove(image);
                                                  });
                                                },
                                                child: Container(
                                                  decoration:
                                                      const BoxDecoration(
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
                                        );
                                      }).toList(),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            _buildCustomTextField(
                              label: 'Other Details',
                              controller: remarksController,
                              hint: 'Additional remarks',
                              maxLines: 3,
                              prefixIcon:
                                  const Icon(Icons.note, color: primaryColor),
                            ),
                          ],
                        ),
                      ),
                      _buildSectionCard(
                        title: 'Contact Information',
                        icon: Icons.contacts,
                        child: Column(
                          children: [
                            _buildCustomTextField(
                              label: 'Owner Name',
                              controller: ownerNameController,
                              hint: 'Property owner name',
                              prefixIcon:
                                  const Icon(Icons.person, color: primaryColor),
                            ),
                            _buildCustomTextField(
                              label: 'Contact Number 1',
                              controller: ownerNumberController,
                              hint: '10-digit mobile number',
                              inputType: TextInputType.phone,
                              maxLength: 10,
                              prefixIcon:
                                  const Icon(Icons.phone, color: primaryColor),
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly
                              ],
                            ),
                            _buildCustomTextField(
                              label: 'Contact Number 2',
                              controller: referenceNumberController,
                              hint: '10-digit mobile number',
                              inputType: TextInputType.phone,
                              maxLength: 10,
                              prefixIcon: const Icon(Icons.phone_outlined,
                                  color: primaryColor),
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                    Padding(
                      padding: const EdgeInsets.only(top: 24),
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: (propertyType == 'Rental'
                                      ? Colors.blue
                                      : Colors.green)
                                  .withOpacity(0.3),
                              blurRadius: 12,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: ElevatedButton.icon(
                          onPressed: isLoading ? null : _submitForm,
                          icon: Icon(
                            propertyType == 'Rental' ? Icons.home : Icons.sell,
                            size: 20,
                            color: Colors.white,
                          ),
                          label: Text(
                            propertyType == 'Rental'
                                ? 'Submit Rental Details'
                                : 'Submit',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              letterSpacing: 0.5,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: propertyType == 'Rental'
                                ? const Color(0xFF2196F3)
                                : const Color.fromARGB(255, 69, 154, 46),
                            padding: const EdgeInsets.symmetric(
                                vertical: 18, horizontal: 24),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 8,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (isLoading || isGettingLocation)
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
}
