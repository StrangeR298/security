import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'ui/screens/design_screen.dart';
import 'services/project_manager.dart';
import 'ui/themes/app_theme.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ProjectManager()),
      ],
      child: MaterialApp(
        title: 'SecurityPlan Pro',
        theme: AppTheme.lightTheme,
        debugShowCheckedModeBanner: false,
        home: const DesignScreen(),
      ),
    );
  }
}