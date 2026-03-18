-- ============================================================
-- SQUISHY DASH - Esquema completo de base de datos Supabase
-- ============================================================
-- PASO OBLIGATORIO ANTES DE EJECUTAR:
--   Supabase Dashboard → Authentication → Settings
--   → desactiva "Enable email confirmations"
-- ============================================================

-- Extensiones necesarias
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ============================================================
-- TABLA: profiles
-- Se crea automaticamente al registrarse via trigger
-- ============================================================
CREATE TABLE IF NOT EXISTS public.profiles (
  id            UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  username      TEXT UNIQUE NOT NULL,
  avatar_url    TEXT,
  coins         INTEGER NOT NULL DEFAULT 0,
  created_at    TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at    TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Perfil visible para todos los usuarios autenticados"
  ON public.profiles FOR SELECT
  USING (auth.role() = 'authenticated');

CREATE POLICY "Usuario solo puede actualizar su propio perfil"
  ON public.profiles FOR UPDATE
  USING (auth.uid() = id);

-- ============================================================
-- TABLA: leaderboard
-- Una fila por (usuario, nivel) con la mejor puntuacion
-- ============================================================
CREATE TABLE IF NOT EXISTS public.leaderboard (
  id            UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  user_id       UUID REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
  level_id      INTEGER NOT NULL,
  score         INTEGER NOT NULL DEFAULT 0,
  time_seconds  REAL    NOT NULL DEFAULT 0,
  deaths        INTEGER NOT NULL DEFAULT 0,
  collectibles  INTEGER NOT NULL DEFAULT 0,
  submitted_at  TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  UNIQUE(user_id, level_id)
);

ALTER TABLE public.leaderboard ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Leaderboard visible para todos los autenticados"
  ON public.leaderboard FOR SELECT
  USING (auth.role() = 'authenticated');

CREATE POLICY "Usuario puede insertar su propia puntuacion"
  ON public.leaderboard FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Usuario puede actualizar su propia puntuacion"
  ON public.leaderboard FOR UPDATE
  USING (auth.uid() = user_id);

CREATE INDEX IF NOT EXISTS leaderboard_level_score_idx
  ON public.leaderboard (level_id, score DESC);

CREATE INDEX IF NOT EXISTS leaderboard_user_idx
  ON public.leaderboard (user_id);

-- ============================================================
-- TABLA: user_progress
-- Registra que niveles ha desbloqueado cada usuario
-- ============================================================
CREATE TABLE IF NOT EXISTS public.user_progress (
  id          UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  user_id     UUID REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
  level_id    INTEGER NOT NULL,
  unlocked_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  UNIQUE(user_id, level_id)
);

ALTER TABLE public.user_progress ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Usuario ve su propio progreso"
  ON public.user_progress FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Usuario puede insertar su propio progreso"
  ON public.user_progress FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE INDEX IF NOT EXISTS user_progress_user_idx
  ON public.user_progress (user_id);

-- ============================================================
-- TABLA: power_ups
-- Catalogo de power-ups disponibles en la tienda
-- ============================================================
CREATE TABLE IF NOT EXISTS public.power_ups (
  id            UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  name          TEXT NOT NULL,
  description   TEXT NOT NULL DEFAULT '',
  type          TEXT NOT NULL,
  price         INTEGER NOT NULL DEFAULT 100,
  duration      INTEGER NOT NULL DEFAULT 30,
  icon_url      TEXT,
  is_available  BOOLEAN NOT NULL DEFAULT TRUE,
  created_at    TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

ALTER TABLE public.power_ups ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Power-ups visibles para todos los autenticados"
  ON public.power_ups FOR SELECT
  USING (auth.role() = 'authenticated');

-- ============================================================
-- TABLA: user_inventory
-- Power-ups comprados por cada usuario
-- ============================================================
CREATE TABLE IF NOT EXISTS public.user_inventory (
  id             UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  user_id        UUID REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
  power_up_id    UUID REFERENCES public.power_ups(id) ON DELETE CASCADE NOT NULL,
  transaction_id TEXT UNIQUE,
  quantity       INTEGER NOT NULL DEFAULT 1,
  expires_at     TIMESTAMP WITH TIME ZONE,
  purchased_at   TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

ALTER TABLE public.user_inventory ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Usuario ve su propio inventario"
  ON public.user_inventory FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Usuario puede insertar en su inventario"
  ON public.user_inventory FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Usuario puede actualizar su inventario"
  ON public.user_inventory FOR UPDATE
  USING (auth.uid() = user_id);

CREATE INDEX IF NOT EXISTS user_inventory_user_idx
  ON public.user_inventory (user_id);

-- ============================================================
-- TABLA: lobby_rooms
-- Salas multijugador
-- ============================================================
CREATE TABLE IF NOT EXISTS public.lobby_rooms (
  id             UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  name           TEXT NOT NULL,
  host_id        UUID REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
  host_username  TEXT NOT NULL,
  level_id       INTEGER NOT NULL DEFAULT 1,
  max_players    INTEGER NOT NULL DEFAULT 4,
  status         TEXT NOT NULL DEFAULT 'waiting'
                   CHECK (status IN ('waiting', 'in_progress', 'finished')),
  created_at     TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

ALTER TABLE public.lobby_rooms ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Salas visibles para todos los autenticados"
  ON public.lobby_rooms FOR SELECT
  USING (auth.role() = 'authenticated');

CREATE POLICY "Host puede crear su sala"
  ON public.lobby_rooms FOR INSERT
  WITH CHECK (auth.uid() = host_id);

CREATE POLICY "Host puede actualizar su sala"
  ON public.lobby_rooms FOR UPDATE
  USING (auth.uid() = host_id);

CREATE POLICY "Host puede eliminar su sala"
  ON public.lobby_rooms FOR DELETE
  USING (auth.uid() = host_id);

-- ============================================================
-- TABLA: lobby_players
-- Jugadores en cada sala
-- ============================================================
CREATE TABLE IF NOT EXISTS public.lobby_players (
  id        UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  room_id   UUID REFERENCES public.lobby_rooms(id) ON DELETE CASCADE NOT NULL,
  user_id   UUID REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
  is_ready  BOOLEAN NOT NULL DEFAULT FALSE,
  joined_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  UNIQUE(room_id, user_id)
);

ALTER TABLE public.lobby_players ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Jugadores visibles para todos los autenticados"
  ON public.lobby_players FOR SELECT
  USING (auth.role() = 'authenticated');

CREATE POLICY "Usuario puede unirse como jugador"
  ON public.lobby_players FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Usuario puede actualizar su estado en sala"
  ON public.lobby_players FOR UPDATE
  USING (auth.uid() = user_id);

CREATE POLICY "Usuario puede salir de sala"
  ON public.lobby_players FOR DELETE
  USING (auth.uid() = user_id);

CREATE INDEX IF NOT EXISTS lobby_players_room_idx
  ON public.lobby_players (room_id);

-- ============================================================
-- FUNCION: handle_new_user
-- Trigger: crea perfil automaticamente al registrar usuario
-- ============================================================
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  INSERT INTO public.profiles (id, username, coins)
  VALUES (
    NEW.id,
    COALESCE(
      NEW.raw_user_meta_data->>'username',
      split_part(NEW.email, '@', 1)
    ),
    0
  )
  ON CONFLICT (id) DO NOTHING;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;

CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- ============================================================
-- FUNCION: get_global_leaderboard
-- RPC que devuelve top N jugadores
-- ============================================================
CREATE OR REPLACE FUNCTION public.get_global_leaderboard(limit_count INTEGER DEFAULT 10)
RETURNS TABLE (
  user_id       UUID,
  username      TEXT,
  total_score   BIGINT,
  levels_played BIGINT
)
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
  RETURN QUERY
  SELECT
    p.id            AS user_id,
    p.username,
    SUM(l.score)    AS total_score,
    COUNT(l.id)     AS levels_played
  FROM public.profiles p
  JOIN public.leaderboard l ON p.id = l.user_id
  GROUP BY p.id, p.username
  ORDER BY total_score DESC
  LIMIT limit_count;
END;
$$;

-- ============================================================
-- FUNCION: update_profile_updated_at (auto-actualiza timestamp)
-- ============================================================
CREATE OR REPLACE FUNCTION public.update_profile_updated_at()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS update_profiles_updated_at ON public.profiles;

CREATE TRIGGER update_profiles_updated_at
  BEFORE UPDATE ON public.profiles
  FOR EACH ROW EXECUTE FUNCTION public.update_profile_updated_at();

-- ============================================================
-- FUNCION: cleanup_old_rooms (limpia salas terminadas > 24h)
-- ============================================================
CREATE OR REPLACE FUNCTION public.cleanup_old_rooms()
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
  DELETE FROM public.lobby_rooms
  WHERE status = 'finished'
    AND created_at < NOW() - INTERVAL '24 hours';
END;
$$;

-- ============================================================
-- DATOS INICIALES: power_ups por defecto
-- ============================================================
INSERT INTO public.power_ups (name, description, type, price, duration, is_available)
VALUES
  ('Escudo',          'Proteccion temporal contra un golpe',       'shield',        150, 10, TRUE),
  ('Velocidad',       'Aumenta la velocidad de movimiento',        'speed',         100, 20, TRUE),
  ('Doble Salto',     'Permite saltar dos veces en el aire',       'double_jump',   120, 30, TRUE),
  ('Iman de Monedas', 'Atrae todas las monedas cercanas',          'coin_magnet',   200, 25, TRUE),
  ('Invencibilidad',  'Inmune a todo dano por unos segundos',      'invincible',    500,  8, TRUE),
  ('Vida Extra',      'Agrega una vida adicional al contador',     'extra_life',    300,  0, TRUE),
  ('Tiempo Lento',    'Ralentiza a los enemigos temporalmente',    'slow_time',     250, 15, TRUE)
ON CONFLICT DO NOTHING;

-- ============================================================
-- NOTA: Habilitar Realtime para lobby
-- En Supabase Dashboard > Database > Replication:
--   Activar las tablas: lobby_rooms, lobby_players
-- ============================================================

-- FIN DEL ESQUEMA