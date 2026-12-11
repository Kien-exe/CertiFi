// lib/core/widgets/app_icon_action.dart
import 'package:flutter/material.dart';

/// Nút icon compact 30x30 cho cột THAO TÁC trong Data Table.
/// IconButton mặc định bị Material ép min touch target 48px nên nhiều nút
/// trong cột hẹp sẽ overflow — widget này kiểm soát kích thước tuyệt đối.
class AppIconAction extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const AppIconAction({
    super.key,
    required this.tooltip,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Icon(icon, size: 18, color: color),
        ),
      ),
    );
  }
}
