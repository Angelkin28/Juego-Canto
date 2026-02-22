import 'package:flutter/material.dart';
import '../services/servicio_supabase.dart';

/// Pantalla de registro con verificación OTP
class PantallaRegistro extends StatefulWidget {
  const PantallaRegistro({super.key});

  @override
  State<PantallaRegistro> createState() => _EstadoPantallaRegistro();
}

class _EstadoPantallaRegistro extends State<PantallaRegistro> {
  final _supabase = SupabaseService();
  final _controladorEmail = TextEditingController();
  final _controladorContrasena = TextEditingController();
  final _controladorNombreUsuario = TextEditingController();
  final _controladorCodigoOTP = TextEditingController();

  bool _estaCargando = false;
  bool _ocultarContrasena = true;
  bool _estaVerificando = false;
  String? _mensajeError;
  String? _emailPendiente;

  @override
  void dispose() {
    _controladorEmail.dispose();
    _controladorContrasena.dispose();
    _controladorNombreUsuario.dispose();
    _controladorCodigoOTP.dispose();
    super.dispose();
  }

  Future<void> _manejarRegistro() async {
    if (_controladorEmail.text.isEmpty ||
        _controladorContrasena.text.isEmpty ||
        _controladorNombreUsuario.text.isEmpty) {
      setState(() => _mensajeError = 'Por favor completa todos los campos');
      return;
    }

    setState(() {
      _estaCargando = true;
      _mensajeError = null;
    });

    try {
      final respuesta = await _supabase.signUp(
        email: _controladorEmail.text.trim(),
        password: _controladorContrasena.text,
        username: _controladorNombreUsuario.text.trim(),
      );

      if (respuesta.user != null && mounted) {
        setState(() {
          _emailPendiente = _controladorEmail.text.trim();
          _estaVerificando = true;
          _estaCargando = false;
          _mensajeError = null;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('¡Código OTP enviado! Revisa tu correo electrónico.'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      setState(() => _mensajeError = 'Error: ${e.toString()}');
    } finally {
      setState(() => _estaCargando = false);
    }
  }

  Future<void> _manejarVerificacionOTP() async {
    if (_controladorCodigoOTP.text.isEmpty ||
        _controladorCodigoOTP.text.length != 6) {
      setState(
        () => _mensajeError = 'Por favor ingresa el código de 6 dígitos',
      );
      return;
    }

    setState(() {
      _estaCargando = true;
      _mensajeError = null;
    });

    try {
      final respuesta = await _supabase.verifyOTP(
        email: _emailPendiente!,
        token: _controladorCodigoOTP.text.trim(),
      );

      if (respuesta.user != null && mounted) {
        await _supabase.signOut();

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('¡Cuenta verificada! Ahora puedes iniciar sesión.'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );

        // Ir a la pantalla de inicio de sesión para que el usuario inicie sesión
        Navigator.of(context).pushReplacementNamed('/login');
      }
    } catch (e) {
      setState(() => _mensajeError = 'Código inválido o expirado');
    } finally {
      setState(() => _estaCargando = false);
    }
  }

  Future<void> _manejarReenvioOTP() async {
    if (_emailPendiente == null) return;

    setState(() {
      _estaCargando = true;
      _mensajeError = null;
    });

    try {
      await _supabase.resendOTP(_emailPendiente!);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Código reenviado. Revisa tu correo.'),
            backgroundColor: Colors.blue,
          ),
        );
      }
    } catch (e) {
      setState(() => _mensajeError = 'Error reenviando código');
    } finally {
      setState(() => _estaCargando = false);
    }
  }

  Widget _construirFormularioVerificacion() {
    return Column(
      children: [
        const Icon(Icons.email_outlined, size: 64, color: Color(0xFFFFD700)),
        const SizedBox(height: 16),
        const Text(
          'Verificación de Email',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Color(0xFFFFD700),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Ingresa el código de 6 dígitos\nenviado a $_emailPendiente',
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white70, fontSize: 14),
        ),
        const SizedBox(height: 32),

        // Campo código OTP
        TextField(
          controller: _controladorCodigoOTP,
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          maxLength: 6,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 24,
            letterSpacing: 8,
            fontWeight: FontWeight.bold,
          ),
          decoration: InputDecoration(
            hintText: '000000',
            hintStyle: TextStyle(
              color: Colors.white.withValues(alpha: 0.3),
              letterSpacing: 8,
            ),
            counterText: '',
            filled: true,
            fillColor: Colors.white.withValues(alpha: 0.1),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFFFD700), width: 2),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: const Color(0xFFFFD700).withValues(alpha: 0.5),
                width: 2,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFFFD700), width: 2),
            ),
          ),
        ),
        const SizedBox(height: 24),

        // Mensaje de error
        if (_mensajeError != null)
          Container(
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: Colors.red.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.red),
            ),
            child: Row(
              children: [
                const Icon(Icons.error, color: Colors.red, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _mensajeError!,
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),

        // Botón verificar
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: _estaCargando ? null : _manejarVerificacionOTP,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFFD700),
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 5,
            ),
            child: _estaCargando
                ? const CircularProgressIndicator(color: Colors.black)
                : const Text(
                    'VERIFICAR CÓDIGO',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
          ),
        ),
        const SizedBox(height: 16),

        // Botón reenviar
        TextButton(
          onPressed: _estaCargando ? null : _manejarReenvioOTP,
          child: const Text(
            'Reenviar código',
            style: TextStyle(
              color: Color(0xFFFFD700),
              fontSize: 14,
              decoration: TextDecoration.underline,
            ),
          ),
        ),

        // Botón cancelar
        TextButton(
          onPressed: () {
            setState(() {
              _estaVerificando = false;
              _emailPendiente = null;
              _controladorCodigoOTP.clear();
            });
          },
          child: const Text(
            'Cancelar',
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
        ),
      ],
    );
  }

  Widget _construirFormularioRegistro() {
    return Column(
      children: [
        const Text(
          'CREAR CUENTA',
          style: TextStyle(
            fontSize: 36,
            fontWeight: FontWeight.bold,
            color: Color(0xFFFFD700),
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 40),

        // Campo Nombre de Usuario
        TextField(
          controller: _controladorNombreUsuario,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: 'Nombre de usuario',
            hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.5)),
            prefixIcon: const Icon(Icons.person, color: Color(0xFFFFD700)),
            filled: true,
            fillColor: Colors.white.withValues(alpha: 0.1),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Campo Email
        TextField(
          controller: _controladorEmail,
          keyboardType: TextInputType.emailAddress,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: 'Correo electrónico',
            hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.5)),
            prefixIcon: const Icon(Icons.email, color: Color(0xFFFFD700)),
            filled: true,
            fillColor: Colors.white.withValues(alpha: 0.1),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Campo Contraseña
        TextField(
          controller: _controladorContrasena,
          obscureText: _ocultarContrasena,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: 'Contraseña',
            hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.5)),
            prefixIcon: const Icon(Icons.lock, color: Color(0xFFFFD700)),
            suffixIcon: IconButton(
              icon: Icon(
                _ocultarContrasena ? Icons.visibility : Icons.visibility_off,
                color: const Color(0xFFFFD700),
              ),
              onPressed: () =>
                  setState(() => _ocultarContrasena = !_ocultarContrasena),
            ),
            filled: true,
            fillColor: Colors.white.withValues(alpha: 0.1),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 24),

        // Mensaje de error
        if (_mensajeError != null)
          Container(
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: Colors.red.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.red),
            ),
            child: Row(
              children: [
                const Icon(Icons.error, color: Colors.red, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _mensajeError!,
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),

        // Botón Registrarse
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: _estaCargando ? null : _manejarRegistro,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFFD700),
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 5,
            ),
            child: _estaCargando
                ? const CircularProgressIndicator(color: Colors.black)
                : const Text(
                    'REGISTRARSE',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
          ),
        ),
        const SizedBox(height: 20),

        // Botón Regresar
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(
            'Regresar',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
      ],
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
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 24),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 500),
                child: _estaVerificando
                    ? _construirFormularioVerificacion()
                    : _construirFormularioRegistro(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
