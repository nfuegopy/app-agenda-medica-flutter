import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../widgets/custom_widgets.dart'; // <--- Importa ModernInput y ModernButton
import '../config/theme.dart'; // <--- Importa AppTheme
import 'register_stepper_screen.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final AuthService _authService = AuthService();
  bool _isLoading = false;

  void _login() async {
    FocusScope.of(context).unfocus();

    if (_emailCtrl.text.isEmpty || _passCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Ingresa email y contraseña")),
      );
      return;
    }

    setState(() => _isLoading = true);

    final success = await _authService.login(
      _emailCtrl.text.trim(),
      _passCtrl.text.trim(),
    );

    setState(() => _isLoading = false);

    if (success && mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Credenciales incorrectas'),
          backgroundColor: AppTheme.error, // <--- Uso de AppTheme
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo Circular Moderno
              Container(
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 20,
                      offset: Offset(0, 10),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.medical_services_rounded,
                  size: 70,
                  color: AppTheme.secondary, // <--- Uso de AppTheme
                ),
              ),
              const SizedBox(height: 30),

              Text(
                "Mi App Médica",
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: AppTheme.primary, // <--- Uso de AppTheme
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 40),

              // Inputs Modernos
              ModernInput(
                // <--- CORREGIDO: ModernInput
                label: "Email",
                icon: Icons.email_outlined,
                controller: _emailCtrl,
                type: TextInputType.emailAddress,
              ),
              ModernInput(
                // <--- CORREGIDO: ModernInput
                label: "Contraseña",
                icon: Icons.lock_outline,
                controller: _passCtrl,
                isPassword: true,
              ),

              const SizedBox(height: 30),

              // Botón Moderno
              ModernButton(
                // <--- CORREGIDO: ModernButton
                text: "INGRESAR",
                onPressed: _login,
                isLoading: _isLoading,
              ),

              const SizedBox(height: 25),

              GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const RegisterStepperScreen(),
                  ),
                ),
                child: const Text(
                  "¿No tienes cuenta? Regístrate aquí",
                  style: TextStyle(
                    color: AppTheme.secondary, // <--- Uso de AppTheme
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
