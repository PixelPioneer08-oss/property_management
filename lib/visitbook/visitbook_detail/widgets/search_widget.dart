import 'package:flutter/material.dart';

class SearchWidget extends StatelessWidget {
  final TextEditingController controller;
  final List<dynamic> searchResults;
  final Function(String) onSearchChanged;
  final Function(dynamic) onResultTap;

  const SearchWidget({
    super.key,
    required this.controller,
    required this.searchResults,
    required this.onSearchChanged,
    required this.onResultTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextField(
          controller: controller,
          decoration: InputDecoration(
            labelText: 'Search Client Name or Mobile No',
            border: OutlineInputBorder(),
            suffixIcon: const Icon(Icons.search),
          ),
          onChanged: onSearchChanged,
        ),
        const SizedBox(height: 16),
        if (searchResults.isNotEmpty)
          ListView.builder(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            itemCount: searchResults.length,
            itemBuilder: (context, index) {
              final result = searchResults[index];
              return ListTile(
                title: Text(result['customer_name'] ?? result['project_name'] ?? 'Unknown'),
                subtitle: Text(result['mobile_number'] ?? '${result['city'] ?? 'Unknown City'}, ${result['area'] ?? 'Unknown Area'}'),
                onTap: () => onResultTap(result),
              );
            },
          ),
      ],
    );
  }
}
