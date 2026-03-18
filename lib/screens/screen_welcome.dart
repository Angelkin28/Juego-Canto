import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Pantalla inicial de bienvenida
class ScreenWelcome extends StatefulWidget {
  const ScreenWelcome({super.key});

  @override
  State<ScreenWelcome> createState() => _ScreenWelcomeState();
}

class _ScreenWelcomeState extends State<ScreenWelcome>
    with TickerProviderStateMixin {
  late AnimationController _titleCtrl;
  late AnimationController _pulseCtrl;
  late Animation<double> _titleFade;
  late Animation<Offset> _titleSlide;
  late Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _titleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    _titleFade = CurvedAnimation(parent: _titleCtrl, curve: Curves.easeOut);
    _titleSlide = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _titleCtrl, curve: Curves.easeOut));
    _pulseAnim = Tween<double>(
      begin: 0.85,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));

    Future.delayed(
      const Duration(milliseconds: 200),
      () => _titleCtrl.forward(),
    );
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: const AssetImage(
              'assets/images/Componentes/Fondo_sinlogo.jpg',
            ),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
              Colors.black.withValues(alpha: 0.4),
              BlendMode.darken,
            ),
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // LEFT SIDE: Logo + Title
              Positioned(
                top: 40,
                left: 40,
                right: 40, // Limit right side so it doesn't overflow
                child: FadeTransition(
                  opacity: _titleFade,
                  child: SlideTransition(
                    position: _titleSlide,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final logoWidth = (constraints.maxWidth * 0.7).clamp(
                          200.0,
                          420.0,
                        );
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Logo image
                            Image.asset(
                              'assets/images/Componentes/Logo_Bienvenida.jpg',
                              width: logoWidth,
                              fit: BoxFit.contain,
                            ),
                            const SizedBox(height: 20),
                            // Animated subtitle
                            AnimatedBuilder(
                              animation: _pulseAnim,
                              builder: (context, child) => Transform.scale(
                                scale: _pulseAnim.value,
                                alignment: Alignment.centerLeft,
                                child: child,
                              ),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(
                                    0xFFFFD700,
                                  ).withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: const Color(
                                      0xFFFFD700,
                                    ).withValues(alpha: 0.4),
                                    width: 1,
                                  ),
                                ),
                                child: const Text(
                                  "La aventura de Squishy comienza aqui!",
                                  style: TextStyle(
                                    color: Color(0xFFFFD700),
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),

              // RIGHT SIDE: Buttons
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.only(right: 40),
                  child: FadeTransition(
                    opacity: _titleFade,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        _construirBoton(
                          texto: 'INICIAR SESION',
                          icono: Icons.login_rounded,
                          colorFondo: const Color(0xFFFFD700),
                          colorTexto: Colors.black,
                          onPressed: () =>
                              Navigator.of(context).pushNamed('/login'),
                        ),
                        const SizedBox(height: 16),
                        _construirBoton(
                          texto: 'REGISTRARSE',
                          icono: Icons.person_add_rounded,
                          colorFondo: Colors.transparent,
                          colorTexto: const Color(0xFFFFD700),
                          tieneBorde: true,
                          onPressed: () =>
                              Navigator.of(context).pushNamed('/registro'),
                        ),
                        const SizedBox(height: 16),
                        _construirBoton(
                          texto: 'SALIR',
                          icono: Icons.exit_to_app_rounded,
                          colorFondo: Colors.transparent,
                          colorTexto: Colors.white70,
                          tieneBorde: true,
                          borderColor: Colors.white38,
                          onPressed: () => SystemNavigator.pop(),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Version tag bottom left
              const Positioned(
                bottom: 12,
                left: 20,
                child: Text(
                  'v1.0.0 - Squishy Dash',
                  style: TextStyle(color: Colors.white30, fontSize: 11),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _construirBoton({
    required String texto,
    required IconData icono,
    required Color colorFondo,
    required Color colorTexto,
    bool tieneBorde = false,
    Color? borderColor,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: 300,
      height: 62,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: colorFondo,
          foregroundColor: colorTexto,
          shadowColor: colorFondo == Colors.transparent
              ? Colors.transparent
              : colorFondo.withValues(alpha: 0.4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
            side: tieneBorde
                ? BorderSide(color: borderColor ?? colorTexto, width: 2)
                : BorderSide.none,
          ),
          elevation: colorFondo == Colors.transparent ? 0 : 8,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icono, size: 26),
            const SizedBox(width: 12),
            Text(
              texto,
              style: const TextStyle(
                fontSize: 18,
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

/// Pantalla inicial de bienvenida
