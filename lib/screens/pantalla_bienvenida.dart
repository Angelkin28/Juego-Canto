import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Pantalla inicial de bienvenida
class PantallaBienvenida extends StatefulWidget {
  const PantallaBienvenida({super.key});

  @override
  State<PantallaBienvenida> createState() => _PantallaBienvenidaState();
}

class _PantallaBienvenidaState extends State<PantallaBienvenida> {
  // Eliminar navegación automática, solo botones manuales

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
              // Logo en la parte superior izquierda
              Positioned(
                top: 60,
                left: 40,
                child: Image.asset(
                  'assets/images/Componentes/Logo_Bienvenida.jpg',
                  width: 450,
                  fit: BoxFit.contain,
                ),
              ),

              // Botones centrados verticalmente en el lado derecho
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.only(right: 40),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _construirBoton(
                        contexto: context,
                        texto: 'INICIAR SESIÓN',
                        icono: Icons.login,
                        colorFondo: Colors.white,
                        colorTexto: Colors.deepPurple,
                        onPressed: () {
                          Navigator.of(context).pushNamed('/login');
                        },
                      ),
                      const SizedBox(height: 20),
                      _construirBoton(
                        contexto: context,
                        texto: 'REGISTRARSE',
                        icono: Icons.person_add,
                        colorFondo: Colors.deepPurple,
                        colorTexto: Colors.white,
                        onPressed: () {
                          Navigator.of(context).pushNamed('/registro');
                        },
                      ),
                      const SizedBox(height: 20),
                      _construirBoton(
                        contexto: context,
                        texto: 'SALIR',
                        icono: Icons.exit_to_app,
                        colorFondo: Colors.redAccent,
                        colorTexto: Colors.white,
                        onPressed: () {
                          SystemNavigator.pop();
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

  Widget _construirBoton({
    required BuildContext contexto,
    required String texto,
    required IconData icono,
    required Color colorFondo,
    required Color colorTexto,
    bool tieneBorde = false,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: 300,
      height: 60,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: colorFondo,
          foregroundColor: colorTexto,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
            side: tieneBorde
                ? BorderSide(color: colorTexto, width: 2)
                : BorderSide.none,
          ),
          elevation: colorFondo == Colors.transparent ? 0 : 8,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icono, size: 28),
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
