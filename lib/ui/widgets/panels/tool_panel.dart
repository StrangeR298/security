import 'package:flutter/material.dart';

class ToolPanel extends StatelessWidget {
  final VoidCallback onSelectPressed;
  final VoidCallback onUndoPressed;
  final VoidCallback onDeletePressed;
  final bool canUndo;

  const ToolPanel({
    super.key,
    required this.onSelectPressed,
    required this.onUndoPressed,
    required this.onDeletePressed,
    this.canUndo = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ToolButton(
            icon: Icons.ads_click,
            tooltip: 'Выделение',
            onPressed: onSelectPressed,
          ),
          _ToolButton(
            icon: Icons.undo,
            tooltip: 'Отменить',
            onPressed: canUndo ? onUndoPressed : null,
            color: canUndo ? Colors.black : Colors.grey,
          ),
          _ToolButton(
            icon: Icons.delete,
            tooltip: 'Удалить',
            onPressed: onDeletePressed,
            color: Colors.red,
          ),
        ],
      ),
    );
  }
}

class _ToolButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final Color? color;

  const _ToolButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: IconButton(
        iconSize: 20,
        icon: Icon(icon, color: color ?? Colors.black),
        tooltip: tooltip,
        onPressed: onPressed,
      ),
    );
  }
}