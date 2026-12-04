-- BƯỚC 2B — KHÓA (chạy SAU KHI bản app mới đã được gộp vào main và đang chạy)
-- Nếu chạy trước, các trang đang mở bản cũ sẽ không cộng/trừ quỹ hay lưu cài đặt được.
--
-- 1) Hàm cộng/trừ quỹ cũ không kiểm tra người gọi -> thu hồi quyền gọi từ ngoài.
revoke execute on function public.adjust_fund_balance(uuid, numeric) from public, anon, authenticated;

-- 2) Bảng settings: chỉ cho ĐỌC trực tiếp; ghi/xóa phải qua admin_save_setting / admin_delete_setting.
drop policy if exists "Anyone can delete settings" on public.settings;
drop policy if exists "Anyone can upsert settings" on public.settings;
drop policy if exists "Anyone can update settings" on public.settings;
drop policy if exists settings_insert on public.settings;
drop policy if exists settings_update on public.settings;

-- Hoàn tác:
--   grant execute on function public.adjust_fund_balance(uuid, numeric) to anon, authenticated;
--   create policy settings_insert on public.settings for insert to public with check (true);
--   create policy settings_update on public.settings for update to public using (true) with check (true);
--   create policy "Anyone can delete settings" on public.settings for delete to public using (true);
