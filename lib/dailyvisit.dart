import 'package:flutter/material.dart';

class DailyVisitsScreen extends StatefulWidget {
  const DailyVisitsScreen({super.key});

  @override
  _DailyVisitsScreenState createState() => _DailyVisitsScreenState();
}

class _DailyVisitsScreenState extends State<DailyVisitsScreen> {
  int totalVisitsToday = 0;
  List<String> visitorList = [];

  void _addNewVisitor() {
    setState(() {
      totalVisitsToday += 1;
      visitorList.insert(0, 'Visitor $totalVisitsToday');
      if (visitorList.length > 10) {
        visitorList.removeLast();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
            Text('Daily Visits', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.blueAccent,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Total Visits Today
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blueAccent.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Icon(Icons.people, size: 28, color: Colors.orange),
                  SizedBox(width: 10),
                  Text(
                    'Total Visits Today:',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  Spacer(),
                  Text(
                    '$totalVisitsToday',
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.orange),
                  ),
                ],
              ),
            ),

            SizedBox(height: 20),

            // Recent Visitors List
            Text(
              'Recent Visitors',
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.blueAccent),
            ),
            SizedBox(height: 10),

            Expanded(child: _buildVisitorList()),

            SizedBox(height: 20),

            // Add Visitor Button
            Center(
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                  padding: EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                ),
                onPressed: _addNewVisitor,
                icon: Icon(Icons.add, color: Colors.white),
                label: Text(
                  'Add New Visitor',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Visitor List Widget
  Widget _buildVisitorList() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
              color: Colors.grey.withOpacity(0.3),
              spreadRadius: 2,
              blurRadius: 5),
        ],
      ),
      child: ListView.separated(
        itemCount: visitorList.length,
        separatorBuilder: (context, index) => Divider(),
        itemBuilder: (context, index) {
          return ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.blueAccent,
              child: Icon(Icons.person, color: Colors.white),
            ),
            title: Text(visitorList[index],
                style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('Checked in just now'),
            trailing: Icon(Icons.access_time, color: Colors.blueAccent),
          );
        },
      ),
    );
  }
}
