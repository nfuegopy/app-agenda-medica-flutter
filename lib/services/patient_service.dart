import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'session_manager.dart';

class PatientService {
  final Dio _dio = Dio();
  final String _baseUrl = dotenv.env['API_URL'] ?? '';

  // Helper para Headers con Token (Bearer)
  Options get _authOptions {
    final token = SessionManager.token;
    return Options(
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );
  }

  // Obtener lista de pacientes
  Future<List<dynamic>> getPacientes() async {
    try {
      // Intentamos traer los asignados al médico logueado si tenemos su ID
      // Si no, traemos todos (depende de tu backend)
      final response = await _dio.get(
        '$_baseUrl/pacientes',
        options: _authOptions,
      );
      return response.data;
    } catch (e) {
      print("❌ Error obteniendo pacientes: $e");
      return [];
    }
  }

  // Crear Paciente (Flujo Complejo: Persona -> Paciente)
  Future<bool> createPatient({
    required String nombre,
    required String apellido,
    required String ci,
    required String telefono,
    required String fechaNacimiento, // Format: YYYY-MM-DD
    required String genero, // "M" o "F"
    required String grupoSanguineo,
  }) async {
    try {
      print("🚀 Iniciando creación de paciente...");

      // 1. Crear PERSONA
      // Usamos Ciudad ID 1 (Hardcode) y Tipo Doc 1 (CI) por defecto para agilizar
      final personaData = {
        "nombre": nombre,
        "apellido": apellido,
        "telefono": telefono,
        "direccion": "Registrado desde App",
        "ciudad_id": 1,
        "documentos": [
          {
            "tipo_documento_id": 1, // CI
            "numero": ci,
            "fecha_vencimiento": "2030-01-01",
          },
        ],
      };

      final personaResp = await _dio.post(
        '$_baseUrl/personas',
        data: personaData,
        options: _authOptions,
      );

      final int personaId = personaResp.data['id'];
      print("✅ Persona creada ID: $personaId");

      // 2. Crear PACIENTE
      final pacienteData = {
        "persona_id": personaId,
        "fecha_nacimiento": fechaNacimiento,
        "grupo_sanguineo": grupoSanguineo,
        "genero": genero,
      };

      final pacienteResp = await _dio.post(
        '$_baseUrl/pacientes',
        data: pacienteData,
        options: _authOptions,
      );

      final int pacienteId = pacienteResp.data['id'];
      print("✅ Paciente creado ID: $pacienteId");

      // 3. (Opcional) ASIGNAR AL MÉDICO
      // Si tenemos el ID del médico en la sesión, lo asignamos.
      // Si no, queda creado pero "suelto" (el backend podría manejar esto).
      /*
      if (SessionManager.user?['medico_id'] != null) {
         await _dio.post('$_baseUrl/pacientes-asignados', ...);
      }
      */

      return true;
    } catch (e) {
      print("🛑 Error creando paciente: $e");
      if (e is DioException) {
        print("Datos error: ${e.response?.data}");
      }
      return false;
    }
  }
}
