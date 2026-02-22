# ⚠️ PROBLEMAS DE SEGURIDAD CRÍTICOS - ACCIÓN INMEDIATA REQUERIDA

## 🚨 PROBLEMA PRINCIPAL: SECRET KEY EXPUESTA

Tu clave secreta de Stripe (`sk_live_...`) está visible en el código del cliente. Esto es **EXTREMADAMENTE PELIGROSO** porque:

1. Cualquier persona puede descompilar tu app y obtener la clave
2. Pueden hacer cargos fraudulentos ilimitados a tu cuenta
3. Pueden reembolsar transacciones legítimas
4. Tienen acceso completo a tu dashboard de Stripe
5. Pueden ver información sensible de tus clientes

## 📋 ACCIONES INMEDIATAS

### PASO 1: ROTAR TUS CLAVES DE STRIPE (AHORA)
1. Ve a https://dashboard.stripe.com/apikeys
2. Elimina/revoca la clave secreta actual
3. Genera una nueva clave secreta
4. NUNCA la pongas en el código del cliente

### PASO 2: IMPLEMENTAR BACKEND SEGURO

Necesitas crear un backend (Supabase Edge Functions o similar) que:

```typescript
// supabase/functions/create-payment-intent/index.ts
import { serve } from 'https://deno.land/std@0.168.0/http/server.ts'
import Stripe from 'https://esm.sh/stripe@14.0.0'

const stripe = new Stripe(Deno.env.get('STRIPE_SECRET_KEY') || '', {
  apiVersion: '2023-10-16',
})

serve(async (req) => {
  try {
    const { amount, powerUpId, userId } = await req.json()
    
    // VALIDAR que el usuario está autenticado
    const authHeader = req.headers.get('Authorization')!
    const token = authHeader.replace('Bearer ', '')
    const { data: { user }, error } = await supabaseClient.auth.getUser(token)
    
    if (error || !user) {
      return new Response(JSON.stringify({ error: 'No autorizado' }), { 
        status: 401 
      })
    }
    
    // VALIDAR que el power-up existe y el precio es correcto
    const { data: powerUp } = await supabaseClient
      .from('power_ups')
      .select('*')
      .eq('id', powerUpId)
      .single()
    
    if (!powerUp || powerUp.price !== amount) {
      return new Response(JSON.stringify({ error: 'Precio inválido' }), { 
        status: 400 
      })
    }
    
    // Crear Payment Intent
    const paymentIntent = await stripe.paymentIntents.create({
      amount: Math.round(amount * 100),
      currency: 'mxn',
      metadata: {
        userId: user.id,
        powerUpId: powerUpId,
      },
    })
    
    return new Response(JSON.stringify({ 
      clientSecret: paymentIntent.client_secret 
    }), {
      headers: { 'Content-Type': 'application/json' },
    })
  } catch (error) {
    return new Response(JSON.stringify({ error: error.message }), {
      status: 500,
    })
  }
})
```

### PASO 3: IMPLEMENTAR WEBHOOK DE STRIPE

```typescript
// supabase/functions/stripe-webhook/index.ts
import { serve } from 'https://deno.land/std@0.168.0/http/server.ts'
import Stripe from 'https://esm.sh/stripe@14.0.0'

const stripe = new Stripe(Deno.env.get('STRIPE_SECRET_KEY') || '', {
  apiVersion: '2023-10-16',
})

const webhookSecret = Deno.env.get('STRIPE_WEBHOOK_SECRET')!

serve(async (req) => {
  const signature = req.headers.get('stripe-signature')!
  const body = await req.text()
  
  try {
    const event = stripe.webhooks.constructEvent(body, signature, webhookSecret)
    
    if (event.type === 'payment_intent.succeeded') {
      const paymentIntent = event.data.object
      
      // AQUÍ es donde realmente das el power-up
      const { userId, powerUpId } = paymentIntent.metadata
      
      await supabaseClient.from('user_inventory').insert({
        user_id: userId,
        power_up_id: powerUpId,
        transaction_id: paymentIntent.id,
        quantity: 1,
      })
    }
    
    return new Response(JSON.stringify({ received: true }), { status: 200 })
  } catch (error) {
    return new Response(JSON.stringify({ error: error.message }), { 
      status: 400 
    })
  }
})
```

### PASO 4: ACTUALIZAR EL CLIENTE FLUTTER

```dart
// Eliminar completamente la Secret Key del cliente
class StripeService {
  static const String publishableKey = 'pk_live_...'; // Solo la pública
  // ❌ NO MÁS SECRET KEY AQUÍ
  
  Future<String?> createPaymentIntent({
    required double amount,
    required String powerUpId,
  }) async {
    // Llamar a tu Edge Function
    final response = await supabase.functions.invoke(
      'create-payment-intent',
      body: {
        'amount': amount,
        'powerUpId': powerUpId,
      },
    );
    
    return response.data['clientSecret'];
  }
  
  Future<bool> processPayment({
    required double amount,
    required String powerUpId,
  }) async {
    // 1. Obtener client secret desde el servidor
    final clientSecret = await createPaymentIntent(
      amount: amount,
      powerUpId: powerUpId,
    );
    
    if (clientSecret == null) return false;
    
    // 2. Inicializar y mostrar Payment Sheet
    await Stripe.instance.initPaymentSheet(
      paymentSheetParameters: SetupPaymentSheetParameters(
        paymentIntentClientSecret: clientSecret,
        merchantDisplayName: 'Squishy Dash',
      ),
    );
    
    await Stripe.instance.presentPaymentSheet();
    
    // 3. NO dar el power-up aquí
    // El webhook lo hará cuando el pago sea confirmado
    return true;
  }
}
```

## 🔒 CHECKLIST DE SEGURIDAD

- [ ] Secret Key rotada y eliminada del código
- [ ] Edge Function creada para crear Payment Intents
- [ ] Webhook configurado para confirmar pagos
- [ ] Validación de precios en servidor
- [ ] Validación de autenticación en servidor
- [ ] Sistema de idempotencia (evitar duplicados)
- [ ] Logs de todas las transacciones
- [ ] Manejo de errores y reembolsos

## ⏰ TEMPORALIDAD

**ACCIÓN INMEDIATA**: Si ya tienes usuarios reales pagando, debes:
1. Rotar las claves YA
2. Deshabilitar pagos temporalmente
3. Implementar el backend seguro
4. Reactivar pagos solo cuando esté seguro

## 📞 RECURSOS

- Documentación Stripe: https://stripe.com/docs/security/guide
- Supabase Edge Functions: https://supabase.com/docs/guides/functions
- Best Practices: https://stripe.com/docs/security/best-practices

---

**NOTA**: No uses la aplicación para pagos reales hasta que esto esté corregido. El riesgo financiero es MUY alto.
