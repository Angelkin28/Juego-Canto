import 'package:flutter/material.dart';
import 'pantalla_seleccion_niveles.dart';
import 'pantalla_multijugador.dart';

/// Pantalla de selecci\u00f3n de modo de juego (Solo o Multijugador)
class PantallaModosJuego extends StatelessWidget {
  const PantallaModosJuego({super.key});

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
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight:
                    MediaQuery.of(context).size.height -
                    MediaQuery.of(context).padding.top -
                    MediaQuery.of(context).padding.bottom,
              ),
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
                            'MODO DE JUEGO',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Color(0xFFFFD700),
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 48), // Espaciado para centrar
                      ],
                    ),
                  ),

                  const SizedBox(height: 80),

                  // Botones lado a lado
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Botón SOLO
                        Expanded(
                          child: _construirBotonModo(
                            contexto: context,
                            texto: 'SOLO',
                            icono: Icons.person,
                            descripcion: 'Juega niveles individuales',
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      const PantallaSeleccionNiveles(),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 20),
                        // Botón MULTIJUGADOR
                        Expanded(
                          child: _construirBotonModo(
                            contexto: context,
                            texto: 'MULTIJUGADOR',
                            icono: Icons.group,
                            descripcion: 'Compite con otros jugadores',
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const PantallaMultijugador(),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _construirBotonModo({
    required BuildContext contexto,
    required String texto,
    required IconData icono,
    required String descripcion,
    required VoidCallback onPressed,
  }) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFFFFD700),
        foregroundColor: Colors.black,
        padding: const EdgeInsets.symmetric(vertical: 20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        elevation: 8,
      ),
      child: Column(
        children: [
          Icon(icono, size: 50),
          const SizedBox(height: 10),
          Text(
            texto,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            descripcion,
            style: const TextStyle(fontSize: 12, color: Colors.black87),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
