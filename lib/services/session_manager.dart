class SessionManager {
  static String? token;
  static Map<String, dynamic>? user;

  // Guardamos los datos al hacer login
  static void saveSession(String newToken, Map<String, dynamic> newUser) {
    token = newToken;
    user = newUser;
    print(
      "💾 Sesión guardada. Usuario: ${user?['nombre']} (${user?['email']})",
    );
  }

  // Limpiamos al cerrar sesión
  static void logout() {
    token = null;
    user = null;
    print("👋 Sesión cerrada");
  }

  // Helper para saber si estamos logueados
  static bool get isLoggedIn => token != null;
}
