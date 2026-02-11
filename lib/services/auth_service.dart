import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'session_manager.dart'; // <--- Importante: Asegúrate de haber creado este archivo antes

class AuthService {
  final Dio _dio = Dio();
  final String _baseUrl = dotenv.env['API_URL'] ?? '';

  // --- LOGIN ---
  Future<bool> login(String email, String password) async {
    try {
      print("🔐 Intentando Login en: $_baseUrl/auth/login");

      final response = await _dio.post(
        '$_baseUrl/auth/login',
        data: {"email": email, "password": password},
      );

      // Verificamos si la respuesta es exitosa (200 o 201)
      if (response.statusCode == 200 || response.statusCode == 201) {
        print("✅ Respuesta del servidor recibida.");

        // NestJS suele devolver 'access_token'. Verificamos si viene ese o 'token'.
        final token = response.data['access_token'] ?? response.data['token'];
        final userData = response.data['user']; // El objeto usuario completo

        if (token != null && userData != null) {
          // Guardamos la sesión en memoria
          SessionManager.saveSession(token, userData);
          return true;
        } else {
          print(
            "⚠️ El servidor respondió OK pero faltan datos (token o user).",
          );
          return false;
        }
      }

      return false;
    } catch (e) {
      print("❌ Error Login: $e");
      if (e is DioException) {
        print("🔍 Detalles del error: ${e.response?.data}");
        print("🔢 Status Code: ${e.response?.statusCode}");
      }
      return false;
    }
  }

  // --- REGISTRO MÉDICO (ADMINISTRADOR) ---
  Future<bool> registerMedico({
    required String nombre,
    required String apellido,
    required String telefono,
    required String email,
    required String password,
    required int tipoDocId,
    required String numDoc,
    required int especialidadId,
    required String matricula,
    required int ciudadId, // Recibimos el ID (aunque sea 1 fijo desde la UI)
  }) async {
    print("\n🚀 --- INICIANDO REGISTRO DE ADMINISTRADOR MÉDICO ---");

    try {
      // 1. PERSONA: Creamos la identidad física + Documentos + Ciudad
      // Se envía todo anidado para cumplir con la validación del Backend
      print("📡 [1/3] Registrando Persona y Documentos...");
      final personaResp = await _dio.post(
        '$_baseUrl/personas',
        data: {
          "nombre": nombre,
          "apellido": apellido,
          "telefono": telefono,
          "direccion": "App Móvil",
          "ciudad_id": ciudadId,
          "documentos": [
            {
              "tipo_documento_id": tipoDocId,
              "numero": numDoc,
              "fecha_vencimiento": "2030-01-01", // Fecha dummy requerida
            },
          ],
        },
      );

      // Obtenemos el ID de la persona recién creada
      final int personaId = personaResp.data['id'];
      print("✅ Persona creada con ID: $personaId");

      // 2. USUARIO: Creamos el acceso (Login)
      print("📡 [2/3] Creando Usuario Administrador...");
      await _dio.post(
        '$_baseUrl/usuarios',
        data: {
          "email": email,
          "password": password,
          "persona_id": personaId,
          "rol_id": 1, // <--- ROL 1: ADMINISTRADOR (Requerimiento cumplido)
        },
      );
      print("✅ Usuario Admin creado correctamente");

      // 3. MÉDICO: Creamos el perfil profesional
      print("📡 [3/3] Creando Perfil Médico...");
      await _dio.post(
        '$_baseUrl/medicos',
        data: {
          "persona_id": personaId,
          "especialidad_id": especialidadId,
          "matricula_profesional": matricula,
          "activo": true,
        },
      );
      print("✅ Perfil Médico vinculado correctamente");

      print("🎉 --- REGISTRO COMPLETADO CON ÉXITO --- \n");
      return true;
    } catch (e) {
      print("\n🛑 --- ERROR EN EL FLUJO DE REGISTRO ---");
      if (e is DioException) {
        print("🔗 URL: ${e.requestOptions.path}");
        print("🔢 Status: ${e.response?.statusCode}");
        print("📥 Respuesta Backend: ${e.response?.data}");
      } else {
        print("🐛 Error desconocido: $e");
      }
      return false;
    }
  }
}
