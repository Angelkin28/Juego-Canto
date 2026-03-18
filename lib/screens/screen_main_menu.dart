import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/service_supabase.dart';
import 'screen_settings.dart';
import 'screen_profile.dart';
import 'screen_records.dart';
import 'screen_shop.dart';
import '../services/audio_service.dart';

/// Pantalla del menú principal del juego
class ScreenMainMenu extends StatefulWidget {
  const ScreenMainMenu({super.key});

  @override
  State<ScreenMainMenu> createState() => _EstadoScreenMainMenu();
}

class _AnimatedMenuButton extends StatefulWidget {
  final String texto;
  final IconData icono;
  final VoidCallback onPressed;
  final Color? colorFondo;
  final Color? colorTexto;
  final bool isBorder;
  const _AnimatedMenuButton({
    required this.texto,
    required this.icono,
    required this.onPressed,
    this.colorFondo,
    this.colorTexto,
    this.isBorder = false,
  });
  @override
  State<_AnimatedMenuButton> createState() => _AnimatedMenuButtonState();
}

class _AnimatedMenuButtonState extends State<_AnimatedMenuButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
      lowerBound: 0.93,
      upperBound: 1.0,
      value: 1.0,
    );
    _scale = _ctrl;
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = widget.colorFondo ?? const Color(0xFFFFD700);
    final fgColor = widget.colorTexto ?? Colors.black;
    return GestureDetector(
      onTapDown: (_) => _ctrl.reverse(),
      onTapUp: (_) {
        _ctrl.forward();
        widget.onPressed();
      },
      onTapCancel: () => _ctrl.forward(),
      child: ScaleTransition(
        scale: _scale,
        child: Container(
          width: 300,
          padding: const EdgeInsets.symmetric(vertical: 18),
          decoration: BoxDecoration(
            color: widget.isBorder ? Colors.transparent : bgColor,
            borderRadius: BorderRadius.circular(15),
            border: widget.isBorder
                ? Border.all(color: bgColor, width: 2)
                : null,
            boxShadow: widget.isBorder
                ? null
                : [
                    BoxShadow(
                      color: bgColor.withValues(alpha: 0.4),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(widget.icono, size: 28, color: fgColor),
              const SizedBox(width: 12),
              Text(
                widget.texto,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                  color: fgColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EstadoScreenMainMenu extends State<ScreenMainMenu>
    with SingleTickerProviderStateMixin {
  final _supabase = SupabaseService();
  String _nombreUsuario = 'Jugador';
  late AnimationController _fadeCtrl;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _cargarDatosUsuario();
    AudioService.playBgmForRoute('/menu');
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    _fadeCtrl.forward();
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    super.dispose();
  }

  Future<void> _cargarDatosUsuario() async {
    final usuario = _supabase.currentUser;
    if (usuario != null) {
      final perfil = await _supabase.getProfile(usuario.id);
      if (perfil != null && mounted) {
        setState(() {
          _nombreUsuario = perfil['username'] ?? 'Player';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/Componentes/Fondo_sinlogo.jpg'),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
              Colors.black.withValues(alpha: 0.3),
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
                            builder: (_) => const ScreenProfile(),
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
                            builder: (_) => const ScreenSettings(),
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
              Positioned(
                left: 40,
                top: 0,
                bottom: 0,
                child: Center(
                  child: Text(
                    'SQUISHY DASH',
                    style: TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFFFFD700),
                      letterSpacing: 3,
                      shadows: const [
                        Shadow(
                          color: Colors.black54,
                          offset: Offset(3, 3),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Botones del menú centrados verticalmente en el lado derecho
              FadeTransition(
                opacity: _fadeAnim,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: const EdgeInsets.only(
                      right: 40,
                      top: 16,
                      bottom: 16,
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          _AnimatedMenuButton(
                            texto: 'JUGAR',
                            icono: Icons.play_arrow_rounded,
                            onPressed: () =>
                                Navigator.pushNamed(context, '/niveles'),
                          ),
                          const SizedBox(height: 16),
                          _AnimatedMenuButton(
                            texto: 'STORY',
                            icono: Icons.menu_book_rounded,
                            onPressed: () =>
                                Navigator.pushNamed(context, '/historia'),
                            colorFondo: const Color(0xFF7C4DFF),
                            colorTexto: Colors.white,
                          ),
                          const SizedBox(height: 16),
                          _AnimatedMenuButton(
                            texto: 'RECORDS',
                            icono: Icons.emoji_events_rounded,
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const ScreenRecords(),
                              ),
                            ),
                            colorFondo: const Color(0xFF00BCD4),
                            colorTexto: Colors.white,
                          ),
                          const SizedBox(height: 16),
                          _AnimatedMenuButton(
                            texto: 'SHOP',
                            icono: Icons.shopping_cart_rounded,
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const ScreenShop(),
                              ),
                            ),
                            colorFondo: const Color(0xFF4CAF50),
                            colorTexto: Colors.white,
                          ),
                          const SizedBox(height: 16),
                          _AnimatedMenuButton(
                            texto: 'SALIR',
                            icono: Icons.exit_to_app,
                            onPressed: () => SystemNavigator.pop(),
                            colorFondo: Colors.redAccent,
                            colorTexto: Colors.white,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
