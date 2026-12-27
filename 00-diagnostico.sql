-- h134 diagnóstico READ-ONLY da falha "Ver quanto falta" (rpc_p0_balance).
-- Sem PII: só agregados/estado. Correr no SQL editor Lovable (produção).
-- 1) Estado TC: blockers, real_shape_ok, coluna de desconto identificada.
select o.slug, c.enabled, c.preflight_verified,
       markiva_p0.real_shape_ok() as real_shape_ok,
       markiva_p0.discount_column() as discount_column
  from public.organizations o
  left join markiva_p0.org_config c on c.organization_id = o.id
 where o.slug = 'tc-nail-beauty';

-- 2) Colunas candidatas a desconto em bookings (nome/tipo apenas).
select column_name, data_type
  from information_schema.columns
 where table_schema = 'public' and table_name = 'bookings'
   and column_name ~* '(discount|desconto)'
 order by column_name;

-- 3) Marcações TC futuras/recentes por estado de ligação a oferta:
--    'none' = saldo deve abrir; restantes = balance_json recusa com
--    real_offer_amount_unverified / discount_column_unverified /
--    discount_stacking_ambiguous / invalid_real_offer_linkage.
select markiva_p0.offer_linkage_state(a.id)->>'state' as linkage_state,
       count(*) as appointments
  from public.appointments a
  join public.organizations o on o.id = a.organization_id
 where o.slug = 'tc-nail-beauty'
   and a.appointment_date >= current_date - interval '30 days'
 group by 1
 order by 2 desc;
