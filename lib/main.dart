import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'config/supabase_config.dart';
import 'screens/screen_welcome.dart';
import 'screens/screen_login.dart';
import 'screens/screen_register.dart';
import 'screens/screen_main_menu.dart';
import 'screens/screen_story_viewer.dart';
import 'screens/screen_play.dart';
import 'screens/screen_shop.dart';
import 'screens/screen_records.dart';
import 'services/audio_service.dart';
import 'screens/screen_level_select.dart';
import 'services/service_stripe.dart';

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
        '/': (_) => const ScreenWelcome(),
        '/login': (_) => const ScreenLogin(),
        '/registro': (_) => const ScreenRegister(),
        '/menu': (_) => const ScreenMainMenu(),
        '/jugar': (_) => const ScreenPlay(),
        '/niveles': (_) => const ScreenLevelSelect(),
        '/historia': (_) => const ScreenStoryViewer(),
        '/tienda': (_) => const ScreenShop(),
        '/records': (_) => const ScreenRecords(),
      },
    );
  }
}
