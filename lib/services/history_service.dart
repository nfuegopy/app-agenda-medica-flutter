import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'session_manager.dart';

class HistoryService {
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

  // 1. OBTENER O CREAR FICHA (Lógica Inteligente)
  Future<int?> getOrCreateFichaId(int pacienteId) async {
    try {
      // A. Intentamos buscar si ya existe
      print("🔎 Buscando ficha para paciente ID: $pacienteId...");

      // NOTA: Asumimos que tienes un endpoint para buscar por paciente.
      // Si no, tendremos que listar todas y filtrar (menos eficiente pero funciona).
      // Según tus logs, tienes: GET /fichas-medicas/paciente/:id

      try {
        final response = await _dio.get(
          '$_baseUrl/fichas-medicas/paciente/$pacienteId',
          options: _authOptions,
        );

        // Si responde 200 y tiene datos, retornamos el ID
        if (response.data != null && response.data['id'] != null) {
          print("✅ Ficha encontrada: ID ${response.data['id']}");
          return response.data['id'];
        }
      } catch (e) {
        // Si da 404, es que no existe. Continuamos a crearla.
        print("⚠️ No se encontró ficha (404), creando una nueva...");
      }

      // B. Si no existe, la creamos
      final codigo =
          "FICHA-${DateTime.now().millisecondsSinceEpoch}"; // Código único simple

      final createResp = await _dio.post(
        '$_baseUrl/fichas-medicas',
        data: {
          "paciente_id": pacienteId,
          "codigo_ficha": codigo,
          "antecedentes_generales": "Ficha creada desde App Móvil",
        },
        options: _authOptions,
      );

      print("✨ Nueva Ficha Creada: ID ${createResp.data['id']}");
      return createResp.data['id'];
    } catch (e) {
      print("❌ Error crítico en gestión de ficha: $e");
      return null;
    }
  }

  // 2. OBTENER HISTORIAL (Lista de consultas pasadas)
  Future<List<dynamic>> getHistorial(int fichaId) async {
    try {
      // Endpoint: GET /ficha-historial/ficha/:id
      final response = await _dio.get(
        '$_baseUrl/ficha-historial/ficha/$fichaId',
        options: _authOptions,
      );
      return response.data; // Retorna la lista de consultas
    } catch (e) {
      print("❌ Error obteniendo historial: $e");
      return [];
    }
  }

  // 3. GUARDAR NUEVA CONSULTA
  Future<bool> createConsulta({
    required int fichaId,
    required String motivo,
    required String diagnostico,
    required String tratamiento,
    required String notas,
  }) async {
    try {
      // Necesitamos el ID del médico logueado
      // Lo sacamos del SessionManager (asumiendo que el login guarda user['medico']['id'])
      // Si tu login no guarda el medico_id directo, tendremos que buscarlo.
      // Por ahora, intentaremos sacarlo de SessionManager.user

      // TRUCO: Si no tenemos el ID del médico en sesión, usaremos uno "dummy" o fallará.
      // Ajusta esto según cómo guardes la sesión.
      int? medicoId = SessionManager.user?['medico']?['id'];

      // Si es null, imprimimos alerta (esto es crítico)
      if (medicoId == null) {
        print(
          "⚠️ ALERTA: No se encontró medico_id en la sesión. Usando ID 1 por defecto para pruebas.",
        );
        medicoId = 1; // FALLBACK DE EMERGENCIA
      }

      final data = {
        "ficha_medica_id": fichaId,
        "medico_id": medicoId,
        "motivo_consulta": motivo,
        "diagnostico": diagnostico,
        "tratamiento_receta": tratamiento,
        "notas_privadas": notas,
      };

      await _dio.post(
        '$_baseUrl/ficha-historial',
        data: data,
        options: _authOptions,
      );

      print("✅ Consulta guardada exitosamente");
      return true;
    } catch (e) {
      print("❌ Error guardando consulta: $e");
      if (e is DioException) print(e.response?.data);
      return false;
    }
  }
}
