import 'package:flutter/material.dart';
import '../../../config/theme.dart';
import '../../../widgets/custom_widgets.dart';
import '../../../services/patient_service.dart';

class CreatePatientScreen extends StatefulWidget {
  const CreatePatientScreen({super.key});

  @override
  State<CreatePatientScreen> createState() => _CreatePatientScreenState();
}

class _CreatePatientScreenState extends State<CreatePatientScreen> {
  final _nombreCtrl = TextEditingController();
  final _apellidoCtrl = TextEditingController();
  final _ciCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();

  String? _selectedGender; // M, F
  String? _selectedBlood; // O+, A+, etc.
  DateTime? _birthDate;

  bool _isLoading = false;
  final PatientService _patientService = PatientService();

  void _save() async {
    if (_nombreCtrl.text.isEmpty ||
        _apellidoCtrl.text.isEmpty ||
        _ciCtrl.text.isEmpty ||
        _birthDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Completa los campos obligatorios")),
      );
      return;
    }

    setState(() => _isLoading = true);

    final success = await _patientService.createPatient(
      nombre: _nombreCtrl.text.trim(),
      apellido: _apellidoCtrl.text.trim(),
      ci: _ciCtrl.text.trim(),
      telefono: _phoneCtrl.text.trim(),
      fechaNacimiento: _birthDate!.toIso8601String().split(
        'T',
      )[0], // YYYY-MM-DD
      genero: _selectedGender ?? "M",
      grupoSanguineo: _selectedBlood ?? "O+",
    );

    setState(() => _isLoading = false);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Paciente registrado con éxito"),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context); // Vuelve a la lista
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Error al registrar"),
          backgroundColor: AppTheme.error,
        ),
      );
    }
  }

  // Selector de Fecha
  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1920),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: AppTheme.theme.copyWith(
            colorScheme: const ColorScheme.light(primary: AppTheme.primary),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) setState(() => _birthDate = picked);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.background,
        title: const Text("Nuevo Paciente"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Datos Personales",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            ModernInput(
              label: "Nombre",
              icon: Icons.person,
              controller: _nombreCtrl,
            ),
            ModernInput(
              label: "Apellido",
              icon: Icons.person_outline,
              controller: _apellidoCtrl,
            ),
            ModernInput(
              label: "Cédula (CI)",
              icon: Icons.badge_outlined,
              controller: _ciCtrl,
              type: TextInputType.number,
            ),
            ModernInput(
              label: "Teléfono",
              icon: Icons.phone_outlined,
              controller: _phoneCtrl,
              type: TextInputType.phone,
            ),

            const SizedBox(height: 10),

            // Selector Fecha Nacimiento (Estilo Input)
            GestureDetector(
              onTap: _pickDate,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 18,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primary.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today, color: AppTheme.textLight),
                    const SizedBox(width: 15),
                    Text(
                      _birthDate == null
                          ? "Fecha de Nacimiento"
                          : "${_birthDate!.day}/${_birthDate!.month}/${_birthDate!.year}",
                      style: TextStyle(
                        color: _birthDate == null
                            ? AppTheme.textLight
                            : AppTheme.textDark,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Selectores rápidos de Género y Sangre
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    decoration: InputDecoration(
                      labelText: "Género",
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    value: _selectedGender,
                    items: ["M", "F"]
                        .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                        .toList(),
                    onChanged: (v) => setState(() => _selectedGender = v),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    decoration: InputDecoration(
                      labelText: "Sangre",
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    value: _selectedBlood,
                    items: ["O+", "O-", "A+", "A-", "B+", "B-", "AB+", "AB-"]
                        .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                        .toList(),
                    onChanged: (v) => setState(() => _selectedBlood = v),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 40),

            ModernButton(
              text: "GUARDAR PACIENTE",
              onPressed: _save,
              isLoading: _isLoading,
            ),
          ],
        ),
      ),
    );
  }
}
