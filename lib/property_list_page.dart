import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
// Ensure these imports match your project structure
import 'package:visit/property_detail_page.dart';
import 'package:visit/propertyfilter.dart';

class PropertyListPage extends StatefulWidget {
  final double minPrice;
  final double maxPrice;
  final double minArea;
  final double maxArea;
  final String selectedFurnishing;
  final String selectedProjectStatus;
  final String selectedListedBy;
  final String selectedSorting;
  final List<String> selectedFlatFacings;
  final List<String> selectedBuildingFacings;
  final bool nearToMainRoad;
  final bool noRoadHit;
  final bool resale;
  final bool newProperty;
  final String builtupArea;
  final String location;
  final String propertyType;
  final String carParking;

  const PropertyListPage({
    super.key,
    required this.minPrice,
    required this.maxPrice,
    required this.minArea,
    required this.maxArea,
    required this.selectedFurnishing,
    required this.selectedProjectStatus,
    required this.selectedListedBy,
    required this.selectedSorting,
    required this.selectedFlatFacings,
    required this.selectedBuildingFacings,
    required this.nearToMainRoad,
    required this.noRoadHit,
    required this.resale,
    required this.newProperty,
    required this.location,
    required this.builtupArea,
    this.propertyType = 'apartments',
    this.carParking = '',
  });

  @override
  State<PropertyListPage> createState() => _PropertyListPageState();
}

class _PropertyListPageState extends State<PropertyListPage>
    with TickerProviderStateMixin {
  List<dynamic> properties = [];
  bool isLoading = true;
  String? errorMessage;
  late AnimationController _animationController;
  late AnimationController _staggerController;
  late String currentPropertyType;
  bool _hasMore = false; // No pagination
  bool _isLoadingMore = false;

  static const Color primaryBlue = Color(0xFF2196F3);
  static const Color primaryBlueDark = Color(0xFF1976D2);
  static const Color accentOrange = Color(0xFFFF9800);
  static const Color surfaceColor = Color(0xFFFAFAFA);
  static const Color cardColor = Colors.white;
  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);
  static const Color textTertiary = Color(0xFF9E9E9E);

  final List<PropertyTypeItem> propertyTypes = [
    PropertyTypeItem('apartments', 'Apartments', Icons.apartment_rounded),
    PropertyTypeItem('individual', 'Individual Houses', Icons.home_rounded),
    PropertyTypeItem('open_plot', 'Open Plots', Icons.landscape_rounded),
    PropertyTypeItem('commercial', 'Commercial', Icons.business_rounded),
    PropertyTypeItem('venture', 'Ventures', Icons.account_balance_rounded),
  ];

  @override
  void initState() {
    super.initState();
    currentPropertyType = widget.propertyType;
    _setupAnimations();
    fetchProperties();
  }

  void _setupAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _staggerController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    _staggerController.dispose();
    super.dispose();
  }

  void _changePropertyType(String newType) {
    if (currentPropertyType != newType) {
      setState(() {
        currentPropertyType = newType;
        isLoading = true;
        errorMessage = null;
        properties = [];
        _hasMore = false;
      });
      _staggerController.reset();
      _animationController.reset();
      fetchProperties();
    }
  }

  Future<void> fetchProperties({bool loadMore = false}) async {
    if (!_hasMore && loadMore) return;

    if (loadMore) {
      setState(() {
        _isLoadingMore = true;
      });
    } else {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });
    }

    try {
      // Build query parameters - ONLY property_type
      final Map<String, String> queryParameters = {
        'property_type': currentPropertyType,
      };

      debugPrint('=== API REQUEST ===');
      debugPrint('Property Type: $currentPropertyType');
      debugPrint('Query Parameters: $queryParameters');

      final uri = Uri.https(
        'manailluu.com',
        '/api/view_properties_api.php',
        queryParameters,
      );

      debugPrint('Full URL: $uri');

      final response = await http.get(uri).timeout(const Duration(seconds: 30));

      debugPrint('=== API RESPONSE ===');
      debugPrint('Status Code: ${response.statusCode}');
      debugPrint('Response Body: ${response.body}');

      await _handleResponse(response, loadMore);
    } catch (e) {
      debugPrint('=== API ERROR ===');
      debugPrint('Error: $e');

      setState(() {
        isLoading = false;
        _isLoadingMore = false;
        errorMessage =
            'Unable to load properties. Please check your internet connection and try again.';
      });
    }
  }

  Future<void> _handleResponse(http.Response response, bool loadMore) async {
    if (response.statusCode == 200) {
      try {
        final jsonBody = json.decode(response.body);

        if (jsonBody['status'] == 'success') {
          final List<dynamic> fetchedProperties =
              (jsonBody['data'] as List?) ?? [];

          debugPrint(
              'Successfully fetched ${fetchedProperties.length} properties');

          setState(() {
            if (loadMore) {
              properties.addAll(fetchedProperties);
            } else {
              properties = fetchedProperties;
            }
            isLoading = false;
            _isLoadingMore = false;
            // Since we removed pagination, always set hasMore to false
            _hasMore = false;
            errorMessage = null;
          });

          if (!loadMore && fetchedProperties.isNotEmpty) {
            _animationController.forward();
            _staggerController.forward();
          }

          // If no properties found, show helpful message
          if (!loadMore && fetchedProperties.isEmpty) {
            setState(() {
              errorMessage = jsonBody['message'] ??
                  'No ${_getPropertyTypeDisplay().toLowerCase()} found.';
            });
          }
        } else {
          setState(() {
            isLoading = false;
            _isLoadingMore = false;
            errorMessage = jsonBody['message'] ??
                'No properties found matching your criteria.';
          });
        }
      } catch (e) {
        debugPrint('JSON Parse Error: $e');
        setState(() {
          isLoading = false;
          _isLoadingMore = false;
          errorMessage = 'Failed to parse server response.';
        });
      }
    } else if (response.statusCode == 404) {
      setState(() {
        isLoading = false;
        _isLoadingMore = false;
        errorMessage = 'Server endpoint not found. Please contact support.';
      });
    } else {
      setState(() {
        isLoading = false;
        _isLoadingMore = false;
        errorMessage =
            'Server error (${response.statusCode}). Please try again later.';
      });
    }
  }

  String _getPropertyTypeDisplay() {
    final type = propertyTypes.firstWhere(
      (t) => t.key == currentPropertyType,
      orElse: () => propertyTypes[0],
    );
    return type.displayName;
  }

  IconData _getPropertyTypeIcon() {
    final type = propertyTypes.firstWhere(
      (t) => t.key == currentPropertyType,
      orElse: () => propertyTypes[0],
    );
    return type.icon;
  }

  Widget _buildPropertyTypeSelector() {
    return Container(
      height: 60,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        itemCount: propertyTypes.length,
        itemBuilder: (context, index) {
          final type = propertyTypes[index];
          final isSelected = currentPropertyType == type.key;

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => _changePropertyType(type.key),
                borderRadius: BorderRadius.circular(20),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected ? primaryBlue : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color:
                          isSelected ? primaryBlueDark : Colors.grey.shade300,
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        type.icon,
                        size: 18,
                        color: isSelected ? Colors.white : textSecondary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        type.displayName,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w600,
                          color: isSelected ? Colors.white : textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPropertyCard(dynamic property, int index) {
    final propertyType = currentPropertyType.toLowerCase();

    switch (propertyType) {
      case 'apartments':
        return _buildApartmentCard(property, index);
      case 'individual':
        return _buildIndividualHouseCard(property, index);
      case 'open_plot':
        return _buildOpenPlotCard(property, index);
      case 'commercial':
        return _buildCommercialCard(property, index);
      case 'venture':
        return _buildVenturesCard(property, index);
      default:
        return _buildFallbackCard(property, index);
    }
  }

  Widget _buildApartmentCard(dynamic property, int index) {
    final images = property['images'];
    final imageUrl =
        (images is List && images.isNotEmpty) ? images[0]?.toString() : null;
    final price = property['price_for_flat']?.toString() ??
        property['price']?.toString() ??
        'Price on Request';
    final bhk = property['bhk']?.toString() ?? '';
    final builtupArea = property['builtup_area']?.toString() ?? '';
    final location = property['area']?.toString() ??
        property['location']?.toString() ??
        'Unknown Location';
    final condition = property['condition']?.toString() ?? '';
    final propertyName = property['project_name']?.toString() ?? 'Apartment';
    final uds = property['uds']?.toString() ?? '';
    final amenities = property['amenities']?.toString() ?? '';
    final flatFacing = property['flatFacing']?.toString() ??
        ''; // Note: this is 'flatFacing' from API

    return _buildBaseCard(
      property: property,
      index: index,
      imageUrl: imageUrl,
      propertyName: propertyName,
      location: location,
      condition: condition,
      price: price,
      details: [
        if (bhk.isNotEmpty)
          DetailItem(Icons.hotel, _formatBhkWithFacing(bhk, flatFacing), ""),
        if (builtupArea.isNotEmpty)
          DetailItem(Icons.square_foot, builtupArea, "sq.ft"),
        if (uds.isNotEmpty) DetailItem(Icons.landscape_outlined, uds, "UDS"),
        if (amenities.isNotEmpty)
          DetailItem(Icons.star, _truncateAmenities(amenities), ""),
      ],
    );
  }

  Widget _buildIndividualHouseCard(dynamic property, int index) {
    final images = property['images'];
    final imageUrl =
        (images is List && images.isNotEmpty) ? images[0]?.toString() : null;
    final price = property['price']?.toString() ??
        property['total_price']?.toString() ??
        'Price on Request';
    final sqYard = property['sq_yard']?.toString() ??
        property['plot_size']?.toString() ??
        '';
    final location = property['area']?.toString() ??
        property['location']?.toString() ??
        'Unknown Location';
    final condition = property['condition']?.toString() ?? '';
    final propertyName = property['project_name']?.toString() ??
        property['name']?.toString() ??
        'Individual House';
    final amenities = property['amenities']?.toString() ?? '';

    return _buildBaseCard(
      property: property,
      index: index,
      imageUrl: imageUrl,
      propertyName: propertyName,
      location: location,
      condition: condition,
      price: price,
      details: [
        if (sqYard.isNotEmpty) DetailItem(Icons.square_foot, sqYard, "sq.yd"),
        if (amenities.isNotEmpty)
          DetailItem(Icons.star, _truncateAmenities(amenities), ""),
      ],
    );
  }

  Widget _buildOpenPlotCard(dynamic property, int index) {
    final images = property['images'];
    final imageUrl =
        (images is List && images.isNotEmpty) ? images[0]?.toString() : null;
    final price = property['price']?.toString() ??
        property['total_price']?.toString() ??
        'Price on Request';
    final sqYard = property['sq_yard']?.toString() ??
        property['plot_size']?.toString() ??
        '';
    final location = property['area']?.toString() ??
        property['location']?.toString() ??
        'Unknown Location';
    final condition = property['condition']?.toString() ?? '';
    final ventureType = property['venture_type']?.toString() ??
        property['name']?.toString() ??
        '';
    final propertyName = ventureType.isNotEmpty ? ventureType : 'Open Plot';
    final amenities = property['amenities']?.toString() ?? '';

    return _buildBaseCard(
      property: property,
      index: index,
      imageUrl: imageUrl,
      propertyName: propertyName,
      location: location,
      condition: condition,
      price: price,
      details: [
        if (sqYard.isNotEmpty) DetailItem(Icons.square_foot, sqYard, "sq.yd"),
        if (amenities.isNotEmpty)
          DetailItem(Icons.star, _truncateAmenities(amenities), ""),
      ],
    );
  }

  Widget _buildCommercialCard(dynamic property, int index) {
    final images = property['images'];
    final imageUrl =
        (images is List && images.isNotEmpty) ? images[0]?.toString() : null;
    final price = property['price']?.toString() ??
        property['total_price']?.toString() ??
        'Price on Request';
    final sqFeet = property['square_feet']?.toString() ??
        property['area_size']?.toString() ??
        '';
    final location = property['area']?.toString() ??
        property['location']?.toString() ??
        'Unknown Location';
    final condition = property['condition']?.toString() ?? '';
    final locationType = property['location_type']?.toString() ??
        property['type']?.toString() ??
        '';
    final propertyName =
        locationType.isNotEmpty ? locationType : 'Commercial Property';
    final amenities = property['amenities']?.toString() ?? '';

    return _buildBaseCard(
      property: property,
      index: index,
      imageUrl: imageUrl,
      propertyName: propertyName,
      location: location,
      condition: condition,
      price: price,
      details: [
        if (sqFeet.isNotEmpty) DetailItem(Icons.square_foot, sqFeet, "sq.ft"),
        if (amenities.isNotEmpty)
          DetailItem(Icons.star, _truncateAmenities(amenities), ""),
      ],
    );
  }

  Widget _buildVenturesCard(dynamic property, int index) {
    final images = property['images'];
    final imageUrl =
        (images is List && images.isNotEmpty) ? images[0]?.toString() : null;
    final price = property['price']?.toString() ??
        property['total_price']?.toString() ??
        'Price on Request';
    final sqYard = property['sq_yard']?.toString() ??
        property['plot_size']?.toString() ??
        '';
    final location = property['area']?.toString() ??
        property['location']?.toString() ??
        'Unknown Location';
    final condition = property['condition']?.toString() ?? '';
    final ventureName = property['venture_name']?.toString() ??
        property['name']?.toString() ??
        property['project_name']?.toString() ??
        '';
    final propertyName = ventureName.isNotEmpty ? ventureName : 'Venture Plot';
    final amenities = property['amenities']?.toString() ?? '';

    return _buildBaseCard(
      property: property,
      index: index,
      imageUrl: imageUrl,
      propertyName: propertyName,
      location: location,
      condition: condition,
      price: price,
      details: [
        if (sqYard.isNotEmpty) DetailItem(Icons.square_foot, sqYard, "sq.yd"),
        if (amenities.isNotEmpty)
          DetailItem(Icons.star, _truncateAmenities(amenities), ""),
      ],
    );
  }

  Widget _buildFallbackCard(dynamic property, int index) {
    final images = property['images'];
    final imageUrl =
        (images is List && images.isNotEmpty) ? images[0]?.toString() : null;
    final price = property['price']?.toString() ??
        property['total_price']?.toString() ??
        'Price on Request';
    final area = property['area']?.toString() ??
        property['location']?.toString() ??
        'Unknown Location';
    final condition = property['condition']?.toString() ?? '';
    final propertyName = property['name']?.toString() ??
        property['project_name']?.toString() ??
        'Property';
    final size = property['size']?.toString() ??
        property['sq_yard']?.toString() ??
        property['square_feet']?.toString() ??
        '';
    final amenities = property['amenities']?.toString() ?? '';

    return _buildBaseCard(
      property: property,
      index: index,
      imageUrl: imageUrl,
      propertyName: propertyName,
      location: area,
      condition: condition,
      price: price,
      details: [
        if (size.isNotEmpty) DetailItem(Icons.square_foot, size, "Size"),
        if (amenities.isNotEmpty)
          DetailItem(Icons.star, _truncateAmenities(amenities), ""),
      ],
    );
  }

  String _truncateAmenities(String amenities) {
    final items = amenities.split(',').map((e) => e.trim()).toList();
    return items.take(2).join(', ');
  }

  // NEW: Format BHK with facing in a single line
  String _formatBhkWithFacing(String bhk, String flatFacing) {
    String formattedBhk = bhk;

    // Remove duplicate "BHK" if present
    if (formattedBhk.toLowerCase().contains('bhk')) {
      formattedBhk = formattedBhk
          .replaceAll(RegExp(r'bhk', caseSensitive: false), '')
          .trim();
      formattedBhk = '$formattedBhk BHK';
    }

    // Add facing if available
    if (flatFacing.isNotEmpty) {
      final formattedFacing = _formatFlatFacing(flatFacing);
      return '$formattedBhk • $formattedFacing';
    }

    return formattedBhk;
  }

  String _formatFlatFacing(String flatFacing) {
    // Format the flat facing text to be more readable
    if (flatFacing.isEmpty) return '';

    // Handle common formats and make them more user-friendly
    final formatted = flatFacing
        .replaceAll('_', ' ')
        .replaceAll('-', ' ')
        .toLowerCase()
        .split(' ')
        .map((word) =>
            word.isNotEmpty ? word[0].toUpperCase() + word.substring(1) : '')
        .join(' ');

    return formatted;
  }

  Widget _buildBaseCard({
    required dynamic property,
    required int index,
    required String? imageUrl,
    required String propertyName,
    required String location,
    required String condition,
    required String price,
    required List<DetailItem> details,
  }) {
    return AnimatedBuilder(
      animation: _staggerController,
      builder: (context, child) {
        final animationValue = Curves.easeOutCubic.transform(
            (_staggerController.value - (index * 0.1)).clamp(0.0, 1.0));
        return Transform.translate(
          offset: Offset(0, 30 * (1 - animationValue)),
          child: Opacity(opacity: animationValue, child: child),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
        child: Material(
          elevation: 2,
          borderRadius: BorderRadius.circular(20),
          shadowColor: Colors.black.withOpacity(0.08),
          color: cardColor,
          child: InkWell(
            onTap: () => _navigateToDetail(property),
            borderRadius: BorderRadius.circular(20),
            splashColor: primaryBlue.withOpacity(0.1),
            highlightColor: primaryBlue.withOpacity(0.05),
            child: Container(
              constraints: const BoxConstraints(minHeight: 140),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Colors.grey.shade100,
                  width: 1,
                ),
              ),
              child: IntrinsicHeight(
                child: Row(
                  children: [
                    _buildImageSection(imageUrl, condition, index),
                    Expanded(
                      child: _buildContentSection(
                        property: property,
                        propertyName: propertyName,
                        price: price,
                        location: location,
                        details: details,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImageSection(String? imageUrl, String condition, int index) {
    return ClipRRect(
      borderRadius: const BorderRadius.only(
        topLeft: Radius.circular(20),
        bottomLeft: Radius.circular(20),
      ),
      child: SizedBox(
        width: 140,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (imageUrl != null && imageUrl.isNotEmpty)
              Hero(
                tag: 'property_${imageUrl}_$index',
                child: Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      _buildImagePlaceholder(),
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return _buildImageLoading();
                  },
                ),
              )
            else
              _buildImagePlaceholder(),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withOpacity(0.1),
                    Colors.black.withOpacity(0.4),
                  ],
                  stops: const [0.0, 0.6, 1.0],
                ),
              ),
            ),
            if (condition.isNotEmpty)
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getConditionColor(condition),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: _getConditionColor(condition).withOpacity(0.3),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    condition.toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
            Positioned(
              bottom: 12,
              right: 12,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.9),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: IconButton(
                  icon: const Icon(Icons.favorite_border, size: 18),
                  onPressed: () {},
                  color: textSecondary,
                  padding: const EdgeInsets.all(6),
                  constraints:
                      const BoxConstraints(minWidth: 32, minHeight: 32),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePlaceholder() {
    return Container(
      color: Colors.grey.shade100,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.business,
            size: 32,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 8),
          Text(
            'No Image',
            style: TextStyle(
              color: Colors.grey.shade500,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageLoading() {
    return Container(
      color: Colors.grey.shade100,
      child: const Center(
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(primaryBlue),
        ),
      ),
    );
  }

  Widget _buildContentSection({
    required dynamic property,
    required String propertyName,
    required String price,
    required String location,
    required List<DetailItem> details,
  }) {
    final propertyId = property['id']?.toString() ?? 'N/A';

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Property ID - HIGHLIGHTED and moved to top
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [primaryBlue.withOpacity(0.9), primaryBlueDark],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: primaryBlue.withOpacity(0.3),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.fingerprint,
                      size: 14,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'ID: $propertyId',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),

              // Property Name
              Text(
                propertyName,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: textPrimary,
                  height: 1.2,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),

              // Location
              Row(
                children: [
                  const Icon(Icons.location_on_outlined,
                      size: 12, color: textSecondary),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      location,
                      style: const TextStyle(
                        fontSize: 12,
                        color: textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (details.isNotEmpty)
            Column(
              children: [
                const SizedBox(height: 8),
                ...details.map((detail) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: _buildDetailRow(
                          detail.icon, detail.value, detail.suffix),
                    )),
              ],
            ),
          Column(
            children: [
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Price',
                          style: TextStyle(
                            fontSize: 10,
                            color: textTertiary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          price == 'Price on Request'
                              ? price
                              : "₹ ${_formatPrice(price)}",
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: primaryBlueDark,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [primaryBlue, primaryBlueDark],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: primaryBlue.withOpacity(0.3),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => _navigateToDetail(property),
                        child: const Padding(
                          padding:
                              EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'View',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(width: 3),
                              Icon(Icons.arrow_forward_ios,
                                  color: Colors.white, size: 10),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String value, String suffix) {
    // Check if this is the BHK row with facing (contains •)
    final bool isBhkWithFacing = value.contains('•');

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: primaryBlue.withOpacity(0.1),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Icon(icon, size: 10, color: primaryBlue),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: isBhkWithFacing
              ? _buildBhkWithFacingRow(value)
              : RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: value,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: textPrimary,
                        ),
                      ),
                      if (suffix.isNotEmpty)
                        TextSpan(
                          text: ' $suffix',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: textSecondary,
                          ),
                        ),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
        ),
      ],
    );
  }

  // NEW: Special builder for BHK with facing to highlight both parts
  Widget _buildBhkWithFacingRow(String value) {
    final parts = value.split('•');
    final bhkPart = parts[0].trim();
    final facingPart = parts.length > 1 ? parts[1].trim() : '';

    return RichText(
      text: TextSpan(
        children: [
          // BHK part - bold and primary color
          TextSpan(
            text: bhkPart,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: primaryBlueDark,
            ),
          ),
          // Separator
          if (facingPart.isNotEmpty)
            const TextSpan(
              text: ' • ',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: textSecondary,
              ),
            ),
          // Facing part - highlighted with accent color
          if (facingPart.isNotEmpty)
            TextSpan(
              text: facingPart,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: accentOrange,
                fontStyle: FontStyle.italic,
              ),
            ),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  String _formatPrice(String price) {
    if (price == 'Price on Request' || price == 'N/A') return price;
    try {
      final numPrice = double.parse(price.replaceAll(',', ''));
      if (numPrice >= 10000000) {
        return '${(numPrice / 10000000).toStringAsFixed(1)} Cr';
      } else if (numPrice >= 100000) {
        return '${(numPrice / 100000).toStringAsFixed(1)} L';
      }
      return price;
    } catch (_) {
      return price;
    }
  }

  Color _getConditionColor(String condition) {
    switch (condition.toLowerCase()) {
      case 'new':
        return const Color(0xFF4CAF50);
      case 'resale':
        return accentOrange;
      case 'under construction':
        return const Color(0xFF2196F3);
      case 'ready to move':
        return const Color(0xFF9C27B0);
      case 'rental':
        return const Color(0xFFE91E63);
      case 'sale':
        return const Color(0xFF4CAF50);
      case 'development':
        return const Color(0xFFFF5722);
      default:
        return const Color(0xFF607D8B);
    }
  }

  void _navigateToDetail(dynamic property) {
    final propertyId = property['id']?.toString() ?? '';
    if (propertyId.isEmpty) {
      debugPrint('Invalid property ID for navigation: ${property['id']}');
      return;
    }

    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            PropertyDetailPage(
          propertyId: propertyId, // Pass the string ID directly
        ),
        transitionDuration: const Duration(milliseconds: 400),
        reverseTransitionDuration: const Duration(milliseconds: 300),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(1.0, 0.0),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            )),
            child: FadeTransition(opacity: animation, child: child),
          );
        },
      ),
    );
  }

  Widget _buildSuggestionItem(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 14,
                color: textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Map<String, dynamic> _getPropertyTypeSuggestions(String propertyType) {
    switch (propertyType) {
      case 'commercial':
        return {
          'priceRange': '1Cr - 10Cr+',
          'areaRange': '500 - 10,000+ sq.ft',
          'suggestions': [
            'Commercial properties typically start at 1 crore',
            'Consider prime business locations',
            'Look for properties with good accessibility'
          ]
        };
      case 'apartments':
        return {
          'priceRange': '20L - 2Cr+',
          'areaRange': '500 - 3,000 sq.ft',
          'suggestions': [
            '2-3 BHK apartments are most common',
            'Check for amenities like parking, security',
            'Consider proximity to workplaces/schools'
          ]
        };
      case 'individual':
        return {
          'priceRange': '50L - 5Cr+',
          'areaRange': '1,000 - 5,000 sq.ft',
          'suggestions': [
            'Individual houses offer more privacy',
            'Check land ownership documents carefully',
            'Consider maintenance costs'
          ]
        };
      case 'open_plot':
        return {
          'priceRange': '10L - 2Cr+',
          'areaRange': '100 - 10,000+ sq.yd',
          'suggestions': [
            'Verify land use permissions',
            'Check for clear titles',
            'Consider development potential'
          ]
        };
      case 'venture':
        return {
          'priceRange': '5L - 1Cr+',
          'areaRange': '50 - 5,000+ sq.yd',
          'suggestions': [
            'Verify developer reputation',
            'Check layout approval status',
            'Consider infrastructure development'
          ]
        };
      default:
        return {
          'priceRange': 'Varies',
          'areaRange': 'Varies',
          'suggestions': ['Try adjusting your search criteria']
        };
    }
  }

  Widget _buildEmptyState() {
    final suggestions = _getPropertyTypeSuggestions(currentPropertyType);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: primaryBlue.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.search_off_rounded,
                size: 64,
                color: primaryBlue.withOpacity(0.7),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'No ${_getPropertyTypeDisplay()} Found',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  const Text(
                    'Typical Price Range:',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '₹ ${suggestions['priceRange']}',
                    style: const TextStyle(
                      fontSize: 14,
                      color: textSecondary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Suggestions:',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...(suggestions['suggestions'] as List<String>)
                      .map((suggestion) => _buildSuggestionItem(suggestion)),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: () async {
                    setState(() {
                      isLoading = true;
                      errorMessage = null;
                    });
                    _staggerController.reset();
                    _animationController.reset();
                    await fetchProperties();
                  },
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Try Again'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryBlue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            const PropertyFilterPage(category: 'Filter'),
                      ),
                    );
                  },
                  icon: const Icon(Icons.tune_rounded),
                  label: const Text('Adjust Filters'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: primaryBlue,
                    side: BorderSide(color: primaryBlue),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.error_outline_rounded,
                size: 64,
                color: Colors.red.shade400,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Something Went Wrong',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                errorMessage ??
                    'An unexpected error occurred while loading properties.',
                style: const TextStyle(
                  fontSize: 16,
                  color: textSecondary,
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () async {
                setState(() {
                  isLoading = true;
                  errorMessage = null;
                });
                _staggerController.reset();
                _animationController.reset();
                await fetchProperties();
              },
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryBlue,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                elevation: 4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            strokeWidth: 3,
            valueColor: AlwaysStoppedAnimation<Color>(primaryBlue),
          ),
          SizedBox(height: 24),
          Text(
            'Finding Properties...',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: textPrimary,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Please wait while we search for the best options',
            style: TextStyle(
              fontSize: 14,
              color: textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = widget.location.trim();
    return Scaffold(
      backgroundColor: surfaceColor,
      appBar: AppBar(
        title: Text(
          _getPropertyTypeDisplay(),
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 20),
        ),
        backgroundColor: Colors.white,
        foregroundColor: textPrimary,
        elevation: 0,
        centerTitle: false,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: Colors.grey.shade200),
        ),
        actions: [
          if (!isLoading)
            IconButton(
              icon: const Icon(Icons.tune_rounded),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        const PropertyFilterPage(category: 'Filter'),
                  ),
                );
              },
              tooltip: 'Filter',
            ),
          if (!isLoading)
            IconButton(
              icon: const Icon(Icons.refresh_rounded),
              onPressed: () async {
                setState(() {
                  isLoading = true;
                  errorMessage = null;
                });
                _staggerController.reset();
                _animationController.reset();
                await fetchProperties();
              },
              tooltip: 'Refresh',
            ),
        ],
      ),
      body: Column(
        children: [
          _buildPropertyTypeSelector(),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                setState(() {
                  isLoading = true;
                  errorMessage = null;
                });
                _staggerController.reset();
                _animationController.reset();
                await fetchProperties();
              },
              color: primaryBlue,
              child: isLoading
                  ? _buildLoadingState()
                  : errorMessage != null
                      ? _buildErrorState()
                      : properties.isEmpty
                          ? _buildEmptyState()
                          : Column(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(16),
                                  color: Colors.white,
                                  child: Row(
                                    children: [
                                      Icon(
                                        _getPropertyTypeIcon(),
                                        size: 20,
                                        color: primaryBlue,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        '${properties.length} ${properties.length == 1 ? 'Property' : 'Properties'} Found',
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                          color: textPrimary,
                                        ),
                                      ),
                                      const Spacer(),
                                      if (loc.isNotEmpty)
                                        Flexible(
                                          child: Text(
                                            'in $loc',
                                            style: const TextStyle(
                                              fontSize: 14,
                                              color: textSecondary,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  child: ListView.builder(
                                    padding: const EdgeInsets.only(
                                        top: 8, bottom: 16),
                                    itemCount: properties.length,
                                    itemBuilder: (context, index) {
                                      return _buildPropertyCard(
                                          properties[index], index);
                                    },
                                  ),
                                ),
                              ],
                            ),
            ),
          ),
        ],
      ),
    );
  }
}

class PropertyTypeItem {
  final String key;
  final String displayName;
  final IconData icon;

  PropertyTypeItem(this.key, this.displayName, this.icon);
}

class DetailItem {
  final IconData icon;
  final String value;
  final String suffix;

  DetailItem(this.icon, this.value, this.suffix);
}
