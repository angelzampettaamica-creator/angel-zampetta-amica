CREATE SCHEMA b4_contact;
REVOKE ALL ON SCHEMA b4_contact FROM PUBLIC, anon, authenticated;

CREATE TABLE b4_contact.tickets (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  receipt_hash text UNIQUE NOT NULL,
  category text NOT NULL CHECK (category IN ('privacy', 'assistenza')),
  message text NOT NULL CHECK (length(message) BETWEEN 10 AND 1500),
  response text,
  created_at timestamptz NOT NULL DEFAULT now(),
  resolved_at timestamptz
);
CREATE TABLE b4_contact.limits (
  bucket text PRIMARY KEY,
  hits integer NOT NULL,
  expires_at timestamptz NOT NULL
);
ALTER TABLE b4_contact.tickets ENABLE ROW LEVEL SECURITY;
ALTER TABLE b4_contact.limits ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON ALL TABLES IN SCHEMA b4_contact FROM PUBLIC, anon, authenticated, service_role;

CREATE FUNCTION public.b4_contact_api(p_action text, p_hash text, p_bucket text,
  p_category text DEFAULT NULL, p_message text DEFAULT NULL)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE n integer; result jsonb;
BEGIN
  IF p_hash IS NULL OR p_bucket IS NULL OR p_hash !~ '^[0-9a-f]{64}$' OR p_bucket !~ '^[0-9a-f]{64}$'
     OR p_action IS NULL OR p_action NOT IN ('submit', 'read') THEN
    RETURN jsonb_build_object('status', 400);
  END IF;
  DELETE FROM b4_contact.limits WHERE expires_at <= now();
  INSERT INTO b4_contact.limits VALUES (p_bucket, 1, now() + interval '1 hour')
    ON CONFLICT (bucket) DO UPDATE SET hits = b4_contact.limits.hits + 1
      WHERE b4_contact.limits.hits < 8 RETURNING hits INTO n;
  IF n IS NULL THEN RETURN jsonb_build_object('status', 429); END IF;
  IF p_action = 'submit' THEN
    INSERT INTO b4_contact.limits VALUES ('global-submit', 1, now() + interval '1 hour')
      ON CONFLICT (bucket) DO UPDATE SET hits = b4_contact.limits.hits + 1
        WHERE b4_contact.limits.hits < 40 RETURNING hits INTO n;
    IF n IS NULL THEN RETURN jsonb_build_object('status', 429); END IF;
    INSERT INTO b4_contact.tickets(receipt_hash, category, message) VALUES (p_hash, p_category, p_message);
    RETURN jsonb_build_object('status', 201);
  END IF;
  SELECT jsonb_build_object('status', 200, 'response', response) INTO result
    FROM b4_contact.tickets WHERE receipt_hash=p_hash
      AND (resolved_at IS NULL OR resolved_at > now() - interval '90 days');
  RETURN coalesce(result, jsonb_build_object('status', 404));
END $$;
REVOKE ALL ON FUNCTION public.b4_contact_api(text,text,text,text,text) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.b4_contact_api(text,text,text,text,text) TO service_role;

CREATE FUNCTION public.b4_contact_operator(p_id uuid DEFAULT NULL, p_reply text DEFAULT NULL)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE changed uuid;
BEGIN
  IF NOT EXISTS (SELECT 1 FROM public.amministratori WHERE utente_id=auth.uid() AND ruolo='fondatore') THEN
    RAISE EXCEPTION 'Accesso riservato' USING ERRCODE='42501';
  END IF;
  IF p_id IS NULL AND p_reply IS NULL THEN
    RETURN coalesce((SELECT jsonb_agg(to_jsonb(t)) FROM
      (SELECT id, category, message, created_at FROM b4_contact.tickets
        WHERE resolved_at IS NULL ORDER BY created_at, id LIMIT 50) t), '[]'::jsonb);
  END IF;
  IF p_id IS NULL OR p_reply IS NULL OR length(btrim(p_reply)) NOT BETWEEN 1 AND 1500 THEN
    RAISE EXCEPTION 'Risposta non valida' USING ERRCODE='22023';
  END IF;
  UPDATE b4_contact.tickets SET response=btrim(p_reply), resolved_at=now()
    WHERE id=p_id AND resolved_at IS NULL RETURNING id INTO changed;
  RETURN jsonb_build_object('resolved',changed IS NOT NULL);
END $$;
REVOKE ALL ON FUNCTION public.b4_contact_operator(uuid,text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.b4_contact_operator(uuid,text) TO authenticated;
