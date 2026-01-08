import 'package:flutter/material.dart';
import '../../../models/wall.dart';
import '../../../models/device.dart';

class GestureState {
  Offset? startPoint;
  Offset? currentPoint;
  Offset? dragStartPoint;
  bool isDrawing = false;
  bool isDragging = false;
  bool isResizing = false;
  bool isScaling = false;
  double scale = 1.0;
  Offset offset = Offset.zero;
  Offset previousOffset = Offset.zero;
  double previousScale = 1.0;
}

class GestureHandler {
  final GestureState state = GestureState();
  String selectedTool = 'select';
  
  // Коллбэки
  Function(Wall)? onWallCreated;
  Function(Device)? onDeviceAdded;
  Function(String)? onDeviceSelected;
  Function(String)? onWallSelected;
  Function(Offset, int?)? onWallEndpointSelected;
  Function()? onSelectionCleared;
  
  void onScaleStart(ScaleStartDetails details) {
    state.previousScale = state.scale;
    state.previousOffset = state.offset;
    state.isScaling = details.pointerCount > 1;
    
    if (!state.isScaling) {
      // Обработка начала жеста
    }
  }
  
  void onScaleUpdate(ScaleUpdateDetails details) {
    if (state.isScaling || details.scale != 1.0) {
      // Масштабирование
      state.scale = (state.previousScale * details.scale).clamp(0.5, 5.0);
      
      final focalPoint = details.localFocalPoint;
      final previousFocal = (focalPoint - state.previousOffset) / state.previousScale;
      final newFocal = previousFocal * state.scale;
      state.offset = focalPoint - newFocal;
    }
  }
  
  void onScaleEnd(ScaleEndDetails details) {
    state.previousScale = state.scale;
  }
  
  void onTapDown(TapDownDetails details) {
    // Базовая реализация
  }
  
  // Очистка состояния
  void clear() {
    state.isDrawing = false;
    state.isDragging = false;
    state.isResizing = false;
    state.startPoint = null;
    state.currentPoint = null;
    state.dragStartPoint = null;
  }
  
  // Установка инструмента
  void setTool(String tool) {
    selectedTool = tool;
    clear();
  }
}