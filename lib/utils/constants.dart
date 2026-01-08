class AppConstants {
  // Размеры и масштабы
  static const double pixelsPerMeter = 20.0;
  static const double gridSize = 20.0;
  static const double defaultWallThickness = 0.2;
  
  // Размеры объектов
  static const double deviceIconSize = 24.0;
  static const double selectionRadius = 15.0;
  static const double lineHitTolerance = 10.0;
  
  // Ограничения
  static const double minZoom = 0.5;
  static const double maxZoom = 5.0;
  static const int maxHistorySize = 20;
  
  // Цвета
  static const int primaryColorValue = 0xFF2563EB;
  static const int secondaryColorValue = 0xFF64748B;
  static const int dangerColorValue = 0xFFDC2626;
  static const int successColorValue = 0xFF16A34A;
  static const int warningColorValue = 0xFFF59E0B;
  
  // Типы инструментов
  static const List<String> constructionTools = ['wall', 'door', 'window'];
  static const List<String> equipmentTools = [
    'sensor', 'magnet', 'siren', 'panel', 'power', 'camera'
  ];
}