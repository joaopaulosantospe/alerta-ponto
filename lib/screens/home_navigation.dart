import 'package:flutter/material.dart';
import 'package:jornada/screens/welcome_screen.dart';
import 'package:jornada/screens/schedule_config_screen.dart';
import 'package:jornada/screens/status_screen.dart';
import 'package:jornada/services/schedule_service.dart';

class HomeNavigation extends StatefulWidget {
  const HomeNavigation({super.key});

  @override
  State<HomeNavigation> createState() => _HomeNavigationState();
}

class _HomeNavigationState extends State<HomeNavigation> {
  int _currentIndex = 0;
  final _service = ScheduleService();

  @override
  void initState() {
    super.initState();
    _service.initialize();
  }

  final List<Widget> _screens = [
    const WelcomeScreen(),
    const ScheduleConfigScreen(),
    const StatusScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: theme.colorScheme.shadow.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          backgroundColor: theme.colorScheme.surface,
          selectedItemColor: theme.colorScheme.primary,
          unselectedItemColor: theme.colorScheme.onSurface.withValues(alpha: 0.5),
          type: BottomNavigationBarType.fixed,
          elevation: 0,
          selectedFontSize: 12,
          unselectedFontSize: 12,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Perfil'),
            BottomNavigationBarItem(icon: Icon(Icons.schedule), label: 'Configuração'),
            BottomNavigationBarItem(icon: Icon(Icons.analytics), label: 'Status'),
          ],
        ),
      ),
    );
  }
}
