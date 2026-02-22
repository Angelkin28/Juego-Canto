-- Supabase Database Schema for Squishy Dash
-- Run this SQL in your Supabase SQL Editor

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Profiles table (extends auth.users)
CREATE TABLE IF NOT EXISTS public.profiles (
  id UUID REFERENCES auth.users ON DELETE CASCADE PRIMARY KEY,
  username TEXT UNIQUE NOT NULL,
  avatar_url TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Enable Row Level Security
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

-- Profiles policies
CREATE POLICY "Profiles are viewable by everyone" ON public.profiles
  FOR SELECT USING (true);

CREATE POLICY "Users can update own profile" ON public.profiles
  FOR UPDATE USING (auth.uid() = id);

-- Leaderboard table
CREATE TABLE IF NOT EXISTS public.leaderboard (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  user_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
  level_id TEXT NOT NULL,
  score INTEGER NOT NULL,
  time DOUBLE PRECISION NOT NULL,
  deaths INTEGER NOT NULL,
  collectibles INTEGER NOT NULL,
  submitted_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  UNIQUE(user_id, level_id)
);

-- Leaderboard indexes
CREATE INDEX IF NOT EXISTS idx_leaderboard_level_score ON public.leaderboard(level_id, score DESC);
CREATE INDEX IF NOT EXISTS idx_leaderboard_user ON public.leaderboard(user_id);

-- Enable RLS for leaderboard
ALTER TABLE public.leaderboard ENABLE ROW LEVEL SECURITY;

-- Leaderboard policies
CREATE POLICY "Leaderboard is viewable by everyone" ON public.leaderboard
  FOR SELECT USING (true);

CREATE POLICY "Users can insert own scores" ON public.leaderboard
  FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own scores" ON public.leaderboard
  FOR UPDATE USING (auth.uid() = user_id);

-- Lobby rooms table
CREATE TABLE IF NOT EXISTS public.lobby_rooms (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  name TEXT NOT NULL,
  host_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
  host_username TEXT NOT NULL,
  max_players INTEGER NOT NULL DEFAULT 4,
  level_id TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'waiting', -- waiting, starting, in_progress
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Lobby rooms indexes
CREATE INDEX IF NOT EXISTS idx_lobby_rooms_status ON public.lobby_rooms(status);
CREATE INDEX IF NOT EXISTS idx_lobby_rooms_created ON public.lobby_rooms(created_at DESC);

-- Enable RLS for lobby rooms
ALTER TABLE public.lobby_rooms ENABLE ROW LEVEL SECURITY;

-- Lobby rooms policies
CREATE POLICY "Lobby rooms are viewable by everyone" ON public.lobby_rooms
  FOR SELECT USING (true);

CREATE POLICY "Authenticated users can create rooms" ON public.lobby_rooms
  FOR INSERT WITH CHECK (auth.uid() = host_id);

CREATE POLICY "Host can update own room" ON public.lobby_rooms
  FOR UPDATE USING (auth.uid() = host_id);

CREATE POLICY "Host can delete own room" ON public.lobby_rooms
  FOR DELETE USING (auth.uid() = host_id);

-- Lobby players table
CREATE TABLE IF NOT EXISTS public.lobby_players (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  room_id UUID REFERENCES public.lobby_rooms(id) ON DELETE CASCADE NOT NULL,
  user_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
  is_ready BOOLEAN NOT NULL DEFAULT false,
  joined_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  UNIQUE(room_id, user_id)
);

-- Lobby players indexes
CREATE INDEX IF NOT EXISTS idx_lobby_players_room ON public.lobby_players(room_id);

-- Enable RLS for lobby players
ALTER TABLE public.lobby_players ENABLE ROW LEVEL SECURITY;

-- Lobby players policies
CREATE POLICY "Lobby players are viewable by everyone" ON public.lobby_players
  FOR SELECT USING (true);

CREATE POLICY "Users can join rooms" ON public.lobby_players
  FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can leave rooms" ON public.lobby_players
  FOR DELETE USING (auth.uid() = user_id);

CREATE POLICY "Users can update own ready status" ON public.lobby_players
  FOR UPDATE USING (auth.uid() = user_id);

-- Function to get global leaderboard
CREATE OR REPLACE FUNCTION get_global_leaderboard(limit_count INTEGER)
RETURNS TABLE (
  user_id UUID,
  username TEXT,
  avatar_url TEXT,
  total_score BIGINT,
  levels_completed INTEGER
) AS $$
BEGIN
  RETURN QUERY
  SELECT 
    p.id,
    p.username,
    p.avatar_url,
    SUM(l.score)::BIGINT AS total_score,
    COUNT(DISTINCT l.level_id)::INTEGER AS levels_completed
  FROM public.profiles p
  INNER JOIN public.leaderboard l ON p.id = l.user_id
  GROUP BY p.id, p.username, p.avatar_url
  ORDER BY total_score DESC
  LIMIT limit_count;
END;
$$ LANGUAGE plpgsql;

-- Function to create profile on signup
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.profiles (id, username, avatar_url)
  VALUES (
    NEW.id,
    COALESCE(NEW.raw_user_meta_data->>'username', 'Player' || substr(NEW.id::text, 1, 8)),
    NEW.raw_user_meta_data->>'avatar_url'
  );
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Trigger to create profile on signup
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- Function to clean up old lobby rooms (optional)
CREATE OR REPLACE FUNCTION cleanup_old_rooms()
RETURNS void AS $$
BEGIN
  DELETE FROM public.lobby_rooms
  WHERE created_at < NOW() - INTERVAL '1 hour'
  AND status = 'waiting';
END;
$$ LANGUAGE plpgsql;

-- Power-ups table for store
CREATE TABLE IF NOT EXISTS public.power_ups (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  name TEXT NOT NULL,
  description TEXT NOT NULL,
  type TEXT NOT NULL, -- 'speed', 'jump', 'double_jump', 'shield', 'extra_life'
  price DECIMAL(10,2) NOT NULL,
  duration INTEGER, -- duration in seconds (null for permanent)
  icon_url TEXT,
  is_available BOOLEAN NOT NULL DEFAULT true,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- User inventory table
CREATE TABLE IF NOT EXISTS public.user_inventory (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  user_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
  power_up_id UUID REFERENCES public.power_ups(id) ON DELETE CASCADE NOT NULL,
  transaction_id TEXT NOT NULL,
  quantity INTEGER NOT NULL DEFAULT 1,
  purchased_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  expires_at TIMESTAMP WITH TIME ZONE
);

-- Indexes for user inventory
CREATE INDEX IF NOT EXISTS idx_user_inventory_user ON public.user_inventory(user_id);
CREATE INDEX IF NOT EXISTS idx_user_inventory_power_up ON public.user_inventory(power_up_id);

-- Enable RLS for power-ups
ALTER TABLE public.power_ups ENABLE ROW LEVEL SECURITY;

-- Power-ups policies
CREATE POLICY "Power-ups are viewable by everyone" ON public.power_ups
  FOR SELECT USING (true);

-- Enable RLS for user inventory
ALTER TABLE public.user_inventory ENABLE ROW LEVEL SECURITY;

-- User inventory policies
CREATE POLICY "Users can view own inventory" ON public.user_inventory
  FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Users can add to own inventory" ON public.user_inventory
  FOR INSERT WITH CHECK (auth.uid() = user_id);

-- Insert default power-ups
INSERT INTO public.power_ups (name, description, type, price, duration, is_available) VALUES
  ('Velocidad Extra', 'Aumenta tu velocidad de movimiento en un 30%', 'speed', 10.00, 300, true),
  ('Super Salto', 'Aumenta la altura de tu salto en un 50%', 'jump', 10.00, 300, true),
  ('Doble Salto Infinito', 'Permite hacer doble salto ilimitado durante el nivel', 'double_jump', 10.00, 300, true),
  ('Escudo Protector', 'Te protege de 3 golpes mortales', 'shield', 10.00, null, true),
  ('Vida Extra', 'Añade una vida extra permanente', 'extra_life', 10.00, null, true),
  ('Pack Básico', 'Velocidad + Super Salto', 'pack_basic', 10.00, 300, true),
  ('Pack Premium', 'Todos los potenciadores por 5 minutos', 'pack_premium', 10.00, 300, true)
ON CONFLICT DO NOTHING;

