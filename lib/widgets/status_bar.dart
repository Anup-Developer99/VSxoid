import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class StatusBar extends StatelessWidget {
  const StatusBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 27,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      color: const Color(0xFF1769AA),
      child: const Row(
        children: [
          Icon(Icons.code, size: 13, color: Colors.white),
          SizedBox(width: 6),
          Text(
            'VSxoid',
            style: TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
          Spacer(),
          Icon(Icons.sync_rounded, size: 12, color: Colors.white),
          SizedBox(width: 5),
          Text(
            'Workspace ready',
            style: TextStyle(color: Colors.white, fontSize: 10),
          ),
          SizedBox(width: 10),
          Icon(Icons.notifications_none, size: 13, color: Colors.white),
        ],
      ),
    );
  }
}
