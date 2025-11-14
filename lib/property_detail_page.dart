import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'edit_property.dart';

void main() {
  runApp(const MyApp());
}

/// ---------- APP SHELL ----------
class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mana Illuu',
      theme: ThemeData(
        useMaterial3: false,
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.grey[50],
      ),
      home: const PropertyListPage(),
    );
  }
}

/// ---------- API + PARSING HELPERS ----------
String s(dynamic v) => (v ?? '').toString();
String sOrEmpty(dynamic v) {
  final t = (v ?? '').toString();
  if (t == 'null') return '';
  return t;
}

List<String> listOfStrings(dynamic v) {
  if (v is List) {
    return v
        .map((e) => e.toString())
        .where((e) => e.trim().isNotEmpty)
        .toList();
  }
  if (v is String && v.trim().isNotEmpty) {
    // Try JSON array first
    try {
      final arr = json.decode(v);
      if (arr is List) {
        return arr
            .map((e) => e.toString())
            .where((e) => e.trim().isNotEmpty)
            .toList();
      }
    } catch (_) {}
    // Fallback: comma-separated values
    return v
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }
  return const [];
}

Future<List<Map<String, dynamic>>> fetchProperties({
  int limit = 20,
  int offset = 0,
  String propertyType = '',
  String location = '',
}) async {
  final uri = Uri.parse('https://manailluu.com/api/view_properties_api.php');

  // Build query parameters
  final Map<String, String> queryParams = {
    'limit': limit.toString(),
    'offset': offset.toString(),
  };

  // Add optional filters
  if (propertyType.isNotEmpty) {
    queryParams['property_type'] = propertyType;
  }
  if (location.isNotEmpty) {
    queryParams['location'] = location;
  }

  final finalUri = uri.replace(queryParameters: queryParams);

  try {
    final res =
        await http.get(finalUri, headers: {'Accept': 'application/json'});

    if (res.statusCode != 200) {
      throw Exception('API error ${res.statusCode}');
    }

    final decoded = json.decode(res.body);

    // Handle API response structure
    if (decoded is Map && decoded['status'] == 'success') {
      if (decoded['data'] is List) {
        return List<Map<String, dynamic>>.from(decoded['data']);
      }
    }

    if (decoded is Map && decoded['status'] == 'error') {
      throw Exception(decoded['message'] ?? 'Unknown API error');
    }

    return [];
  } catch (e) {
    throw Exception('Network error: $e');
  }
}

// FIXED: Updated API integration with proper property_id parameter
Future<Map<String, dynamic>> fetchPropertyById(String propertyId) async {
  final uri = Uri.parse(
      'https://manailluu.com/api/view_property_by_id_api.php?property_id=$propertyId');

  debugPrint('=== FETCHING PROPERTY DETAILS ===');
  debugPrint('Property ID: $propertyId');
  debugPrint('Full URL: $uri');

  try {
    final res = await http.get(uri, headers: {'Accept': 'application/json'});

    debugPrint('=== API RESPONSE ===');
    debugPrint('Status Code: ${res.statusCode}');
    debugPrint('Response Body: ${res.body}');

    if (res.statusCode != 200) {
      throw Exception('API error ${res.statusCode}');
    }

    final decoded = json.decode(res.body);

    // Handle API response structure
    if (decoded is Map && decoded['status'] == 'success') {
      if (decoded['data'] is Map) {
        debugPrint('Successfully fetched property data');
        return Map<String, dynamic>.from(decoded['data']);
      } else if (decoded['data'] is List &&
          (decoded['data'] as List).isNotEmpty) {
        debugPrint('Data is List, using first element');
        return Map<String, dynamic>.from(decoded['data'][0]);
      }
    }

    if (decoded is Map && decoded['status'] == 'error') {
      throw Exception(decoded['message'] ?? 'Unknown API error');
    }

    throw Exception('Invalid API response structure');
  } catch (e) {
    debugPrint('=== API ERROR ===');
    debugPrint('Error: $e');
    throw Exception('Failed to fetch property: $e');
  }
}

PropertyDetailPage buildPropertyDetailFromApi(Map<String, dynamic> p) {
  return PropertyDetailPage(
    propertyId: sOrEmpty(p['id'] ?? p['property_id']),
    price: sOrEmpty(p['price_for_flat']),
    description: sOrEmpty(p['remarks']),
    bhk: sOrEmpty(p['bhk']),
    location: sOrEmpty(p['area']),
    date: sOrEmpty(p['created_at']),
    images: listOfStrings(p['images']),
    builtup_area: sOrEmpty(p['builtup_area']),
    car_parking: sOrEmpty(p['car_parking']),
    furnishing: sOrEmpty(p['furnishing']),
    projectStatus: sOrEmpty(p['status']),
    listedBy: sOrEmpty(
        p['agent_name'].toString().isNotEmpty ? p['agent_name'] : 'Owner'),
    facing: sOrEmpty(p['flatFacing']),
    carpet_area: sOrEmpty(p['carpet_area']),
    maintenance: sOrEmpty(p['maintenance_charges']),
    totalFloors: sOrEmpty(p['total_floors']),
    floorNo: sOrEmpty((p['apartment_floor']?.toString().isNotEmpty ?? false)
        ? p['apartment_floor']
        : p['floor']),
    projectName: sOrEmpty(p['project_name']),
    pricepersqfeet: sOrEmpty(p['price_sq_feet']),
    uds: sOrEmpty(p['uds']),
    area: sOrEmpty(p['area']),
    buildernumber: sOrEmpty(p['builder_phone']),
    community_type: sOrEmpty(p['community_type']),
    verified_property: sOrEmpty(p['verified_property']),
    rera_approval: sOrEmpty(p['rera_approval']),
    rera_no: sOrEmpty(p['rera_no']),
    priority: sOrEmpty(p['priority']),
    resale_age: sOrEmpty(p['resale_age']),
    completion_duration: sOrEmpty(p['completion_duration']),
    near_main_road: sOrEmpty(p['near_main_road']),
    property_in_loan: sOrEmpty(p['property_in_loan'] ?? p['propertyInLoan']),
    square_feet: sOrEmpty(p['square_feet']),
    owner_name: sOrEmpty(p['owner_name']),
    owner_phone: sOrEmpty(p['owner_phone']),
    builder_name: sOrEmpty(p['builder_name']),
    builder_phone: sOrEmpty(p['builder_phone']),
    builder_phones: listOfStrings(p['builder_phones']),
    supervisor_name: sOrEmpty(p['supervisor_name']),
    supervisor_phone: sOrEmpty(p['supervisor_phone']),
    total_flats: sOrEmpty(p['total_flats']),
    agent_name: sOrEmpty(p['agent_name']),
    agent_phone: sOrEmpty(p['agent_phone']),
    gst_charges: sOrEmpty(p['gst_charges']),
    labourence_charges: sOrEmpty(p['labourence_charges']),
    registration_fee: sOrEmpty(p['registration_fee']),
    carpus_fund: sOrEmpty(p['carpus_fund']),
    maintenance_charges: sOrEmpty(p['maintenance_charges']),
    bank_name: sOrEmpty(p['bank_name']),
    loan_amount: sOrEmpty(p['loan_amount']),
    building_facing: sOrEmpty(p['building_facing']),
    building_entrance_facing: sOrEmpty(p['building_entrance_facing']),
    total_no_of_floors: sOrEmpty(p['total_no_of_floors']),
    floors_available: sOrEmpty(p['floors_available']),
    total_flats_available: sOrEmpty(p['total_flats_available']),
    car_parking_count: sOrEmpty(p['car_parking_count']),
    price_sq_feet: sOrEmpty(p['price_sq_feet']),
    price_for_flat: sOrEmpty(p['price_for_flat']),
    apartment_address: sOrEmpty(p['apartment_address']),
    apartment_floor: sOrEmpty(p['apartment_floor']),
    road_hit: sOrEmpty(p['road_hit']),
    muncipal_water: sOrEmpty(p['muncipal_water']),
    gst: sOrEmpty(p['gst']),
    brochure_images: listOfStrings(p['brochure_images']),
    condition: sOrEmpty(p['condition']),
    property_type: sOrEmpty(p['property_type']),
    mapLink: sOrEmpty(p['mapLink']),
    videoLink: sOrEmpty(p['videoLink']),
    amenitiesRaw: sOrEmpty(p['amenities']),
    amenities: listOfStrings(p['amenities']),
    id: sOrEmpty(p['id'] ?? p['property_id']),
    user_id: sOrEmpty(p['user_id']),
    city: sOrEmpty(p['city']),
    location_type: sOrEmpty(p['location_type']),
    individual_house_type: sOrEmpty(p['individual_house_type']),
    sq_yard: sOrEmpty(p['sq_yard']),
    msouth: sOrEmpty(p['msouth']),
    mnorth: sOrEmpty(p['mnorth']),
    meast: sOrEmpty(p['meast']),
    mwest: sOrEmpty(p['mwest']),
    rental_value: sOrEmpty(p['rental_value']),
    sale_type: sOrEmpty(p['sale_type']),
    rental_income: sOrEmpty(p['rental_income']),
    referance_name: sOrEmpty(p['referance_name']),
    referance_phone: sOrEmpty(p['referance_phone']),
    bank_loan_facility: sOrEmpty(p['bank_loan_facility']),
    venture_type: sOrEmpty(p['venture_type']),
    approval_type: sOrEmpty(p['approval_type']),
    distance_to_mainroad: sOrEmpty(p['distance_to_mainroad']),
    monthly_rent: sOrEmpty(p['monthly_rent']),
    development_for: sOrEmpty(p['development_for']),
    owner_type: sOrEmpty(p['owner_type']),
    builder_ratio: sOrEmpty(p['builder_ratio']),
    land_owner_ratio: sOrEmpty(p['land_owner_ratio']),
    advance_expectation: sOrEmpty(p['advance_expectation']),
    lease_years: sOrEmpty(p['lease_years']),
    venture_name: sOrEmpty(p['venture_name']),
    project_features: sOrEmpty(p['project_features']),
    coordinator_name: sOrEmpty(p['coordinator_name']),
    coordinator_phone: sOrEmpty(p['coordinator_phone']),
    source_platform: sOrEmpty(p['source_platform']),
    price_per_sq_yard: sOrEmpty(p['price_per_sq_yard']),
    ground_floor: sOrEmpty(p['ground_floor']),
    first_floor: sOrEmpty(p['first_floor']),
    second_floor: sOrEmpty(p['second_floor']),
    third_floor: sOrEmpty(p['third_floor']),
    pent_house: sOrEmpty(p['pent_house']),
    total_floors_available: sOrEmpty(p['total_floors_available']),
    total_floots_available: sOrEmpty(p['total_floots_available']),
  );
}

/// ---------- LIST PAGE ----------
class PropertyListPage extends StatefulWidget {
  const PropertyListPage({super.key});
  @override
  State<PropertyListPage> createState() => _PropertyListPageState();
}

class _PropertyListPageState extends State<PropertyListPage> {
  late Future<List<Map<String, dynamic>>> _future;
  String _selectedPropertyType = '';
  final String _selectedLocation = '';

  @override
  void initState() {
    super.initState();
    _future = fetchProperties(limit: 20);
  }

  String _formatPrice(String price) {
    if (price.isEmpty) return 'Price on request';
    final fmt = NumberFormat('#,##,###', 'en_IN');
    try {
      return '₹${fmt.format(double.parse(price.replaceAll(RegExp(r'[^\d.]'), '')))}';
    } catch (_) {
      return price;
    }
  }

  // Get display title from API data
  String _getDisplayTitle(Map<String, dynamic> property) {
    // Use display_title from API if available
    if (property['display_title'] != null &&
        property['display_title'].toString().isNotEmpty &&
        property['display_title'] != 'null') {
      return property['display_title'];
    }

    // Fallback to original logic
    final bhk = sOrEmpty(property['bhk']);
    final area = sOrEmpty(property['area']);
    final propertyType = sOrEmpty(property['property_type']);

    if (bhk.isNotEmpty && area.isNotEmpty) {
      return '$bhk • $area';
    } else if (bhk.isNotEmpty) {
      return bhk;
    } else if (area.isNotEmpty) {
      return area;
    } else {
      return propertyType.isNotEmpty ? propertyType : 'Property';
    }
  }

  // Get display price from API data
  String _getDisplayPrice(Map<String, dynamic> property) {
    // Use display_price from API if available
    if (property['display_price'] != null &&
        property['display_price'].toString().isNotEmpty &&
        property['display_price'] != 'null') {
      return property['display_price'];
    }

    // Fallback to original logic
    return sOrEmpty(property['price_for_flat']);
  }

  // Refresh properties with filters
  void _refreshProperties() {
    setState(() {
      _future = fetchProperties(
        limit: 20,
        propertyType: _selectedPropertyType,
        location: _selectedLocation,
      );
    });
  }

  // Property type filter widget
  Widget _buildPropertyTypeFilter() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: DropdownButtonFormField<String>(
              initialValue:
                  _selectedPropertyType.isEmpty ? null : _selectedPropertyType,
              decoration: InputDecoration(
                labelText: 'Property Type',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12),
              ),
              items: [
                const DropdownMenuItem(value: '', child: Text('All Types')),
                const DropdownMenuItem(
                    value: 'apartments', child: Text('Apartments')),
                const DropdownMenuItem(
                    value: 'commercial', child: Text('Commercial')),
                const DropdownMenuItem(
                    value: 'open_plot', child: Text('Open Plots')),
                const DropdownMenuItem(
                    value: 'individual_house',
                    child: Text('Individual Houses')),
                const DropdownMenuItem(
                    value: 'individual', child: Text('Individual')),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedPropertyType = value ?? '';
                });
                _refreshProperties();
              },
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: _refreshProperties,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Properties'),
        actions: [
          IconButton(
            onPressed: _refreshProperties,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Column(
        children: [
          // Property type filter
          _buildPropertyTypeFilter(),

          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: _future,
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snap.hasError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline,
                            size: 64, color: Colors.red),
                        const SizedBox(height: 16),
                        Text('Error: ${snap.error}'),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _refreshProperties,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }
                final data = snap.data ?? [];
                if (data.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off, size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text('No properties found.'),
                      ],
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: data.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, i) {
                    final p = data[i];
                    final images = listOfStrings(p['images']);
                    final thumb = images.isNotEmpty ? images.first : null;
                    final propertyId = sOrEmpty(p['id'] ?? p['property_id']);

                    return InkWell(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                PropertyDetailPage(propertyId: propertyId),
                          ),
                        );
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                                color: Colors.black.withOpacity(0.04),
                                blurRadius: 8,
                                offset: const Offset(0, 2)),
                          ],
                        ),
                        child: Row(
                          children: [
                            // Property Image
                            ClipRRect(
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(12),
                                bottomLeft: Radius.circular(12),
                              ),
                              child: SizedBox(
                                width: 120,
                                height: 100,
                                child: thumb != null
                                    ? Image.network(thumb, fit: BoxFit.cover)
                                    : Container(
                                        color: Colors.grey[200],
                                        child: const Icon(Icons.home,
                                            size: 40, color: Colors.grey),
                                      ),
                              ),
                            ),
                            const SizedBox(width: 12),

                            // Property Details
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    vertical: 12, horizontal: 4),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Property Title
                                    Text(
                                      _getDisplayTitle(p),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700),
                                    ),
                                    const SizedBox(height: 4),

                                    // Property ID - Enhanced display
                                    if (propertyId.isNotEmpty)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: Colors.blue.withOpacity(0.1),
                                          borderRadius:
                                              BorderRadius.circular(6),
                                          border: Border.all(
                                              color:
                                                  Colors.blue.withOpacity(0.3),
                                              width: 1),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(Icons.fingerprint,
                                                size: 12,
                                                color: Colors.blue[700]),
                                            const SizedBox(width: 4),
                                            Text(
                                              'ID: $propertyId',
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w700,
                                                color: Colors.blue[700],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    const SizedBox(height: 6),

                                    // Property Type Badge
                                    if (p['property_type'] != null &&
                                        p['property_type']
                                            .toString()
                                            .isNotEmpty &&
                                        p['property_type'] != 'null')
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: _getPropertyTypeColor(
                                              p['property_type']),
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: Text(
                                          p['property_type']
                                              .toString()
                                              .toUpperCase(),
                                          style: const TextStyle(
                                            fontSize: 10,
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    const SizedBox(height: 6),

                                    // Location
                                    Row(
                                      children: [
                                        const Icon(Icons.location_on,
                                            size: 14, color: Colors.grey),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            sOrEmpty(p['area']),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                                fontSize: 13,
                                                color: Colors.grey),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),

                                    // Price
                                    Text(
                                      _formatPrice(_getDisplayPrice(p)),
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.green[700],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // Helper to get color based on property type
  Color _getPropertyTypeColor(String? propertyType) {
    switch (propertyType) {
      case 'apartments':
        return Colors.blue;
      case 'commercial':
        return Colors.orange;
      case 'open_plot':
        return Colors.green;
      case 'individual_house':
        return Colors.purple;
      case 'individual':
        return Colors.teal;
      default:
        return Colors.grey;
    }
  }
}

/// ---------- DETAIL PAGE ----------
class PropertyDetailPage extends StatefulWidget {
  // Property ID as string
  final String propertyId;

  // All other fields remain the same...
  final String price;
  final String description;
  final String bhk;
  final String location;
  final String date;
  final List<String> images;
  final String builtup_area;
  final String car_parking;
  final String furnishing;
  final String projectStatus;
  final String listedBy;
  final String facing;
  final String carpet_area;
  final String maintenance;
  final String totalFloors;
  final String floorNo;
  final String projectName;
  final String pricepersqfeet;
  final String uds;
  final String area;
  final String buildernumber;
  final String community_type;
  final String verified_property;
  final String rera_approval;
  final String rera_no;
  final String priority;
  final String resale_age;
  final String completion_duration;
  final String near_main_road;
  final String property_in_loan;
  final String square_feet;
  final String owner_name;
  final String owner_phone;
  final String builder_name;
  final String builder_phone;
  final List<String> builder_phones;
  final String supervisor_name;
  final String supervisor_phone;
  final String total_flats;
  final String agent_name;
  final String agent_phone;
  final String gst_charges;
  final String labourence_charges;
  final String registration_fee;
  final String carpus_fund;
  final String maintenance_charges;
  final String bank_name;
  final String loan_amount;
  final String building_facing;
  final String building_entrance_facing;
  final String total_no_of_floors;
  final String floors_available;
  final String total_flats_available;
  final String car_parking_count;
  final String price_sq_feet;
  final String price_for_flat;
  final String apartment_address;
  final String apartment_floor;
  final String road_hit;
  final String muncipal_water;
  final String gst;
  final List<String> brochure_images;
  final String condition;
  final String property_type;
  final String mapLink;
  final String videoLink;
  final String amenitiesRaw;
  final List<String> amenities;
  final String id;
  final String user_id;
  final String city;
  final String location_type;
  final String individual_house_type;
  final String sq_yard;
  final String msouth;
  final String mnorth;
  final String meast;
  final String mwest;
  final String rental_value;
  final String sale_type;
  final String rental_income;
  final String referance_name;
  final String referance_phone;
  final String bank_loan_facility;
  final String venture_type;
  final String approval_type;
  final String distance_to_mainroad;
  final String monthly_rent;
  final String development_for;
  final String owner_type;
  final String builder_ratio;
  final String land_owner_ratio;
  final String advance_expectation;
  final String lease_years;
  final String venture_name;
  final String project_features;
  final String coordinator_name;
  final String coordinator_phone;
  final String source_platform;
  final String price_per_sq_yard;
  final String ground_floor;
  final String first_floor;
  final String second_floor;
  final String third_floor;
  final String pent_house;
  final String total_floors_available;
  final String total_floots_available;

  const PropertyDetailPage({
    super.key,
    required this.propertyId,
    this.price = '',
    this.description = '',
    this.bhk = '',
    this.location = '',
    this.date = '',
    this.images = const [],
    this.builtup_area = '',
    this.car_parking = '',
    this.furnishing = '',
    this.projectStatus = '',
    this.listedBy = '',
    this.facing = '',
    this.carpet_area = '',
    this.maintenance = '',
    this.totalFloors = '',
    this.floorNo = '',
    this.projectName = '',
    this.pricepersqfeet = '',
    this.uds = '',
    this.area = '',
    this.buildernumber = '',
    this.community_type = '',
    this.verified_property = '',
    this.rera_approval = '',
    this.rera_no = '',
    this.priority = '',
    this.resale_age = '',
    this.completion_duration = '',
    this.near_main_road = '',
    this.property_in_loan = '',
    this.square_feet = '',
    this.owner_name = '',
    this.owner_phone = '',
    this.builder_name = '',
    this.builder_phone = '',
    this.builder_phones = const [],
    this.supervisor_name = '',
    this.supervisor_phone = '',
    this.total_flats = '',
    this.agent_name = '',
    this.agent_phone = '',
    this.gst_charges = '',
    this.labourence_charges = '',
    this.registration_fee = '',
    this.carpus_fund = '',
    this.maintenance_charges = '',
    this.bank_name = '',
    this.loan_amount = '',
    this.building_facing = '',
    this.building_entrance_facing = '',
    this.total_no_of_floors = '',
    this.floors_available = '',
    this.total_flats_available = '',
    this.car_parking_count = '',
    this.price_sq_feet = '',
    this.price_for_flat = '',
    this.apartment_address = '',
    this.apartment_floor = '',
    this.road_hit = '',
    this.muncipal_water = '',
    this.gst = '',
    this.brochure_images = const [],
    this.condition = '',
    this.property_type = '',
    this.mapLink = '',
    this.videoLink = '',
    this.amenitiesRaw = '',
    this.amenities = const [],
    this.id = '',
    this.user_id = '',
    this.city = '',
    this.location_type = '',
    this.individual_house_type = '',
    this.sq_yard = '',
    this.msouth = '',
    this.mnorth = '',
    this.meast = '',
    this.mwest = '',
    this.rental_value = '',
    this.sale_type = '',
    this.rental_income = '',
    this.referance_name = '',
    this.referance_phone = '',
    this.bank_loan_facility = '',
    this.venture_type = '',
    this.approval_type = '',
    this.distance_to_mainroad = '',
    this.monthly_rent = '',
    this.development_for = '',
    this.owner_type = '',
    this.builder_ratio = '',
    this.land_owner_ratio = '',
    this.advance_expectation = '',
    this.lease_years = '',
    this.venture_name = '',
    this.project_features = '',
    this.coordinator_name = '',
    this.coordinator_phone = '',
    this.source_platform = '',
    this.price_per_sq_yard = '',
    this.ground_floor = '',
    this.first_floor = '',
    this.second_floor = '',
    this.third_floor = '',
    this.pent_house = '',
    this.total_floors_available = '',
    this.total_floots_available = '',
  });

  @override
  State<PropertyDetailPage> createState() => _PropertyDetailPageState();
}

class _PropertyDetailPageState extends State<PropertyDetailPage> {
  late Future<Map<String, dynamic>> _futureProperty;
  int _currentPage = 0;

  // Number formatter for Indian currency
  final NumberFormat _currencyFormat = NumberFormat('#,##,###', 'en_IN');

  @override
  void initState() {
    super.initState();
    // FIXED: Using the updated API integration
    _futureProperty = fetchPropertyById(widget.propertyId);
  }

  // All other methods remain the same...
  String _formatPrice(String price) {
    final cleanPrice = price.replaceAll(RegExp(r'[^\d.]'), '');
    if (cleanPrice.isEmpty) return '';
    try {
      final priceValue = double.parse(cleanPrice);
      return _currencyFormat.format(priceValue);
    } catch (_) {
      return price;
    }
  }

  String _formatDate(String dateString) {
    final trimmed = dateString.trim();
    if (trimmed.isEmpty) return 'Not specified';
    try {
      final date = DateTime.parse(trimmed);
      return DateFormat('MMM dd, yyyy').format(date);
    } catch (_) {
      try {
        final parts = trimmed.split('/');
        if (parts.length == 3) {
          final day = int.parse(parts[0]);
          final month = int.parse(parts[1]);
          final year = int.parse(parts[2]);
          final date = DateTime(year, month, day);
          return DateFormat('MMM dd, yyyy').format(date);
        }
      } catch (_) {}
      return trimmed;
    }
  }

  String _displayValue(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty ||
        trimmed.toLowerCase() == 'null' ||
        trimmed == 'null') {
      return 'Not specified';
    }
    return value;
  }

  String _formatAreaValue(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty ||
        trimmed.toLowerCase() == 'null' ||
        trimmed == 'null') {
      return 'Not specified';
    }
    if (RegExp(r'^\d+(\.\d+)?$').hasMatch(trimmed)) {
      return '$trimmed sq.ft';
    }
    return trimmed;
  }

  String _formatCarParking(String value, String count) {
    final trimmedValue = value.trim();
    final trimmedCount = count.trim();
    if (trimmedValue.isEmpty && trimmedCount.isEmpty) {
      return 'Not specified';
    }
    final v = trimmedValue.toLowerCase();
    if (v == '0' || v == 'no') return 'No Parking';
    if (RegExp(r'^\d+$').hasMatch(trimmedCount)) {
      return '$trimmedCount Car Parking';
    }
    if (RegExp(r'^\d+$').hasMatch(trimmedValue)) {
      return '$trimmedValue Car Parking';
    }
    return trimmedValue;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: FutureBuilder<Map<String, dynamic>>(
        future: _futureProperty,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Error: ${snap.error}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _futureProperty = fetchPropertyById(widget.propertyId);
                      });
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }
          if (!snap.hasData || snap.data!.isEmpty) {
            return const Center(child: Text('Property not found.'));
          }

          final p = snap.data!;
          final property = buildPropertyDetailFromApi(p);

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 300,
                pinned: true,
                backgroundColor: Colors.white,
                foregroundColor: Colors.black,
                elevation: 0,
                flexibleSpace: FlexibleSpaceBar(
                    background: _buildImageCarousel(property.images)),
                actions: [
                  IconButton(
                      icon: const Icon(Icons.favorite_border),
                      onPressed: () {}),
                  IconButton(icon: const Icon(Icons.share), onPressed: () {}),
                ],
              ),
              SliverToBoxAdapter(
                child: Container(
                  color: Colors.white,
                  child: Column(
                    children: [
                      _buildPropertyHeader(property),
                      const SizedBox(height: 16),
                      _buildQuickActionsRow(property),
                      const SizedBox(height: 16),
                      _buildPropertyIdSection(
                          property), // NEW: Property ID section
                      const SizedBox(height: 16),
                      _buildBasicDetails(property),
                      const SizedBox(height: 16),
                      _buildCommunityReraPriority(property),
                      const SizedBox(height: 16),
                      _buildPropertyDetails(property),
                      const SizedBox(height: 16),
                      _buildPricingDetails(property),
                      const SizedBox(height: 16),
                      _buildProjectDetails(property),
                      const SizedBox(height: 16),
                      _buildAdditionalDetails(property),
                      const SizedBox(height: 16),
                      _buildContactsSection(property),
                      const SizedBox(height: 16),
                      if (property.amenities.isNotEmpty ||
                          property.amenitiesRaw.isNotEmpty)
                        _buildAmenities(property),
                      const SizedBox(height: 16),
                      if (property.brochure_images.isNotEmpty)
                        _buildBrochures(property),
                      const SizedBox(height: 16),
                      _buildDescription(property),
                      const SizedBox(height: 16),
                      _buildEditDeleteOptions(),
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: FutureBuilder<Map<String, dynamic>>(
        future: _futureProperty,
        builder: (context, snap) {
          if (!snap.hasData || snap.hasError) {
            return const SizedBox.shrink();
          }
          final property = buildPropertyDetailFromApi(snap.data!);
          return _buildBottomActions(property);
        },
      ),
    );
  }

  // NEW: Property ID Section
  Widget _buildPropertyIdSection(PropertyDetailPage property) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.blue[100]!),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue[100],
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.fingerprint,
              color: Colors.blue[700],
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Property ID",
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  property.propertyId,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[700],
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              _copyToClipboard(property.propertyId);
            },
            icon: Icon(Icons.copy, color: Colors.blue[700]),
            tooltip: 'Copy Property ID',
          ),
        ],
      ),
    );
  }

  // Copy to clipboard function
  void _copyToClipboard(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Property ID: $text'),
        backgroundColor: Colors.blue[600],
      ),
    );
  }

  // COMPLETE UI BUILDER METHODS
  Widget _buildImageCarousel(List<String> images) {
    if (images.isEmpty) {
      return Container(
        color: Colors.grey[200],
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.image_not_supported, size: 80, color: Colors.grey),
              SizedBox(height: 8),
              Text('No images available',
                  style: TextStyle(color: Colors.grey, fontSize: 16)),
            ],
          ),
        ),
      );
    }

    return Stack(
      children: [
        PageView.builder(
          itemCount: images.length,
          onPageChanged: (index) => setState(() => _currentPage = index),
          itemBuilder: (_, index) {
            return Image.network(
              images[index],
              fit: BoxFit.cover,
              width: double.infinity,
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return Container(
                  color: Colors.grey[200],
                  child: Center(
                    child: CircularProgressIndicator(
                      value: progress.expectedTotalBytes != null
                          ? progress.cumulativeBytesLoaded /
                              progress.expectedTotalBytes!
                          : null,
                    ),
                  ),
                );
              },
              errorBuilder: (_, __, ___) => Container(
                color: Colors.grey[200],
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.broken_image, size: 80, color: Colors.grey),
                    SizedBox(height: 8),
                    Text('Failed to load image',
                        style: TextStyle(color: Colors.grey, fontSize: 14)),
                  ],
                ),
              ),
            );
          },
        ),
        if (images.length > 1)
          Positioned(
            bottom: 20,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                images.length,
                (index) => Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color:
                        index == _currentPage ? Colors.white : Colors.white54,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
        Positioned(
          top: 20,
          right: 16,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
            decoration: BoxDecoration(
                color: Colors.black54, borderRadius: BorderRadius.circular(20)),
            child: Text('${_currentPage + 1} / ${images.length}',
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                    fontSize: 12)),
          ),
        ),
      ],
    );
  }

  Widget _buildPropertyHeader(PropertyDetailPage property) {
    String date = property.date.trim();
    if (date.isEmpty || date.toLowerCase() == 'null') {
      date = 'Not specified';
    } else {
      date = _formatDate(date);
    }
    String totalPrice = property.price_for_flat.isNotEmpty
        ? property.price_for_flat
        : property.price;
    if (totalPrice.isEmpty &&
        property.price_sq_feet.isNotEmpty &&
        property.builtup_area.isNotEmpty) {
      final psf =
          double.tryParse(property.price_sq_feet.replaceAll(',', '')) ?? 0;
      final sft =
          double.tryParse(property.builtup_area.replaceAll(',', '')) ?? 0;
      if (psf > 0 && sft > 0) totalPrice = (psf * sft).toStringAsFixed(0);
    }

    final facingText = property.facing.isNotEmpty
        ? property.facing
        : (property.building_facing.isNotEmpty ? property.building_facing : '');

    final tags = [
      if (property.property_type.trim().isNotEmpty &&
          property.property_type.trim().toLowerCase() != 'null')
        property.property_type.trim(),
      if (property.condition.trim().isNotEmpty &&
          property.condition.trim().toLowerCase() != 'null')
        property.condition.trim(),
      if (property.verified_property.trim().isNotEmpty &&
          property.verified_property.trim().toLowerCase() != 'null')
        'Verified',
      if (property.priority.trim().isNotEmpty &&
          property.priority.trim().toLowerCase() != 'null')
        'Priority: ${property.priority.trim()}',
      if (property.sale_type.trim().isNotEmpty &&
          property.sale_type.trim().toLowerCase() != 'null')
        property.sale_type.trim(),
      if (property.venture_type.trim().isNotEmpty &&
          property.venture_type.trim().toLowerCase() != 'null')
        property.venture_type.trim(),
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "${_displayValue(property.bhk)}, ${_displayValue(property.area)}",
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    Text(
                      "Listed on: ${_formatDate(property.date)}",
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.location_on,
                            size: 16, color: Colors.grey[600]),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            "${_displayValue(property.location)}${property.city.trim().isNotEmpty && property.city.trim().toLowerCase() != 'null' ? ', ${_displayValue(property.city)}' : ''}",
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    if (facingText.trim().isNotEmpty &&
                        facingText.trim().toLowerCase() != 'null')
                      Row(
                        children: [
                          Icon(Icons.explore,
                              size: 16, color: Colors.grey[600]),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              _displayValue(facingText),
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                              ),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
              if (totalPrice.trim().isNotEmpty &&
                  totalPrice.trim().toLowerCase() != 'null')
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.blue[600]!, Colors.blue[700]!],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blue.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    "₹${_formatPrice(totalPrice)}",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
          ),
          if (tags.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: tags
                  .map(
                    (t) => Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.blueGrey[50],
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.blueGrey[100]!),
                      ),
                      child: Text(
                        t,
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.blueGrey[700],
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildQuickActionsRow(PropertyDetailPage property) {
    final hasVideo = property.videoLink.trim().isNotEmpty &&
        property.videoLink.trim().toLowerCase() != 'null';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () {
                if (property.mapLink.trim().isNotEmpty &&
                    property.mapLink.trim().toLowerCase() != 'null') {
                  _launchUrl(property.mapLink);
                } else {
                  _showNoMapLinkDialog();
                }
              },
              icon: const Icon(Icons.map),
              label: const Text("Open Map"),
            ),
          ),
          if (hasVideo) const SizedBox(width: 12),
          if (hasVideo)
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _launchUrl(property.videoLink),
                icon: const Icon(Icons.play_circle),
                label: const Text("Watch Video"),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBasicDetails(PropertyDetailPage property) {
    return _buildSection(
      title: "Basic Information",
      color: Colors.blue[50]!,
      iconColor: Colors.blue[700]!,
      items: [
        {
          "label": "Area/Type",
          "value":
              "${_displayValue(property.area)}${property.city.trim().isNotEmpty ? ', ${_displayValue(property.city)}' : ''}",
          "icon": Icons.map
        },
        {
          "label": "Location",
          "value": property.location,
          "icon": Icons.location_on
        },
        {
          "label": "Facing Direction",
          "value": property.facing.trim().isNotEmpty
              ? property.facing
              : property.building_facing,
          "icon": Icons.explore
        },
        {
          "label": "Furnishing Status",
          "value": property.furnishing,
          "icon": Icons.chair
        },
        {
          "label": "Condition",
          "value": property.condition,
          "icon": Icons.fact_check
        },
        {"label": "Sale Type", "value": property.sale_type, "icon": Icons.sell},
        {
          "label": "Property Type",
          "value": property.property_type,
          "icon": Icons.apartment
        },
        {
          "label": "Individual House Type",
          "value": property.individual_house_type,
          "icon": Icons.home_work
        },
      ],
    );
  }

  Widget _buildCommunityReraPriority(PropertyDetailPage property) {
    return _buildSection(
      title: "Community & Compliance",
      color: Colors.indigo[50]!,
      iconColor: Colors.indigo[700]!,
      items: [
        {
          "label": "Community Type",
          "value": property.community_type,
          "icon": Icons.groups_3
        },
        {
          "label": "Verified Property",
          "value": property.verified_property,
          "icon": Icons.verified_user
        },
        {
          "label": "RERA Approval",
          "value": property.rera_approval,
          "icon": Icons.verified
        },
        {
          "label": "RERA Number",
          "value": property.rera_no,
          "icon": Icons.confirmation_number
        },
        {"label": "Priority", "value": property.priority, "icon": Icons.flag},
        {
          "label": "Approval Type",
          "value": property.approval_type,
          "icon": Icons.approval
        },
      ],
    );
  }

  Widget _buildPropertyDetails(PropertyDetailPage property) {
    return _buildSection(
      title: "Property Specifications",
      color: Colors.purple[50]!,
      iconColor: Colors.purple[700]!,
      items: [
        {
          "label": "Built-up Area",
          "value": property.builtup_area,
          "icon": Icons.straighten,
          "isArea": true
        },
        {
          "label": "Carpet Area",
          "value": property.carpet_area,
          "icon": Icons.crop_din,
          "isArea": true
        },
        {
          "label": "Square Feet",
          "value": property.square_feet,
          "icon": Icons.square_foot,
          "isArea": true
        },
        {
          "label": "Square Yards",
          "value": property.sq_yard,
          "icon": Icons.square,
          "isArea": true
        },
        {
          "label": "UDS (Undivided Share)",
          "value": property.uds,
          "icon": Icons.pie_chart
        },
        {
          "label": "Near Main Road",
          "value": property.near_main_road,
          "icon": Icons.alt_route
        },
        {
          "label": "Distance to Main Road",
          "value": property.distance_to_mainroad,
          "icon": Icons.directions
        },
        {
          "label": "Property in Loan",
          "value": property.property_in_loan,
          "icon": Icons.account_balance
        },
        {
          "label": "Completion Duration",
          "value": property.completion_duration,
          "icon": Icons.timelapse
        },
        {
          "label": "Resale Age",
          "value": property.resale_age,
          "icon": Icons.history
        },
        {
          "label": "Floor Number",
          "value": property.floorNo,
          "icon": Icons.layers
        },
        {
          "label": "Total Floors",
          "value": property.totalFloors.trim().isNotEmpty
              ? property.totalFloors
              : property.total_no_of_floors,
          "icon": Icons.apartment
        },
        {
          "label": "Floors Available",
          "value": property.floors_available,
          "icon": Icons.stairs
        },
        {
          "label": "Total Floors Available",
          "value": property.total_floors_available.trim().isNotEmpty
              ? property.total_floors_available
              : property.total_floots_available,
          "icon": Icons.format_list_numbered
        },
        {
          "label": "Total Flats",
          "value": property.total_flats,
          "icon": Icons.home_work
        },
        {
          "label": "Total Flats Available",
          "value": property.total_flats_available,
          "icon": Icons.format_list_numbered
        },
        {
          "label": "Car Parking",
          "value": property.car_parking,
          "icon": Icons.local_parking,
          "isParking": true
        },
        {
          "label": "Entrance Facing",
          "value": property.building_entrance_facing,
          "icon": Icons.door_front_door
        },
        {
          "label": "Municipal Water",
          "value": property.muncipal_water,
          "icon": Icons.waves
        },
        {
          "label": "GST Applicable",
          "value": property.gst,
          "icon": Icons.receipt_long
        },
        {
          "label": "Road Hit",
          "value": property.road_hit,
          "icon": Icons.alt_route
        },
      ],
    );
  }

  Widget _buildPricingDetails(PropertyDetailPage property) {
    final totalPrice = property.price_for_flat.trim().isNotEmpty
        ? property.price_for_flat
        : property.price;
    final psf = property.price_sq_feet.trim().isNotEmpty
        ? property.price_sq_feet
        : property.pricepersqfeet;
    final maintenance = property.maintenance_charges.trim().isNotEmpty
        ? property.maintenance_charges
        : property.maintenance;

    return _buildSection(
      title: "Pricing Information",
      color: Colors.orange[50]!,
      iconColor: Colors.orange[700]!,
      items: [
        {
          "label": "Total Price",
          "value":
              totalPrice.trim().isEmpty ? '' : "₹${_formatPrice(totalPrice)}",
          "icon": Icons.currency_rupee
        },
        {
          "label": "Price per Sq.Ft",
          "value": psf.trim().isEmpty ? '' : "₹${_formatPrice(psf)}",
          "icon": Icons.calculate
        },
        {
          "label": "Price per Sq.Yard",
          "value": property.price_per_sq_yard.trim().isEmpty
              ? ''
              : "₹${_formatPrice(property.price_per_sq_yard)}",
          "icon": Icons.calculate
        },
        {
          "label": "Maintenance Charges",
          "value": maintenance,
          "icon": Icons.build
        },
        {
          "label": "GST Charges",
          "value": property.gst_charges,
          "icon": Icons.request_quote
        },
        {
          "label": "Registration Fee",
          "value": property.registration_fee,
          "icon": Icons.app_registration
        },
        {
          "label": "Corpus Fund",
          "value": property.carpus_fund,
          "icon": Icons.savings
        },
        {
          "label": "Labourence Charges",
          "value": property.labourence_charges,
          "icon": Icons.account_balance_wallet
        },
        {
          "label": "Bank Name",
          "value": property.bank_name,
          "icon": Icons.account_balance
        },
        {
          "label": "Loan Amount",
          "value": property.loan_amount,
          "icon": Icons.credit_score
        },
        {
          "label": "Rental Value",
          "value": property.rental_value.trim().isEmpty
              ? ''
              : "₹${_formatPrice(property.rental_value)}",
          "icon": Icons.monetization_on
        },
        {
          "label": "Rental Income",
          "value": property.rental_income.trim().isEmpty
              ? ''
              : "₹${_formatPrice(property.rental_income)}",
          "icon": Icons.monetization_on
        },
        {
          "label": "Monthly Rent",
          "value": property.monthly_rent.trim().isEmpty
              ? ''
              : "₹${_formatPrice(property.monthly_rent)}",
          "icon": Icons.monetization_on
        },
        {
          "label": "Advance Expectation",
          "value": property.advance_expectation.trim().isEmpty
              ? ''
              : "₹${_formatPrice(property.advance_expectation)}",
          "icon": Icons.payment
        },
      ],
    );
  }

  Widget _buildProjectDetails(PropertyDetailPage property) {
    return _buildSection(
      title: "Project & Location Details",
      color: Colors.green[50]!,
      iconColor: Colors.green[700]!,
      items: [
        {
          "label": "Project Name",
          "value": property.projectName,
          "icon": Icons.apartment
        },
        {
          "label": "Venture Name",
          "value": property.venture_name,
          "icon": Icons.apartment
        },
        {
          "label": "Apartment Address",
          "value": property.apartment_address,
          "icon": Icons.location_on
        },
        {
          "label": "Apartment Floor",
          "value": property.apartment_floor,
          "icon": Icons.stairs
        },
        {
          "label": "Project Status",
          "value": property.projectStatus,
          "icon": Icons.construction
        },
        {
          "label": "Listed By",
          "value": property.listedBy,
          "icon": Icons.person
        },
        {
          "label": "Building Facing",
          "value": property.building_facing.trim().isNotEmpty
              ? property.building_facing
              : property.facing,
          "icon": Icons.explore
        },
        {
          "label": "Venture Type",
          "value": property.venture_type,
          "icon": Icons.business
        },
        {
          "label": "Location Type",
          "value": property.location_type,
          "icon": Icons.map
        },
      ],
    );
  }

  Widget _buildAdditionalDetails(PropertyDetailPage property) {
    return _buildSection(
      title: "Additional Details",
      color: Colors.cyan[50]!,
      iconColor: Colors.cyan[700]!,
      items: [
        {"label": "User ID", "value": property.user_id, "icon": Icons.person},
        {
          "label": "Bank Loan Facility",
          "value": property.bank_loan_facility,
          "icon": Icons.account_balance
        },
        {
          "label": "Development For",
          "value": property.development_for,
          "icon": Icons.construction
        },
        {
          "label": "Owner Type",
          "value": property.owner_type,
          "icon": Icons.person
        },
        {
          "label": "Builder Ratio",
          "value": property.builder_ratio,
          "icon": Icons.pie_chart
        },
        {
          "label": "Land Owner Ratio",
          "value": property.land_owner_ratio,
          "icon": Icons.pie_chart
        },
        {
          "label": "Lease Years",
          "value": property.lease_years,
          "icon": Icons.calendar_today
        },
        {
          "label": "Project Features",
          "value": property.project_features,
          "icon": Icons.star
        },
        {
          "label": "Source Platform",
          "value": property.source_platform,
          "icon": Icons.source
        },
      ],
    );
  }

  Widget _buildContactsSection(PropertyDetailPage property) {
    List<Map<String, dynamic>> items = [];

    String ownerValue = [
      property.owner_name.trim(),
      property.owner_phone.trim()
    ].where((e) => e.isNotEmpty && e.toLowerCase() != 'null').join('  ');
    if (ownerValue.isNotEmpty) {
      items.add({"label": "Owner", "value": ownerValue, "icon": Icons.person});
    }

    String builderPhone = property.builder_phone.trim().isNotEmpty
        ? property.builder_phone.trim()
        : property.buildernumber.trim();
    String builderValue = [property.builder_name.trim(), builderPhone]
        .where((e) => e.isNotEmpty && e.toLowerCase() != 'null')
        .join('  ');
    if (builderValue.isNotEmpty) {
      items.add({
        "label": "Builder",
        "value": builderValue,
        "icon": Icons.engineering
      });
    }

    String altPhonesValue = property.builder_phones
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty && e.toLowerCase() != 'null')
        .join(', ');
    if (altPhonesValue.isNotEmpty) {
      items.add({
        "label": "Alt Builder Numbers",
        "value": altPhonesValue,
        "icon": Icons.contact_phone
      });
    }

    String supervisorValue = [
      property.supervisor_name.trim(),
      property.supervisor_phone.trim()
    ].where((e) => e.isNotEmpty && e.toLowerCase() != 'null').join('  ');
    if (supervisorValue.isNotEmpty) {
      items.add({
        "label": "Supervisor",
        "value": supervisorValue,
        "icon": Icons.supervisor_account
      });
    }

    String agentValue = [
      property.agent_name.trim(),
      property.agent_phone.trim()
    ].where((e) => e.isNotEmpty && e.toLowerCase() != 'null').join('  ');
    if (agentValue.isNotEmpty) {
      items.add(
          {"label": "Agent", "value": agentValue, "icon": Icons.support_agent});
    }

    String coordinatorValue = [
      property.coordinator_name.trim(),
      property.coordinator_phone.trim()
    ].where((e) => e.isNotEmpty && e.toLowerCase() != 'null').join('  ');
    if (coordinatorValue.isNotEmpty) {
      items.add({
        "label": "Coordinator",
        "value": coordinatorValue,
        "icon": Icons.support_agent
      });
    }

    String referenceValue = [
      property.referance_name.trim(),
      property.referance_phone.trim()
    ].where((e) => e.isNotEmpty && e.toLowerCase() != 'null').join('  ');
    if (referenceValue.isNotEmpty) {
      items.add({
        "label": "Reference",
        "value": referenceValue,
        "icon": Icons.person_pin
      });
    }

    if (items.isEmpty) {
      return const SizedBox.shrink();
    }

    return _buildSection(
      title: "Contacts",
      color: Colors.teal[50]!,
      iconColor: Colors.teal[700]!,
      items: items,
    );
  }

  Widget _buildAmenities(PropertyDetailPage property) {
    final items = property.amenities.isNotEmpty
        ? property.amenities
        : _parseAmenities(property.amenitiesRaw);
    if (items.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: _cardDeco(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.check_circle, color: Colors.green[700]),
              const SizedBox(width: 8),
              const Text(
                "Amenities",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: items
                .map(
                  (a) => Chip(
                    label: Text(a, style: const TextStyle(fontSize: 12)),
                    backgroundColor: Colors.green[50],
                    side: BorderSide(color: Colors.green[100]!),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildBrochures(PropertyDetailPage property) {
    if (property.brochure_images.isEmpty ||
        property.brochure_images.every((img) =>
            img.trim().isEmpty || img.trim().toLowerCase() == 'null')) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: _cardDeco(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.collections_bookmark, color: Colors.indigo[700]),
              const SizedBox(width: 8),
              const Text(
                "Brochure Images",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 100,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: property.brochure_images.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (_, i) {
                final img = property.brochure_images[i];
                if (img.trim().isEmpty || img.trim().toLowerCase() == 'null') {
                  return const SizedBox.shrink();
                }
                return ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    img,
                    height: 100,
                    width: 140,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      height: 100,
                      width: 140,
                      color: Colors.grey[200],
                      child: const Icon(Icons.broken_image, color: Colors.grey),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDescription(PropertyDetailPage property) {
    final isEmpty = property.description.trim().isEmpty;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: _cardDeco(borderIfEmpty: isEmpty),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(Icons.description,
              color: isEmpty ? Colors.red[700] : Colors.grey[700], size: 24),
          const SizedBox(width: 8),
          Text("Description",
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isEmpty ? Colors.red[700] : Colors.black87)),
          if (isEmpty) ...[
            const SizedBox(width: 8),
            Icon(Icons.warning_amber_rounded, color: Colors.red[600], size: 20)
          ],
        ]),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
              color: isEmpty ? Colors.red[50] : Colors.grey[50],
              borderRadius: BorderRadius.circular(8)),
          child: Text(
            _displayValue(property.description),
            style: TextStyle(
              fontSize: 15,
              height: 1.6,
              color: isEmpty ? Colors.red[700] : Colors.grey[700],
              fontStyle: isEmpty ? FontStyle.italic : FontStyle.normal,
            ),
          ),
        ),
      ]),
    );
  }

  Widget _buildBottomActions(PropertyDetailPage property) {
    String phoneNumber = '';
    if (property.builder_phone.trim().isNotEmpty) {
      phoneNumber = property.builder_phone.trim();
    } else if (property.buildernumber.trim().isNotEmpty) {
      phoneNumber = property.buildernumber.trim();
    } else if (property.builder_phones.isNotEmpty) {
      phoneNumber = property.builder_phones.first.trim();
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(color: Colors.white, boxShadow: [
        BoxShadow(
            color: Color(0x33000000), blurRadius: 10, offset: Offset(0, -2))
      ]),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () {
                if (phoneNumber.isNotEmpty) {
                  _makePhoneCall(phoneNumber);
                } else {
                  _showNoContactDialog();
                }
              },
              icon: const Icon(Icons.phone, size: 20),
              label: const Text("Call"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green[600],
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () => _showMessageOptions(property),
              icon: const Icon(Icons.message, size: 20),
              label: const Text("Message"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue[600],
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditDeleteOptions() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: _cardDeco(),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(Icons.settings, color: Colors.grey[700], size: 24),
          const SizedBox(width: 8),
          const Text("Property Actions",
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87))
        ]),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => EditPropertyPage(
                      propertyId: widget.propertyId,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.edit, size: 20),
              label: const Text("Edit Property"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange[600],
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: _deleteProperty,
              icon: const Icon(Icons.delete, size: 20),
              label: const Text("Delete Property"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red[600],
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ]),
      ]),
    );
  }

  Widget _buildSection({
    required String title,
    required Color color,
    required Color iconColor,
    required List<Map<String, dynamic>> items,
  }) {
    final filteredItems = items.where((item) {
      final rawValue = (item["value"] as String?)?.trim() ?? '';
      if (rawValue.isEmpty || rawValue.toLowerCase() == 'null') {
        return false;
      }
      String displayedValue;
      if (item["isArea"] == true) {
        displayedValue = _formatAreaValue(rawValue);
      } else if (item["isParking"] == true) {
        displayedValue =
            _formatCarParking(rawValue, widget.car_parking_count.trim());
      } else {
        displayedValue = _displayValue(rawValue);
      }
      return displayedValue != 'Not specified';
    }).toList();

    if (filteredItems.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: _cardDeco(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 16),
          ...filteredItems.map((item) {
            final rawValue = (item["value"] as String?)?.trim() ?? '';
            String value;
            if (item["isArea"] == true) {
              value = _formatAreaValue(rawValue);
            } else if (item["isParking"] == true) {
              value =
                  _formatCarParking(rawValue, widget.car_parking_count.trim());
            } else {
              value = _displayValue(rawValue);
            }
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(item["icon"] as IconData,
                        size: 20, color: iconColor),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item["label"] as String,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          value,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  BoxDecoration _cardDeco({bool borderIfEmpty = false}) => BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: borderIfEmpty
            ? Border.all(color: Colors.red[200]!, width: 1)
            : null,
        boxShadow: [
          BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 2))
        ],
      );

  Future<void> _launchUrl(String url) async {
    final trimmedUrl = url.trim();
    final uri = Uri.tryParse(trimmedUrl);
    if (uri == null) return;
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: const Text("Could not open link"),
              backgroundColor: Colors.red[600]),
        );
      }
    }
  }

  void _makePhoneCall(String phoneNumber) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: Text("Calling $phoneNumber"),
          backgroundColor: Colors.green[600]),
    );
  }

  void _showNoContactDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("No Contact Information"),
        content: const Text("No phone number is available for this property."),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text("OK"))
        ],
      ),
    );
  }

  void _showNoMapLinkDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("No Map Available"),
        content: const Text("No map link is available for this property."),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  void _showMessageOptions(PropertyDetailPage property) {
    showModalBottomSheet(
      context: context,
      builder: (_) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text("Contact Options",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          ListTile(
            leading: const Icon(Icons.sms, color: Colors.blue),
            title: const Text("Send SMS"),
            onTap: () {
              Navigator.pop(context);
              _sendSMS(property);
            },
          ),
          ListTile(
            leading: const Icon(Icons.email, color: Colors.red),
            title: const Text("Send Email"),
            onTap: () {
              Navigator.pop(context);
              _sendEmail();
            },
          ),
        ]),
      ),
    );
  }

  void _sendSMS(PropertyDetailPage property) {
    String phoneNumber = '';
    if (property.builder_phone.trim().isNotEmpty) {
      phoneNumber = property.builder_phone.trim();
    } else if (property.buildernumber.trim().isNotEmpty) {
      phoneNumber = property.buildernumber.trim();
    } else if (property.builder_phones.isNotEmpty) {
      phoneNumber = property.builder_phones.first.trim();
    }

    if (phoneNumber.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text("Sending SMS to $phoneNumber"),
            backgroundColor: Colors.blue[600]),
      );
    } else {
      _showNoContactDialog();
    }
  }

  void _sendEmail() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: const Text("Opening email client"),
          backgroundColor: Colors.blue[600]),
    );
  }

  void _deleteProperty() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Delete Property"),
        content: const Text("Are you sure you want to delete this property?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                    content: const Text("Property deleted"),
                    backgroundColor: Colors.red[600]),
              );
              Navigator.of(context).pop();
            },
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  List<String> _parseAmenities(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return [];
    try {
      final d = json.decode(trimmed);
      if (d is List) {
        return d
            .map((e) => e.toString().trim())
            .where((e) => e.isNotEmpty)
            .toList();
      }
      if (d is String) {
        return d
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();
      }
    } catch (_) {}
    return trimmed
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }
}
