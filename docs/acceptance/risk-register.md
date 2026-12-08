# Sổ đăng ký rủi ro

> Source: SRS v0.1 (Planned) — §9.3

Chấm khả năng × ảnh hưởng trên thang 1–5. Mức 1–4 là Thấp, 5–9 là Trung bình, 10–15 là Cao và 16–25 là Rất cao. Điểm dưới đây là đánh giá ban đầu để ưu tiên thử nghiệm và phân công xử lý.

| Mã / loại | Rủi ro và dấu hiệu phát hiện | Điểm | Giảm thiểu / chủ sở hữu |
| --- | --- | --- | --- |
| R-01 · Nghiệp vụ | Nhập nhầm mã lô hoặc cân sai. Tỷ lệ đính chính tăng hoặc căn cứ cân thiếu. | 4 × 5 = 20 · Rất cao | Quét mã tại nguồn và đích, kiểm cân theo chính sách, áp dụng hai người với hồ sơ quan trọng. Phân tích mẫu đính chính theo cơ sở. QA và sơ chế. |
| R-02 · Nghiệp vụ | Hàng đã trộn nhưng sự kiện gộp chưa được ghi. Lô thành phẩm không có đủ quãng phả hệ. | 3 × 5 = 15 · Cao | Chặn phát hành khi thiếu bằng chứng biến đổi, đối chiếu ca sản xuất với cân và lịch sử tồn. Diễn tập truy ngược từ tem bán lẻ. Trưởng sơ chế. |
| R-03 · Nghiệp vụ | Cửa hàng thao tác ngoài hệ thống khi mất kết nối. Số ghi bán thực tế lệch hoặc thông báo chưa được xác nhận. | 4 × 5 = 20 · Rất cao | Quy trình dừng bán/giao, khu cách ly, người trực theo đầu mối và phương án liên lạc khẩn. Đối soát giao dịch ngoài kết nối theo phiếu và thời điểm. Chỉ huy thu hồi và bán lẻ. |
| R-04 · Nghiệp vụ | Bằng chứng khoanh nhầm phạm vi, dẫn đến bỏ sót nhánh hoặc thu hồi rộng hơn cần thiết. | 3 × 5 = 15 · Cao | Duyệt DAG có đường lan truyền, lưu căn cứ loại nhánh, giữ chốt tạm đến khi đủ phạm vi và lập phiên bản mới cho bằng chứng phát sinh. QA và Recall. |
| R-05 · Nghiệp vụ | Kết quả an toàn thể hiện sai do ngưỡng PHI hoặc chính sách bảo quản cũ. | 3 × 5 = 15 · Cao | Chính sách có phiên bản và hiệu lực theo mặt hàng, cơ sở và thị trường. Bắt buộc người sở hữu chính sách phê duyệt thay đổi và chạy fixture hồi quy. Trưởng QA. |
| R-06 · Nghiệp vụ | Tem được sao chép hoặc dùng lại. Kiểu quét bất thường và khiếu nại tăng. | 3 × 4 = 12 · Cao | Liên kết mã với lô và lịch sử phát hành, dùng tín hiệu tổng hợp để điều tra và hỗ trợ thay mã. Với hàng cần xác thực từng tem, đánh giá pilot serial riêng. Chủ sản phẩm và QA. |
| R-07 · Kỹ thuật | Replay hoặc đồng thời gây trừ tồn hai lần. Đối soát movement và balance lệch. | 3 × 5 = 15 · Cao | Khóa giao dịch theo thứ tự xác định, khóa duy nhất nghiệp vụ, inbox/outbox và fault injection trước/sau commit. Đội Lot. |
| R-08 · Kỹ thuật | Broker, consumer hoặc projection chậm ngay khi thu hồi. Lag tăng hoặc scope cập nhật muộn. | 4 × 5 = 20 · Rất cao | Chốt đồng bộ tại Lot, QR đọc an toàn trực tiếp, hàng đợi ưu tiên tác vụ trọng yếu, cảnh báo lag và cơ chế replay. Lot, Recall và SRE. |
| R-09 · Kỹ thuật | KMS, WORM hoặc watermark không sẵn sàng. Tồn đọng bản ghi chờ neo. | 3 × 5 = 15 · Cao | Tách quyền kho và ký, cảnh báo quá hạn, giữ cổng phát hành, sao lưu khóa công khai và diễn tập phục hồi. Giữ quy trình thu hồi hoạt động trong khi bằng chứng đang chờ. Audit và SRE. |
| R-10 · Kỹ thuật | Mẫu cảm biến đến muộn, gán sai khoang hoặc thiết bị khai sai thời gian. | 4 × 4 = 16 · Rất cao | Lịch sử gán theo khoảng hiệu lực, kiểm lệch đồng hồ, phát hiện mất mẫu, đối chiếu bằng chứng giao nhận và kiểm tra thực địa khi có tranh chấp. Quality và Logistics. |
| R-11 · Kỹ thuật | AI đề xuất sai hoặc lộ nội dung ngoài phạm vi công bố. | 3 × 5 = 15 · Cao | Truy xuất theo danh sách nguồn, xác minh trích dẫn, fallback, người duyệt và bộ thử câu hỏi vượt quyền. Theo dõi chất lượng từng bản mô hình. AI, QA và bảo mật. |
| R-12 · Kỹ thuật | Bản khôi phục sau thảm họa thiếu chuyển giao hoặc lệnh thu hồi mới nhất. | 2 × 5 = 10 · Cao | Giữ chế độ an toàn khi phục hồi, đối chiếu watermark với hồ sơ bên nhận và checkpoint, chỉ mở lại phát hành sau khi xác minh vùng dữ liệu mất. SRE, Recall và kiểm toán. |
| R-13 · Kỹ thuật | Tải QR hoặc dữ liệu cảm biến dồn làm bão hòa cơ sở dữ liệu. Latency hoặc CPU vượt ngưỡng cùng lúc với lệnh khẩn. | 4 × 4 = 16 · Rất cao | Cô lập pool, quota và replica theo dịch vụ, giới hạn tải nguồn công khai, giữ tài nguyên cho giao dịch Lot, chạy diễn tập tải đỉnh kết hợp thu hồi. SRE và chủ dịch vụ. |
