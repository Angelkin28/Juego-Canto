import 'package:flutter/material.dart';
import 'screen_shop_impl.dart';

/// Pantalla de tienda (usa la tienda existente)
class ScreenShop extends StatelessWidget {
  const ScreenShop({super.key});

  @override
  Widget build(BuildContext context) {
    // Usa la pantalla de tienda existente
    return const ScreenShopImpl();
  }
}
