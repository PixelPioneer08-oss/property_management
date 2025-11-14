import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:visit/dashboard.dart';
import 'package:visit/visitbook/calendardetail_screen.dart';
import 'package:visit/visitbook/visitbook_detail/services/visitbook_service.dart';
import 'package:visit/visitbook/visitbook_detail/utils/navigation_helper.dart';
import 'package:visit/visitbook/visitbook_detail/widgets/calendar_widget.dart';
import 'package:visit/visitbook/visitbook_detail/widgets/search_widget.dart';
import 'package:visit/visitbook/visitbook_detail/widgets/stats_cards_widget.dart';
import 'package:visit/visitbook/visitbook_detail/widgets/user_profile_widget.dart';

class Visitbook extends StatefulWidget {
  const Visitbook({super.key});

  @override
  _VisitbookState createState() => _VisitbookState();
}

class _VisitbookState extends State<Visitbook> {
  Map<String, String> userProfile = {};
  Map<String, String> stats = {};
  List<Map<String, String>> selectedDateEvents = [];
  List<dynamic> searchResults = [];
  TextEditingController searchController = TextEditingController();
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _initializeData();
    searchController.addListener(_onSearchChanged);
  }

  Future<void> _initializeData() async {
    setState(() => isLoading = true);

    try {
      final profileData = await VisitbookService.fetchUserProfile();
      final statsData = await VisitbookService.fetchVisitBookStats();

      setState(() {
        userProfile = profileData;
        stats = statsData;
        isLoading = false;
      });
    } catch (e) {
      print('Error initializing data: $e');
      setState(() => isLoading = false);
    }
  }

  void _onSearchChanged() {
    _performSearch(searchController.text);
  }

  Future<void> _performSearch(String query) async {
    final results = await VisitbookService.searchProperties(query);
    setState(() {
      searchResults = results;
    });
  }

  void _onSearchResultTap(dynamic result) {
    // Handle search result tap
    print('Selected: ${result['customer_name'] ?? result['project_name']}');
  }

  void _onStatsCardTap(String screenType) {
    NavigationHelper.navigateToScreen(context, screenType);
  }

  Future<void> _onCalendarDaySelected(DateTime selectedDay) async {
    String formattedDate = DateFormat('dd-MM-yyyy').format(selectedDay);
    print('Selected day: $formattedDate');

    final events = await VisitbookService.fetchCalendarEvents(formattedDate);
    setState(() {
      selectedDateEvents = events;
    });

    showModalBottomSheet(
      context: context,
      builder: (context) {
        return EventDetailScreen(
          events: selectedDateEvents,
          selectedDate: selectedDay,
        );
      },
      isScrollControlled: true,
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Visit Book'),
        backgroundColor: Colors.teal,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const DashboardScreen()),
            );
          },
        ),
        actions: const [
          Icon(Icons.notifications),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    UserProfileWidget(
                      name: userProfile['name'] ?? 'Unknown',
                      email: userProfile['email'] ?? 'Unknown',
                      rm: userProfile['rm'] ?? 'undefined',
                      branch: userProfile['branch'] ?? 'undefined',
                    ),
                    const SizedBox(height: 16),
                    SearchWidget(
                      controller: searchController,
                      searchResults: searchResults,
                      onSearchChanged: _performSearch,
                      onResultTap: _onSearchResultTap,
                    ),
                    const SizedBox(height: 16),
                    StatsCardsWidget(
                      stats: stats,
                      onCardTap: _onStatsCardTap,
                    ),
                    const SizedBox(height: 16),
                    CalendarWidget(
                      onDaySelected: _onCalendarDaySelected,
                      eventsByDate: {},
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
    );
  }
}
