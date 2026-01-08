import 'package:flutter/material.dart';
import '../utils/math_utils.dart';

class Wall {
  final String id;
  final Offset start;
  final Offset end;
  
  Wall({
    String? id,
    required this.start,
    required this.end,
  }) : id = id ?? 'wall_${DateTime.now().millisecondsSinceEpoch}';
  
  double get length => MathUtils.pixelsToMeters(MathUtils.distance(start, end));
  
  Wall copyWith({
    String? id,
    Offset? start,
    Offset? end,
  }) {
    return Wall(
      id: id ?? this.id,
      start: start ?? Offset(this.start.dx, this.start.dy),
      end: end ?? Offset(this.end.dx, this.end.dy),
    );
  }
}