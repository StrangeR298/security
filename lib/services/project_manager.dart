import 'dart:ui';

import 'package:flutter/foundation.dart';
import '../models/project.dart';
import '../models/wall.dart';
import '../models/device.dart';

class ProjectManager extends ChangeNotifier {
  Project? _currentProject;
  final List<ProjectState> _history = [];
  int _historyIndex = -1;
  
  Project? get currentProject => _currentProject;
  bool get canUndo => _historyIndex > 0;
  bool get canRedo => _historyIndex < _history.length - 1;
  
  String? _selectedDeviceId;
  String? _selectedWallId;
  
  String? get selectedDeviceId => _selectedDeviceId;
  String? get selectedWallId => _selectedWallId;
  
  Future<void> createNewProject(String name) async {
    _currentProject = Project.createNew(name);
    _saveToHistory();
    notifyListeners();
  }
  
  void addWall(Wall wall) {
    if (_currentProject != null) {
      _currentProject = _currentProject!.addWall(wall);
      _saveToHistory();
      notifyListeners();
    }
  }
  
  void addDevice(Device device) {
    if (_currentProject != null) {
      _currentProject = _currentProject!.addDevice(device);
      _saveToHistory();
      notifyListeners();
    }
  }
  
  void deleteSelected() {
    if (_selectedDeviceId != null && _currentProject != null) {
      _currentProject = _currentProject!.removeDevice(_selectedDeviceId!);
      _selectedDeviceId = null;
      _saveToHistory();
      notifyListeners();
    } else if (_selectedWallId != null && _currentProject != null) {
      _currentProject = _currentProject!.removeWall(_selectedWallId!);
      _selectedWallId = null;
      _saveToHistory();
      notifyListeners();
    }
  }
  
  void moveDevice(String deviceId, Offset newPosition) {
    if (_currentProject == null) return;
    
    try {
      final device = _currentProject!.devices.firstWhere((d) => d.id == deviceId);
      final updatedDevice = device.copyWith(position: newPosition);
      _currentProject = _currentProject!.updateDevice(deviceId, updatedDevice);
      _saveToHistory();
      notifyListeners();
    } catch (e) {
      if (kDebugMode) {
        print('Device not found: $deviceId');
      }
    }
  }
  
  void moveWall(String wallId, Offset delta) {
    if (_currentProject == null) return;
    
    try {
      final wall = _currentProject!.walls.firstWhere((w) => w.id == wallId);
      final updatedWall = wall.copyWith(
        start: Offset(wall.start.dx + delta.dx, wall.start.dy + delta.dy),
        end: Offset(wall.end.dx + delta.dx, wall.end.dy + delta.dy),
      );
      _currentProject = _currentProject!.updateWall(wallId, updatedWall);
      _saveToHistory();
      notifyListeners();
    } catch (e) {
      if (kDebugMode) {
        print('Wall not found: $wallId');
      }
    }
  }
  
  void selectDevice(String deviceId) {
    _selectedDeviceId = deviceId;
    _selectedWallId = null;
    notifyListeners();
  }
  
  void selectWall(String wallId) {
    _selectedWallId = wallId;
    _selectedDeviceId = null;
    notifyListeners();
  }
  
  void clearSelection() {
    _selectedDeviceId = null;
    _selectedWallId = null;
    notifyListeners();
  }
  
  void undo() {
    if (canUndo) {
      _historyIndex--;
      _restoreFromHistory();
      notifyListeners();
    }
  }
  
  void redo() {
    if (canRedo) {
      _historyIndex++;
      _restoreFromHistory();
      notifyListeners();
    }
  }
  
  void _saveToHistory() {
    if (_currentProject != null) {
      // Удаляем будущие состояния
      if (_historyIndex < _history.length - 1) {
        _history.removeRange(_historyIndex + 1, _history.length);
      }
      
      // Сохраняем текущее состояние
      _history.add(_currentProject!.state);
      
      // Ограничиваем размер истории
      if (_history.length > 20) {
        _history.removeAt(0);
        _historyIndex--;
      }
      
      _historyIndex = _history.length - 1;
    }
  }
  
  void _restoreFromHistory() {
    if (_historyIndex >= 0 && _historyIndex < _history.length && _currentProject != null) {
      final state = _history[_historyIndex];
      
      // Восстанавливаем проект из состояния
      _currentProject = Project(
        id: _currentProject!.id,
        name: _currentProject!.name,
        createdAt: _currentProject!.createdAt,
        updatedAt: DateTime.now(),
        walls: state.walls.map((w) => Wall(
          id: w.id,
          start: Offset(w.start.dx, w.start.dy),
          end: Offset(w.end.dx, w.end.dy),
        )).toList(),
        devices: state.devices.map((d) => Device(
          id: d.id,
          type: d.type,
          position: Offset(d.position.dx, d.position.dy),
          name: d.name,
        )).toList(),
      );
      
      // Сбрасываем выделение при отмене
      _selectedDeviceId = null;
      _selectedWallId = null;
    }
  }
}