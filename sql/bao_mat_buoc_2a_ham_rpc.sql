-- BƯỚC 2A — Hàm RPC có kiểm tra phiên đăng nhập + vai trò (CHỈ THÊM HÀM MỚI, chưa đổi hành vi cũ)
-- Ứng dụng dùng đăng nhập SĐT + PIN riêng (bảng login_sessions), không dùng Supabase Auth,
-- nên chính sách RLS không biết "ai đang gọi". Vì vậy các thao tác nhạy cảm phải đi qua hàm
-- SECURITY DEFINER tự xác thực p_actor + p_token rồi mới làm.

-- Xác thực người gọi; ném lỗi nếu phiên sai/hết hạn/bị khóa. Không cho anon gọi trực tiếp.
create or replace function public._auth_actor(p_actor uuid, p_token text)
returns public.profiles
language plpgsql security definer set search_path = public as $$
declare v public.profiles;
begin
  if p_actor is null or p_token is null or p_token = '' then
    raise exception 'Chưa đăng nhập';
  end if;
  select * into v from public.profiles where id = p_actor;
  if not found or coalesce(v.is_banned, false) then
    raise exception 'Tài khoản không hợp lệ';
  end if;
  if not exists (select 1 from public.login_sessions where token = p_token and user_id = p_actor) then
    raise exception 'Phiên đăng nhập đã hết hạn';
  end if;
  return v;
end $$;
revoke all on function public._auth_actor(uuid, text) from public, anon, authenticated;

-- Cộng/trừ quỹ cá nhân. Quy tắc:
--  • admin: mọi thao tác
--  • thành viên: chỉ TRỪ quỹ của chính mình
--  • chủ sân (host) của p_session_id: được TRỪ quỹ bất kỳ thành viên (chốt buổi / pool);
--    được CỘNG (hoàn) chỉ khi có khoản thanh toán hợp lệ trong buổi đó, không vượt số đã tính
create or replace function public.adjust_fund_balance_v2(
  p_actor uuid, p_token text, p_user_id uuid, p_delta numeric, p_session_id uuid default null)
returns numeric
language plpgsql security definer set search_path = public as $$
declare
  a public.profiles; v_new numeric; v_ok boolean := false; v_host uuid;
begin
  a := public._auth_actor(p_actor, p_token);
  if p_user_id is null or p_delta is null then raise exception 'Dữ liệu không hợp lệ'; end if;

  if a.is_admin is true then
    v_ok := true;
  elsif p_user_id = p_actor and p_delta <= 0 then
    v_ok := true;
  elsif p_session_id is not null then
    select host_id into v_host from public.sessions where id = p_session_id;
    if v_host = p_actor then
      if p_delta <= 0 then
        v_ok := true;
      else
        v_ok := exists (select 1 from public.payments
                         where session_id = p_session_id and user_id = p_user_id
                           and p_delta <= -coalesce(amount, 0) + 1)
             or exists (select 1 from public.guest_payments
                         where session_id = p_session_id and assigned_to_user_id = p_user_id
                           and p_delta <= coalesce(amount, 0));
      end if;
    end if;
  end if;

  if not v_ok then raise exception 'Không có quyền điều chỉnh quỹ'; end if;

  update public.profiles set fund_balance = coalesce(fund_balance, 0) + p_delta
   where id = p_user_id returning fund_balance into v_new;
  if not found then raise exception 'Không tìm thấy thành viên'; end if;
  return v_new;
end $$;
grant execute on function public.adjust_fund_balance_v2(uuid, text, uuid, numeric, uuid) to anon, authenticated;

-- Ghi / xóa cài đặt chung (ưu đãi, hình nền...). Chỉ admin.
create or replace function public.admin_save_setting(p_actor uuid, p_token text, p_key text, p_value text)
returns void
language plpgsql security definer set search_path = public as $$
declare a public.profiles;
begin
  a := public._auth_actor(p_actor, p_token);
  if a.is_admin is not true then raise exception 'Chỉ admin mới được đổi cài đặt'; end if;
  insert into public.settings(key, value) values (p_key, p_value)
  on conflict (key) do update set value = excluded.value;
end $$;
grant execute on function public.admin_save_setting(uuid, text, text, text) to anon, authenticated;

create or replace function public.admin_delete_setting(p_actor uuid, p_token text, p_key text)
returns void
language plpgsql security definer set search_path = public as $$
declare a public.profiles;
begin
  a := public._auth_actor(p_actor, p_token);
  if a.is_admin is not true then raise exception 'Chỉ admin mới được đổi cài đặt'; end if;
  delete from public.settings where key = p_key;
end $$;
grant execute on function public.admin_delete_setting(uuid, text, text) to anon, authenticated;
