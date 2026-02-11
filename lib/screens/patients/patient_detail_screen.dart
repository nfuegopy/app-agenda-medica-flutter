import 'package:flutter/material.dart';
import '../../config/theme.dart';
import '../../services/history_service.dart';
import 'consultation_screen.dart';

class PatientDetailScreen extends StatefulWidget {
  final Map<String, dynamic> paciente;

  const PatientDetailScreen({super.key, required this.paciente});

  @override
  State<PatientDetailScreen> createState() => _PatientDetailScreenState();
}

class _PatientDetailScreenState extends State<PatientDetailScreen> {
  final HistoryService _historyService = HistoryService();
  int? _fichaId;
  List<dynamic> _historial = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initFicha();
  }

  void _initFicha() async {
    // Si el objeto paciente no tiene ID, evitamos error
    if (widget.paciente['id'] == null) {
      setState(() => _isLoading = false);
      return;
    }

    final pacienteId = widget.paciente['id'];
    final id = await _historyService.getOrCreateFichaId(pacienteId);

    if (mounted) {
      setState(() => _fichaId = id);
      if (id != null) {
        _loadHistorial(id);
      } else {
        setState(() => _isLoading = false);
      }
    }
  }

  void _loadHistorial(int id) async {
    final data = await _historyService.getHistorial(id);
    if (mounted) {
      setState(() {
        _historial = data;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Extracción segura de datos
    final persona = widget.paciente['persona'] ?? {};
    final nombre = persona['nombre'] ?? "Sin Nombre";
    final apellido = persona['apellido'] ?? "";

    String ci = "S/D";
    if (persona['documentos'] != null &&
        (persona['documentos'] as List).isNotEmpty) {
      ci = persona['documentos'][0]['numero'].toString();
    }

    final sangre = widget.paciente['grupo_sanguineo'] ?? "-";

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text("Expediente"),
        backgroundColor: AppTheme.background,
        elevation: 0,
        iconTheme: const IconThemeData(
          color: AppTheme.textDark,
        ), // Flecha negra
        titleTextStyle: AppTheme.theme.textTheme.headlineMedium?.copyWith(
          fontSize: 20,
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _fichaId == null
            ? null
            : () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ConsultationScreen(
                      fichaId: _fichaId!,
                      nombrePaciente: "$nombre $apellido",
                    ),
                  ),
                );
                if (result == true) _loadHistorial(_fichaId!);
              },
        backgroundColor: AppTheme.primary,
        icon: const Icon(Icons.edit_note_rounded, color: Colors.white),
        label: const Text(
          "NUEVA CONSULTA",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          // 1. TARJETA DE DATOS DEL PACIENTE
          Container(
            margin: const EdgeInsets.all(20),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF3B82F6), Color(0xFF2563EB)],
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.blue.withOpacity(0.3),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.person,
                    color: Colors.white,
                    size: 40,
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  // Evita overflow si el nombre es muy largo
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "$nombre $apellido",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 5),
                      Text(
                        "CI: $ci",
                        style: const TextStyle(color: Colors.white70),
                      ),
                      const SizedBox(height: 5),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          "Sangre: $sangre",
                          style: const TextStyle(
                            color: AppTheme.primary,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // 2. TÍTULO HISTORIAL
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                Text(
                  "Historial Clínico",
                  style: AppTheme.theme.textTheme.titleMedium,
                ),
                const Spacer(),
                if (_isLoading)
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // 3. LISTA DE CONSULTAS
          Expanded(
            child: _historial.isEmpty && !_isLoading
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.history_toggle_off_rounded,
                          size: 60,
                          color: Colors.grey.shade300,
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          "Sin historial registrado",
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    itemCount: _historial.length,
                    itemBuilder: (context, index) {
                      final item = _historial[index];

                      // --- CORRECCIÓN TODO TERRENO DE FECHAS ---
                      final rawDate =
                          item['createdAt'] ??
                          item['created_at'] ??
                          item['fecha_creacion'] ??
                          item['fecha'] ??
                          null;
                      String fechaStr = "Fecha desc.";
                      if (rawDate != null) {
                        try {
                          fechaStr = rawDate.toString().split('T')[0];
                        } catch (e) {
                          fechaStr = rawDate.toString();
                        }
                      }

                      final motivo = item['motivo_consulta'] ?? "Sin motivo";
                      final dx = item['diagnostico'] ?? "Sin diagnóstico";

                      return Container(
                        margin: const EdgeInsets.only(bottom: 15),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.grey.shade100),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.02),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade100,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    fechaStr,
                                    style: TextStyle(
                                      color: AppTheme.textLight,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const Icon(
                                  Icons.assignment_turned_in_outlined,
                                  size: 18,
                                  color: AppTheme.secondary,
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              motivo,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: AppTheme.textDark,
                              ),
                            ),
                            const SizedBox(height: 5),
                            RichText(
                              text: TextSpan(
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: AppTheme.textLight,
                                ),
                                children: [
                                  const TextSpan(
                                    text: "Dx: ",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  TextSpan(text: dx),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
