import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'config/theme.dart'; // <--- Importamos el nuevo theme
import 'screens/login_screen.dart';

Future<void> main() async {
  // Asegúrate de que el archivo .env exista
  await dotenv.load(fileName: ".env");
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mi App Médica',
      theme: AppTheme.theme, // <--- CORREGIDO: Usamos AppTheme
      home: const LoginScreen(),
    );
  }
}
