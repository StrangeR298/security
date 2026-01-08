import 'dart:ui';

import 'wall.dart';
import 'device.dart';

class ProjectState {
  final List<Wall> walls;
  final List<Device> devices;
  
  const ProjectState({
    required this.walls,
    required this.devices,
  });
  
  ProjectState copy() {
    return ProjectState(
      walls: walls.map((w) => Wall(
        id: w.id,
        start: Offset(w.start.dx, w.start.dy),
        end: Offset(w.end.dx, w.end.dy),
      )).toList(),
      devices: devices.map((d) => Device(
        id: d.id,
        type: d.type,
        position: Offset(d.position.dx, d.position.dy),
        name: d.name,
      )).toList(),
    );
  }
}

class Project {
  final String id;
  final String name;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<Wall> walls;
  final List<Device> devices;
  
  Project({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.updatedAt,
    required this.walls,
    required this.devices,
  });
  
  ProjectState get state => ProjectState(
    walls: walls.map((w) => Wall(
      id: w.id,
      start: Offset(w.start.dx, w.start.dy),
      end: Offset(w.end.dx, w.end.dy),
    )).toList(),
    devices: devices.map((d) => Device(
      id: d.id,
      type: d.type,
      position: Offset(d.position.dx, d.position.dy),
      name: d.name,
    )).toList(),
  );
  
  double get area {
    if (walls.isEmpty) return 0;
    return walls.length * 10.0;
  }
  
  Map<String, int> get equipmentCount {
    final count = <String, int>{};
    for (final device in devices) {
      final typeName = device.type.toString().split('.').last;
      count[typeName] = (count[typeName] ?? 0) + 1;
    }
    return count;
  }
  
  double get totalWallLength {
    return walls.fold(0.0, (sum, wall) => sum + wall.length);
  }
  
  Project copyWith({
    String? id,
    String? name,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<Wall>? walls,
    List<Device>? devices,
  }) {
    return Project(
      id: id ?? this.id,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      walls: walls ?? List.from(this.walls),
      devices: devices ?? List.from(this.devices),
    );
  }
  
  Project addWall(Wall wall) {
    return copyWith(
      walls: [...walls, wall],
    );
  }
  
  Project addDevice(Device device) {
    return copyWith(
      devices: [...devices, device],
    );
  }
  
  Project removeDevice(String deviceId) {
    return copyWith(
      devices: devices.where((d) => d.id != deviceId).toList(),
    );
  }
  
  Project removeWall(String wallId) {
    return copyWith(
      walls: walls.where((w) => w.id != wallId).toList(),
    );
  }
  
  Project updateDevice(String deviceId, Device updatedDevice) {
    final newDevices = devices.map((d) {
      return d.id == deviceId ? updatedDevice : d;
    }).toList();
    
    return copyWith(devices: newDevices);
  }
  
  Project updateWall(String wallId, Wall updatedWall) {
    final newWalls = walls.map((w) {
      return w.id == wallId ? updatedWall : w;
    }).toList();
    
    return copyWith(walls: newWalls);
  }
  
  factory Project.createNew(String name) {
    final now = DateTime.now();
    return Project(
      id: now.millisecondsSinceEpoch.toString(),
      name: name,
      createdAt: now,
      updatedAt: now,
      walls: [],
      devices: [],
    );
  }
}