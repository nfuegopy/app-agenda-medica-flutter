import 'package:flutter/material.dart';
import '../../config/theme.dart';
import '../../services/patient_service.dart';
import 'create_patient_screen.dart';
import 'patient_detail_screen.dart'; // <--- IMPORTANTE: Necesario para la navegación

class PatientsScreen extends StatefulWidget {
  const PatientsScreen({super.key});

  @override
  State<PatientsScreen> createState() => _PatientsScreenState();
}

class _PatientsScreenState extends State<PatientsScreen> {
  final PatientService _patientService = PatientService();
  List<dynamic> _pacientes = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPacientes();
  }

  Future<void> _loadPacientes() async {
    // Si quieres mostrar loading cada vez que recargas, descomenta esto:
    // setState(() => _isLoading = true);

    final data = await _patientService.getPacientes();
    if (mounted) {
      setState(() {
        _pacientes = data;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.background,
        title: Text(
          "Mis Pacientes",
          style: AppTheme.theme.textTheme.headlineMedium,
        ),
        centerTitle: false,
        elevation: 0,
        // Icono atrás negro para que se vea bien en fondo claro
        iconTheme: const IconThemeData(color: AppTheme.textDark),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          // Navegamos al formulario y esperamos a que vuelva para recargar la lista
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CreatePatientScreen()),
          );
          _loadPacientes(); // Recargar al volver
        },
        backgroundColor: AppTheme.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          "NUEVO",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _pacientes.isEmpty
          ? _buildEmptyState()
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: _pacientes.length,
              itemBuilder: (context, index) {
                final p = _pacientes[index];

                // Extracción segura de datos anidados
                final persona = p['persona'] ?? {};
                final nombre = persona['nombre'] ?? "Sin Nombre";
                final apellido = persona['apellido'] ?? "";

                // Extraer CI de la lista de documentos
                String ci = "S/D";
                if (persona['documentos'] != null &&
                    (persona['documentos'] as List).isNotEmpty) {
                  ci = persona['documentos'][0]['numero'].toString();
                }

                return _PatientCard(
                  name: "$nombre $apellido",
                  ci: ci,
                  age:
                      "Edad: --", // Puedes implementar cálculo de edad aquí si deseas
                  bloodType: p['grupo_sanguineo'] ?? "-",
                  onTap: () {
                    // --- NAVEGACIÓN AL DETALLE ---
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PatientDetailScreen(paciente: p),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.person_off_rounded, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 20),
          Text(
            "No tienes pacientes aún",
            style: TextStyle(color: AppTheme.textLight, fontSize: 18),
          ),
          const SizedBox(height: 10),
          Text(
            "Toca el botón 'Nuevo' para agregar uno",
            style: TextStyle(color: AppTheme.textLight),
          ),
        ],
      ),
    );
  }
}

// Widget Interno de Tarjeta
class _PatientCard extends StatelessWidget {
  final String name;
  final String ci;
  final String age;
  final String bloodType;
  final VoidCallback onTap;

  const _PatientCard({
    required this.name,
    required this.ci,
    required this.age,
    required this.bloodType,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(15),
        onTap: onTap,
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.secondary.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.person, color: AppTheme.secondary),
        ),
        title: Text(
          name,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 5),
            Text("CI: $ci", style: const TextStyle(fontSize: 13)),
            Row(
              children: [
                Text(
                  age,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    bloodType,
                    style: const TextStyle(
                      color: Colors.red,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios_rounded,
          size: 16,
          color: Colors.grey,
        ),
      ),
    );
  }
}
