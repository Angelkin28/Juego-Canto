# 💳 Guía de Implementación de Pagos con Stripe y Supabase

Esta guía detalla los pasos necesarios para implementar un sistema de pagos seguro utilizando **Stripe**, **Supabase Database** y **Supabase Edge Functions**, personalizada con tus credenciales actuales.

> [!IMPORTANT]
> **SEGURIDAD CRÍTICA**: He detectado que tu `Secret Key` (sk_live...) está actualmente en el código de Flutter (`lib/services/servicio_stripe.dart`). **ESTO ES PELIGROSO**.
> Esta guía te enseña cómo mover esa clave al servidor (Edge Functions) para que nadie pueda robarla y hacer reembolsos o ver datos sensibles.

---

## 1. Tus Credenciales Actuales

Ya hemos identificado las credenciales que estás usando. Asegúrate de usarlas en los lugares correctos:

### Stripe (Live Mode)
*   **Publishable Key** (Para la App Flutter):
    `YOUR_STRIPE_PUBLISHABLE_KEY`
*   **Secret Key** (Para el Servidor/Edge Functions **SOLAMENTE**):
    `YOUR_STRIPE_SECRET_KEY`

### Supabase
*   **Project URL**: `https://oxdjwuoazzjgexnlpfbc.supabase.co`
*   **Anon Key** (Para la App Flutter):
    `eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im94ZGp3dW9henpqZ2V4bmxwZmJjIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjMxNzQyODYsImV4cCI6MjA3ODc1MDI4Nn0.dXx9FXSV4dpCsKxblls7HHCN0ZzXXzy9-Kwak09BhaE`

---

## 2. Configuración de la Base de Datos (PostgreSQL)

Ejecuta el siguiente SQL en el **SQL Editor** de Supabase para crear las tablas necesarias.

```sql
-- 1. Tabla de Productos (Power-ups, Items, etc.)
CREATE TABLE IF NOT EXISTS public.products (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  name TEXT NOT NULL,
  description TEXT,
  price DECIMAL(10,2) NOT NULL, -- Precio en MXN
  metadata JSONB,
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 2. Tabla de Inventario/Compras del Usuario
CREATE TABLE IF NOT EXISTS public.user_purchases (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  product_id UUID REFERENCES public.products(id) ON DELETE SET NULL,
  transaction_id TEXT NOT NULL, -- ID de transacción de Stripe (pi_...)
  amount_paid DECIMAL(10,2) NOT NULL,
  status TEXT DEFAULT 'completed',
  purchased_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 3. Habilitar Row Level Security (RLS)
ALTER TABLE public.products ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_purchases ENABLE ROW LEVEL SECURITY;

-- 4. Políticas de Seguridad
CREATE POLICY "Public view products" ON public.products 
  FOR SELECT USING (is_active = true);

CREATE POLICY "User view own purchases" ON public.user_purchases 
  FOR SELECT USING (auth.uid() = user_id);
```

---

## 3. Implementación del Backend (Supabase Edge Functions)

### A. Configurar Variables de Entorno en Supabase
En tu dashboard de Supabase, ve a **Edge Functions > Secrets** y añade:
*   `STRIPE_SECRET_KEY`: `YOUR_STRIPE_SECRET_KEY`

### B. Código de la Función `create-payment-intent`

Crea un archivo `index.ts` para tu función.

```typescript
// supabase/functions/create-payment-intent/index.ts
import { serve } from 'https://deno.land/std@0.168.0/http/server.ts'
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'
import Stripe from 'https://esm.sh/stripe@14.0.0'

// Inicializa Stripe con tu Secret Key (desde variables de entorno)
const stripe = new Stripe(Deno.env.get('STRIPE_SECRET_KEY') || '', {
  apiVersion: '2023-10-16',
})

serve(async (req) => {
  try {
    const { productId } = await req.json()
    
    // Validar usuario
    const authHeader = req.headers.get('Authorization')!
    const supabaseClient = createClient(
      Deno.env.get('SUPABASE_URL') ?? '',
      Deno.env.get('SUPABASE_ANON_KEY') ?? '',
      { global: { headers: { Authorization: authHeader } } }
    )
    const { data: { user } } = await supabaseClient.auth.getUser()
    
    if (!user) throw new Error('No autorizado')

    // Obtener precio real del producto
    const supabaseAdmin = createClient(
      Deno.env.get('SUPABASE_URL') ?? '',
      Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? ''
    )
    
    const { data: product, error } = await supabaseAdmin
      .from('products')
      .select('*')
      .eq('id', productId)
      .single()
      
    if (error || !product) throw new Error('Producto no encontrado')

    // Crear PaymentIntent
    const paymentIntent = await stripe.paymentIntents.create({
      amount: Math.round(product.price * 100),
      currency: 'mxn',
      metadata: {
        userId: user.id,
        productId: productId,
      },
      automatic_payment_methods: { enabled: true },
    })

    return new Response(
      JSON.stringify({ clientSecret: paymentIntent.client_secret }),
      { headers: { 'Content-Type': 'application/json' } }
    )

  } catch (error) {
    return new Response(JSON.stringify({ error: error.message }), { status: 400 })
  }
})
```

---

## 4. Implementación en la App (Flutter)

### Configuración Inicial (`main.dart`)
```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Tu Publishable Key REAL
  Stripe.publishableKey = 'pk_live_51SToQCItae2L8L7yqMsdBK7YqxJvclnP3dxDEGTuwRqA0WrtQD8Zdne5dXUGUSc6DJtUz4wdjSDLAM9UwfZRYvpU00W9JS2fty';
  
  // Tu Configuración de Supabase REAL
  await Supabase.initialize(
    url: 'https://oxdjwuoazzjgexnlpfbc.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im94ZGp3dW9henpqZ2V4bmxwZmJjIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjMxNzQyODYsImV4cCI6MjA3ODc1MDI4Nn0.dXx9FXSV4dpCsKxblls7HHCN0ZzXXzy9-Kwak09BhaE',
  );
  
  runApp(MyApp());
}
```

### Servicio de Pagos (`payment_service.dart`)

```dart
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/material.dart';

class PaymentService {
  final SupabaseClient supabase = Supabase.instance.client;

  Future<void> buyProduct(String productId) async {
    try {
      // 1. Llamar a la Edge Function (NO usar la Secret Key aquí)
      final response = await supabase.functions.invoke(
        'create-payment-intent',
        body: {'productId': productId},
      );
      
      final clientSecret = response.data['clientSecret'];

      // 2. Inicializar la hoja de pagos
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: clientSecret,
          merchantDisplayName: 'Squishy Dash',
          appearance: PaymentSheetAppearance(
            colors: PaymentSheetAppearanceColors(
              primary: Colors.blue,
            ),
          ),
        ),
      );

      // 3. Mostrar la hoja de pagos
      await Stripe.instance.presentPaymentSheet();

      print('✅ Pago completado exitosamente');

    } on StripeException catch (e) {
      print('❌ Error de Stripe: ${e.error.localizedMessage}');
    } catch (e) {
      print('❌ Error general: $e');
    }
  }
}
```

---

## 5. Resumen de Seguridad

1.  **Secret Key**: `sk_live_...` -> **SOLO** en Supabase Edge Functions (Secrets).
2.  **Publishable Key**: `pk_live_...` -> En Flutter (`main.dart`).
3.  **Precios**: Nunca los envíes desde la app. La Edge Function debe buscarlos en la base de datos usando el ID del producto.
