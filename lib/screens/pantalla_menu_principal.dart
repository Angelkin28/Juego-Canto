import 'package:flutter/material.dart';
import '../services/servicio_supabase.dart';
import 'pantalla_configuracion.dart';
import 'pantalla_perfil.dart';
import 'pantalla_seleccion_niveles.dart';
import 'pantalla_ver_historia.dart';
import 'pantalla_records.dart';
import 'pantalla_tienda.dart';
import '../services/audio_service.dart';

/// Pantalla del menú principal del juego
class PantallaMenuPrincipal extends StatefulWidget {
  const PantallaMenuPrincipal({super.key});

  @override
  State<PantallaMenuPrincipal> createState() => _EstadoPantallaMenuPrincipal();
}

class _EstadoPantallaMenuPrincipal extends State<PantallaMenuPrincipal> {
  final _supabase = SupabaseService();
  String _nombreUsuario = 'Usuario';

  @override
  void initState() {
    super.initState();
    _cargarDatosUsuario();
    // Reproducir música del menú al entrar
    // Fire-and-forget para no bloquear la UI
    AudioService.playBgmForRoute('/menu');
  }

  Future<void> _cargarDatosUsuario() async {
    final usuario = _supabase.currentUser;
    if (usuario != null) {
      final perfil = await _supabase.getProfile(usuario.id);
      if (perfil != null && mounted) {
        setState(() {
          _nombreUsuario = perfil['username'] ?? 'Usuario';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/Componentes/Fondo_sinlogo.jpg'),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
              Colors.black.withOpacity(0.3), // Filtro oscuro al 30%
              BlendMode.darken,
            ),
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // Barra superior con usuario y configuración
              Positioned(
                top: 16,
                left: 16,
                right: 16,
                child: Row(
                  children: [
                    // Foto de perfil (cuadrado)
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const PantallaPerfil(),
                          ),
                        );
                      },
                      child: Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFD700),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: const Icon(
                          Icons.person,
                          size: 30,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),

                    // Nombre de usuario
                    Expanded(
                      child: Text(
                        _nombreUsuario,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),

                    // Botón configuración
                    IconButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const PantallaConfiguracion(),
                          ),
                        );
                      },
                      icon: const Icon(
                        Icons.settings,
                        color: Color(0xFFFFD700),
                        size: 32,
                      ),
                    ),
                  ],
                ),
              ),

              // Título del juego a la izquierda
              const Positioned(
                top: 120,
                left: 40,
                child: Text(
                  'SQUISHY DASH',
                  style: TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFFFD700),
                    letterSpacing: 3,
                    shadows: [
                      Shadow(
                        color: Colors.black54,
                        offset: Offset(3, 3),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                ),
              ),

              // Botones del menú centrados verticalmente en el lado derecho
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.only(right: 40),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _construirBotonMenu(
                        texto: 'JUGAR',
                        icono: Icons.play_arrow,
                        onPressed: () {
                          Navigator.pushNamed(context, '/niveles');
                        },
                      ),
                      const SizedBox(height: 20),

                      _construirBotonMenu(
                        texto: 'HISTORIA',
                        icono: Icons.book,
                        onPressed: () {
                          Navigator.pushNamed(context, '/historia');
                        },
                      ),
                      const SizedBox(height: 20),

                      _construirBotonMenu(
                        texto: 'RECORDS',
                        icono: Icons.leaderboard,
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const PantallaRecords(),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 20),

                      _construirBotonMenu(
                        texto: 'TIENDA',
                        icono: Icons.store,
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const PantallaTienda(),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _construirBotonMenu({
    required String texto,
    required IconData icono,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: 300,
      height: 70,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFFFD700),
          foregroundColor: Colors.black,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          elevation: 8,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icono, size: 32),
            const SizedBox(width: 12),
            Text(
              texto,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
