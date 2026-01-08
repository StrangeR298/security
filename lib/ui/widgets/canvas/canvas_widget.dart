import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:provider/provider.dart';
import '../../../services/project_manager.dart';
import '../../../models/wall.dart';
import '../../../models/device.dart';
import '../../../utils/math_utils.dart';
import 'canvas_painter.dart'; // Импортируем CanvasPainter

class CanvasWidget extends StatefulWidget {
  final String? selectedTool;
  
  const CanvasWidget({
    super.key,
    this.selectedTool = 'select',
  });
  
  @override
  State<CanvasWidget> createState() => _CanvasWidgetState();
}

class _CanvasWidgetState extends State<CanvasWidget> {
  Offset? _drawStart;
  Offset? _drawCurrent;
  Device? _selectedDevice;
  Wall? _selectedWall;
  bool _isDragging = false;
  Offset _dragStart = Offset.zero;
  Offset _canvasOffset = Offset.zero;
  double _canvasScale = 1.0;
  double _previousScale = 1.0;
  Offset _previousOffset = Offset.zero;
  
  @override
  Widget build(BuildContext context) {
    return Consumer<ProjectManager>(
      builder: (context, projectManager, child) {
        final project = projectManager.currentProject;
        
        return GestureDetector(
          onScaleStart: (details) => _onScaleStart(details, projectManager),
          onScaleUpdate: (details) => _onScaleUpdate(details, projectManager),
          onScaleEnd: (details) => _onScaleEnd(details, projectManager),
          onTapDown: (details) => _onTapDown(details, projectManager),
          onDoubleTap: _resetView,
          child: Transform.scale(
            scale: _canvasScale,
            child: Transform.translate(
              offset: _canvasOffset,
              child: CustomPaint(
                size: MediaQuery.of(context).size,
                painter: CanvasPainter( // Используем CanvasPainter из отдельного файла
                  walls: project?.walls ?? [],
                  devices: project?.devices ?? [],
                  drawStart: _drawStart,
                  drawCurrent: _drawCurrent,
                  selectedTool: widget.selectedTool ?? 'select',
                  selectedDevice: _selectedDevice,
                  selectedWall: _selectedWall,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
  
  void _onTapDown(TapDownDetails details, ProjectManager manager) {
    if (_isEquipmentTool(widget.selectedTool ?? '')) {
      final position = _globalToLocal(details.localPosition);
      final snappedPosition = MathUtils.snapToGrid(position);
      
      _addEquipment(snappedPosition, manager);
    }
  }
  
  void _onScaleStart(ScaleStartDetails details, ProjectManager manager) {
    _previousScale = _canvasScale;
    _previousOffset = _canvasOffset;
    
    final position = _globalToLocal(details.localFocalPoint);
    
    if (details.pointerCount == 1) {
      // Сохраняем точку начала касания
      setState(() {
        _drawStart = position;
      });
      
      if (widget.selectedTool == 'wall' || 
          widget.selectedTool == 'door' || 
          widget.selectedTool == 'window') {
        // Начало рисования конструкции
        setState(() {
          if (widget.selectedTool == 'wall') {
            _drawCurrent = _drawStart;
          }
          _clearSelection();
        });
      } else if (widget.selectedTool == 'select') {
        // Проверяем выделение объекта
        _handleSelectionOrDragStart(position, manager);
      }
    }
  }
  
  void _onScaleUpdate(ScaleUpdateDetails details, ProjectManager manager) {
    final position = _globalToLocal(details.localFocalPoint);
    
    if (details.pointerCount > 1) {
      // Масштабирование двумя пальцами
      _canvasScale = (_previousScale * details.scale).clamp(0.5, 5.0);
      
      // Корректируем смещение
      final focalPoint = details.localFocalPoint;
      final previousFocal = (focalPoint - _previousOffset) / _previousScale;
      final newFocal = previousFocal * _canvasScale;
      _canvasOffset = focalPoint - newFocal;
      
      setState(() {});
    } else if (details.pointerCount == 1) {
      // Одиночное касание
      if (widget.selectedTool == 'wall' && _drawStart != null) {
        // Рисование стены - обновляем предпросмотр
        setState(() {
          _drawCurrent = position;
        });
      } else if (_isDragging && _selectedDevice != null) {
        // Перемещение устройства
        final delta = position - _dragStart;
        manager.moveDevice(_selectedDevice!.id, 
          MathUtils.snapToGrid(_selectedDevice!.position + delta));
        _dragStart = position;
      } else if (_isDragging && _selectedWall != null) {
        // Перемещение стены
        final delta = position - _dragStart;
        manager.moveWall(_selectedWall!.id, delta);
        _dragStart = position;
      } else if (widget.selectedTool == 'select' && !_isDragging) {
        // Панорамирование канваса
        final delta = details.localFocalPoint - details.focalPoint;
        _canvasOffset = _previousOffset + delta;
        setState(() {});
      }
    }
  }
  
  void _onScaleEnd(ScaleEndDetails details, ProjectManager manager) {
    // Завершение рисования конструкции
    if ((widget.selectedTool == 'wall' || 
         widget.selectedTool == 'door' || 
         widget.selectedTool == 'window') && 
        _drawStart != null) {
      
      if (widget.selectedTool == 'wall' && _drawCurrent != null) {
        // Для стены нужна минимальная длина
        final distance = MathUtils.distance(_drawStart!, _drawCurrent!);
        if (distance > 10) {
          final start = MathUtils.snapToGrid(_drawStart!);
          final end = MathUtils.snapToGrid(_drawCurrent!);
          manager.addWall(Wall(start: start, end: end));
        }
      } else if (widget.selectedTool == 'door' || widget.selectedTool == 'window') {
        // Для дверей и окон добавляем в точку тапа
        final position = MathUtils.snapToGrid(_drawStart!);
        
        if (widget.selectedTool == 'door') {
          manager.addDevice(Device(
            type: DeviceType.door,
            position: position,
          ));
        } else if (widget.selectedTool == 'window') {
          manager.addDevice(Device(
            type: DeviceType.window,
            position: position,
          ));
        }
      }
    }
    
    setState(() {
      _drawStart = null;
      _drawCurrent = null;
      _isDragging = false;
    });
    
    _previousScale = _canvasScale;
    _previousOffset = _canvasOffset;
  }
  
  void _addEquipment(Offset position, ProjectManager manager) {
    if (!_isEquipmentTool(widget.selectedTool ?? '')) return;
    
    final deviceType = _getDeviceTypeFromTool(widget.selectedTool!);
    
    manager.addDevice(Device(
      type: deviceType,
      position: position,
    ));
  }
  
  void _handleSelectionOrDragStart(Offset position, ProjectManager manager) {
    final project = manager.currentProject;
    if (project == null) return;
    
    // Проверяем устройства
    for (final device in project.devices) {
      if (_isPointInDevice(position, device)) {
        setState(() {
          _selectedDevice = device;
          _selectedWall = null;
          _isDragging = true;
          _dragStart = position;
        });
        
        manager.selectDevice(device.id);
        return;
      }
    }
    
    // Проверяем стены
    for (final wall in project.walls) {
      if (_isPointOnWall(position, wall)) {
        setState(() {
          _selectedWall = wall;
          _selectedDevice = null;
          _isDragging = true;
          _dragStart = position;
        });
        
        manager.selectWall(wall.id);
        return;
      }
    }
    
    // Ничего не выделено - снимаем выделение
    _clearSelection();
    manager.clearSelection();
  }
  
  void _clearSelection() {
    setState(() {
      _selectedDevice = null;
      _selectedWall = null;
      _isDragging = false;
    });
  }
  
  bool _isPointInDevice(Offset point, Device device) {
    const size = 24.0;
    final dx = point.dx - device.position.dx;
    final dy = point.dy - device.position.dy;
    return math.sqrt(dx * dx + dy * dy) <= size / 2;
  }
  
  bool _isPointOnWall(Offset point, Wall wall) {
    return MathUtils.isPointOnLine(point, wall.start, wall.end, 10 / _canvasScale);
  }
  
  bool _isEquipmentTool(String tool) {
    return tool == 'sensor' || 
           tool == 'magnet' || 
           tool == 'siren' || 
           tool == 'panel' || 
           tool == 'power' || 
           tool == 'camera';
  }
  
  DeviceType _getDeviceTypeFromTool(String tool) {
    switch (tool) {
      case 'sensor': return DeviceType.sensor;
      case 'magnet': return DeviceType.magnet;
      case 'siren': return DeviceType.siren;
      case 'panel': return DeviceType.panel;
      case 'power': return DeviceType.power;
      case 'camera': return DeviceType.camera;
      case 'door': return DeviceType.door;
      case 'window': return DeviceType.window;
      default: return DeviceType.sensor;
    }
  }
  
  Offset _globalToLocal(Offset global) {
    return (global - _canvasOffset) / _canvasScale;
  }
  
  void _resetView() {
    setState(() {
      _canvasOffset = Offset.zero;
      _canvasScale = 1.0;
      _previousScale = 1.0;
      _previousOffset = Offset.zero;
    });
  }
}