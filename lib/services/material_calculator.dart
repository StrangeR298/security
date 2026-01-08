import '../models/project.dart';

class MaterialCalculator {
  static double calculateCableLength(Project project) {
    if (project.devices.isEmpty) return 0;
    
    // Упрощенный расчет
    return project.devices.length * 5.0;
  }
  
  static Map<String, dynamic> generateBillOfMaterials(Project project) {
    return {
      'equipment': project.equipmentCount,
      'cable_length': calculateCableLength(project),
      'total_cost': _estimateCost(project),
    };
  }
  
  static double _estimateCost(Project project) {
    const Map<String, double> prices = {
      'sensor': 1500.0,
      'magnet': 800.0,
      'siren': 2500.0,
      'panel': 12000.0,
      'power': 3000.0,
      'camera': 5000.0,
    };
    
    double total = 0;
    final equipment = project.equipmentCount;
    
    equipment.forEach((type, count) {
      total += (prices[type] ?? 1000.0) * count;
    });
    
    total += calculateCableLength(project) * 50.0; // Кабель 50 руб/м
    total += 5000.0; // Монтажные работы
    
    return total;
  }
}