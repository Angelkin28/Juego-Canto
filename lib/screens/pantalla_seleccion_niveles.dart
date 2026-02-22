import 'package:flutter/material.dart';
import 'pantalla_juego_nueva.dart';
import 'pantalla_historia.dart';
import '../services/servicio_supabase.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Pantalla de selección de niveles
class PantallaSeleccionNiveles extends StatefulWidget {
  const PantallaSeleccionNiveles({super.key});

  @override
  State<PantallaSeleccionNiveles> createState() =>
      _EstadoPantallaSeleccionNiveles();
}

class _EstadoPantallaSeleccionNiveles extends State<PantallaSeleccionNiveles> {
  final List<Map<String, dynamic>> _niveles = [
    {'numero': 1, 'nombre': 'Tutorial', 'desbloqueado': true},
    {'numero': 2, 'nombre': 'Bosque Encantado', 'desbloqueado': false},
    {'numero': 3, 'nombre': 'Montañas Heladas', 'desbloqueado': false},
    {'numero': 4, 'nombre': 'Desierto Ardiente', 'desbloqueado': false},
    {'numero': 5, 'nombre': 'Cueva Oscura', 'desbloqueado': false},
    {'numero': 6, 'nombre': 'Ciudad Futurista', 'desbloqueado': false},
    {'numero': 7, 'nombre': 'Volcán Activo', 'desbloqueado': false},
    {'numero': 8, 'nombre': 'Templo Antiguo', 'desbloqueado': false},
    {'numero': 9, 'nombre': 'Castillo del Rey', 'desbloqueado': false},
    {'numero': 10, 'nombre': 'Jefe Final', 'desbloqueado': false},
  ];

  @override
  void initState() {
    super.initState();
    // Inicializar persistencia local y luego cargar
    SupabaseService().initLocalPersistence().then((_) {
      if (mounted) _cargarProgresoNiveles();
    });
  }

  Future<void> _cargarProgresoNiveles() async {
    try {
      final sup = SupabaseService();
      final userId = sup.userId;
      
      // 1. Obtener niveles completados desde 'leaderboard' (si hay usuario)
      if (userId != null) {
        final completedLevels = await sup.getUserCompletedLevels(userId);
        final completedInts = completedLevels
            .map((s) => int.tryParse(s) ?? 0)
            .where((i) => i > 0)
            .toList();
            
        for (final n in completedInts) {
          if (n - 1 >= 0 && n - 1 < _niveles.length) {
            _niveles[n - 1]['desbloqueado'] = true;
          }
          if (n < _niveles.length) {
            _niveles[n]['desbloqueado'] = true;
          }
        }

        // 2. Obtener niveles desbloqueados explícitamente desde 'user_progress'
        try {
          final response = await sup.client
              .from('user_progress')
              .select('level_id')
              .eq('user_id', userId);
          
          for (final row in response) {
            final lid = row['level_id'];
            int levelNum = 0;
            if (lid is int) levelNum = lid;
            if (lid is String) levelNum = int.tryParse(lid) ?? 0;
            
            if (levelNum > 0 && levelNum - 1 < _niveles.length) {
               _niveles[levelNum - 1]['desbloqueado'] = true;
            }
          }
        } catch (e) {
          print('Error leyendo user_progress: $e');
        }
      }

      // 3. Niveles desbloqueados localmente (sesión actual + persistencia local)
      for (final n in sup.localUnlockedLevels) {
        if (n - 1 >= 0 && n - 1 < _niveles.length) {
          _niveles[n - 1]['desbloqueado'] = true;
        }
      }

      // Siempre desbloquear nivel 1 por defecto
      _niveles[0]['desbloqueado'] = true;

      // PARCHE TEMPORAL ELIMINADO: Ya no se desbloquean todos los niveles por defecto
      // for (var nivel in _niveles) {
      //   nivel['desbloqueado'] = true;
      // }

      // 4. Verificar Power-Up "Desbloquear Niveles"
      final prefs = await SharedPreferences.getInstance();
      final unlockAll = prefs.getBool('effect_unlock_levels') ?? false;
      if (unlockAll) {
        for (var nivel in _niveles) {
          nivel['desbloqueado'] = true;
        }
      }

      if (mounted) {
        setState(() {});
      }
    } catch (e) {
      print('Error cargando progreso: $e');
    }
  }

  void _jugarNivel(int numeroNivel) {
    if (!_niveles[numeroNivel - 1]['desbloqueado']) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Debes completar el nivel ${numeroNivel - 1} primero'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PantallaJuegoNueva(nivelInicial: numeroNivel),
      ),
    );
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
                      onPressed: () {
                        // Navegación segura al menú principal
                        if (Navigator.canPop(context)) {
                          Navigator.pop(context);
                        } else {
                          Navigator.pushReplacementNamed(context, '/menu');
                        }
                      },
                      icon: const Icon(
                        Icons.arrow_back,
                        color: Color(0xFFFFD700),
                        size: 32,
                      ),
                    ),
                    const Expanded(
                      child: Text(
                        'SELECCIONA NIVEL',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFFFFD700),
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () async {
                        await SupabaseService().resetLocalProgress();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Progreso local reiniciado')),
                          );
                          // Recargar pantalla
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (_) => const PantallaSeleccionNiveles()),
                          );
                        }
                      },
                      icon: const Icon(
                        Icons.delete_forever,
                        color: Colors.redAccent,
                        size: 28,
                      ),
                      tooltip: 'Reiniciar Progreso Local',
                    ),
                    const SizedBox(width: 16), // Adjusted spacing
                  ],
                ),
              ),

              // Grid de niveles
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.all(20),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 20,
                    crossAxisSpacing: 20,
                    childAspectRatio: 1.2,
                  ),
                  itemCount: _niveles.length,
                  itemBuilder: (context, index) {
                    final nivel = _niveles[index];
                    final desbloqueado = nivel['desbloqueado'] as bool;

                    return GestureDetector(
                      onTap: () => _jugarNivel(nivel['numero'] as int),
                      child: Container(
                        decoration: BoxDecoration(
                          // Usamos colores sólidos para evitar artefactos de renderizado (glitch visual)
                          color: desbloqueado 
                              ? const Color(0xFFFFD700) 
                              : const Color(0xFF424242),
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(
                            color: desbloqueado
                                ? Colors.white
                                : Colors.grey.shade600,
                            width: 3,
                          ),
                          // Sombra eliminada para mejorar rendimiento y evitar ruido visual
                        ),
                        child: Stack(
                          children: [
                            // Candado si está bloqueado
                            if (!desbloqueado)
                              const Center(
                                child: Icon(
                                  Icons.lock,
                                  size: 50,
                                  color: Colors.white54,
                                ),
                              ),

                            // Contenido del nivel
                            Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'NIVEL ${nivel['numero']}',
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: desbloqueado
                                          ? Colors.black
                                          : Colors.white70,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    nivel['nombre'] as String,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: desbloqueado
                                          ? Colors.black87
                                          : Colors.white54,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Icono de estrella si está desbloqueado
                            if (desbloqueado)
                              Positioned(
                                top: 8,
                                right: 8,
                                child: Icon(
                                  Icons.star,
                                  color: Colors.black.withValues(alpha: 0.3),
                                  size: 24,
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
