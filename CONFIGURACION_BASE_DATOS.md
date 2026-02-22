# 🗄️ Configuración de Base de Datos - Supabase

## 📋 PASOS PARA RECREAR LA TABLA user_inventory

### PASO 1: Eliminar la tabla user_inventory existente

Ve a tu **Supabase SQL Editor** (https://supabase.com/dashboard/project/YOUR_PROJECT/sql) y ejecuta:

```sql
-- Eliminar tabla existente (esto borrará todos los datos)
DROP TABLE IF EXISTS public.user_inventory CASCADE;
```

⚠️ **ADVERTENCIA**: Esto eliminará todos los registros de compras existentes.

---

### PASO 2: Crear la tabla user_inventory correctamente

**SOLUCIÓN RÁPIDA** - Copia y pega todo esto en tu Supabase SQL Editor:

```sql
-- PASO 1: Eliminar tabla existente
DROP TABLE IF EXISTS public.user_inventory CASCADE;

-- PASO 2: Crear tabla con power_up_id como TEXT (compatible con tu BD actual)
CREATE TABLE public.user_inventory (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  user_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
  power_up_id TEXT REFERENCES public.power_ups(id) ON DELETE CASCADE NOT NULL,
  transaction_id TEXT NOT NULL,
  quantity INTEGER NOT NULL DEFAULT 1,
  purchased_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  expires_at TIMESTAMP WITH TIME ZONE,
  UNIQUE(user_id, power_up_id, transaction_id)
);

-- PASO 3: Crear índices
CREATE INDEX idx_user_inventory_user ON public.user_inventory(user_id);
CREATE INDEX idx_user_inventory_power_up ON public.user_inventory(power_up_id);
CREATE INDEX idx_user_inventory_transaction ON public.user_inventory(transaction_id);

-- PASO 4: Habilitar seguridad
ALTER TABLE public.user_inventory ENABLE ROW LEVEL SECURITY;

-- PASO 5: Crear políticas
CREATE POLICY "Users can view own inventory" ON public.user_inventory
  FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Users can add to own inventory" ON public.user_inventory
  FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own inventory" ON public.user_inventory
  FOR UPDATE USING (auth.uid() = user_id);
```

✅ **Ejecuta todo el bloque de arriba de una vez** y presiona RUN
```

---

### PASO 3: Verificar la estructura de la tabla

Ejecuta este query para confirmar que tiene todas las columnas:

```sql
SELECT 
  column_name, 
  data_type, 
  is_nullable,
  column_default
FROM information_schema.columns 
WHERE table_schema = 'public' 
  AND table_name = 'user_inventory'
ORDER BY ordinal_position;
```

Deberías ver estas columnas:
- ✅ id (uuid)
- ✅ user_id (uuid)
- ✅ power_up_id (uuid)
- ✅ **transaction_id (text)** ← Esta es la que faltaba
- ✅ quantity (integer)
- ✅ purchased_at (timestamp with time zone)
- ✅ expires_at (timestamp with time zone)

---

### PASO 4: Verificar que power_ups tiene datos

```sql
SELECT id, name, price, type FROM public.power_ups;
```

Si está vacía, ejecuta:

```sql
INSERT INTO public.power_ups (name, description, type, price, duration, is_available) VALUES
  ('Doble Salto', 'Salta dos veces en el aire', 'double_jump', 10.00, 300, true),
  ('Velocidad Extra', 'Corre más rápido', 'speed', 10.00, 300, true),
  ('Escudo Protector', 'Protección contra 1 golpe', 'shield', 10.00, null, true);
```

---

### PASO 5: Test de inserción

Prueba que todo funcione:

```sql
-- Test: Insertar un registro de prueba
INSERT INTO public.user_inventory (user_id, power_up_id, transaction_id, quantity)
VALUES (
  auth.uid(),
  (SELECT id FROM public.power_ups LIMIT 1),
  'test_' || gen_random_uuid()::text,
  1
) RETURNING *;

-- Ver tu inventario
SELECT 
  ui.*,
  pu.name as power_up_name,
  pu.price
FROM public.user_inventory ui
JOIN public.power_ups pu ON ui.power_up_id = pu.id
WHERE ui.user_id = auth.uid();
```

Si ves el registro, ¡funciona! 🎉

---

## 🔧 ACTUALIZAR CÓDIGO FLUTTER

Ahora restaura el código completo con transaction_id:

```dart
// En servicio_supabase.dart
Future<bool> purchasePowerUp({
  required String userId,
  required String powerUpId,
  required String transactionId,
}) async {
  try {
    final response = await client.from('user_inventory').insert({
      'user_id': userId,
      'power_up_id': powerUpId,
      'transaction_id': transactionId,
      'quantity': 1,
    }).select();

    debugPrint('✅ Compra guardada: $response');
    return response.isNotEmpty;
  } catch (e) {
    debugPrint('❌ Error al guardar compra: $e');
    rethrow;
  }
}
```

---

## ✅ VERIFICACIÓN FINAL

Después de completar los pasos:

1. ✅ La tabla `user_inventory` existe
2. ✅ Tiene la columna `transaction_id`
3. ✅ Las políticas RLS están activas
4. ✅ Puedes insertar registros de prueba
5. ✅ El código Flutter está actualizado

**¡Ya puedes hacer compras en la app!** 🎮💰
