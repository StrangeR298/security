import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../../../models/wall.dart';
import '../../../models/device.dart';

class CanvasPainter extends CustomPainter {
  final List<Wall> walls;
  final List<Device> devices;
  final Offset? drawStart;
  final Offset? drawCurrent;
  final String selectedTool;
  final Device? selectedDevice;
  final Wall? selectedWall;
  
  const CanvasPainter({
    required this.walls,
    required this.devices,
    this.drawStart,
    this.drawCurrent,
    required this.selectedTool,
    this.selectedDevice,
    this.selectedWall,
  });
  
  @override
  void paint(Canvas canvas, Size size) {
    // 1. Рисуем сетку
    _drawGrid(canvas, size);
    
    // 2. Рисуем стены
    for (final wall in walls) {
      _drawWall(canvas, wall, wall == selectedWall);
    }
    
    // 3. Рисуем оборудование
    for (final device in devices) {
      _drawDevice(canvas, device, device == selectedDevice);
    }
    
    // 4. Рисуем предпросмотр (если рисуем)
    if ((selectedTool == 'wall' || selectedTool == 'door' || selectedTool == 'window') && 
        drawStart != null && drawCurrent != null) {
      _drawConstructionPreview(canvas, drawStart!, drawCurrent!, selectedTool);
    }
  }
  
  // Отрисовка сетки
  void _drawGrid(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.grey.withOpacity(0.3)
      ..strokeWidth = 0.5;
    
    const step = 20.0;
    
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }
  
  // Отрисовка стены
  void _drawWall(Canvas canvas, Wall wall, bool isSelected) {
    final paint = Paint()
      ..color = isSelected ? Colors.blue : Colors.black
      ..strokeWidth = isSelected ? 4.0 : 3.0
      ..strokeCap = StrokeCap.round;
    
    canvas.drawLine(wall.start, wall.end, paint);
    
    // Отображение длины для выделенных стен
    if (isSelected) {
      _drawWallLength(canvas, wall);
    }
  }
  
  // Отображение длины стены
  void _drawWallLength(Canvas canvas, Wall wall) {
    final center = Offset(
      (wall.start.dx + wall.end.dx) / 2,
      (wall.start.dy + wall.end.dy) / 2,
    );
    
    final text = '${wall.length.toStringAsFixed(2)} м';
    final textSpan = TextSpan(
      text: text,
      style: const TextStyle(
        color: Colors.blue,
        fontSize: 12,
        backgroundColor: Colors.white,
      ),
    );
    
    final textPainter = TextPainter(
      text: textSpan,
      textDirection: TextDirection.ltr,
    )..layout();
    
    textPainter.paint(canvas, 
      Offset(center.dx - textPainter.width / 2, center.dy - textPainter.height / 2));
  }
  
  // Отрисовка устройства
  void _drawDevice(Canvas canvas, Device device, bool isSelected) {
    const size = 24.0;
    
    // Выделение
    if (isSelected) {
      final paint = Paint()
        ..color = Colors.blue.withOpacity(0.3)
        ..style = PaintingStyle.fill;
      
      canvas.drawCircle(device.position, size, paint);
    }
    
    // Основная иконка
    final color = _getDeviceColor(device.type);
    final paint = Paint()
      ..color = isSelected ? Colors.blue : color
      ..style = PaintingStyle.fill;
    
    // Отрисовка в зависимости от типа
    switch (device.type) {
      case DeviceType.sensor:
        canvas.drawCircle(device.position, size / 2, paint);
        canvas.drawCircle(device.position, size / 4, Paint()..color = Colors.white);
        break;
        
      case DeviceType.magnet:
        canvas.drawRect(
          Rect.fromCenter(
            center: device.position,
            width: size,
            height: size,
          ),
          paint,
        );
        break;
        
      case DeviceType.door:
        _drawDoor(canvas, device.position, size, paint);
        break;
        
      case DeviceType.window:
        _drawWindow(canvas, device.position, size, paint);
        break;
        
      case DeviceType.siren:
        _drawSiren(canvas, device.position, size, paint);
        break;
        
      case DeviceType.panel:
        _drawHexagon(canvas, device.position, size / 2, paint);
        break;
        
      case DeviceType.power:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: device.position,
              width: size * 1.2,
              height: size,
            ),
            const Radius.circular(4),
          ),
          paint,
        );
        break;
        
      case DeviceType.camera:
        _drawCamera(canvas, device.position, size, paint);
        break;
        
      default:
        canvas.drawCircle(device.position, size / 2, paint);
    }
  }
  
  // Отрисовка двери
  void _drawDoor(Canvas canvas, Offset position, double size, Paint paint) {
    final doorRect = Rect.fromCenter(
      center: position,
      width: size * 0.8,
      height: size * 1.5,
    );
    
    canvas.drawRect(doorRect, paint);
    
    // Ручка
    final handlePaint = Paint()
      ..color = Colors.yellow
      ..style = PaintingStyle.fill;
    
    canvas.drawCircle(
      Offset(position.dx + size * 0.3, position.dy),
      size * 0.1,
      handlePaint,
    );
  }
  
  // Отрисовка окна
  void _drawWindow(Canvas canvas, Offset position, double size, Paint paint) {
    final windowRect = Rect.fromCenter(
      center: position,
      width: size * 1.8,
      height: size * 1.2,
    );
    
    final framePaint = Paint()
      ..color = Colors.blue
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    
    canvas.drawRect(windowRect, framePaint);
    
    // Перекрестие
    canvas.drawLine(
      Offset(position.dx, position.dy - size * 0.6),
      Offset(position.dx, position.dy + size * 0.6),
      framePaint,
    );
    
    canvas.drawLine(
      Offset(position.dx - size * 0.9, position.dy),
      Offset(position.dx + size * 0.9, position.dy),
      framePaint,
    );
  }
  
  // Отрисовка сирены
  void _drawSiren(Canvas canvas, Offset position, double size, Paint paint) {
    final path = Path()
      ..moveTo(position.dx, position.dy - size / 2)
      ..lineTo(position.dx - size / 2, position.dy + size / 2)
      ..lineTo(position.dx + size / 2, position.dy + size / 2)
      ..close();
    canvas.drawPath(path, paint);
  }
  
  // Отрисовка шестиугольника (панель)
  void _drawHexagon(Canvas canvas, Offset center, double size, Paint paint) {
    final path = Path();
    for (int i = 0; i < 6; i++) {
      final angle = 2.0 * math.pi * i / 6;
      final x = center.dx + size * math.cos(angle);
      final y = center.dy + size * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }
  
  // Отрисовка камеры
  void _drawCamera(Canvas canvas, Offset position, double size, Paint paint) {
    // Корпус
    canvas.drawRect(
      Rect.fromCenter(
        center: position,
        width: size,
        height: size * 0.7,
      ),
      paint,
    );
    
    // Объектив
    final lensPaint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.fill;
    
    canvas.drawCircle(
      Offset(position.dx, position.dy - size * 0.1),
      size * 0.2,
      lensPaint,
    );
  }
  
  // Отрисовка предпросмотра конструкции
  void _drawConstructionPreview(Canvas canvas, Offset start, Offset end, String tool) {
    final paint = Paint()
      ..color = Colors.blue.withOpacity(0.7)
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;
    
    if (tool == 'wall') {
      canvas.drawLine(start, end, paint);
      
      // Конечные точки
      final pointPaint = Paint()
        ..color = Colors.blue
        ..style = PaintingStyle.fill;
      
      canvas.drawCircle(start, 6, pointPaint);
      canvas.drawCircle(end, 6, pointPaint);
    } else if (tool == 'door' || tool == 'window') {
      // Для дверей и окон показываем только точку в месте тапа
      final pointPaint = Paint()
        ..color = Colors.blue
        ..style = PaintingStyle.fill;
      
      canvas.drawCircle(start, 12, pointPaint);
      
      // Показываем иконку превью
      final previewPaint = Paint()
        ..color = Colors.blue.withOpacity(0.5)
        ..style = PaintingStyle.fill;
      
      if (tool == 'door') {
        _drawDoor(canvas, start, 16, previewPaint);
      } else if (tool == 'window') {
        _drawWindow(canvas, start, 16, previewPaint);
      }
    }
  }
  
  // Получение цвета для типа устройства
  Color _getDeviceColor(DeviceType type) {
    switch (type) {
      case DeviceType.sensor: return Colors.green;
      case DeviceType.magnet: return Colors.blue;
      case DeviceType.siren: return Colors.red;
      case DeviceType.panel: return Colors.orange;
      case DeviceType.power: return Colors.purple;
      case DeviceType.camera: return Colors.teal;
      case DeviceType.door: return Colors.brown;
      case DeviceType.window: return Colors.cyan;
    }
  }
  
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}