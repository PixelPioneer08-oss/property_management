import 'package:flutter/material.dart';
import 'package:visit/visitbook/new%20leads/newleads.dart';
import 'package:visit/visitbook/contacts_screen/contacts_screen.dart';
import 'package:visit/visitbook/interested_screen.dart';
import 'package:visit/visitbook/callback_screen.dart';
import 'package:visit/visitbook/missed_screen.dart';
import 'package:visit/visitbook/sales_screen.dart';

class NavigationHelper {
  static Widget getScreenByType(String screenType) {
    switch (screenType) {
      case 'contacts':
        return const ContactsScreen();
      case 'interested':
        return const InterestedScreen();
      case 'NewLeadsScreen':
        return const NewLeadsScreen();
      case 'sales':
        return const SalesScreen();
      case 'missed':
        return const MissedScreen();
      case 'callBack':
        return const CallBackScreen();
      default:
        return const Center(child: Text('Unknown Screen'));
    }
  }

  static void navigateToScreen(BuildContext context, String screenType) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => getScreenByType(screenType)),
    );
  }
}