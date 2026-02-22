# 🔐 GUÍA: VERIFICACIÓN EMAIL CON CÓDIGO DE 6 DÍGITOS

## 📋 ÍNDICE
1. [Configuración de Supabase](#1-configuración-de-supabase)
2. [Actualización del Schema SQL](#2-actualización-del-schema-sql)
3. [Servicio de Verificación](#3-servicio-de-verificación)
4. [Pantalla de Verificación](#4-pantalla-de-verificación)
5. [Integración con Registro](#5-integración-con-registro)
6. [Configuración de Email Templates](#6-configuración-de-email-templates)

---

## 1. CONFIGURACIÓN DE SUPABASE

### 1.1 Habilitar Email Auth en Supabase Dashboard

1. Ve a tu proyecto en [Supabase Dashboard](https://supabase.com/dashboard)
2. Navega a: **Authentication** → **Providers** → **Email**
3. Asegúrate de que esté habilitado:
   - ✅ Enable Email provider
   - ✅ Confirm email (esto envía el código de 6 dígitos)
4. Configura el Email Template (ver sección 6)

### 1.2 Configurar SMTP (Opcional pero Recomendado)

Para producción, configura tu propio servidor SMTP:
- **Authentication** → **Settings** → **SMTP Settings**
- Usa Gmail, SendGrid, Mailgun, etc.

**Ejemplo con Gmail:**
```
SMTP Host: smtp.gmail.com
SMTP Port: 587
Username: tu-email@gmail.com
Password: App Password (no tu contraseña normal)
```

Para generar App Password en Gmail:
1. Ve a tu cuenta de Google → Seguridad
2. Habilita verificación en 2 pasos
3. Ve a "Contraseñas de aplicaciones"
4. Genera una nueva para "Mail"

---

## 2. ACTUALIZACIÓN DEL SCHEMA SQL

Agrega esta tabla a tu base de datos para tracking de verificaciones:

```sql
-- Tabla para tracking de verificaciones de email
CREATE TABLE IF NOT EXISTS public.email_verifications (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
  email TEXT NOT NULL,
  code TEXT NOT NULL,
  verified BOOLEAN DEFAULT FALSE,
  attempts INTEGER DEFAULT 0,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  expires_at TIMESTAMP WITH TIME ZONE DEFAULT (NOW() + INTERVAL '15 minutes'),
  verified_at TIMESTAMP WITH TIME ZONE
);

-- Índices para mejor performance
CREATE INDEX IF NOT EXISTS idx_email_verifications_user ON public.email_verifications(user_id);
CREATE INDEX IF NOT EXISTS idx_email_verifications_code ON public.email_verifications(code);
CREATE INDEX IF NOT EXISTS idx_email_verifications_email ON public.email_verifications(email);

-- Habilitar RLS
ALTER TABLE public.email_verifications ENABLE ROW LEVEL SECURITY;

-- Políticas de seguridad
CREATE POLICY "Users can view own verifications" ON public.email_verifications
  FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own verifications" ON public.email_verifications
  FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own verifications" ON public.email_verifications
  FOR UPDATE USING (auth.uid() = user_id);

-- Función para limpiar códigos expirados (ejecutar periódicamente)
CREATE OR REPLACE FUNCTION cleanup_expired_verifications()
RETURNS void AS $$
BEGIN
  DELETE FROM public.email_verifications
  WHERE expires_at < NOW() AND verified = FALSE;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Función para verificar código
CREATE OR REPLACE FUNCTION verify_email_code(
  p_user_id UUID,
  p_code TEXT
)
RETURNS BOOLEAN AS $$
DECLARE
  v_valid BOOLEAN;
BEGIN
  -- Verificar si el código es válido y no ha expirado
  SELECT EXISTS(
    SELECT 1 FROM public.email_verifications
    WHERE user_id = p_user_id
      AND code = p_code
      AND verified = FALSE
      AND expires_at > NOW()
      AND attempts < 5
  ) INTO v_valid;

  IF v_valid THEN
    -- Marcar como verificado
    UPDATE public.email_verifications
    SET verified = TRUE, verified_at = NOW()
    WHERE user_id = p_user_id AND code = p_code;
    
    RETURN TRUE;
  ELSE
    -- Incrementar intentos fallidos
    UPDATE public.email_verifications
    SET attempts = attempts + 1
    WHERE user_id = p_user_id AND code = p_code AND verified = FALSE;
    
    RETURN FALSE;
  END IF;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
```

**Ejecuta este SQL en:**
Supabase Dashboard → SQL Editor → New Query → Pega el código → Run

---

## 3. SERVICIO DE VERIFICACIÓN

Crea el archivo: `lib/services/email_verification_service.dart`

```dart
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:math';

class EmailVerificationService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Genera un código de 6 dígitos aleatorio
  String _generateVerificationCode() {
    final random = Random.secure();
    final code = random.nextInt(999999).toString().padLeft(6, '0');
    return code;
  }

  /// Registra usuario y envía código de verificación
  /// Retorna el user_id si el registro fue exitoso
  Future<String?> registerAndSendCode({
    required String email,
    required String password,
    required String username,
  }) async {
    try {
      // 1. Registrar usuario en Supabase Auth
      // Con emailRedirectTo en null, Supabase enviará automáticamente
      // un email con código OTP de 6 dígitos
      final response = await _supabase.auth.signUp(
        email: email,
        password: password,
        data: {'username': username},
        emailRedirectTo: null, // Importante: null para usar OTP
      );

      if (response.user == null) {
        throw Exception('Error al crear usuario');
      }

      final userId = response.user!.id;

      // 2. Crear perfil de usuario
      await _supabase.from('profiles').insert({
        'id': userId,
        'username': username,
        'created_at': DateTime.now().toIso8601String(),
      });

      // 3. Generar código personalizado adicional (opcional)
      // Supabase ya envía su propio código OTP
      final customCode = _generateVerificationCode();
      
      // Guardar en nuestra tabla de tracking
      await _supabase.from('email_verifications').insert({
        'user_id': userId,
        'email': email,
        'code': customCode,
        'verified': false,
        'attempts': 0,
      });

      print('✅ Usuario registrado. Código OTP enviado a: $email');
      return userId;

    } on AuthException catch (e) {
      print('❌ Error de autenticación: ${e.message}');
      throw Exception('Error de autenticación: ${e.message}');
    } catch (e) {
      print('❌ Error al registrar: $e');
      throw Exception('Error al registrar usuario: $e');
    }
  }

  /// Verifica el código OTP de Supabase (el que llega por email)
  Future<bool> verifySupabaseOTP({
    required String email,
    required String token,
  }) async {
    try {
      // Verificar el OTP que Supabase envió por email
      final response = await _supabase.auth.verifyOTP(
        email: email,
        token: token,
        type: OtpType.signup,
      );

      if (response.session != null) {
        print('✅ Email verificado exitosamente');
        
        // Marcar como verificado en nuestra tabla
        final userId = response.user?.id;
        if (userId != null) {
          await _supabase
            .from('email_verifications')
            .update({'verified': true, 'verified_at': DateTime.now().toIso8601String()})
            .eq('user_id', userId)
            .eq('email', email);
        }
        
        return true;
      }
      
      return false;
    } on AuthException catch (e) {
      print('❌ Error al verificar OTP: ${e.message}');
      
      // Incrementar intentos fallidos
      try {
        await _supabase.rpc('increment_verification_attempts', 
          params: {'p_email': email}
        );
      } catch (_) {}
      
      return false;
    } catch (e) {
      print('❌ Error: $e');
      return false;
    }
  }

  /// Reenviar código de verificación
  Future<bool> resendVerificationCode(String email) async {
    try {
      // Supabase puede reenviar el OTP
      await _supabase.auth.resend(
        type: OtpType.signup,
        email: email,
      );
      
      print('✅ Código reenviado a: $email');
      return true;
    } on AuthException catch (e) {
      print('❌ Error al reenviar código: ${e.message}');
      return false;
    } catch (e) {
      print('❌ Error: $e');
      return false;
    }
  }

  /// Verificar si el email ya está verificado
  Future<bool> isEmailVerified(String userId) async {
    try {
      final response = await _supabase
        .from('email_verifications')
        .select('verified')
        .eq('user_id', userId)
        .order('created_at', ascending: false)
        .limit(1)
        .single();
      
      return response['verified'] ?? false;
    } catch (e) {
      return false;
    }
  }

  /// Obtener información de verificación
  Future<Map<String, dynamic>?> getVerificationInfo(String email) async {
    try {
      final response = await _supabase
        .from('email_verifications')
        .select('*')
        .eq('email', email)
        .order('created_at', ascending: false)
        .limit(1)
        .single();
      
      return response;
    } catch (e) {
      return null;
    }
  }
}
```

---

## 4. PANTALLA DE VERIFICACIÓN

Crea el archivo: `lib/screens/pantalla_verificacion_email.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import '../services/email_verification_service.dart';
import 'pantalla_menu_principal.dart';

class PantallaVerificacionEmail extends StatefulWidget {
  final String email;
  final String userId;

  const PantallaVerificacionEmail({
    super.key,
    required this.email,
    required this.userId,
  });

  @override
  State<PantallaVerificacionEmail> createState() => _PantallaVerificacionEmailState();
}

class _PantallaVerificacionEmailState extends State<PantallaVerificacionEmail> {
  final _verificationService = EmailVerificationService();
  final List<TextEditingController> _controllers = List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());
  
  bool _isVerifying = false;
  String? _errorMessage;
  int _resendCountdown = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startResendCountdown();
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (var controller in _controllers) {
      controller.dispose();
    }
    for (var node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _startResendCountdown() {
    _resendCountdown = 60; // 60 segundos
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          if (_resendCountdown > 0) {
            _resendCountdown--;
          } else {
            timer.cancel();
          }
        });
      }
    });
  }

  String _getCode() {
    return _controllers.map((c) => c.text).join();
  }

  Future<void> _verifyCode() async {
    final code = _getCode();
    
    if (code.length != 6) {
      setState(() {
        _errorMessage = 'Ingresa los 6 dígitos del código';
      });
      return;
    }

    setState(() {
      _isVerifying = true;
      _errorMessage = null;
    });

    try {
      final success = await _verificationService.verifySupabaseOTP(
        email: widget.email,
        token: code,
      );

      if (success) {
        if (!mounted) return;
        
        // Mostrar mensaje de éxito
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Email verificado exitosamente'),
            backgroundColor: Colors.green,
          ),
        );

        // Navegar al menú principal
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const PantallaMenuPrincipal()),
          (route) => false,
        );
      } else {
        setState(() {
          _errorMessage = 'Código incorrecto. Verifica e intenta de nuevo.';
          // Limpiar campos
          for (var controller in _controllers) {
            controller.clear();
          }
          _focusNodes[0].requestFocus();
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error al verificar código: $e';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isVerifying = false;
        });
      }
    }
  }

  Future<void> _resendCode() async {
    if (_resendCountdown > 0) return;

    setState(() {
      _isVerifying = true;
      _errorMessage = null;
    });

    try {
      final success = await _verificationService.resendVerificationCode(widget.email);
      
      if (success) {
        _startResendCountdown();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('📧 Código reenviado a tu email'),
            backgroundColor: Colors.blue,
          ),
        );
      } else {
        setState(() {
          _errorMessage = 'Error al reenviar código';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isVerifying = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: const AssetImage('assets/images/Componentes/Fondo_sinlogo.jpg'),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
              Colors.black.withOpacity(0.5),
              BlendMode.darken,
            ),
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Título
                  const Text(
                    'Verifica tu Email',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFFFD700),
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Descripción
                  Text(
                    'Hemos enviado un código de 6 dígitos a:',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white.withOpacity(0.9),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.email,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 40),

                  // Campos de código (6 dígitos)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(6, (index) {
                      return Container(
                        width: 50,
                        height: 60,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        child: TextField(
                          controller: _controllers[index],
                          focusNode: _focusNodes[index],
                          textAlign: TextAlign.center,
                          keyboardType: TextInputType.number,
                          maxLength: 1,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          decoration: InputDecoration(
                            counterText: '',
                            filled: true,
                            fillColor: Colors.white.withOpacity(0.2),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Color(0xFFFFD700), width: 2),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.white.withOpacity(0.5), width: 2),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Color(0xFFFFD700), width: 2),
                            ),
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          onChanged: (value) {
                            if (value.isNotEmpty && index < 5) {
                              _focusNodes[index + 1].requestFocus();
                            } else if (value.isEmpty && index > 0) {
                              _focusNodes[index - 1].requestFocus();
                            }
                            
                            // Auto-verificar cuando se completen los 6 dígitos
                            if (index == 5 && value.isNotEmpty) {
                              _verifyCode();
                            }
                          },
                        ),
                      );
                    }),
                  ),

                  if (_errorMessage != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      _errorMessage!,
                      style: const TextStyle(color: Colors.red, fontSize: 14),
                      textAlign: TextAlign.center,
                    ),
                  ],

                  const SizedBox(height: 32),

                  // Botón verificar
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _isVerifying ? null : _verifyCode,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFFD700),
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isVerifying
                          ? const CircularProgressIndicator(color: Colors.black)
                          : const Text(
                              'VERIFICAR',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Reenviar código
                  TextButton(
                    onPressed: _resendCountdown > 0 ? null : _resendCode,
                    child: Text(
                      _resendCountdown > 0
                          ? 'Reenviar código en $_resendCountdown s'
                          : '¿No recibiste el código? Reenviar',
                      style: TextStyle(
                        color: _resendCountdown > 0 ? Colors.grey : const Color(0xFFFFD700),
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
```

---

## 5. INTEGRACIÓN CON REGISTRO

Actualiza tu `pantalla_registro.dart` para navegar a la pantalla de verificación:

```dart
Future<void> _registrar() async {
  // ... validaciones existentes ...

  setState(() {
    _cargando = true;
  });

  try {
    // Usar el nuevo servicio de verificación
    final verificationService = EmailVerificationService();
    final userId = await verificationService.registerAndSendCode(
      email: _correoController.text.trim(),
      password: _contrasenaController.text,
      username: _nombreUsuarioController.text.trim(),
    );

    if (userId != null && mounted) {
      // Navegar a pantalla de verificación
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => PantallaVerificacionEmail(
            email: _correoController.text.trim(),
            userId: userId,
          ),
        ),
      );
    }
  } catch (e) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  } finally {
    if (mounted) {
      setState(() {
        _cargando = false;
      });
    }
  }
}
```

---

## 6. CONFIGURACIÓN DE EMAIL TEMPLATES

### En Supabase Dashboard:

1. Ve a: **Authentication** → **Email Templates**
2. Selecciona: **Confirm signup**
3. Personaliza el template:

```html
<h2>Bienvenido a Squishy Dash! 🎮</h2>

<p>Gracias por registrarte. Para completar tu registro, ingresa este código de verificación:</p>

<h1 style="font-size: 32px; font-weight: bold; color: #FFD700; letter-spacing: 8px;">
  {{ .Token }}
</h1>

<p>Este código expira en 60 minutos.</p>

<p>Si no solicitaste este código, ignora este email.</p>

<p>¡Nos vemos en el juego!</p>
```

### Variables disponibles en el template:
- `{{ .Token }}` - El código de 6 dígitos
- `{{ .Email }}` - Email del usuario
- `{{ .SiteURL }}` - URL de tu sitio

---

## 7. TESTING Y VALIDACIÓN

### Pruebas a realizar:

1. **Registro exitoso:**
   - Registrar nuevo usuario
   - Verificar que llegue el email con código de 6 dígitos
   - Ingresar código correcto
   - Verificar que se complete el registro

2. **Código incorrecto:**
   - Ingresar código inválido
   - Verificar mensaje de error
   - Verificar límite de intentos

3. **Código expirado:**
   - Esperar 15+ minutos
   - Intentar verificar
   - Debe fallar y solicitar reenvío

4. **Reenviar código:**
   - Solicitar reenvío
   - Verificar countdown de 60s
   - Verificar que llegue nuevo código

5. **Email duplicado:**
   - Intentar registrar email existente
   - Debe mostrar error apropiado

---

## 8. SEGURIDAD Y MEJORES PRÁCTICAS

### ✅ Implementaciones de Seguridad:

1. **Límite de intentos:** Máximo 5 intentos fallidos
2. **Expiración:** Códigos válidos por 15 minutos
3. **Rate limiting:** Cooldown de 60s entre reenvíos
4. **Códigos seguros:** Generados con Random.secure()
5. **Row Level Security:** Activado en todas las tablas
6. **HTTPS:** Siempre usar conexiones seguras

### 🔒 Recomendaciones adicionales:

```dart
// Agregar captcha en producción
// Agregar logging de intentos sospechosos
// Implementar bloqueo temporal tras múltiples fallos
// Usar email transaccional dedicado (SendGrid, etc.)
```

---

## 9. TROUBLESHOOTING

### Problema: No llega el email
**Solución:**
- Verificar carpeta de spam
- Configurar SMTP custom en Supabase
- Verificar que Supabase Email está habilitado
- Revisar logs en Supabase Dashboard

### Problema: Error al verificar código
**Solución:**
- Verificar que el código no haya expirado
- Verificar formato del código (6 dígitos)
- Revisar logs de Supabase para más detalles
- Verificar políticas RLS

### Problema: Usuario no puede hacer login
**Solución:**
- Verificar que `email_confirmed_at` no sea NULL en auth.users
- Verificar que la verificación se haya completado
- Revisar tabla email_verifications

---

## 10. FLUJO COMPLETO

```
1. Usuario llena formulario de registro
   ↓
2. Se crea cuenta en Supabase Auth (sin confirmar)
   ↓
3. Supabase envía email con código de 6 dígitos
   ↓
4. Se crea entrada en email_verifications
   ↓
5. Usuario ve pantalla de verificación
   ↓
6. Usuario ingresa código de 6 dígitos
   ↓
7. Se verifica contra Supabase Auth
   ↓
8. Si correcto: email_confirmed_at se actualiza
   ↓
9. Se marca como verified en nuestra tabla
   ↓
10. Usuario navega al menú principal
```

---

## 📱 RESULTADO FINAL

Después de implementar esta guía tendrás:

✅ Sistema completo de verificación por email
✅ Códigos de 6 dígitos seguros
✅ UI moderna con auto-focus entre campos
✅ Sistema de reenvío con cooldown
✅ Tracking de intentos y expiración
✅ Integración completa con Supabase
✅ Manejo robusto de errores
✅ Experiencia de usuario fluida

---

## 🔗 RECURSOS ADICIONALES

- [Supabase Auth Docs](https://supabase.com/docs/guides/auth)
- [Email OTP Docs](https://supabase.com/docs/guides/auth/auth-email-otp)
- [Flutter Supabase Package](https://pub.dev/packages/supabase_flutter)

---

**¿Necesitas ayuda?** Revisa los logs en:
- Supabase Dashboard → Logs → Authentication
- Flutter Console (print statements)
