import 'package:flutter/material.dart';
import '../../config/theme.dart';
import '../../widgets/custom_widgets.dart'; // Usamos tus ModernInput y ModernButton
import '../../services/history_service.dart';

class ConsultationScreen extends StatefulWidget {
  final int fichaId;
  final String nombrePaciente;

  const ConsultationScreen({
    super.key,
    required this.fichaId,
    required this.nombrePaciente,
  });

  @override
  State<ConsultationScreen> createState() => _ConsultationScreenState();
}

class _ConsultationScreenState extends State<ConsultationScreen> {
  final _motivoCtrl = TextEditingController();
  final _diagnosticoCtrl = TextEditingController();
  final _tratamientoCtrl = TextEditingController();
  final _notasCtrl = TextEditingController();

  bool _isLoading = false;
  final HistoryService _historyService = HistoryService();

  void _guardar() async {
    if (_motivoCtrl.text.isEmpty || _diagnosticoCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Motivo y Diagnóstico son obligatorios")),
      );
      return;
    }

    setState(() => _isLoading = true);

    final success = await _historyService.createConsulta(
      fichaId: widget.fichaId,
      motivo: _motivoCtrl.text.trim(),
      diagnostico: _diagnosticoCtrl.text.trim(),
      tratamiento: _tratamientoCtrl.text.trim(),
      notas: _notasCtrl.text.trim(),
    );

    setState(() => _isLoading = false);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Consulta guardada"),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(
        context,
        true,
      ); // Retorna 'true' para que la pantalla anterior recargue
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Error al guardar"),
          backgroundColor: AppTheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text("Nueva Consulta"),
        backgroundColor: AppTheme.background,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Paciente: ${widget.nombrePaciente}",
              style: TextStyle(
                color: AppTheme.textLight,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),

            // Usamos ModernInput pero quizás quieras TextAreas más grandes para esto.
            // Por simplicidad usaré ModernInput, pero podrías ajustar el maxLines si modificas el widget.
            ModernInput(
              label: "Motivo de Consulta",
              icon: Icons.help_outline,
              controller: _motivoCtrl,
            ),

            const SizedBox(height: 10),
            const Text(
              "Evaluación",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 10),

            ModernInput(
              label: "Diagnóstico (CIE-10)",
              icon: Icons.local_hospital_outlined,
              controller: _diagnosticoCtrl,
            ),
            ModernInput(
              label: "Tratamiento / Receta",
              icon: Icons.medication_outlined,
              controller: _tratamientoCtrl,
            ),
            ModernInput(
              label: "Notas Privadas",
              icon: Icons.lock_outline,
              controller: _notasCtrl,
            ),

            const SizedBox(height: 30),

            ModernButton(
              text: "FINALIZAR CONSULTA",
              onPressed: _guardar,
              isLoading: _isLoading,
            ),
          ],
        ),
      ),
    );
  }
}
