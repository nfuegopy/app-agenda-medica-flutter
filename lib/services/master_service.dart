import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class MasterService {
  final Dio _dio = Dio();
  final String _baseUrl = dotenv.env['API_URL'] ?? '';
  final String _apiKey = dotenv.env['API_KEY'] ?? ''; // <--- Leemos la Key

  // Helper para las opciones (Header)
  Options get _authOptions => Options(
    headers: {
      'api-key': _apiKey, // <--- La enviamos en el header
      'Content-Type': 'application/json',
    },
  );

  Future<List<dynamic>> getTiposDocumento() async {
    try {
      final response = await _dio.get(
        '$_baseUrl/tipos-documento',
        options: _authOptions, // <--- Usamos el header
      );
      return response.data;
    } catch (e) {
      print("❌ [MasterService] Error tipos-documento: $e");
      return [];
    }
  }

  Future<List<dynamic>> getEspecialidades() async {
    try {
      final response = await _dio.get(
        '$_baseUrl/especialidades',
        options: _authOptions, // <--- Usamos el header
      );
      return response.data;
    } catch (e) {
      print("❌ [MasterService] Error especialidades: $e");
      return [];
    }
  }

  Future<List<dynamic>> getCiudades() async {
    try {
      print(
        "📡 [MasterService] Obteniendo lista completa de ciudades con API KEY...",
      );
      final response = await _dio.get(
        '$_baseUrl/ciudad',
        options: _authOptions, // <--- Usamos el header
      );
      return response.data;
    } catch (e) {
      // Imprimimos el error detallado para depurar
      if (e is DioException) {
        print("❌ [MasterService] Error Code: ${e.response?.statusCode}");
        print("❌ [MasterService] Error Data: ${e.response?.data}");
      } else {
        print("❌ [MasterService] Error ciudades: $e");
      }
      return [];
    }
  }
}
