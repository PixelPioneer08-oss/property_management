import 'package:flutter/material.dart';

class MyCallsScreen extends StatefulWidget {
  const MyCallsScreen({super.key});

  @override
  _MyCallsScreenState createState() => _MyCallsScreenState();
}

class _MyCallsScreenState extends State<MyCallsScreen> {
  List<Map<String, dynamic>> callHistory = [];

  void _logNewCall(String name, String phone) {
    setState(() {
      callHistory.insert(0, {
        'name': name,
        'phone': phone,
        'time': _formatCurrentTime(),
        'answered': false,
      });
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Call Logged Successfully!'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _toggleCallStatus(int index) {
    setState(() {
      callHistory[index]['answered'] = !callHistory[index]['answered'];
    });
  }

  String _formatCurrentTime() {
    DateTime now = DateTime.now();
    return "${now.year}-${_twoDigits(now.month)}-${_twoDigits(now.day)} ${_twoDigits(now.hour)}:${_twoDigits(now.minute)}:${_twoDigits(now.second)}";
  }

  String _twoDigits(int n) => n.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('My Calls', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.blueAccent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(children: [Expanded(child: _buildCallHistoryList())]),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blueAccent,
        onPressed: _showCallLogDialog,
        child: Icon(Icons.add_call, color: Colors.white),
      ),
    );
  }

  Widget _buildCallHistoryList() {
    if (callHistory.isEmpty) {
      return Center(
        child: Text(
          'No call history available.',
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
      );
    }
    return ListView.separated(
      itemCount: callHistory.length,
      separatorBuilder: (context, index) => Divider(),
      itemBuilder: (context, index) {
        return _buildCallHistoryItem(index);
      },
    );
  }

  Widget _buildCallHistoryItem(int index) {
    return Card(
      elevation: 3,
      margin: EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor:
              callHistory[index]['answered'] ? Colors.green : Colors.red,
          child: Icon(
            callHistory[index]['answered']
                ? Icons.call_received
                : Icons.call_missed,
            color: Colors.white,
          ),
        ),
        title: Text(
          callHistory[index]['name'],
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          'Phone: ${callHistory[index]['phone']}\nTime: ${callHistory[index]['time']}',
        ),
        trailing: IconButton(
          icon: Icon(
            callHistory[index]['answered'] ? Icons.check_circle : Icons.cancel,
            color: Colors.blueAccent,
          ),
          onPressed: () => _toggleCallStatus(index),
        ),
      ),
    );
  }

  void _showCallLogDialog() {
    TextEditingController nameController = TextEditingController();
    TextEditingController phoneController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Log a Call'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildTextField(nameController, 'Visitor Name', Icons.person),
              SizedBox(height: 10),
              _buildTextField(
                phoneController,
                'Phone Number',
                Icons.phone,
                keyboardType: TextInputType.phone,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel', style: TextStyle(color: Colors.red)),
            ),
            TextButton(
              onPressed: () {
                if (nameController.text.isNotEmpty &&
                    phoneController.text.isNotEmpty) {
                  _logNewCall(nameController.text, phoneController.text);
                  Navigator.pop(context);
                }
              },
              child: Text('Save', style: TextStyle(color: Colors.blueAccent)),
            ),
          ],
        );
      },
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon, {
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: Colors.blueAccent),
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}
