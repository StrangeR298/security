import 'package:flutter/material.dart';

class UnitConverters {
  static String formatLength(double meters) {
    return '${meters.toStringAsFixed(2)} м';
  }
  
  static String formatArea(double squareMeters) {
    return '${squareMeters.toStringAsFixed(2)} м²';
  }
  
  static Color getDeviceColor(String type) {
    switch (type) {
      case 'sensor': return Colors.green;
      case 'magnet': return Colors.blue;
      case 'siren': return Colors.red;
      case 'panel': return Colors.orange;
      case 'power': return Colors.purple;
      case 'camera': return Colors.teal;
      case 'door': return Colors.brown;
      case 'window': return Colors.cyan;
      default: return Colors.grey;
    }
  }
  
  static IconData getDeviceIcon(String type) {
    switch (type) {
      case 'sensor': return Icons.sensors;
      case 'magnet': return Icons.cable;
      case 'siren': return Icons.warning;
      case 'panel': return Icons.memory;
      case 'power': return Icons.power;
      case 'camera': return Icons.videocam;
      case 'door': return Icons.door_back_door;
      case 'window': return Icons.window;
      default: return Icons.device_unknown;
    }
  }
  
  static String getDeviceLabel(String type) {
    switch (type) {
      case 'sensor': return 'Датчик';
      case 'magnet': return 'Магнит';
      case 'siren': return 'Сирена';
      case 'panel': return 'Панель';
      case 'power': return 'Питание';
      case 'camera': return 'Камера';
      case 'door': return 'Дверь';
      case 'window': return 'Окно';
      default: return 'Устройство';
    }
  }
}