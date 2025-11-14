import 'package:flutter/material.dart';
import 'package:visit/propertyfilter.dart';

class PropertyViewPage extends StatelessWidget {
  const PropertyViewPage({super.key});

  final List<String> propertyCategories = const [
    'For Sale: Houses & Apartments',
    'Lands & Plots',
    'For Sale: Shops & Offices',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Properties")),
      body: ListView.builder(
        itemCount: propertyCategories.length,
        itemBuilder: (context, index) {
          final category = propertyCategories[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            elevation: 2,
            child: ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
              title: Text(category,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold)),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        const PropertyFilterPage(category: 'Filter'),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
