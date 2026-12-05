-- Bước 4: chỉ người đã đăng nhập (PIN) mới ghi được; tiền/ thanh toán chỉ chủ buổi, admin hoặc chính chủ.
-- Client gửi header x-cv-actor / x-cv-token (xem cvFetch trong index.html). SELECT giữ nguyên (realtime cần).
create or replace function public.current_actor() returns uuid
language plpgsql stable security definer set search_path to 'public' as $$
declare h json; a uuid; t text;
begin
  begin h := current_setting('request.headers', true)::json; exception when others then return null; end;
  if h is null then return null; end if;
  begin a := (h->>'x-cv-actor')::uuid; exception when others then return null; end;
  t := h->>'x-cv-token';
  if a is null or t is null or t = '' then return null; end if;
  if exists (select 1 from public.login_sessions ls join public.profiles p on p.id = ls.user_id
             where ls.token = t and ls.user_id = a and not coalesce(p.is_banned,false)) then return a; end if;
  return null;
end $$;
create or replace function public.current_is_admin() returns boolean
language sql stable security definer set search_path to 'public' as
$$ select coalesce((select is_admin from public.profiles where id = public.current_actor()), false) $$;
create or replace function public.is_session_host(p_sid uuid) returns boolean
language sql stable security definer set search_path to 'public' as
$$ select exists (select 1 from public.sessions where id = p_sid and host_id = public.current_actor()) $$;
revoke all on function public.current_actor(), public.current_is_admin(), public.is_session_host(uuid) from public;
grant execute on function public.current_actor(), public.current_is_admin(), public.is_session_host(uuid) to anon, authenticated;

do $$
declare t text; pol record;
begin
  for t in select unnest(array['sessions','session_members','votes','session_guests','guest_payments','payments','expenses','expense_assignments','guest_expense_assignments','shuttlecock_items','fund_transactions']) loop
    for pol in select policyname from pg_policies where schemaname='public' and tablename=t and cmd <> 'SELECT' loop
      execute format('drop policy %I on public.%I', pol.policyname, t);
    end loop;
  end loop;
end $$;

-- Bảng chỉ cần đăng nhập hợp lệ
do $$
declare t text;
begin
  for t in select unnest(array['sessions','session_guests','expenses','expense_assignments','guest_expense_assignments','shuttlecock_items']) loop
    execute format('create policy w_ins on public.%I for insert to anon, authenticated with check (public.current_actor() is not null)', t);
    execute format('create policy w_upd on public.%I for update to anon, authenticated using (public.current_actor() is not null) with check (public.current_actor() is not null)', t);
    execute format('create policy w_del on public.%I for delete to anon, authenticated using (public.current_actor() is not null)', t);
  end loop;
end $$;

-- votes, session_members: của chính mình, hoặc chủ buổi / admin
do $$
declare t text; c text;
begin
  for t in select unnest(array['votes','session_members']) loop
    c := case when t='votes' then 'voter_id' else 'user_id' end;
    execute format('create policy w_ins on public.%I for insert to anon, authenticated with check (%I = public.current_actor() or public.is_session_host(session_id) or public.current_is_admin())', t, c);
    execute format('create policy w_upd on public.%I for update to anon, authenticated using (%I = public.current_actor() or public.is_session_host(session_id) or public.current_is_admin()) with check (%I = public.current_actor() or public.is_session_host(session_id) or public.current_is_admin())', t, c, c);
    execute format('create policy w_del on public.%I for delete to anon, authenticated using (%I = public.current_actor() or public.is_session_host(session_id) or public.current_is_admin())', t, c);
  end loop;
end $$;

-- payments: chính chủ, chủ buổi, admin
create policy w_ins on public.payments for insert to anon, authenticated with check (user_id = public.current_actor() or public.is_session_host(session_id) or public.current_is_admin());
create policy w_upd on public.payments for update to anon, authenticated using (user_id = public.current_actor() or public.is_session_host(session_id) or public.current_is_admin()) with check (user_id = public.current_actor() or public.is_session_host(session_id) or public.current_is_admin());
create policy w_del on public.payments for delete to anon, authenticated using (public.is_session_host(session_id) or public.current_is_admin());

-- guest_payments: chủ buổi, admin, hoặc thành viên của buổi
create policy w_ins on public.guest_payments for insert to anon, authenticated with check (public.is_session_host(session_id) or public.current_is_admin() or exists (select 1 from public.session_members m where m.session_id = guest_payments.session_id and m.user_id = public.current_actor()));
create policy w_upd on public.guest_payments for update to anon, authenticated using (public.is_session_host(session_id) or public.current_is_admin() or exists (select 1 from public.session_members m where m.session_id = guest_payments.session_id and m.user_id = public.current_actor())) with check (true);
create policy w_del on public.guest_payments for delete to anon, authenticated using (public.is_session_host(session_id) or public.current_is_admin());

-- fund_transactions: không cho tạo deposit đã xác nhận (trigger cộng quỹ), chính chủ / chủ buổi / admin
create policy w_ins on public.fund_transactions for insert to anon, authenticated with check (not (type='deposit' and status='confirmed') and (user_id = public.current_actor() or public.is_session_host(session_id) or public.current_is_admin()));
create policy w_upd on public.fund_transactions for update to anon, authenticated using (user_id = public.current_actor() or public.is_session_host(session_id) or public.current_is_admin()) with check (not (type='deposit' and status='confirmed') or public.current_is_admin());
create policy w_del on public.fund_transactions for delete to anon, authenticated using (public.current_is_admin() or (user_id = public.current_actor() and status = 'pending'));

-- ROLLBACK (mở lại như cũ): với mỗi bảng ở trên:
--   drop policy w_ins/w_upd/w_del ...; create policy "open" on <bảng> for all using (true) with check (true);
