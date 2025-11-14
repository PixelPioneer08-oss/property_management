import 'package:flutter/material.dart';

class PropertyConditionSection extends StatelessWidget {
  final String? propertyCondition;
  final Function(String) onChanged;

  const PropertyConditionSection({
    super.key,
    required this.propertyCondition,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Property Condition', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        Row(
          children: ['New', 'Resale', 'Ready To Move', 'Under Construction'].map((condition) {
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Radio<String>(
                  value: condition,
                  groupValue: propertyCondition,
                  onChanged: (value) => onChanged(value!),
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