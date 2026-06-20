-- Supabase SQL to create the bookings table

CREATE TABLE IF NOT EXISTS public.bookings (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id TEXT NOT NULL,
  user_name TEXT NOT NULL,
  user_email TEXT NOT NULL,
  booking_date DATE NOT NULL,
  time_slot TEXT NOT NULL,
  number_of_people INTEGER NOT NULL CHECK (number_of_people > 0),
  status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'confirmed', 'cancelled')),
  notes TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_email) REFERENCES auth.users(email) ON DELETE CASCADE
);

-- Create index for faster queries
CREATE INDEX IF NOT EXISTS idx_bookings_user_email ON public.bookings(user_email);
CREATE INDEX IF NOT EXISTS idx_bookings_booking_date ON public.bookings(booking_date);
CREATE INDEX IF NOT EXISTS idx_bookings_status ON public.bookings(status);

-- Create profiles table for user metadata and names.
CREATE TABLE IF NOT EXISTS public.profiles (
  id UUID PRIMARY KEY,
  full_name TEXT NOT NULL,
  email TEXT UNIQUE NOT NULL,
  role TEXT DEFAULT 'user',
  created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_profiles_email ON public.profiles(email);

-- Enable RLS for bookings and profiles.
ALTER TABLE public.bookings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

-- Allow users to see their own bookings
CREATE POLICY "Users can view their own bookings" ON public.bookings
FOR SELECT USING (user_email = current_user_email());

-- Allow users to see their own profile
CREATE POLICY "Users can view their own profile" ON public.profiles
FOR SELECT USING (email = current_user_email());

-- Allow users to create or update their own profile
CREATE POLICY "Users can create profiles" ON public.profiles
FOR INSERT WITH CHECK (email = current_user_email());

CREATE POLICY "Users can update their own profile" ON public.profiles
FOR UPDATE USING (email = current_user_email())
WITH CHECK (email = current_user_email());

-- Allow users to create bookings
CREATE POLICY "Users can create bookings" ON public.bookings
FOR INSERT WITH CHECK (user_email = current_user_email());

-- Allow users to update their own bookings
CREATE POLICY "Users can update their own bookings" ON public.bookings
FOR UPDATE USING (user_email = current_user_email());

-- Allow users to delete their own bookings
CREATE POLICY "Users can delete their own bookings" ON public.bookings
FOR DELETE USING (user_email = current_user_email());
