import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:security/utils/constants.dart';

class MathUtils {
  static double distance(Offset a, Offset b) {
    final dx = a.dx - b.dx;
    final dy = a.dy - b.dy;
    return math.sqrt(dx * dx + dy * dy);
  }
  
  static double pixelsToMeters(double pixels) {
    return pixels / AppConstants.pixelsPerMeter;
  }
  
  static double metersToPixels(double meters) {
    return meters * AppConstants.pixelsPerMeter;
  }
  
  static Offset snapToGrid(Offset point) {
    const gridSize = AppConstants.gridSize;
    final snappedX = (point.dx / gridSize).round() * gridSize;
    final snappedY = (point.dy / gridSize).round() * gridSize;
    return Offset(snappedX, snappedY);
  }
  
  static bool isPointNear(Offset point, Offset target, double tolerance) {
    return distance(point, target) <= tolerance;
  }
  
  static bool isPointOnLine(Offset point, Offset start, Offset end, double tolerance) {
    final lineLength = distance(start, end);
    final distanceToStart = distance(point, start);
    final distanceToEnd = distance(point, end);
    
    return (distanceToStart + distanceToEnd - lineLength).abs() < tolerance;
  }
}