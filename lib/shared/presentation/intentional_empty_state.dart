import 'package:flutter/material.dart';

import 'design_system/design_system.dart';

class IntentionalEmptyState extends StatelessWidget {
  const IntentionalEmptyState({
    required this.icon,
    required this.title,
    required this.message,
    super.key,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return SpeedyEmptyState(icon: icon, title: title, message: message);
  }
}
