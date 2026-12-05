-- Correzione preparata per il database originale. Applicata e collaudata solo nel progetto di prova.
BEGIN;
REVOKE TRUNCATE, TRIGGER ON TABLE public.animali, public.profili_custodi FROM authenticated;
COMMIT;
