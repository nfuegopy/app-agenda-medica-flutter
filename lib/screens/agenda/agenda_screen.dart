import 'package:flutter/material.dart';
import '../../config/theme.dart';
import '../../services/appointment_service.dart';
import 'create_appointment_screen.dart';

class AgendaScreen extends StatefulWidget {
  const AgendaScreen({super.key});

  @override
  State<AgendaScreen> createState() => _AgendaScreenState();
}

class _AgendaScreenState extends State<AgendaScreen> {
  final AppointmentService _appointmentService = AppointmentService();

  DateTime _selectedDate = DateTime.now();
  List<dynamic> _allAppointments = [];
  List<dynamic> _dailyAppointments = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAgenda();
  }

  Future<void> _loadAgenda() async {
    final data = await _appointmentService.getMyAppointments();
    if (mounted) {
      setState(() {
        _allAppointments = data;
        _filterAppointments();
        _isLoading = false;
      });
    }
  }

  // Filtra las citas para mostrar solo las del día seleccionado
  void _filterAppointments() {
    _dailyAppointments = _allAppointments.where((cita) {
      final fechaStr = cita['fecha_hora_inicio'];
      if (fechaStr == null) return false;
      final fecha = DateTime.parse(fechaStr);
      return fecha.year == _selectedDate.year &&
          fecha.month == _selectedDate.month &&
          fecha.day == _selectedDate.day;
    }).toList();

    // Ordenar por hora
    _dailyAppointments.sort(
      (a, b) => a['fecha_hora_inicio'].compareTo(b['fecha_hora_inicio']),
    );
  }

  void _onDateSelected(DateTime date) {
    setState(() {
      _selectedDate = date;
      _filterAppointments();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text("Mi Agenda"),
        backgroundColor: AppTheme.background,
        titleTextStyle: AppTheme.theme.textTheme.headlineMedium,
        iconTheme: const IconThemeData(color: AppTheme.textDark),
        centerTitle: false,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CreateAppointmentScreen()),
          );
          _loadAgenda();
        },
        backgroundColor: AppTheme.primary,
        icon: const Icon(Icons.add_alarm_rounded, color: Colors.white),
        label: const Text(
          "AGENDAR",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          // 1. CALENDARIO HORIZONTAL
          _HorizontalCalendar(
            selectedDate: _selectedDate,
            onDateSelected: _onDateSelected,
          ),

          const SizedBox(height: 20),

          // 2. TÍTULO DE LISTA
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                Text(
                  "Citas para hoy",
                  style: TextStyle(
                    color: AppTheme.textLight,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.secondary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    "${_dailyAppointments.length} Pacientes",
                    style: const TextStyle(
                      color: AppTheme.secondary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // 3. LISTA DE CITAS
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _dailyAppointments.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.only(
                      bottom: 80,
                      left: 20,
                      right: 20,
                    ),
                    itemCount: _dailyAppointments.length,
                    itemBuilder: (context, index) {
                      final cita = _dailyAppointments[index];
                      return _AppointmentCard(cita: cita);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.event_available_rounded,
            size: 80,
            color: Colors.grey.shade300,
          ),
          const SizedBox(height: 15),
          const Text(
            "Día libre",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
          const Text(
            "No hay citas para esta fecha",
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

// --- WIDGETS INTERNOS ---

class _HorizontalCalendar extends StatelessWidget {
  final DateTime selectedDate;
  final Function(DateTime) onDateSelected;

  const _HorizontalCalendar({
    required this.selectedDate,
    required this.onDateSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 85,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: 14, // Próximos 14 días
        itemBuilder: (context, index) {
          final date = DateTime.now().add(Duration(days: index));
          final isSelected =
              date.day == selectedDate.day && date.month == selectedDate.month;

          return GestureDetector(
            onTap: () => onDateSelected(date),
            child: Container(
              width: 60,
              margin: const EdgeInsets.only(right: 12),
              decoration: BoxDecoration(
                color: isSelected ? AppTheme.primary : Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  if (!isSelected)
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _getDayName(date.weekday),
                    style: TextStyle(
                      color: isSelected ? Colors.white70 : Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    date.day.toString(),
                    style: TextStyle(
                      color: isSelected ? Colors.white : AppTheme.textDark,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  String _getDayName(int weekday) {
    const days = ['LUN', 'MAR', 'MIE', 'JUE', 'VIE', 'SAB', 'DOM'];
    return days[weekday - 1];
  }
}

class _AppointmentCard extends StatelessWidget {
  final Map<String, dynamic> cita;

  const _AppointmentCard({required this.cita});

  @override
  Widget build(BuildContext context) {
    final inicio = DateTime.parse(cita['fecha_hora_inicio']);
    final hora = "${inicio.hour}:${inicio.minute.toString().padLeft(2, '0')}";

    final paciente = cita['paciente']?['persona'];
    final nombre = paciente != null
        ? "${paciente['nombre']} ${paciente['apellido']}"
        : "Paciente desconocido";
    final motivo = cita['motivo_cita'] ?? "Consulta general";

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          // Columna de Hora
          Column(
            children: [
              Text(
                hora,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const Text(
                "hs",
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(width: 15),

          // Línea divisora vertical
          Container(
            width: 2,
            height: 40,
            color: AppTheme.secondary.withOpacity(0.2),
          ),
          const SizedBox(width: 15),

          // Datos
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nombre,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  motivo,
                  style: const TextStyle(
                    color: AppTheme.textLight,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),

          // Estado
          const Icon(
            Icons.arrow_forward_ios_rounded,
            size: 16,
            color: Colors.grey,
          ),
        ],
      ),
    );
  }
}
