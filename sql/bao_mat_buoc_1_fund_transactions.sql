-- BƯỚC 1 — Chặn tự xác nhận nạp quỹ giả (KHÔNG làm hỏng ứng dụng hiện tại)
--
-- Vấn đề: bảng fund_transactions có policy "open" (ALL, true). Các policy cùng loại
-- được cộng (OR) với nhau, nên "open" vô hiệu hóa policy chặt hơn bên cạnh:
--   fund_transactions_insert / _update: NOT (type='deposit' AND status='confirmed')
-- Hậu quả: bất kỳ ai có khóa anon (nằm sẵn trong index.html) đều có thể đặt một giao dịch
-- nạp quỹ thành 'confirmed' và trigger credit_fund_on_confirm sẽ cộng tiền thật.
--
-- Sau khi xóa "open", các policy còn lại vẫn đủ cho ứng dụng:
--   select (true), insert/update (trừ deposit đã xác nhận), delete (true).
-- Webhook SePay dùng service role nên không bị RLS chặn.
--
-- Hoàn tác (nếu cần):
--   create policy "open" on public.fund_transactions for all to public using (true) with check (true);

drop policy if exists "open" on public.fund_transactions;
