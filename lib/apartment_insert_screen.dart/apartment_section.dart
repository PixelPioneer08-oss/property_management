import 'package:flutter/material.dart';

class ApartmentSection extends StatelessWidget {
  final String? selectedBHK;
  final String? propertyFurnishing;
  final String? propertyCondition;
  final Function(String) onBHKChanged;
  final Function(String) onFurnishingChanged;
  final Function(String) onConditionChanged;

  const ApartmentSection({
    super.key,
    required this.selectedBHK,
    required this.propertyFurnishing,
    required this.propertyCondition,
    required this.onBHKChanged,
    required this.onFurnishingChanged,
    required this.onConditionChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('BHK'),
        Row(
          children: ['1 BHK', '2 BHK', '3 BHK', '4 BHK', '5 BHK'].map((bhk) {
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Radio<String>(
                  value: bhk,
                  groupValue: selectedBHK,
                  onChanged: (value) => onBHKChanged(value!),
                ),
                Text(bhk),
              ],
            );
          }).toList(),
        ),
        const SizedBox(height: 10),
        const Text('Furnishing'),
        Row(
          children: ['Full Finished', 'Semi Finished'].map((furnishing) {
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Radio<String>(
                  value: furnishing,
                  groupValue: propertyFurnishing,
                  onChanged: (value) => onFurnishingChanged(value!),
                ),
                Text(furnishing),
              ],
            );
          }).toList(),
        ),
        const SizedBox(height: 10),
        const Text('Property Condition'),
        Row(
          children: ['New', 'Resale', 'Ready To Move', 'Under Construction'].map((condition) {
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Radio<String>(
                  value: condition,
                  groupValue: propertyCondition,
                  onChanged: (value) => onConditionChanged(value!),
                ),
                Text(condition),
              ],
            );
          }).toList(),
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}
