import 'package:flutter/material.dart';
import '../services/service_supabase.dart';
import 'screen_main_menu.dart';

class ScreenRegister extends StatefulWidget {
  const ScreenRegister({super.key});
  @override
  State<ScreenRegister> createState() => _EstadoScreenRegister();
}

class _EstadoScreenRegister extends State<ScreenRegister> {
  final _supabase = SupabaseService();
  final _controladorEmail = TextEditingController();
  final _controladorContrasena = TextEditingController();
  final _controladorNombreUsuario = TextEditingController();

  bool _estaCargando = false;
  bool _ocultarContrasena = true;
  String? _mensajeError;

  @override
  void dispose() {
    _controladorEmail.dispose();
    _controladorContrasena.dispose();
    _controladorNombreUsuario.dispose();
    super.dispose();
  }

  Future<void> _manejarRegistro() async {
    final email = _controladorEmail.text.trim();
    final password = _controladorContrasena.text;
    final username = _controladorNombreUsuario.text.trim();

    if (email.isEmpty || password.isEmpty || username.isEmpty) {
      setState(() => _mensajeError = 'Por favor llena todos los campos');
      return;
    }
    if (password.length < 6) {
      setState(
        () => _mensajeError = 'La contrasena debe tener al menos 6 caracteres',
      );
      return;
    }

    setState(() {
      _estaCargando = true;
      _mensajeError = null;
    });

    try {
      final respuesta = await _supabase.signUp(
        email: email,
        password: password,
        username: username,
      );

      if (respuesta.user != null && mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const ScreenMainMenu()),
          (route) => false,
        );
      } else if (mounted) {
        setState(
          () => _mensajeError = 'No se pudo crear la cuenta. Intenta de nuevo.',
        );
      }
    } catch (e) {
      final msg = e.toString();
      if (msg.contains('already registered') ||
          msg.contains('already been registered')) {
        setState(
          () =>
              _mensajeError = 'Este correo ya esta registrado. Inicia sesion.',
        );
      } else if (msg.contains('invalid')) {
        setState(
          () => _mensajeError = 'Correo invalido o contrasena muy corta.',
        );
      } else {
        setState(() => _mensajeError = 'Error de registro. Intenta de nuevo.');
      }
    } finally {
      if (mounted) setState(() => _estaCargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/Componentes/Fondo_sinlogo.jpg',
            fit: BoxFit.cover,
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  const Color(0xFF1A0F2E).withValues(alpha: 0.82),
                  const Color(0xFF2D1B4E).withValues(alpha: 0.93),
                ],
              ),
            ),
          ),
          SafeArea(
            child: Row(
              children: [
                // Izquierda: branding
                Expanded(
                  flex: 5,
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 36),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'SQUISHY\nDASH',
                            style: TextStyle(
                              fontSize: 58,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFFFFD700),
                              letterSpacing: 3,
                              height: 1.1,
                              shadows: [
                                Shadow(
                                  color: Colors.black54,
                                  blurRadius: 10,
                                  offset: Offset(3, 3),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          Container(
                            width: 100,
                            height: 3,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFD700),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'Crea tu cuenta gratis\ny comienza tu aventura\ncon Squishy.',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.65),
                              fontSize: 14,
                              height: 1.6,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Derecha: formulario
                Expanded(
                  flex: 5,
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 28,
                        vertical: 24,
                      ),
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 420),
                        padding: const EdgeInsets.all(28),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: const Color(
                              0xFFFFD700,
                            ).withValues(alpha: 0.35),
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(
                                0xFFFFD700,
                              ).withValues(alpha: 0.08),
                              blurRadius: 30,
                              spreadRadius: 3,
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text(
                              'CREAR CUENTA',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFFFFD700),
                                letterSpacing: 2,
                              ),
                            ),
                            const SizedBox(height: 22),
                            _buildField(
                              controller: _controladorNombreUsuario,
                              hint: 'Nombre de Usuario',
                              icon: Icons.person_rounded,
                            ),
                            const SizedBox(height: 12),
                            _buildField(
                              controller: _controladorEmail,
                              hint: 'Email',
                              icon: Icons.email_rounded,
                              keyboardType: TextInputType.emailAddress,
                            ),
                            const SizedBox(height: 12),
                            _buildField(
                              controller: _controladorContrasena,
                              hint: 'Contrasena (min. 6 caracteres)',
                              icon: Icons.lock_rounded,
                              obscure: _ocultarContrasena,
                              toggleObscure: () => setState(
                                () => _ocultarContrasena = !_ocultarContrasena,
                              ),
                            ),
                            const SizedBox(height: 20),
                            if (_mensajeError != null)
                              _buildError(_mensajeError!),
                            _buildPrimaryButton(
                              label: 'REGISTRARSE',
                              loading: _estaCargando,
                              onTap: _manejarRegistro,
                            ),
                            const SizedBox(height: 12),
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: Text(
                                'Ya tienes cuenta — Inicia sesion',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.55),
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    bool obscure = false,
    VoidCallback? toggleObscure,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscure,
      style: const TextStyle(color: Colors.white, fontSize: 15),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.4)),
        prefixIcon: Icon(icon, color: const Color(0xFFFFD700), size: 20),
        suffixIcon: toggleObscure != null
            ? IconButton(
                icon: Icon(
                  obscure
                      ? Icons.visibility_rounded
                      : Icons.visibility_off_rounded,
                  color: const Color(0xFFFFD700),
                  size: 20,
                ),
                onPressed: toggleObscure,
              )
            : null,
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.07),
        contentPadding: const EdgeInsets.symmetric(
          vertical: 16,
          horizontal: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: const Color(0xFFFFD700).withValues(alpha: 0.3),
            width: 1.5,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: const Color(0xFFFFD700).withValues(alpha: 0.3),
            width: 1.5,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFFFD700), width: 2),
        ),
      ),
    );
  }

  Widget _buildError(String msg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.red.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.red.withValues(alpha: 0.6)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_rounded, color: Colors.redAccent, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              msg,
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrimaryButton({
    required String label,
    required bool loading,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: loading ? null : onTap,
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFFD700), Color(0xFFFFA000)],
          ),
          borderRadius: BorderRadius.circular(13),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFFD700).withValues(alpha: 0.35),
              blurRadius: 12,
            ),
          ],
        ),
        child: Center(
          child: loading
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    color: Colors.black,
                    strokeWidth: 2.5,
                  ),
                )
              : Text(
                  label,
                  style: const TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.w900,
                    fontSize: 15,
                    letterSpacing: 1.5,
                  ),
                ),
        ),
      ),
    );
  }
}
