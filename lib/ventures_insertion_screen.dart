import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'dart:convert';

// Image compression imports
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Property Information',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
        fontFamily: 'Roboto',
      ),
      home: const PropertyScreen(),
    );
  }
}

class PropertyScreen extends StatefulWidget {
  const PropertyScreen({super.key});

  @override
  _PropertyScreenState createState() => _PropertyScreenState();
}

class _PropertyScreenState extends State<PropertyScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _ventureNameController =
      TextEditingController(); // Changed from property_name
  final _propertyAddressController = TextEditingController();
  final _propertyDescriptionController = TextEditingController();
  final _ownerNameController = TextEditingController();
  final _ownerPhoneController = TextEditingController();
  final _agentNameController = TextEditingController();
  final _agentPhoneController = TextEditingController();
  final _priceController = TextEditingController();
  final _cityController = TextEditingController();
  final _fullAddressController = TextEditingController();

  List<File> _propertyImages = [];
  List<File> _documentImages = [];
  late TabController _tabController;
  bool _isSubmitting = false;

  // Venture type dropdown values
  String? _selectedVentureType;
  final List<String> _ventureTypeOptions = [
    'Apartment',
    'House',
    'Villa',
    'Commercial',
    'Land',
    'Venture'
  ];

  // Source dropdown values
  String? _selectedSource;
  final List<String> _sourceOptions = [
    'Website',
    'Referral',
    'Newspaper',
    'Social Media'
  ];

  // ===== Image compression helpers =====
  static const int _kMaxImageBytes = 5 * 1024 * 1024; // 5MB

  Future<File> _compressToUnder5MB(File file) async {
    try {
      final originalLen = await file.length();
      if (originalLen <= _kMaxImageBytes) return file;

      final tempDir = await getTemporaryDirectory();
      const CompressFormat outFormat = CompressFormat.jpeg;
      int quality = 90;
      File current = file;

      // up to 8 passes, gradually lowering quality
      for (int i = 0; i < 8; i++) {
        final outPath = p.join(
          tempDir.path,
          'property_${DateTime.now().millisecondsSinceEpoch}_$i.jpg',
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
        if (quality < 40) quality = 40; // keep a reasonable floor
      }
      return current;
    } catch (_) {
      // if anything fails, just return the original file
      return file;
    }
  }

  Future<List<File>> _compressAllFilesToUnder5MB(List<File> files) async {
    return Future.wait(files.map(_compressToUnder5MB));
  }

  // Location functionality
  Future<void> _pickCurrentLocation() async {
    try {
      setState(() => _isSubmitting = true);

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

        setState(() {
          // Fill full address field
          _fullAddressController.text = fullAddress;

          // Fill city field
          if (city != null && city.isNotEmpty) {
            _cityController.text = city;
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
      setState(() => _isSubmitting = false);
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

  // Location field widget
  Widget _buildLocationField() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _labelWithStar('City', required: true),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.1),
                        spreadRadius: 1,
                        blurRadius: 3,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: TextFormField(
                    controller: _cityController,
                    decoration: InputDecoration(
                      hintText: 'Enter City',
                      prefixIcon:
                          const Icon(Icons.location_city, color: Colors.blue),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'City: please enter it';
                      }
                      return null;
                    },
                  ),
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: 56,
                height: 48,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _pickCurrentLocation,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[700],
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: EdgeInsets.zero,
                  ),
                  child: _isSubmitting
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

  // Address field with location button
  Widget _buildAddressWithLocation() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _labelWithStar('Full Address', required: true),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.1),
                        spreadRadius: 1,
                        blurRadius: 3,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: TextFormField(
                    controller: _fullAddressController,
                    maxLines: 2,
                    decoration: InputDecoration(
                      hintText: 'Full address will be auto-filled...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Full Address: please enter it';
                      }
                      return null;
                    },
                  ),
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: 56,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _pickCurrentLocation,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[700],
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: EdgeInsets.zero,
                  ),
                  child: _isSubmitting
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
    );
  }

  // Label with star helper method
  Widget _labelWithStar(String text, {bool required = false}) {
    return RichText(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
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

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  Future<void> _pickPropertyImages() async {
    try {
      final picker = ImagePicker();
      final pickedFiles = await picker.pickMultiImage();
      if (pickedFiles.isEmpty) return;

      final rawFiles = pickedFiles.map((x) => File(x.path)).toList();
      // Compress all selected images to <= 5MB
      final compressed = await _compressAllFilesToUnder5MB(rawFiles);

      setState(() {
        _propertyImages = [..._propertyImages, ...compressed];
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${compressed.length} property photo(s) added'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error selecting images: $e'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _pickSinglePropertyImage() async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: ImageSource.gallery);
      if (pickedFile == null) return;

      final compressed = await _compressToUnder5MB(File(pickedFile.path));
      setState(() {
        _propertyImages.add(compressed);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Property photo added'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error adding photo: $e'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _pickDocumentImages() async {
    try {
      final picker = ImagePicker();
      final pickedFiles = await picker.pickMultiImage();
      if (pickedFiles.isEmpty) return;

      final rawFiles = pickedFiles.map((x) => File(x.path)).toList();
      final compressed = await _compressAllFilesToUnder5MB(rawFiles);

      setState(() {
        _documentImages = [..._documentImages, ...compressed];
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${compressed.length} document image(s) added'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error selecting documents: $e'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _pickSingleDocumentImage() async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: ImageSource.gallery);
      if (pickedFile == null) return;

      final compressed = await _compressToUnder5MB(File(pickedFile.path));
      setState(() {
        _documentImages.add(compressed);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Document image added'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error adding document: $e'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _removePropertyImage(int index) {
    setState(() {
      _propertyImages.removeAt(index);
    });
  }

  void _removeDocumentImage(int index) {
    setState(() {
      _documentImages.removeAt(index);
    });
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isSubmitting = true;
      });

      const String apiUrl = 'https://manailluu.com/api/submit_property.php';

      var request = http.MultipartRequest('POST', Uri.parse(apiUrl));

      Map<String, String> formData = {
        'venture_name':
            _ventureNameController.text, // Changed from property_name
        'property_address': _propertyAddressController.text,
        'property_description': _propertyDescriptionController.text,
        'owner_name': _ownerNameController.text,
        'owner_phone': _ownerPhoneController.text,
        'agent_name': _agentNameController.text,
        'agent_phone': _agentPhoneController.text,
        'source_platform': _selectedSource ?? '',
        'price': _priceController.text,
        'city': _cityController.text,
        'full_address': _fullAddressController.text,
        'venture_type': _selectedVentureType ?? '', // Dropdown selection
        'property_type': 'venture', // Fixed value as "venture"
        'user_id': '1', // Replace with actual user ID
        'status': 'Active',
        'created_at': DateTime.now().toIso8601String(),
      };

      formData.forEach((key, value) {
        if (value.isNotEmpty) {
          request.fields[key] = value;
        }
      });

      // Property Photos (already compressed)
      for (var image in _propertyImages) {
        final imageFile = await http.MultipartFile.fromPath(
          'property_photos[]',
          image.path,
          filename: p.basename(image.path),
        );
        request.files.add(imageFile);
      }

      // Document Images (already compressed)
      for (var document in _documentImages) {
        final documentFile = await http.MultipartFile.fromPath(
          'document_images[]',
          document.path,
          filename: p.basename(document.path),
        );
        request.files.add(documentFile);
      }

      try {
        final response = await request.send();
        final responseBody = await response.stream.bytesToString();
        final jsonResponse = jsonDecode(responseBody);

        setState(() {
          _isSubmitting = false;
        });

        if (response.statusCode == 200 && jsonResponse['status'] == 'success') {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: const [
                  Icon(Icons.check_circle, color: Colors.white),
                  SizedBox(width: 12),
                  Text('Property information submitted successfully!'),
                ],
              ),
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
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
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          );
        }
      } catch (e) {
        setState(() {
          _isSubmitting = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error submitting data: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    }
  }

  void _resetForm() {
    _formKey.currentState!.reset();
    setState(() {
      _selectedVentureType = null;
      _selectedSource = null;
      _propertyImages = [];
      _documentImages = [];
    });

    for (var controller in [
      _ventureNameController, // Changed from property_name
      _propertyAddressController,
      _propertyDescriptionController,
      _ownerNameController,
      _ownerPhoneController,
      _agentNameController,
      _agentPhoneController,
      _priceController,
      _cityController,
      _fullAddressController,
    ]) {
      controller.clear();
    }
  }

  Widget _buildTextField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _labelWithStar(label, required: true),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  spreadRadius: 1,
                  blurRadius: 3,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: TextFormField(
              controller: controller,
              keyboardType: keyboardType,
              maxLines: maxLines,
              decoration: InputDecoration(
                hintText: hint,
                prefixIcon: Icon(icon, color: Colors.blue[600]),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              validator: validator ??
                  (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter $label';
                    }
                    if (label == 'Owner\'s Phone' ||
                        label == 'Agent\'s Phone') {
                      if (value.length != 10) {
                        return 'Enter a valid 10-digit number';
                      }
                    }
                    return null;
                  },
              inputFormatters: (label == 'Owner\'s Phone' ||
                      label == 'Agent\'s Phone' ||
                      label == 'Price')
                  ? [FilteringTextInputFormatter.digitsOnly]
                  : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required String hint,
    required List<String> items,
    required String? value,
    required Function(String?) onChanged,
    required IconData icon,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _labelWithStar(label, required: true),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  spreadRadius: 1,
                  blurRadius: 3,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: DropdownButtonFormField<String>(
              initialValue: value,
              decoration: InputDecoration(
                hintText: hint,
                prefixIcon: Icon(icon, color: Colors.blue[600]),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              items: items.map((String item) {
                return DropdownMenuItem<String>(
                  value: item,
                  child: Text(item),
                );
              }).toList(),
              onChanged: onChanged,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please select $label';
                }
                return null;
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageGrid(List<File> images, Function(int) onRemove) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1,
      ),
      itemCount: images.length,
      itemBuilder: (context, index) {
        return Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: Colors.grey[300]!,
                  width: 2,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(
                  images[index],
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                ),
              ),
            ),
            Positioned(
              top: -8,
              right: -8,
              child: IconButton(
                onPressed: () => onRemove(index),
                icon: const Icon(Icons.cancel),
                color: Colors.red,
                iconSize: 20,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildEmptyState(String message) {
    return Container(
      width: double.infinity,
      height: 100,
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: Colors.grey[300]!,
          style: BorderStyle.solid,
          width: 2,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.image,
            size: 40,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: TextStyle(
              color: Colors.grey[500],
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPropertyPhotosTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _pickSinglePropertyImage,
                icon: const Icon(Icons.add_a_photo),
                label: const Text('Add Photo'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue[600],
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _pickPropertyImages,
                icon: const Icon(Icons.photo_library),
                label: const Text('Multiple Photos'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green[600],
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        if (_propertyImages.isNotEmpty)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Selected Property Photos (${_propertyImages.length})',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 12),
              _buildImageGrid(_propertyImages, _removePropertyImage),
            ],
          )
        else
          _buildEmptyState('No property photos selected'),
      ],
    );
  }

  Widget _buildDocumentsTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _pickSingleDocumentImage,
                icon: const Icon(Icons.add_photo_alternate),
                label: const Text('Add Document'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple[600],
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _pickDocumentImages,
                icon: const Icon(Icons.collections),
                label: const Text('Multiple Documents'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange[600],
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        if (_documentImages.isNotEmpty)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Selected Documents (${_documentImages.length})',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 12),
              _buildImageGrid(_documentImages, _removeDocumentImage),
            ],
          )
        else
          _buildEmptyState('No document images selected'),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Property Information',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.blue[700],
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 30),
                // Form Fields
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.1),
                        spreadRadius: 2,
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      _buildTextField(
                        label: 'Venture Name', // Changed from Property Name
                        hint: 'Enter venture name', // Changed hint
                        controller:
                            _ventureNameController, // Changed controller
                        icon: Icons.home,
                      ),
                      _buildTextField(
                        label: 'Property Address',
                        hint: 'Enter property address',
                        controller: _propertyAddressController,
                        icon: Icons.location_on,
                      ),
                      _buildAddressWithLocation(),
                      _buildLocationField(),
                      _buildTextField(
                        label: 'Property Description',
                        hint: 'Describe the property features',
                        controller: _propertyDescriptionController,
                        icon: Icons.description,
                        maxLines: 3,
                      ),
                      _buildDropdown(
                        label: 'Venture Type',
                        hint: 'Select venture type',
                        items: _ventureTypeOptions,
                        value: _selectedVentureType,
                        onChanged: (String? newValue) {
                          setState(() {
                            _selectedVentureType = newValue;
                          });
                        },
                        icon: Icons.category,
                      ),
                      _buildTextField(
                        label: 'Owner\'s Name',
                        hint: 'Enter owner\'s full name',
                        controller: _ownerNameController,
                        icon: Icons.person,
                      ),
                      _buildTextField(
                        label: 'Owner\'s Phone',
                        hint: 'Enter owner\'s contact number',
                        controller: _ownerPhoneController,
                        icon: Icons.phone,
                        keyboardType: TextInputType.phone,
                      ),
                      _buildTextField(
                        label: 'Agent\'s Name',
                        hint: 'Enter agent\'s full name',
                        controller: _agentNameController,
                        icon: Icons.supervised_user_circle,
                      ),
                      _buildTextField(
                        label: 'Agent\'s Phone',
                        hint: 'Enter agent\'s contact number',
                        controller: _agentPhoneController,
                        icon: Icons.phone,
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: 20),
                      _buildDropdown(
                        label: 'Source Platform',
                        hint: 'Select source platform',
                        items: _sourceOptions,
                        value: _selectedSource,
                        onChanged: (String? newValue) {
                          setState(() {
                            _selectedSource = newValue;
                          });
                        },
                        icon: Icons.share,
                      ),
                      const SizedBox(height: 20),
                      _buildTextField(
                        label: 'Price',
                        hint: 'Enter property price',
                        controller: _priceController,
                        icon: Icons.attach_money,
                        keyboardType: TextInputType.number,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
                // Tabs and Image/Documents
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.1),
                        spreadRadius: 2,
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(15),
                            topRight: Radius.circular(15),
                          ),
                        ),
                        child: TabBar(
                          controller: _tabController,
                          tabs: const [
                            Tab(
                              icon: Icon(Icons.photo_library),
                              text: 'Photos',
                            ),
                            Tab(
                              icon: Icon(Icons.description),
                              text: 'Documents',
                            ),
                          ],
                          labelColor: Colors.blue[700],
                          unselectedLabelColor: Colors.grey[600],
                          indicatorColor: Colors.blue[700],
                          indicatorWeight: 3,
                          labelStyle: const TextStyle(fontSize: 12),
                          unselectedLabelStyle: const TextStyle(fontSize: 12),
                        ),
                      ),
                      Container(
                        height: 400,
                        padding: const EdgeInsets.all(24),
                        child: TabBarView(
                          controller: _tabController,
                          children: [
                            _buildPropertyPhotosTab(),
                            _buildDocumentsTab(),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
                // Submit Button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _isSubmitting ? null : _submitForm,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue[700],
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 3,
                    ),
                    child: Text(
                      _isSubmitting
                          ? 'Submitting...'
                          : 'Submit Property Information',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _ventureNameController.dispose(); // Changed from property_name
    _propertyAddressController.dispose();
    _propertyDescriptionController.dispose();
    _ownerNameController.dispose();
    _ownerPhoneController.dispose();
    _agentNameController.dispose();
    _agentPhoneController.dispose();
    _priceController.dispose();
    _cityController.dispose();
    _fullAddressController.dispose();
    _tabController.dispose();
    super.dispose();
  }
}
