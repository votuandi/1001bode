# Gói Pro và giới hạn bản miễn phí (US-43)

US-43 thuộc Phase 3, làm sau US-67. Chỉ làm khi chủ dự án mở phạm vi đó.

1. Xác nhận với chủ dự án: application id, bundle id, mã sản phẩm trên hai store, giá (`[GIÁ BÁN]` trong mockup T04 là giữ chỗ), và chọn thư viện: `in_app_purchase` (kế hoạch sản phẩm) hay RevenueCat `purchases_flutter`. Không tự tạo tài khoản hay sản phẩm.
2. Mô hình bán: **Pro trọn đời, mua một lần, không tiêu hao**. Không thêm thuê bao hay dùng thử vì một ví dụ trong skill gợi ý. Màn T04 quyết định giao diện; không dùng paywall dựng sẵn.
3. Một lớp quyền duy nhất trong `lib/core/purchases/` (provider Riverpod) trả lời "đã mở Pro chưa" và "còn được làm X không". Màn hình không gọi SDK trực tiếp.
4. Giá và đơn vị tiền lấy từ store. Chỉ khoá công khai nằm trong app; khoá bí mật, keystore và tệp ký không vào git.
5. Giới hạn bản miễn phí (theo AC: số bộ đề, số mã đề, watermark trên PDF, xuất Excel) kiểm tra được mà không cần store. Làm và test phần này trước, tách khỏi phần mua thật.
6. Kiểm: mua thành công, huỷ, lỗi, đang chờ, chạm hai lần, khôi phục trên máy mới cùng tài khoản store, đã mua rồi, mất mạng với quyền đã lưu đệm.
7. Sau khi mua: quay lại đúng thao tác đang dở (trộn thêm mã, xuất PDF không watermark) và hoàn tất nó. Không làm mất bộ đề đang soạn.
8. Nếu chọn RevenueCat: dùng các skill `integrate-revenuecat`, `revenuecat-*` phần Flutter và MCP `revenuecat` (tắt mặc định). Nếu chọn `in_app_purchase`: theo tài liệu package đúng phiên bản qua Context7; xác minh giao dịch trên máy, không cần backend ở MVP.
9. Chế độ thử chứng minh hành vi giao diện. Chỉ sandbox (iOS) hoặc license tester (Google Play) trên build đủ điều kiện mới chứng minh tích hợp store. Thiếu tài khoản hoặc thiết bị thì ghi là chưa kiểm.
10. Không gửi nội dung đề, SBD hay điểm tới store, RevenueCat hay dịch vụ đo lường nào.
