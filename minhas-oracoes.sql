-- Rodar no Supabase (SQL Editor) uma vez.
-- Devolve só os pedidos de oração do aparelho de quem está pedindo (mesmo disp gravado no pedido).
create or replace function public.minhas_oracoes(p_disp jsonb)
returns jsonb
language sql
security definer
set search_path = public
as $$
  select coalesce(jsonb_agg(
    jsonb_build_object(
      'texto', dados->>'texto',
      'quando', coalesce(dados->>'quando', criado::text),
      'resposta', dados->'resposta'
    ) order by criado desc
  ), '[]'::jsonb)
  from (
    select dados, criado
    from public.recebidos
    where tipo = 'oracao'
      and dados->'disp' = p_disp
    order by criado desc
    limit 20
  ) t;
$$;
grant execute on function public.minhas_oracoes(jsonb) to anon, authenticated;
