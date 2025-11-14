-- Fix RLS policy on profiles table to prevent public PII exposure
-- Drop the overly permissive policy that allows anyone to view all profiles
DROP POLICY IF EXISTS "Profiles are viewable by everyone" ON profiles;

-- Create a restricted policy allowing users to only view their own profile
CREATE POLICY "Users can view own profile"
ON profiles FOR SELECT
USING (auth.uid() = user_id);