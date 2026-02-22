import 'dart:convert';
import 'package:http/http.dart' as http;

/// Servicio para integración con Mercado Pago
/// IMPORTANTE: Necesitas tu Access Token de Mercado Pago
/// Obtén tu token en: https://www.mercadopago.com.mx/developers/panel/credentials
class MercadoPagoService {
  // Token de Mercado Pago - ACTUALIZADO
  static const String accessToken =
      'APP_USR-4399476337030330-111421-0db47e0446403f52cea4cd5c3152fc29-1172607073';

  // Public Key (para futuras integraciones de checkout)
  static const String publicKey =
      'APP_USR-4e7c8841-9ec9-4489-aa43-7c8c55a5c092';

  static const String baseUrl = 'https://api.mercadopago.com';

  /// Crear preferencia de pago
  Future<Map<String, dynamic>?> createPreference({
    required String title,
    required double price,
    required int quantity,
    required String userId,
    required String powerUpId,
    String? userEmail,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/checkout/preferences'),
        headers: {
          'Authorization': 'Bearer $accessToken',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'items': [
            {
              'title': title,
              'quantity': quantity,
              'unit_price': price,
              'currency_id': 'MXN',
            },
          ],
          'payer': {'email': userEmail ?? 'comprador@email.com'},
          'back_urls': {
            'success': 'https://www.mercadopago.com.ar',
            'failure': 'https://www.mercadopago.com.ar',
            'pending': 'https://www.mercadopago.com.ar',
          },
          'auto_return': 'all',
          'external_reference': '$userId|$powerUpId', // Para trackear la compra
          // 'notification_url': 'https://tuapp.com/api/notifications', // Webhook deshabilitado temporalmente
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        print(
          '❌ Error Mercado Pago [${response.statusCode}]: ${response.body}',
        );
        return null;
      }
    } catch (e) {
      print('❌ Error creando preferencia: $e');
      return null;
    }
  }

  /// Obtener información de un pago
  Future<Map<String, dynamic>?> getPaymentInfo(String paymentId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/v1/payments/$paymentId'),
        headers: {'Authorization': 'Bearer $accessToken'},
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print('Error getting payment: $e');
      return null;
    }
  }

  /// Verificar estado de pago
  Future<String?> getPaymentStatus(String paymentId) async {
    final paymentInfo = await getPaymentInfo(paymentId);
    return paymentInfo?['status'];
  }
}
