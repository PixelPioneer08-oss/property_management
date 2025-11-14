import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

Future<void> submitPropertyForm({
  required String bhk,
  required String furnishing,
  required String propertyType,
  required String userId,
  required String resaleAge,
  required String completionDuration,
  required String nearMainRoad,
  required String propertyInLoan,
  required String squareFeet,
  required String uds,
  required String builderName,
  required String builderPhone,
  required String supervisorName,
  required String supervisorPhone,
  required String totalFlats,
  required String agentName,
  required String agentPhone,
  required String bankName,
  required String property_in_loan,
  required String loanAmount,
  required String buildingFacing,
  required String floor,
  required String condition,
  required String area,
  required String mapLink,
  required String videoLink,
  required String remarks,
  required String amenities,
  File? image1,
  File? image2,
}) async {
  final uri =
      Uri.parse('https://dvsoft.in/property_management/submit_property.php');

  // Convert images to base64 if provided
  String? base64Image1;
  String? base64Image2;

  if (image1 != null) {
    base64Image1 = base64Encode(await image1.readAsBytes());
  }
  if (image2 != null) {
    base64Image2 = base64Encode(await image2.readAsBytes());
  }

  final body = jsonEncode({
    "bhk": bhk,
    "furnishing": furnishing,
    "property_type": propertyType,
    "admin_id": userId,
    "resale_age": resaleAge,
    "completion_duration": completionDuration,
    "near_main_road": nearMainRoad,
    "property_in_loan": property_in_loan,
    "square_feet": squareFeet,
    "uds": uds,
    "builder_name": builderName,
    "builder_phone": builderPhone,
    "supervisor_name": supervisorName,
    "supervisor_phone": supervisorPhone,
    "total_flats": totalFlats,
    "agent_name": agentName,
    "agent_phone": agentPhone,
    "bank_name": bankName,
    "loan_amount": loanAmount,
    "building_facing": buildingFacing,
    "floor": floor,
    "condition": condition,
    "area": area,
    "mapLink": mapLink,
    "videoLink": videoLink,
    "remarks": remarks,
    "amenities": amenities,
    "image1": base64Image1,
    "image2": base64Image2,
  });

  final response = await http.post(
    uri,
    headers: {"Content-Type": "application/json"},
    body: body,
  );

  if (response.statusCode == 201) {
    print("✅ Property submitted successfully.");
  } else {
    print("❌ Failed to submit property: ${response.body}");
  }
}
