import 'package:flutter/material.dart';

class TopAppBar extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback onMenuPressed;
  final VoidCallback onEquipmentPressed;
  final String projectName;
  
  const TopAppBar({
    super.key,
    required this.onMenuPressed,
    required this.onEquipmentPressed,
    required this.projectName,
  });
  
  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
  
  @override
  Widget build(BuildContext context) {
    return AppBar(
      leading: IconButton(
        icon: const Icon(Icons.menu),
        onPressed: onMenuPressed,
      ),
      title: Text(projectName),
      actions: [
        IconButton(
          icon: const Icon(Icons.assessment),
          onPressed: onEquipmentPressed,
          tooltip: 'Ведомость оборудования',
        ),
      ],
    );
  }
}