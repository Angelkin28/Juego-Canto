import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'config/supabase_config.dart';
import 'screens/pantalla_bienvenida.dart';
import 'screens/pantalla_iniciar_sesion.dart';
import 'screens/pantalla_registro.dart';
import 'screens/pantalla_menu_principal.dart';
import 'screens/pantalla_ver_historia.dart';
import 'screens/pantalla_jugar.dart';
import 'screens/pantalla_tienda.dart';
import 'screens/pantalla_records.dart';
import 'services/audio_service.dart';
import 'screens/pantalla_seleccion_niveles.dart';
import 'services/servicio_stripe.dart';

import 'package:flutter/foundation.dart'; // For kIsWeb

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  // Hide system UI for immersive experience
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  // Initialize Stripe (only on mobile/desktop, skip on web)
  if (!kIsWeb) {
    await StripeService.init();
  }

  // Initialize Supabase
  await Supabase.initialize(
    url: SupabaseConfig.supabaseUrl,
    anonKey: SupabaseConfig.supabaseAnonKey,
  );

  // Initialize audio service (loads BGM/SFX systems)
  await AudioService.init();

  runApp(const SquishyDashApp());
}

class SquishyDashApp extends StatelessWidget {
  const SquishyDashApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Inicializar servicio Supabase (se accede via singleton Supabase.instance) -> remover variable no usada

    return MaterialApp(
      title: 'Squishy Dash',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.red),
        useMaterial3: true,
      ),
      initialRoute: '/',
      navigatorObservers: [audioRouteObserver],
      routes: {
        '/': (_) => const PantallaBienvenida(),
        '/login': (_) => const PantallaIniciarSesion(),
        '/registro': (_) => const PantallaRegistro(),
        '/menu': (_) => const PantallaMenuPrincipal(),
        '/jugar': (_) => const PantallaJugar(),
        '/niveles': (_) => const PantallaSeleccionNiveles(),
        '/historia': (_) => const PantallaVerHistoria(),
        '/tienda': (_) => const PantallaTienda(),
        '/records': (_) => const PantallaRecords(),
      },
    );
  }
}
