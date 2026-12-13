import 'package:flutter/widgets.dart';

/// Satu item pada `AppBottomNavBar` (CMP-P06). [id] membentuk kunci uji
/// `nav_<id>`.
class AppNavItem {
  const AppNavItem({required this.id, required this.icon, required this.label});

  final String id;
  final IconData icon;
  final String label;
}
