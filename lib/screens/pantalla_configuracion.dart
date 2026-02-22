import 'package:flutter/material.dart';
import '../services/servicio_supabase.dart';
import 'pantalla_bienvenida.dart';

/// Pantalla de configuración
class PantallaConfiguracion extends StatelessWidget {
  const PantallaConfiguracion({super.key});

  Future<void> _cerrarSesion(BuildContext context) async {
    final supabase = SupabaseService();
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2D1B4E),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Color(0xFFFFD700), width: 2),
        ),
        title: const Text(
          '¿Cerrar Sesión?',
          style: TextStyle(color: Color(0xFFFFD700)),
        ),
        content: const Text(
          '¿Estás seguro de que deseas cerrar sesión?',
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'Cancelar',
              style: TextStyle(color: Colors.white70),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFFD700),
              foregroundColor: Colors.black,
            ),
            child: const Text('Cerrar Sesión'),
          ),
        ],
      ),
    );

    if (confirmar == true && context.mounted) {
      await supabase.signOut();
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const PantallaBienvenida()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF2D1B4E), Color(0xFF1A0F2E)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Barra superior
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.arrow_back,
                        color: Color(0xFFFFD700),
                        size: 32,
                      ),
                    ),
                    const Expanded(
                      child: Text(
                        'CONFIGURACIÓN',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFFFD700),
                        ),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Opciones de configuración
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    _buildOptionCard(
                      icon: Icons.volume_up,
                      title: 'Sonido',
                      subtitle: 'Ajustar volumen y efectos',
                      onTap: () {
                        _showComingSoon(context, 'Sonido');
                      },
                    ),
                    const SizedBox(height: 15),
                    _buildOptionCard(
                      icon: Icons.language,
                      title: 'Idioma',
                      subtitle: 'Cambiar idioma del juego',
                      onTap: () {
                        _showComingSoon(context, 'Idioma');
                      },
                    ),
                    const SizedBox(height: 15),
                    _buildOptionCard(
                      icon: Icons.gamepad,
                      title: 'Controles',
                      subtitle: 'Personalizar controles',
                      onTap: () {
                        _showComingSoon(context, 'Controles');
                      },
                    ),
                    const SizedBox(height: 15),
                    _buildOptionCard(
                      icon: Icons.notifications,
                      title: 'Notificaciones',
                      subtitle: 'Gestionar notificaciones',
                      onTap: () {
                        _showComingSoon(context, 'Notificaciones');
                      },
                    ),
                    const SizedBox(height: 30),
                    _buildOptionCard(
                      icon: Icons.logout,
                      title: 'Cerrar Sesión',
                      subtitle: 'Salir de tu cuenta',
                      color: Colors.red,
                      onTap: () => _cerrarSesion(context),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOptionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color color = const Color(0xFFFFD700),
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: color.withValues(alpha: 0.3), width: 2),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 30),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.7),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              color: color.withValues(alpha: 0.5),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  void _showComingSoon(BuildContext context, String feature) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2D1B4E),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Color(0xFFFFD700), width: 2),
        ),
        title: Row(
          children: [
            const Icon(Icons.info_outline, color: Color(0xFFFFD700), size: 28),
            const SizedBox(width: 12),
            Text(feature, style: const TextStyle(color: Color(0xFFFFD700))),
          ],
        ),
        content: const Text(
          'Esta función no está disponible en este momento.\n\nEstará disponible en una futura actualización.',
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFFD700),
              foregroundColor: Colors.black,
            ),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }
}
