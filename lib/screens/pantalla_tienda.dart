import 'package:flutter/material.dart';
import 'pantalla_tienda_impl.dart';

/// Pantalla de tienda (usa la tienda existente)
class PantallaTienda extends StatelessWidget {
  const PantallaTienda({super.key});

  @override
  Widget build(BuildContext context) {
    // Usa la pantalla de tienda existente
    return const PantallaTiendaImpl();
  }
}
