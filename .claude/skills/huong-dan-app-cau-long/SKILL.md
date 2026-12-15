---
name: huong-dan-app-cau-long
description: Hướng dẫn sử dụng app Cầu Lông (quỹ + bình chọn + chia tiền sân). Dùng khi người dùng hỏi cách dùng app, một nút/chức năng làm gì, các bước thao tác cho thành viên hoặc admin, xử lý sự cố thường gặp (đóng quỹ, quỹ âm, không vào được, số liệu lệch), hoặc cần soạn tài liệu/slide hướng dẫn cho app này.
---

# Hướng dẫn sử dụng app Cầu Lông

App web một trang (`index.html`) tại https://kythuatcc1.github.io/caulong/ — quản lý bình chọn buổi chơi, chia tiền sân, quỹ chung và kho cầu. Dữ liệu ở Supabase. Luôn trả lời bằng tiếng Việt, ngắn gọn, đánh số bước, gọi đúng tên nút như trên giao diện.

## Cách dùng skill này
1. Xác định người hỏi là **thành viên** hay **admin** (admin mới thấy tab Admin, nút khoá/chia tiền).
2. Tra mục tương ứng bên dưới, trả lời từng bước.
3. Nếu hỏi về tính năng không có ở đây hoặc nghi app đã đổi: đọc `index.html` (tìm theo tên nút/hàm) rồi trả lời theo code thật, không đoán.
4. Không bao giờ yêu cầu người dùng gửi mật khẩu, token hay khoá Supabase.

## 1. Đăng nhập
- Màn hình đầu: nhập **SĐT** (bắt đầu bằng 0, đủ 10 số) và **mật khẩu 4–6 số**.
- Lần đầu: admin phải tạo tài khoản trước; thành viên nhập đúng **họ tên + SĐT** admin đã tạo, rồi tự đặt mật khẩu 4–6 số. Lần sau nhập lại đúng mật khẩu đó.
- Tick "Ghi nhớ đăng nhập" để lần sau vào thẳng. "Đổi SĐT" (menu ☰ hoặc nút trên trang chủ) để đăng xuất.
- Nhập sai nhiều lần sẽ bị khoá tạm. Quên mật khẩu: nhờ admin đặt lại.
- Báo "Số điện thoại chưa được đăng ký" → chưa có tài khoản, nhờ admin tạo.

## 2. Trang chủ (mọi người)
- Bảng điều khiển: **Quỹ tôi** (số dư cá nhân), **Tổng quỹ** (tổng số dư thành viên trừ giá trị cầu còn trong kho), **Tồn kho · N trái** (số cầu và tổng giá trị).
- Tab **Đang mở** (buổi đang bình chọn/chờ chia tiền), **Của tôi** (buổi mình tham gia), **Tất cả** (chỉ admin).
- Thanh dưới: Trang chủ · Quỹ · Tạo buổi · Admin (admin).

## 3. Tham gia buổi chơi (thành viên)
1. Trang chủ → chạm thẻ buổi đang mở.
2. Bấm nút bình chọn để **xác nhận tham gia** (bấm lại để bỏ).
3. Có thể thêm khách đi cùng nếu admin/chủ buổi cho phép; khách ghi theo buổi.
4. Sau khi chủ buổi chia tiền: vào **Thanh toán** để xem phần của mình.

## 4. Tạo và điều hành buổi (admin / chủ buổi)
1. Tab **Tạo buổi**: nhập tên, ngày, giờ, địa điểm, số sân → tạo; gửi mã/đường dẫn mời.
2. Trong buổi: xem danh sách đã xác nhận; **vote hộ** hoặc thêm/xoá người; thêm **khách vãng lai**; thêm **chi phí** (sân, nước, cầu…).
3. **Khoá bình chọn**: dừng bình chọn nhưng vẫn thêm chi phí hoặc mở lại được.
4. **Chia tiền & khoá buổi**: app chia phí cho người tham gia, áp ưu đãi (nếu có cài đặt), trừ vào quỹ hoặc tạo phiếu cần chuyển khoản. Bấm một lần, chờ xong, không bấm lại.
5. **Huỷ buổi** khi không diễn ra (có hỏi xác nhận).
6. Ghi **số cầu đã dùng** của buổi để kho cầu tự trừ.

## 5. Thanh toán
- Trang **Thanh toán** của buổi: hiện số tiền mỗi người, mã QR/nội dung chuyển khoản.
- Người có quỹ đủ được trừ trực tiếp; ưu đãi lớn hơn phí → được hoàn vào quỹ.
- Admin xác nhận đã nhận tiền; thanh toán của khách xử lý ở mục khách.

## 6. Quỹ (mọi người)
- Tab **Quỹ**: số dư, **Đóng quỹ**, **Kho cầu**, **Lịch sử giao dịch**.
- **Đóng quỹ qua QR**:
  1. Bấm **Đóng quỹ**, nhập số tiền, (ghi chú tuỳ chọn) → tạo mã QR.
  2. Chuyển khoản đúng **số tiền** và đúng **nội dung/mã** hiển thị.
  3. **Giữ nguyên bảng** (bấm ra ngoài không tự đóng); chờ app báo xác nhận, hoặc bấm **Huỷ** nếu không chuyển.
  4. Tiền vào quỹ sau khi hệ thống/admin xác nhận.
- Chuyển đúng mã nhưng chưa vào quỹ → báo admin kèm ảnh biên lai để cộng thủ công.

## 7. Admin
Tab **Admin** có 3 phần: **Chờ duyệt**, **Thành viên**, **Lịch sử**.
- **Chờ duyệt**: duyệt/từ chối yêu cầu đóng quỹ đang chờ.
- **Thành viên** (bấm vào thẻ để mở rộng):
  - **Cộng / Trừ**: chỉnh số dư thành viên, có ghi chú lý do; mọi thay đổi vào Lịch sử.
  - **Thêm tài khoản (tên + SĐT)**: nhập họ tên, SĐT 10 số, tick "Cấp quyền admin" nếu cần → **Tạo tài khoản**. Thành viên tự đặt mật khẩu lần đầu.
  - **Khoá / Mở khoá**: khoá thì người đó bị đăng xuất và không vào được.
  - **Xoá tài khoản**: chỉ xoá được khi số dư = 0 **và** chưa có lịch sử (buổi, bình chọn, giao dịch). Đã có lịch sử → dùng **Khoá**.
  - Không tự xoá/khoá chính mình.
- **Lịch sử**: toàn bộ giao dịch quỹ.
- **Kho cầu** (trong tab Quỹ, admin): **Mua ống cầu** (nhập số ống, tổng tiền → trừ quỹ, thêm 12 trái/ống), **Điều chỉnh kho** (thêm/bớt trái), xem lô và giá từng trái.
- **Cài đặt ưu đãi**, **Hình nền**: trong menu ☰.

## 8. Sự cố thường gặp
| Hiện tượng | Nguyên nhân / cách xử lý |
|---|---|
| Không thấy bản mới | Tải lại cứng Ctrl+Shift+R; iPhone: đóng hẳn app mở lại. GitHub Pages cập nhật sau 1–3 phút |
| Quỹ hiện âm | Tổng quỹ = tổng số dư − giá trị cầu tồn kho. Âm khi nhiều người nợ quỹ hoặc kho cầu lớn hơn tiền quỹ; kiểm tra thành viên âm ở tab Admin → Thành viên |
| Tồn kho lẻ vài đồng | Giá cầu từng trái bị làm tròn; số tổng đã tính bằng tổng giá thực từng trái |
| Chuyển khoản không tự cộng quỹ | Chưa có yêu cầu đóng quỹ đang chờ lúc tiền về, hoặc sai nội dung. Admin cộng thủ công |
| Trang admin trống | Tải lại; nếu vẫn trống là lỗi quyền đọc dữ liệu → báo người phát triển |
| Báo "Phiên đăng nhập đã hết hạn" | Đăng nhập lại |

## 9. Khi soạn tài liệu/slide hướng dẫn
- Mỗi chức năng: mục đích → ai dùng → các bước đánh số → lưu ý (màu: đỏ = rủi ro/không hoàn tác, vàng = chú ý, xanh = nên làm).
- Với slide dùng CC1: gọi skill `cc1-bao-cao-khao-sat-pptx` (chữ ≥ 14pt).
- Không đưa dữ liệu thật của thành viên (tên, SĐT, số dư) vào tài liệu; dùng dữ liệu mẫu.
