import 'package:flutter/material.dart';
import '../services/session_manager.dart';
import '../config/theme.dart';
import 'login_screen.dart';
import 'patients/patients_screen.dart';
import 'agenda/agenda_screen.dart'; // <--- IMPORTANTE: Importamos la pantalla de Agenda

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _logout(BuildContext context) {
    SessionManager.logout();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Obtenemos el nombre. Si es muy largo, tomamos solo el primer nombre.
    String nombreCompleto =
        SessionManager.user?['persona']?['nombre'] ?? "Doctor";
    String primerNombre = nombreCompleto.split(' ')[0];

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- HEADER: SALUDO Y PERFIL ---
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Bienvenido,",
                        style: TextStyle(
                          fontSize: 16,
                          color: AppTheme.textLight,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        "Dr. $primerNombre",
                        style: AppTheme.theme.textTheme.headlineLarge?.copyWith(
                          fontSize: 30,
                        ),
                      ),
                    ],
                  ),
                  _ProfileAvatar(onTap: () => _logout(context)),
                ],
              ),

              const SizedBox(height: 35),

              // --- TARJETA PRINCIPAL (HERO) ---
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppTheme.primary, Color(0xFF0D9488)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primary.withOpacity(0.4),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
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
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            "HOY",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.notifications_none_rounded,
                          color: Colors.white,
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      "Panel de Control",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      "Gestiona tu consultorio",
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 35),

              // --- GRID DE GESTIÓN ---
              Text("Gestión", style: AppTheme.theme.textTheme.titleMedium),
              const SizedBox(height: 20),

              Row(
                children: [
                  // TARJETA 1: PACIENTES
                  Expanded(
                    child: _MenuCard(
                      title: "Pacientes",
                      subtitle: "Gestionar lista",
                      icon: Icons.people_alt_rounded,
                      color: AppTheme.secondary,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const PatientsScreen(),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 15),
                  // TARJETA 2: AGENDA (CONECTADA)
                  Expanded(
                    child: _MenuCard(
                      title: "Agenda",
                      subtitle: "Ver calendario",
                      icon: Icons.calendar_month_rounded,
                      color: AppTheme.accent,
                      onTap: () {
                        // NAVEGACIÓN A LA AGENDA
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AgendaScreen(),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              Row(
                children: [
                  // TARJETA 3: CONSULTAS (Futuro módulo directo)
                  Expanded(
                    child: _MenuCard(
                      title: "Consultas",
                      subtitle: "Nueva ficha",
                      icon: Icons.medical_information_rounded,
                      color: const Color(0xFF8B5CF6),
                      onTap: () {
                        // Por ahora va a Pacientes, luego podrías hacer un acceso directo
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const PatientsScreen(),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 15),
                  // TARJETA 4: AJUSTES
                  Expanded(
                    child: _MenuCard(
                      title: "Ajustes",
                      subtitle: "Perfil y App",
                      icon: Icons.settings_rounded,
                      color: AppTheme.textLight,
                      onTap: () {},
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 80),
            ],
          ),
        ),
      ),

      // --- BOTTOM BAR FLOTANTE ---
      extendBody: true,
      bottomNavigationBar: Container(
        margin: const EdgeInsets.only(bottom: 24, left: 40, right: 40),
        height: 65,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(32),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 20,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            IconButton(
              onPressed: () {},
              icon: const Icon(
                Icons.grid_view_rounded,
                color: AppTheme.primary,
                size: 28,
              ),
              tooltip: "Inicio",
            ),
            IconButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const PatientsScreen()),
                );
              },
              icon: Icon(
                Icons.person_search_rounded,
                color: Colors.grey.shade400,
                size: 28,
              ),
              tooltip: "Pacientes",
            ),
            IconButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AgendaScreen()),
                );
              },
              icon: Icon(
                Icons.calendar_today_rounded,
                color: Colors.grey.shade400,
                size: 26,
              ),
              tooltip: "Agenda",
            ),
          ],
        ),
      ),
    );
  }
}

// --- WIDGETS AUXILIARES ---

class _ProfileAvatar extends StatelessWidget {
  final VoidCallback onTap;
  const _ProfileAvatar({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: AppTheme.primary.withOpacity(0.2),
            width: 2,
          ),
        ),
        child: CircleAvatar(
          radius: 24,
          backgroundColor: Colors.grey.shade200,
          child: const Icon(Icons.person, color: AppTheme.textDark),
        ),
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _MenuCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 140,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textLight,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
