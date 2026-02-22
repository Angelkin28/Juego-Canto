import 'dart:convert';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:http/http.dart' as http;

/// Servicio para procesar pagos con Stripe
class StripeService {
  // Claves de Stripe - PRODUCCIÓN
  static const String publishableKey =
      'pk_live_51SToQCItae2L8L7yqMsdBK7YqxJvclnP3dxDEGTuwRqA0WrtQD8Zdne5dXUGUSc6DJtUz4wdjSDLAM9UwfZRYvpU00W9JS2fty';
  static const String secretKey =
      'YOUR_STRIPE_SECRET_KEY';

  /// Inicializar Stripe
  static Future<void> init() async {
    Stripe.publishableKey = publishableKey;
    await Stripe.instance.applySettings();
  }

  /// Crear Payment Intent en Stripe
  Future<Map<String, dynamic>?> createPaymentIntent({
    required double amount,
    required String currency,
    required String description,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      // Convertir cantidad a centavos (Stripe usa centavos)
      final amountInCents = (amount * 100).round();

      final response = await http.post(
        Uri.parse('https://api.stripe.com/v1/payment_intents'),
        headers: {
          'Authorization': 'Bearer $secretKey',
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: {
          'amount': amountInCents.toString(),
          'currency': currency.toLowerCase(),
          'description': description,
          'payment_method_types[]': 'card',
          if (metadata != null)
            ...metadata.map(
              (key, value) => MapEntry('metadata[$key]', value.toString()),
            ),
        },
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  /// Mostrar formulario de pago de Stripe
  Future<bool> presentPaymentSheet() async {
    try {
      await Stripe.instance.presentPaymentSheet();
      return true; // Pago exitoso
    } on StripeException {
      return false; // Pago cancelado o error
    } catch (e) {
      return false; // Pago cancelado o error
    }
  }

  /// Inicializar Payment Sheet con el client secret
  Future<bool> initPaymentSheet({
    required String clientSecret,
    required String customerName,
    String? customerEmail,
  }) async {
    try {
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: clientSecret,
          merchantDisplayName: 'Squishy Dash',
          billingDetails: BillingDetails(
            name: customerName,
            email: customerEmail,
          ),
        ),
      );
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Proceso completo de pago
  Future<bool> processPayment({
    required double amount,
    required String description,
    required String customerName,
    String? customerEmail,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      // 1. Crear Payment Intent
      final paymentIntent = await createPaymentIntent(
        amount: amount,
        currency: 'mxn', // Pesos mexicanos
        description: description,
        metadata: metadata,
      );

      if (paymentIntent == null) {
        return false;
      }

      final clientSecret = paymentIntent['client_secret'] as String;

      // 2. Inicializar Payment Sheet
      final initialized = await initPaymentSheet(
        clientSecret: clientSecret,
        customerName: customerName,
        customerEmail: customerEmail,
      );

      if (!initialized) {
        return false;
      }

      // 3. Mostrar formulario de pago
      final success = await presentPaymentSheet();

      return success;
    } catch (e) {
      return false;
    }
  }
}
