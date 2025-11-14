import 'package:flutter/material.dart';

class StatsCardsWidget extends StatelessWidget {
  final Map<String, String> stats;
  final Function(String) onCardTap;

  const StatsCardsWidget({
    super.key,
    required this.stats,
    required this.onCardTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildStatsCard(context, '0', 'Create Leads', Colors.purple, 'NewLeadsScreen'),
            _buildStatsCard(context, stats['totalLeads']!, 'Total Leads', Colors.orange, 'contacts'),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildStatsCard(context, stats['interested']!, 'Interested', Colors.green, 'interested'),
            _buildStatsCard(context, stats['callBack']!, 'Call Back', Colors.amber, 'callBack'),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildStatsCard(context, stats['notInterested']!, 'Missed', Colors.red, 'missed'),
            _buildStatsCard(context, '0', 'Sales', Colors.blue, 'sales'),
          ],
        ),
      ],
    );
  }

  Widget _buildStatsCard(BuildContext context, String value, String label, Color color, String navigateTo) {
    return InkWell(
      onTap: () => onCardTap(navigateTo),
      child: Card(
        elevation: 4,
        child: Container(
          padding: const EdgeInsets.all(16.0),
          width: 150,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: color.withOpacity(0.1),
          ),
          child: Column(
            children: [
              Text(
                value,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color),
              ),
              Text(label),
            ],
          ),
        ),
      ),
    );
  }
}