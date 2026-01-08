import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/project_manager.dart';
import '../widgets/common/top_app_bar.dart';
import '../widgets/canvas/canvas_widget.dart';
import '../widgets/panels/tool_panel.dart';
import '../widgets/panels/bottom_menu.dart';

class DesignScreen extends StatefulWidget {
  const DesignScreen({super.key});

  @override
  State<DesignScreen> createState() => _DesignScreenState();
}

class _DesignScreenState extends State<DesignScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _showEquipmentPanel = false;
  String _selectedTool = 'select';
  
  @override
  void initState() {
  super.initState();
  // Создаем проект при запуске
  WidgetsBinding.instance.addPostFrameCallback((_) {
    final manager = Provider.of<ProjectManager>(context, listen: false);
    manager.createNewProject('Офис №5');
  });
  }

  

  void _onToolSelected(String tool) {
    setState(() {
      _selectedTool = tool;
    });
  }

  void _onSelectPressed() {
    setState(() {
      _selectedTool = 'select';
    });
  }

  void _onUndoPressed() {
  final manager = Provider.of<ProjectManager>(context, listen: false);
  if (manager.canUndo) {
    manager.undo();
  }
}

  void _onDeletePressed() {
  final manager = Provider.of<ProjectManager>(context, listen: false);
  manager.deleteSelected();
}

  void _showEquipmentModal() {
    setState(() {
      _showEquipmentPanel = true;
    });
  }

  void _hideEquipmentModal() {
    setState(() {
      _showEquipmentPanel = false;
    });
  }

  void _openDrawer() {
    _scaffoldKey.currentState?.openDrawer();
  }

  @override
  Widget build(BuildContext context) {
    final manager = Provider.of<ProjectManager>(context);
    final project = manager.currentProject;

    return Scaffold(
      key: _scaffoldKey,
      drawer: _buildDrawer(),
      appBar: TopAppBar(
        onMenuPressed: _openDrawer,
        onEquipmentPressed: _showEquipmentModal,
        projectName: project?.name ?? 'Новый проект',
      ),
      body: Stack(
        children: [
          // Основной контент
          Column(
            children: [
              Expanded(
                child: CanvasWidget(
                  selectedTool: _selectedTool,
                ),
              ),
              BottomMenu(onToolSelected: _onToolSelected, selectedTool: _selectedTool,),
            ],
          ),
          
          // Правая панель инструментов
          Positioned(
            right: 16,
            top: 100,
            child: ToolPanel(
              onSelectPressed: _onSelectPressed,
              onUndoPressed: _onUndoPressed,
              onDeletePressed: _onDeletePressed,
              canUndo: manager.canUndo,
            ),
          ),
          
          // Модальное окно оборудования
          if (_showEquipmentPanel) _buildEquipmentModal(manager),
        ],
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(
              color: Colors.blue,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'SecurityPlan Pro',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Проектирование сигнализации',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.add),
            title: const Text('Новый проект'),
            onTap: () {
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.folder),
            title: const Text('Мои проекты'),
            onTap: () {
              Navigator.pop(context);
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Настройки'),
            onTap: () {
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.help),
            title: const Text('Справка'),
            onTap: () {
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildEquipmentModal(ProjectManager manager) {
    final project = manager.currentProject;
    if (project == null) return const SizedBox.shrink();

    return Stack(
      children: [
        // Затемнение фона
        Positioned.fill(
          child: Container(
            color: Colors.black54,
          ),
        ),
        // Модальное окно
        Center(
          child: Container(
            width: 300,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.assessment, color: Colors.blue),
                    SizedBox(width: 8),
                    Text(
                      'Оборудование',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                
                // Оборудование
                ...project.equipmentCount.entries.map((entry) {
                  return _buildEquipmentItem(
                    _getEquipmentName(entry.key),
                    '${entry.value} шт.',
                  );
                }).toList(),
                
                // Если оборудование отсутствует
                if (project.equipmentCount.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      'Оборудование не добавлено',
                      style: TextStyle(
                        color: Colors.grey,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _hideEquipmentModal,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Закрыть'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEquipmentItem(String name, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(name, style: const TextStyle(fontSize: 16)),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.blue,
            ),
          ),
        ],
      ),
    );
  }

  String _getEquipmentName(String type) {
    switch (type) {
      case 'sensor': return 'Датчики движения';
      case 'magnet': return 'Магнитные датчики';
      case 'siren': return 'Сирены';
      case 'panel': return 'Панели управления';
      case 'power': return 'Блоки питания';
      case 'camera': return 'Камеры';
      default: return 'Оборудование';
    }
  }
}