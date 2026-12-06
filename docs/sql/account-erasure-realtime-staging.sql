CREATE POLICY angel_erasure_block_realtime_notifications ON public.notifiche AS RESTRICTIVE
FOR SELECT TO authenticated
USING (NOT (SELECT public.angel_erasure_blocked()));
