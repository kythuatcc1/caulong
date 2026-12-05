-- Bước 3: chặn host tự cộng quỹ cho người khác.
-- Nhật ký điều chỉnh quỹ (chỉ hàm SECURITY DEFINER ghi được; client không có quyền).
create table if not exists public.fund_adjust_log(
  id bigserial primary key, actor uuid, user_id uuid not null, session_id uuid,
  delta numeric not null, created_at timestamptz default now());
alter table public.fund_adjust_log enable row level security;
revoke all on public.fund_adjust_log from anon, authenticated;
create index if not exists fund_adjust_log_us on public.fund_adjust_log(user_id, session_id);

create or replace function public.adjust_fund_balance_v2(p_actor uuid, p_token text, p_user_id uuid, p_delta numeric, p_session_id uuid default null)
returns numeric language plpgsql security definer set search_path to 'public' as $f$
declare a public.profiles; v_new numeric; v_ok boolean := false; v_host uuid; v_net numeric;
begin
  a := public._auth_actor(p_actor, p_token);
  if p_user_id is null or p_delta is null then raise exception 'Dữ liệu không hợp lệ'; end if;
  if a.is_admin is true then
    v_ok := true;
  else
    -- net đã trừ của user trong buổi này (dương = đã bị trừ)
    select coalesce(-sum(delta),0) into v_net from public.fund_adjust_log
      where user_id = p_user_id and session_id is not distinct from p_session_id and p_session_id is not null;
    if p_user_id = p_actor and p_delta <= 0 then
      v_ok := abs(p_delta) <= 2000000;
    elsif p_session_id is not null then
      select host_id into v_host from public.sessions where id = p_session_id;
      if v_host = p_actor then
        if p_delta < 0 then
          v_ok := abs(p_delta) <= 200000 and v_net + abs(p_delta) <= 300000;
        elsif p_delta > 0 then
          v_ok := p_delta <= v_net;   -- chỉ hoàn lại tối đa số đã trừ trong buổi này
        else v_ok := true; end if;
      end if;
    end if;
  end if;
  if not v_ok then raise exception 'Không có quyền điều chỉnh quỹ'; end if;
  update public.profiles set fund_balance = coalesce(fund_balance,0)+p_delta where id=p_user_id returning fund_balance into v_new;
  if not found then raise exception 'Không tìm thấy thành viên'; end if;
  insert into public.fund_adjust_log(actor,user_id,session_id,delta) values (p_actor,p_user_id,p_session_id,p_delta);
  return v_new;
end $f$;
-- ROLLBACK: dán lại định nghĩa cũ trong bao_mat_buoc_2a_ham_rpc.sql
