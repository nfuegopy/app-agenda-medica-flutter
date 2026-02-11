import 'package:flutter/material.dart';
import '../../config/theme.dart';
import '../../widgets/custom_widgets.dart';
import '../../services/appointment_service.dart';
import '../../services/patient_service.dart';

class CreateAppointmentScreen extends StatefulWidget {
  const CreateAppointmentScreen({super.key});

  @override
  State<CreateAppointmentScreen> createState() =>
      _CreateAppointmentScreenState();
}

class _CreateAppointmentScreenState extends State<CreateAppointmentScreen> {
  final _motivoCtrl = TextEditingController();
  final AppointmentService _appointmentService = AppointmentService();
  final PatientService _patientService = PatientService();

  List<dynamic> _pacientes = [];
  int? _selectedPacienteId;
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadPacientes();
  }

  void _loadPacientes() async {
    final data = await _patientService.getPacientes();
    setState(() => _pacientes = data);
  }

  void _save() async {
    if (_selectedPacienteId == null || _motivoCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Completa paciente y motivo")),
      );
      return;
    }

    setState(() => _isLoading = true);

    // Combinar fecha y hora
    final inicio = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    final success = await _appointmentService.createAppointment(
      pacienteId: _selectedPacienteId!,
      fechaHoraInicio: inicio,
      motivo: _motivoCtrl.text.trim(),
    );

    setState(() => _isLoading = false);

    if (success && mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Cita agendada"),
          backgroundColor: Colors.green,
        ),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Error al agendar")));
    }
  }

  // Pickers
  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null) setState(() => _selectedTime = picked);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text("Nueva Cita"),
        backgroundColor: AppTheme.background,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Dropdown Pacientes
            DropdownButtonFormField<int>(
              decoration: InputDecoration(
                labelText: "Seleccionar Paciente",
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                prefixIcon: const Icon(Icons.person_search),
              ),
              value: _selectedPacienteId,
              items: _pacientes.map((p) {
                final nombre =
                    "${p['persona']['nombre']} ${p['persona']['apellido']}";
                return DropdownMenuItem<int>(
                  value: p['id'],
                  child: Text(nombre, overflow: TextOverflow.ellipsis),
                );
              }).toList(),
              onChanged: (val) => setState(() => _selectedPacienteId = val),
            ),
            const SizedBox(height: 20),

            // Fecha y Hora
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: _pickDate,
                    child: _InfoBox(
                      icon: Icons.calendar_today,
                      text:
                          "${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}",
                    ),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: GestureDetector(
                    onTap: _pickTime,
                    child: _InfoBox(
                      icon: Icons.access_time,
                      text: _selectedTime.format(context),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            ModernInput(
              label: "Motivo de la cita",
              icon: Icons.notes,
              controller: _motivoCtrl,
            ),

            const SizedBox(height: 40),
            ModernButton(
              text: "CONFIRMAR CITA",
              onPressed: _save,
              isLoading: _isLoading,
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoBox extends StatelessWidget {
  final IconData icon;
  final String text;
  const _InfoBox({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.primary),
          const SizedBox(width: 10),
          Text(text, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
