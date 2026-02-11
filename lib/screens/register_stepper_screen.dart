import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/master_service.dart';
import '../widgets/custom_widgets.dart'; // <--- Importamos ModernInput
import '../config/theme.dart'; // <--- Importamos AppTheme

class RegisterStepperScreen extends StatefulWidget {
  const RegisterStepperScreen({super.key});

  @override
  State<RegisterStepperScreen> createState() => _RegisterStepperScreenState();
}

class _RegisterStepperScreenState extends State<RegisterStepperScreen> {
  int _currentStep = 0;
  bool _isLoading = false;

  final _nombreCtrl = TextEditingController();
  final _apellidoCtrl = TextEditingController();
  final _numDocCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _matriculaCtrl = TextEditingController();

  List<dynamic> _especialidades = [];
  List<dynamic> _tiposDoc = [];

  int? _selectedEspecialidadId;
  int? _selectedTipoDocId;

  // Recuerda: Hardcodeamos ciudadId = 1 en el servicio, así que no necesitamos variables aquí.

  final MasterService _masterService = MasterService();
  final AuthService _authService = AuthService();

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  void _cargarDatos() async {
    final docs = await _masterService.getTiposDocumento();
    final esp = await _masterService.getEspecialidades();
    setState(() {
      _tiposDoc = docs;
      _especialidades = esp;
    });
  }

  void _finalizarRegistro() async {
    if (_selectedTipoDocId == null || _selectedEspecialidadId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Por favor selecciona documento y especialidad"),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    final success = await _authService.registerMedico(
      nombre: _nombreCtrl.text.trim(),
      apellido: _apellidoCtrl.text.trim(),
      telefono: _phoneCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      password: _passCtrl.text.trim(),
      tipoDocId: _selectedTipoDocId!,
      numDoc: _numDocCtrl.text.trim(),
      especialidadId: _selectedEspecialidadId!,
      matricula: _matriculaCtrl.text.trim(),
      ciudadId: 1, // HARDCODE
    );

    setState(() => _isLoading = false);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("¡Registro exitoso!"),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context); // Vuelve al Login
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Registro Médico"),
        backgroundColor: AppTheme.background,
        scrolledUnderElevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Stepper(
              type: StepperType.vertical,
              currentStep: _currentStep,
              onStepContinue: () => _currentStep < 2
                  ? setState(() => _currentStep++)
                  : _finalizarRegistro(),
              onStepCancel: () =>
                  _currentStep > 0 ? setState(() => _currentStep--) : null,
              controlsBuilder: (context, details) {
                return Padding(
                  padding: const EdgeInsets.only(top: 20),
                  child: Row(
                    children: [
                      Expanded(
                        child: ModernButton(
                          // <--- Usamos ModernButton
                          text: _currentStep == 2 ? "FINALIZAR" : "CONTINUAR",
                          onPressed: details.onStepContinue!,
                        ),
                      ),
                      if (_currentStep > 0) ...[
                        const SizedBox(width: 10),
                        TextButton(
                          onPressed: details.onStepCancel,
                          child: const Text("ATRÁS"),
                        ),
                      ],
                    ],
                  ),
                );
              },
              steps: [
                // PASO 1
                Step(
                  title: const Text(
                    "Identidad",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  isActive: _currentStep >= 0,
                  content: Column(
                    children: [
                      ModernInput(
                        label: "Nombre",
                        icon: Icons.person,
                        controller: _nombreCtrl,
                      ), // <--- ModernInput
                      ModernInput(
                        label: "Apellido",
                        icon: Icons.person_outline,
                        controller: _apellidoCtrl,
                      ), // <--- ModernInput
                      const SizedBox(height: 10),

                      DropdownButtonFormField<int>(
                        decoration: InputDecoration(
                          labelText: "Tipo Doc",
                          prefixIcon: const Icon(Icons.badge),
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        value: _selectedTipoDocId,
                        items: _tiposDoc
                            .map(
                              (t) => DropdownMenuItem<int>(
                                value: t['id'],
                                child: Text(t['nombre']),
                              ),
                            )
                            .toList(),
                        onChanged: (val) =>
                            setState(() => _selectedTipoDocId = val),
                      ),
                      const SizedBox(height: 20),
                      ModernInput(
                        label: "Nro. Documento",
                        icon: Icons.numbers,
                        controller: _numDocCtrl,
                        type: TextInputType.number,
                      ), // <--- ModernInput
                    ],
                  ),
                ),

                // PASO 2
                Step(
                  title: const Text(
                    "Contacto y Cuenta",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  isActive: _currentStep >= 1,
                  content: Column(
                    children: [
                      ModernInput(
                        label: "Teléfono",
                        icon: Icons.phone,
                        controller: _phoneCtrl,
                        type: TextInputType.phone,
                      ), // <--- ModernInput
                      ModernInput(
                        label: "Email",
                        icon: Icons.email,
                        controller: _emailCtrl,
                        type: TextInputType.emailAddress,
                      ), // <--- ModernInput
                      ModernInput(
                        label: "Contraseña",
                        icon: Icons.lock,
                        controller: _passCtrl,
                        isPassword: true,
                      ), // <--- ModernInput
                    ],
                  ),
                ),

                // PASO 3
                Step(
                  title: const Text(
                    "Profesión",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  isActive: _currentStep >= 2,
                  content: Column(
                    children: [
                      DropdownButtonFormField<int>(
                        decoration: InputDecoration(
                          labelText: "Especialidad",
                          prefixIcon: const Icon(Icons.medical_services),
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        value: _selectedEspecialidadId,
                        items: _especialidades
                            .map(
                              (e) => DropdownMenuItem<int>(
                                value: e['id'],
                                child: Text(e['nombre']),
                              ),
                            )
                            .toList(),
                        onChanged: (val) =>
                            setState(() => _selectedEspecialidadId = val),
                      ),
                      const SizedBox(height: 20),
                      ModernInput(
                        label: "Matrícula Profesional",
                        icon: Icons.verified,
                        controller: _matriculaCtrl,
                      ), // <--- ModernInput
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
