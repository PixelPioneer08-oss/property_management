import 'package:flutter/material.dart';

class AmenitiesSection extends StatelessWidget {
  final Set<String> selectedAmenities;
  final Function(String, bool) onChanged;

  const AmenitiesSection({
    super.key,
    required this.selectedAmenities,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    List<String> amenities = [
      'Home Theater', 'Pooja Room', 'Balcony', 'Modular kitchen', 'Attached Bathrooms',
      'BedRooms', 'Hall', 'Air Conditioning', 'Municipal Water', 'Lift/Elevator',
      'Generator', 'Car Parking', 'Swimming Pool', 'Garden/Open Space', 'CCTV Surveillance',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Amenities', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: amenities.map((amenity) {
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Checkbox(
                  value: selectedAmenities.contains(amenity),
                  onChanged: (bool? value) {
                    onChanged(amenity, value ?? false);
                  },
                ),
                Text(amenity),
              ],
            );
          }).toList(),
        ),
      ],
    );
  }
}
