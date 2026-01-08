import 'package:flutter/material.dart';

class BottomMenu extends StatefulWidget {
  final Function(String) onToolSelected;
  final String selectedTool;
  
  const BottomMenu({
    super.key, 
    required this.onToolSelected,
    required this.selectedTool,
  });

  @override
  State<BottomMenu> createState() => _BottomMenuState();
}

class _BottomMenuState extends State<BottomMenu> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isExpanded = false;

  final List<Map<String, dynamic>> _constructionTools = [
    {'icon': Icons.square, 'label': 'Стена', 'tool': 'wall'},
    {'icon': Icons.door_back_door, 'label': 'Дверь', 'tool': 'door'},
    {'icon': Icons.window, 'label': 'Окно', 'tool': 'window'},
  ];

  final List<Map<String, dynamic>> _equipmentTools = [
    {'icon': Icons.sensors, 'label': 'Датчик', 'tool': 'sensor'},
    {'icon': Icons.cable, 'label': 'Магнит', 'tool': 'magnet'},
    {'icon': Icons.warning, 'label': 'Сирена', 'tool': 'siren'},
    {'icon': Icons.memory, 'label': 'Панель', 'tool': 'panel'},
    {'icon': Icons.power, 'label': 'Питание', 'tool': 'power'},
    {'icon': Icons.videocam, 'label': 'Камера', 'tool': 'camera'},
  ];

  void _toggleExpand() {
    setState(() {
      _isExpanded = !_isExpanded;
    });
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      height: _isExpanded ? 200 : 100,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            height: 36,
            child: Row(
              children: [
                Expanded(
                  child: TabBar(
                    controller: _tabController,
                    labelColor: Colors.blue,
                    unselectedLabelColor: Colors.grey,
                    indicatorColor: Colors.blue,
                    tabs: const [
                      Tab(text: 'Конструкции'),
                      Tab(text: 'Оборудование'),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(
                    _isExpanded ? Icons.expand_less : Icons.expand_more,
                    size: 18,
                  ),
                  onPressed: _toggleExpand,
                ),
              ],
            ),
          ),
          
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildToolsRow(_constructionTools),
                _buildToolsWrap(_equipmentTools),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToolsRow(List<Map<String, dynamic>> tools) {
    return Container(
      padding: const EdgeInsets.all(8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: tools.map((tool) {
          final isSelected = widget.selectedTool == tool['tool'];
          return _BottomMenuButton(
            icon: tool['icon'] as IconData,
            label: tool['label'] as String,
            isSelected: isSelected,
            onPressed: () {
              widget.onToolSelected(tool['tool'] as String);
            },
          );
        }).toList(),
      ),
    );
  }

  Widget _buildToolsWrap(List<Map<String, dynamic>> tools) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(8),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: tools.map((tool) {
          final isSelected = widget.selectedTool == tool['tool'];
          return SizedBox(
            width: 80,
            child: _BottomMenuButton(
              icon: tool['icon'] as IconData,
              label: tool['label'] as String,
              isSelected: isSelected,
              onPressed: () {
                widget.onToolSelected(tool['tool'] as String);
              },
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _BottomMenuButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onPressed;

  const _BottomMenuButton({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue.withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          border: isSelected 
              ? Border.all(color: Colors.blue, width: 1)
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon, 
              size: 22, 
              color: isSelected ? Colors.blue : Colors.grey[700],
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                color: isSelected ? Colors.blue : Colors.grey[700],
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}