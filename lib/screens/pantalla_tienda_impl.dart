import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/power_up.dart';
import '../services/servicio_supabase.dart';
import '../services/servicio_stripe.dart';
import 'pantalla_iniciar_sesion.dart';

class PantallaTiendaImpl extends StatefulWidget {
  const PantallaTiendaImpl({super.key});

  @override
  State<PantallaTiendaImpl> createState() => _EstadoPantallaTiendaImpl();
}

class _EstadoPantallaTiendaImpl extends State<PantallaTiendaImpl> {
  final _supabase = SupabaseService();
  final _stripe = StripeService();

  List<PowerUp> _powerUps = [];
  List<String> _ownedPowerUpIds = [];
  final List<String> _activePowerUpIds = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadActivePowerUps();
    _loadPowerUps();
  }

  Future<void> _loadActivePowerUps() async {
    final prefs = await SharedPreferences.getInstance();
    final active = prefs.getStringList('active_powerups');
    if (active != null) {
      setState(() {
        _activePowerUpIds.clear();
        _activePowerUpIds.addAll(active);
      });
    }
  }

  Future<void> _loadPowerUps() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final data = await _supabase.getAvailablePowerUps();
      setState(() {
        _powerUps = data.map((e) => PowerUp.fromMap(e)).toList();
      });

      // Load user inventory if authenticated
      if (_supabase.isAuthenticated) {
        await _loadUserInventory();
      }

      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Error cargando tienda: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _loadUserInventory() async {
    try {
      final userId = _supabase.client.auth.currentUser?.id;
      if (userId == null) return;

      final inventory = await _supabase.getUserInventory(userId);
      setState(() {
        _ownedPowerUpIds = inventory
            .map((item) => item['power_up_id'] as String)
            .toList();
      });
    } catch (e) {
      // Error al cargar inventario
    }
  }

  Future<void> _togglePowerUp(PowerUp powerUp) async {
    setState(() {
      if (_activePowerUpIds.contains(powerUp.id)) {
        _activePowerUpIds.remove(powerUp.id);
      } else {
        _activePowerUpIds.add(powerUp.id);
      }
    });

    // Guardar estado de activación en SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('active_powerups', _activePowerUpIds);

    // Reset flags first
    await prefs.setBool('effect_50_lives', false);
    await prefs.setBool('effect_double_speed', false);
    await prefs.setBool('effect_boss_immunity', false);
    await prefs.setBool('effect_unlock_levels', false);
    await prefs.setBool('effect_unlock_history', false);

    // Set flags based on active powerups (we need to iterate active IDs and find their types)
    // Since we only have the current 'powerUp' object easily accessible here, 
    // we should iterate _powerUps list and check if their ID is in _activePowerUpIds
    
    for (final p in _powerUps) {
      if (_activePowerUpIds.contains(p.id)) {
        if (p.name.contains('50 Vidas')) {
          await prefs.setBool('effect_50_lives', true);
          debugPrint('Activado: 50 Vidas');
        } else if (p.name.contains('Velocidad')) {
          await prefs.setBool('effect_double_speed', true);
          debugPrint('Activado: Doble Velocidad');
        } else if (p.name.contains('Inmune')) {
          await prefs.setBool('effect_boss_immunity', true);
          debugPrint('Activado: Inmunidad Boss');
        } else if (p.name.contains('Niveles')) {
          await prefs.setBool('effect_unlock_levels', true);
          debugPrint('Activado: Desbloquear Niveles (Flag)');
        } else if (p.name.contains('Historia')) {
          await prefs.setBool('effect_unlock_history', true);
          debugPrint('Activado: Desbloquear Historia (Flag)');
        }
      }
    }

    // Aplicar efectos inmediatos (Desbloqueos)
    if (_activePowerUpIds.contains(powerUp.id)) {
      if (powerUp.name.contains('Niveles')) {
        // Desbloquear todos los niveles inmediatamente
        debugPrint('Activado: Desbloquear Niveles');
        for (int i = 1; i <= 10; i++) {
          await _supabase.unlockLevel(_supabase.userId ?? 'local_session', i);
        }
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('¡Todos los niveles desbloqueados!')),
        );
      } else if (powerUp.name.contains('Historia')) {
        // Desbloquear toda la historia inmediatamente
        debugPrint('Activado: Desbloquear Historia');
        for (int i = 1; i <= 10; i++) {
          await _supabase.unlockHistory(i);
        }
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('¡Toda la historia desbloqueada!')),
        );
      }
    }
  }

  Future<void> _purchasePowerUp(PowerUp powerUp) async {
    if (!_supabase.isAuthenticated) {
      // Mostrar diálogo para iniciar sesión
      final result = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: const Color(0xFF2D1B4E),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Color(0xFFFFD700), width: 2),
          ),
          title: const Row(
            children: [
              Icon(Icons.login, color: Color(0xFFFFD700), size: 32),
              SizedBox(width: 12),
              Text(
                'Iniciar Sesión',
                style: TextStyle(
                  color: Color(0xFFFFD700),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          content: const Text(
            'Necesitas una cuenta para realizar compras.\n\n'
            '¿Deseas iniciar sesión o registrarte?',
            style: TextStyle(color: Colors.white),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text(
                'Cancelar',
                style: TextStyle(color: Colors.white70),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFD700),
                foregroundColor: Colors.black,
              ),
              child: const Text('Iniciar Sesión'),
            ),
          ],
        ),
      );

      if (result == true && mounted) {
        // Navegar a la pantalla de login
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const PantallaIniciarSesion()),
        );
      }
      return;
    }

    // Mostrar loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(
        child: CircularProgressIndicator(color: Color(0xFFFFD700)),
      ),
    );

    try {
      // Procesar pago con Stripe
      final userName =
          _supabase.currentUser?.userMetadata?['username'] as String? ??
          'Usuario';
      final userEmail = _supabase.currentUser?.email;

      final success = await _stripe.processPayment(
        amount: powerUp.price,
        description: powerUp.name,
        customerName: userName,
        customerEmail: userEmail,
        metadata: {
          'user_id': _supabase.userId!,
          'power_up_id': powerUp.id,
          'power_up_name': powerUp.name,
        },
      );

      if (mounted) {
        Navigator.pop(context); // Cerrar loading

        if (success) {
          // Pago exitoso - Intentar guardar en base de datos
          try {
            await _supabase.purchasePowerUp(
              userId: _supabase.userId!,
              powerUpId: powerUp.id,
              transactionId: 'stripe_${DateTime.now().millisecondsSinceEpoch}',
            );

            // Recargar inventario
            await _loadUserInventory();

            // Mostrar mensaje de éxito
            _showSuccessDialog(powerUp);

            // Auto-activar si es un desbloqueo
            if (powerUp.name.contains('Niveles') || powerUp.name.contains('Historia')) {
              await _togglePowerUp(powerUp);
            }
          } catch (dbError) {
            // El pago se hizo pero hubo error al guardar
            _showMessage(
              'Pago realizado exitosamente. '
              'Si no ves el item, contacta soporte con este código: '
              'stripe_${DateTime.now().millisecondsSinceEpoch}',
            );
            debugPrint(
              '❌ Error guardando compra después de pago exitoso: $dbError',
            );
          }
        } else {
          _showMessage('Pago cancelado');
        }
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        _showMessage('Error al procesar el pago: ${e.toString()}');
      }
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFF2D1B4E),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showSuccessDialog(PowerUp powerUp) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2D1B4E),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: powerUp.color, width: 2),
        ),
        title: Row(
          children: [
            Icon(powerUp.iconData, color: powerUp.color, size: 32),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                '¡Compra Exitosa!',
                style: TextStyle(
                  color: powerUp.color,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          '¡Felicidades! Has comprado "${powerUp.name}".\n\n'
          'Ya puedes activarlo desde la tienda cuando quieras.',
          style: const TextStyle(color: Colors.white),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Entendido',
              style: TextStyle(
                color: powerUp.color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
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
              _buildHeader(),
              Expanded(
                child: _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFFFFD700),
                        ),
                      )
                    : _errorMessage != null
                    ? _buildError()
                    : _buildGrid(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.3),
        border: const Border(
          bottom: BorderSide(color: Color(0xFFFFD700), width: 2),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white, size: 28),
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFFFD700).withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.store, color: Color(0xFFFFD700), size: 28),
          ),
          const SizedBox(width: 12),
          const Text(
            'TIENDA',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
          const Spacer(),
          if (_supabase.isAuthenticated)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF27AE60),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.check_circle, color: Colors.white, size: 16),
                  SizedBox(width: 4),
                  Text(
                    'Conectado',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 80),
            const SizedBox(height: 24),
            Text(
              _errorMessage!,
              style: const TextStyle(color: Colors.white, fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _loadPowerUps,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFD700),
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGrid() {
    if (_powerUps.isEmpty) {
      return const Center(
        child: Text(
          'No hay potenciadores disponibles',
          style: TextStyle(color: Colors.white, fontSize: 18),
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(24),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 20,
        mainAxisSpacing: 20,
        childAspectRatio: 0.75,
      ),
      itemCount: _powerUps.length,
      itemBuilder: (context, index) {
        final powerUp = _powerUps[index];
        return _buildPowerUpCard(powerUp);
      },
    );
  }

  Widget _buildPowerUpCard(PowerUp powerUp) {
    final bool isOwned = _ownedPowerUpIds.contains(powerUp.id);
    final bool isActive = _activePowerUpIds.contains(powerUp.id);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            powerUp.color.withValues(alpha: isOwned ? 0.1 : 0.05),
            Colors.black.withValues(alpha: 0.3),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isOwned ? powerUp.color : Colors.grey.shade700,
          width: 3,
        ),
        boxShadow: [
          BoxShadow(
            color: (isOwned ? powerUp.color : Colors.grey).withValues(
              alpha: 0.3,
            ),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Icon with glow effect
                      Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: powerUp.color.withValues(
                            alpha: isOwned ? 0.2 : 0.1,
                          ),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isOwned
                                ? powerUp.color
                                : Colors.grey.shade700,
                            width: 2,
                          ),
                          boxShadow: isOwned
                              ? [
                                  BoxShadow(
                                    color: powerUp.color.withValues(alpha: 0.5),
                                    blurRadius: 15,
                                    spreadRadius: 1,
                                  ),
                                ]
                              : [],
                        ),
                        child: Icon(
                          powerUp.iconData,
                          size: 40,
                          color: isOwned ? powerUp.color : Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Name
                      Text(
                        powerUp.name,
                        style: TextStyle(
                          color: isOwned ? Colors.white : Colors.grey.shade500,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),

                      // Description
                      Text(
                        powerUp.description,
                        style: TextStyle(
                          color: isOwned
                              ? Colors.white.withValues(alpha: 0.7)
                              : Colors.grey.shade600.withValues(alpha: 0.7),
                          fontSize: 11,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),

              // Price section
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.5),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(17),
                    bottomRight: Radius.circular(17),
                  ),
                  border: Border(
                    top: BorderSide(
                      color: isOwned ? powerUp.color : Colors.grey.shade700,
                      width: 2,
                    ),
                  ),
                ),
                child: Column(
                  children: [
                    // Price (only show if not owned)
                    if (!isOwned) ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            '\$',
                            style: TextStyle(
                              color: Color(0xFFFFD700),
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              powerUp.priceFormatted.substring(4), // Remove MX$
                              style: const TextStyle(
                                color: Color(0xFFFFD700),
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                    ],

                    // Buy or Activate/Deactivate button
                    SizedBox(
                      width: double.infinity,
                      height: 40,
                      child: ElevatedButton(
                        onPressed: isOwned
                            ? () => _togglePowerUp(powerUp)
                            : () => _purchasePowerUp(powerUp),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isOwned
                              ? (isActive ? Colors.red : Colors.green)
                              : powerUp.color,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 5,
                          shadowColor: isOwned
                              ? (isActive ? Colors.red : Colors.green)
                              : powerUp.color,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              isOwned
                                  ? (isActive
                                        ? Icons.toggle_on
                                        : Icons.toggle_off)
                                  : Icons.shopping_cart,
                              size: 20,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              isOwned
                                  ? (isActive ? 'DESACTIVAR' : 'ACTIVAR')
                                  : 'COMPRAR',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          // Lock overlay for items not owned (only covers the top part)
          if (!isOwned)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              bottom: 120, // Leave space for price and button
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.6),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: const Center(
                  child: Icon(Icons.lock, size: 60, color: Colors.white54),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
