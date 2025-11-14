import 'package:flutter/material.dart';

class LogScreen extends StatefulWidget {
  const LogScreen({super.key});

  @override
  _LogScreenState createState() => _LogScreenState();
}

class _LogScreenState extends State<LogScreen> {
  TextEditingController searchController = TextEditingController();
  TextEditingController nameController = TextEditingController();
  TextEditingController visitController = TextEditingController();

  List<Map<String, dynamic>> sites = [
    {"name": "RVIT", "visits": 0, "visitRecords": []},
    {"name": "XYZ Tech", "visits": 0, "visitRecords": []},
    {"name": "ABC Corp", "visits": 0, "visitRecords": []},
    {"name": "DEF Solutions", "visits": 0, "visitRecords": []},
  ];

  List<Map<String, dynamic>> filteredSites = [];

  @override
  void initState() {
    super.initState();
    filteredSites = sites;
  }

  void filterSites(String query) {
    setState(() {
      filteredSites =
          sites
              .where(
                (site) =>
                    site["name"].toLowerCase().contains(query.toLowerCase()),
              )
              .toList();
    });
  }

  void addOrEditSite({String? existingName}) {
    nameController.text = existingName ?? '';
    visitController.text =
        existingName != null
            ? sites
                .firstWhere((site) => site["name"] == existingName)["visits"]
                .toString()
            : '';

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(existingName == null ? "Add New Site" : "Edit Site"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: InputDecoration(labelText: "Site Name"),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                if (nameController.text.isNotEmpty) {
                  setState(() {
                    if (existingName == null) {
                      sites.add({
                        "name": nameController.text,
                        "visits": 0,
                        "visitRecords": [],
                      });
                    } else {
                      int index = sites.indexWhere(
                        (site) => site["name"] == existingName,
                      );
                      if (index != -1) {
                        sites[index]["name"] = nameController.text;
                      }
                    }
                    filterSites(searchController.text);
                  });
                  Navigator.pop(context);
                }
              },
              child: Text(existingName == null ? "Add" : "Update"),
            ),
          ],
        );
      },
    );
  }

  void recordVisit(int index) {
    setState(() {
      sites[index]["visits"] += 1;
      sites[index]["visitRecords"].add(DateTime.now());
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Logs"),
        backgroundColor: Colors.blueAccent,
        actions: [
          IconButton(icon: Icon(Icons.add), onPressed: () => addOrEditSite()),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                labelText: "Search Sites",
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: filterSites,
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: filteredSites.length,
              itemBuilder: (context, index) {
                int originalIndex = sites.indexWhere(
                  (site) => site["name"] == filteredSites[index]["name"],
                );
                return Card(
                  child: ListTile(
                    leading: Icon(Icons.location_city, color: Colors.blue),
                    title: Text(filteredSites[index]["name"]),
                    subtitle: Text(
                      "Total Visits: ${filteredSites[index]["visits"]}",
                    ),
                    trailing: IconButton(
                      icon: Icon(Icons.edit, color: Colors.orange),
                      onPressed:
                          () => addOrEditSite(
                            existingName: filteredSites[index]["name"],
                          ),
                    ),
                    onTap: () {
                      recordVisit(originalIndex);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (context) => SiteDetailsScreen(
                                siteIndex: originalIndex,
                                siteData: sites[originalIndex],
                              ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class SiteDetailsScreen extends StatefulWidget {
  final int siteIndex;
  final Map<String, dynamic> siteData;

  const SiteDetailsScreen({
    super.key,
    required this.siteIndex,
    required this.siteData,
  });

  @override
  _SiteDetailsScreenState createState() => _SiteDetailsScreenState();
}

class _SiteDetailsScreenState extends State<SiteDetailsScreen> {
  void updateVisit(int index) {
    setState(() {
      widget.siteData["visitRecords"].updateAt(index);
      widget.siteData["visits"] += 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.siteData["name"]),
        backgroundColor: Colors.blueAccent,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(15.0),
            child: Text(
              "📌 Site: ${widget.siteData["name"]}",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ),
          Text(
            "🔢 Total Visits: ${widget.siteData["visits"]}",
            style: TextStyle(fontSize: 18, color: Colors.grey),
          ),
          SizedBox(height: 10),
          Expanded(
            child: ListView.builder(
              itemCount: widget.siteData["visitRecords"].length,
              itemBuilder: (context, index) {
                return Card(
                  margin: EdgeInsets.symmetric(vertical: 5, horizontal: 10),
                  child: Padding(
                    padding: EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Visit ${index + 1}: ${widget.siteData["visitRecords"][index]}",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            ElevatedButton.icon(
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      "Calling ${widget.siteData["name"]}...",
                                    ),
                                  ),
                                );
                              },
                              icon: Icon(Icons.call),
                              label: Text("Call"),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                              ),
                            ),
                            ElevatedButton.icon(
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      "Viewing details of visit ${index + 1}",
                                    ),
                                  ),
                                );
                              },
                              icon: Icon(Icons.visibility),
                              label: Text("View"),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.orange,
                              ),
                            ),
                            ElevatedButton.icon(
                              onPressed: () => updateVisit(index),
                              icon: Icon(Icons.update),
                              label: Text("Update"),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue,
                              ),
                            ),
                          ],
                        ),
                      ],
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
}
