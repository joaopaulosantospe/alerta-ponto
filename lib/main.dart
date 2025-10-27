import 'package:flutter/material.dart';
import 'package:jornada/theme.dart';
import 'package:jornada/screens/home_navigation.dart';
import 'package:jornada/services/visual_notification_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Alerta de Ponto',
      debugShowCheckedModeBanner: false,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: ThemeMode.system,
      home: const HomeNavigation(),
      navigatorKey: VisualNotificationService.instance.navigatorKey,
    );
  }
}
