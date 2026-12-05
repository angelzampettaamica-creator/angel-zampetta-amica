-- Riduce la superficie API: gli animali sono accessibili solo ai proprietari autenticati tramite RLS.
REVOKE ALL PRIVILEGES ON TABLE public.animali FROM anon;
