import 'package:flutter/material.dart';

enum DeviceType {
  sensor,
  magnet,
  siren,
  panel,
  power,
  camera,
  door,
  window,
}

class Device {
  final String id;
  final DeviceType type;
  final Offset position;
  final String name;
  
  Device({
    String? id,
    required this.type,
    required this.position,
    String? name,
  }) : 
    id = id ?? 'dev_${DateTime.now().millisecondsSinceEpoch}',
    name = name ?? _getDefaultName(type);
  
  static String _getDefaultName(DeviceType type) {
    switch (type) {
      case DeviceType.sensor: return 'Датчик движения';
      case DeviceType.magnet: return 'Магнитный датчик';
      case DeviceType.siren: return 'Сирена';
      case DeviceType.panel: return 'Панель управления';
      case DeviceType.power: return 'Блок питания';
      case DeviceType.camera: return 'Камера';
      case DeviceType.door: return 'Дверь';
      case DeviceType.window: return 'Окно';
      default: return 'Устройство';
    }
  }
  
  Device copyWith({
    String? id,
    DeviceType? type,
    Offset? position,
    String? name,
  }) {
    return Device(
      id: id ?? this.id,
      type: type ?? this.type,
      position: position ?? Offset(this.position.dx, this.position.dy),
      name: name ?? this.name,
    );
  }
}