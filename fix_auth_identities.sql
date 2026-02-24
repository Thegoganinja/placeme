-- ============================================================
-- FIX: Add auth.identities for seeded company users
-- Run this in your Supabase SQL Editor to fix login
-- ============================================================

INSERT INTO auth.identities (
  id, user_id, identity_data, provider, provider_id,
  last_sign_in_at, created_at, updated_at
)
SELECT
  u.id,           -- id
  u.id,           -- user_id
  jsonb_build_object(
    'sub', u.id::text,
    'email', u.email,
    'email_verified', true
  ),               -- identity_data
  'email',         -- provider
  u.id::text,      -- provider_id
  now(),           -- last_sign_in_at
  now(),           -- created_at
  now()            -- updated_at
FROM auth.users u
WHERE u.id IN (
  'a1111111-1111-1111-1111-111111111111',
  'a2222222-2222-2222-2222-222222222222',
  'a3333333-3333-3333-3333-333333333333',
  'a4444444-4444-4444-4444-444444444444',
  'a5555555-5555-5555-5555-555555555555',
  'a6666666-6666-6666-6666-666666666666'
)
AND NOT EXISTS (
  SELECT 1 FROM auth.identities i WHERE i.user_id = u.id
);
