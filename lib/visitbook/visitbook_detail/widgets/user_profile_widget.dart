import 'package:flutter/material.dart';

class UserProfileWidget extends StatelessWidget {
  final String name;
  final String email;
  final String rm;
  final String branch;

  const UserProfileWidget({
    super.key,
    required this.name,
    required this.email,
    required this.rm,
    required this.branch,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          backgroundColor: Colors.blue,
          child: const Icon(Icons.person, color: Colors.white),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(name),
            Text(email),
            Text('R.M - $rm'),
            Text('Branch - $branch'),
          ],
        ),
      ],
    );
  }
}
