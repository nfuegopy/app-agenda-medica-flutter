import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'session_manager.dart';

class AppointmentService {
  final Dio _dio = Dio();
  final String _baseUrl = dotenv.env['API_URL'] ?? '';

  Options get _authOptions {
    final token = SessionManager.token;
    return Options(
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );
  }

  // Obtener citas del médico logueado
  Future<List<dynamic>> getMyAppointments() async {
    try {
      // Intentamos obtener el ID del médico de la sesión
      // Ajusta esto según cómo venga tu objeto 'user' en el login
      int? medicoId =
          SessionManager.user?['medico']?['id'] ??
          SessionManager.user?['medico_id']; // Variantes comunes

      // Si no hay ID de médico (ej: es admin), intentamos traer todas
      // O usamos el endpoint específico si lo tienes
      String endpoint = '$_baseUrl/citas-medicas';

      if (medicoId != null) {
        endpoint = '$_baseUrl/citas-medicas/medico/$medicoId';
      }

      print("📅 Consultando agenda en: $endpoint");
      final response = await _dio.get(endpoint, options: _authOptions);
      return response.data;
    } catch (e) {
      print("❌ Error obteniendo agenda: $e");
      return [];
    }
  }

  // Crear nueva cita
  Future<bool> createAppointment({
    required int pacienteId,
    required DateTime fechaHoraInicio,
    required String motivo,
  }) async {
    try {
      int? medicoId =
          SessionManager.user?['medico']?['id'] ?? 1; // Fallback a 1 si falla

      // Calculamos fin (por defecto 30 mins después)
      final fechaHoraFin = fechaHoraInicio.add(const Duration(minutes: 30));

      final data = {
        "medico_id": medicoId,
        "paciente_id": pacienteId,
        "fecha_hora_inicio": fechaHoraInicio.toIso8601String(),
        "fecha_hora_fin": fechaHoraFin.toIso8601String(),
        "motivo_cita": motivo,
        "estado": "PENDIENTE", // O el estado que use tu backend
      };

      await _dio.post(
        '$_baseUrl/citas-medicas',
        data: data,
        options: _authOptions,
      );

      return true;
    } catch (e) {
      print("❌ Error creando cita: $e");
      if (e is DioException) print(e.response?.data);
      return false;
    }
  }
}
