-- Add user_code column to profiles table if it does not exist
ALTER TABLE public.profiles
ADD COLUMN IF NOT EXISTS user_code text UNIQUE;

CREATE INDEX IF NOT EXISTS idx_profiles_user_code
ON public.profiles(user_code);

-- Ensure handle_new_user function sets user_code to NULL by default (will be populated by application)
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER SET search_path = public
AS $$
BEGIN
  INSERT INTO public.profiles (user_id, email, full_name, user_code)
  VALUES (
    new.id,
    new.email,
    new.raw_user_meta_data->>'full_name',
    NULL
  );
  RETURN new;
END;
$$;

-- Backfill missing user_code entries with NULL (so they can be updated via application logic)
UPDATE public.profiles
SET user_code = NULL
WHERE user_code IS DISTINCT FROM user_code;






