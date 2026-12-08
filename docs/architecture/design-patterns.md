# Mẫu thiết kế Backend

## Thiết kế mục tiêu

> Source: SRS v0.1 (Planned) — §3.3, §6.4, §7.1, INT-01–INT-06, ADR-02 và ADR-03.

### Transactional Outbox và Inbox

Xử lý sự kiện. Producer ghi miền nghiệp vụ và outbox cùng giao dịch rồi gửi theo cơ chế at least once. Consumer ghi inbox cùng tác động cục bộ, sau đó mới ACK. Dùng eventId để khử trùng, aggregateVersion để kiểm soát thứ tự và tham chiếu phụ thuộc khi cần. Người nhận giữ thông điệp thiếu phiên bản hoặc thiếu đối tượng tiên quyết trong hàng chờ có giới hạn. Retry có backoff và jitter. Thông điệp vượt ngân sách retry vào DLQ, có cảnh báo và công cụ replay giữ nguyên eventId. Tác vụ gọi ngoài dùng cùng khóa nghiệp vụ hoặc tra kết quả trước khi gửi lại. Sự cố broker giữ cho outbox tiếp tục tích lũy trong giới hạn dung lượng đã cấu hình.

Relay chỉ đánh dấu đã phát sau publisher confirm và định tuyến thành công. Consumer giữ inbox và tác động cục bộ trong cùng transaction. Replay giữ nguyên `source + id`. Dùng khóa tự nhiên hoặc mã lệnh cho các event khác nhau diễn đạt cùng ý định. Xem [INT-01 đến INT-06](../api/api-contracts.md#idempotency-thứ-tự-retry-và-dlq).

### Idempotency và optimistic concurrency

Lệnh ghi. Lệnh tạo tác động mang Idempotency-Key và operationId do bên gọi tạo trước lần gửi đầu tiên. Dịch vụ sở hữu lưu digest của phương thức, tài nguyên, chủ thể và payload chuẩn hóa cùng kết quả. Gửi lại cùng khóa và nội dung trả kết quả hoặc tiến độ đã lưu. Cùng khóa khác nội dung trả 409 IDEMPOTENCY_CONFLICT. Khóa HTTP được tra lại trong tối thiểu 30 ngày. Sổ lệnh của các tác động trọng yếu như biến đổi, chuyển tồn, kích hoạt thu hồi và đính chính tiếp tục giữ operationId theo thời hạn hồ sơ nghiệp vụ.

Phiên bản và phân trang. API lấy tài nguyên có thể trả ETag. Thao tác cập nhật trên phiên bản đã đọc phải gửi If-Match nếu endpoint yêu cầu. Thiếu điều kiện trả 428. Phiên bản đã đổi trả 412. Danh sách phả hệ hoặc phạm vi thu hồi dùng cursor gắn với phạm vi quyền, bộ lọc và snapshot. Mặc định 100 bản ghi, tối đa 500 mỗi trang. Quyền được kiểm tra lại khi truy xuất trang kế tiếp.

### Khóa theo thứ tự lotId

Giao dịch lô và giao nhận. Khi gộp hoặc tách, Lot khóa số dư đầu vào theo thứ tự lotId, kiểm tra quyền giữ hàng, phiên bản, khối lượng và trạng thái an toàn. Cùng giao dịch đó, dịch vụ trừ đầu vào, tạo đầu ra và cạnh phả hệ, rồi ghi outbox. Logistics lập yêu cầu giữ lượng có thời hạn và gọi xác nhận xuất tại thời điểm bàn giao. Lot trả cùng kết quả cho lần gửi lại cùng khóa và cùng nội dung. Khi timeout, Logistics tra trạng thái lệnh trước khi tiếp tục. Nếu đã xảy ra bàn giao vật lý, hệ thống đối soát bằng sự kiện nghiệp vụ mới. Khi hàng đến nơi, hàng có thể được ghi nhận trong kho chờ, sau đó QA mới quyết định giải phóng dựa trên bằng chứng chất lượng.

### Network Gate và Recall Barrier

Thu hồi và thao tác đồng thời. Recall giữ hồ sơ ở PENDING_ACTIVATION cho đến khi Lot xác nhận mở chốt. Trong pilot, Lot dùng chốt theo mạng truy xuất trong giai đoạn chưa khoanh đủ phạm vi. Giao dịch ghi gộp, tách, xuất, bán hoặc xác nhận chuyển giao kiểm tra chốt dưới khóa chia sẻ. Giao dịch mở chốt lấy khóa độc quyền theo cùng thứ tự khóa. Thao tác đã commit trước chốt được tính vào phạm vi truy xuôi và danh sách điểm nhận. Thao tác đến sau chốt bị từ chối. Khi Lot đã tính, ghi và xác nhận khóa theo từng lô, chốt tạm mới được dỡ. Chốt của các vụ chồng lấn được quản lý độc lập. Nếu Lot chưa phản hồi, giao diện báo lệnh chưa được xác nhận và kích hoạt quy trình liên lạc khẩn. Các điểm mất kết nối áp dụng chế độ dừng giao hoặc bán theo quy trình vận hành.

### Append-only hash chain và WORM checkpoint

Bằng chứng chống sửa. Sự kiện quan trọng có payload chuẩn hóa, nguồn, phiên bản lược đồ, thời điểm thực tế, thời điểm ghi nhận và mã đính chính nếu có. Audit cấp số thứ tự liên tục theo stream của mạng và tính hash bao phủ cả payload, số thứ tự và hash trước đó. Checkpoint định kỳ ký dải thứ tự, hash cuối và hash checkpoint trước. Manifest tham chiếu phiên bản object đã được khóa lưu giữ. Kết quả ANCHORED chỉ được trả sau khi đọc lại và xác minh thành công. Verifier đối chiếu sổ với checkpoint, bản ghi nguồn và watermark do từng producer công bố để phát hiện cả trường hợp mất đoạn cuối hoặc thiếu sự kiện từ nguồn. Cần giữ lịch sử khóa công khai để xác minh sau khi luân chuyển khóa. Bằng chứng chưa được neo giữ trạng thái chờ. Nếu mất cả dữ liệu nguồn lẫn bản sao độc lập trước lần đối chiếu đầu tiên, khả năng xác định chính xác bản ghi đã mất bị giới hạn.

## Căn cứ trong repo

| Mẫu | Bằng chứng hiện có |
| --- | --- |
| Outbox/inbox và sổ idempotency | DDL bootstrap theo [thiết kế dữ liệu](database-design.md). Relay, xử lý inbox, lưu kết quả lệnh và xác nhận broker là phần kế hoạch. |
| Correlation và lỗi | [Middleware dùng chung](../../backend/src/BuildingBlocks/AgriTrace.BuildingBlocks/Web/ServiceBootstrapExtensions.cs) và [Problem Details factory](../../backend/src/BuildingBlocks/AgriTrace.BuildingBlocks/Errors/AgriTraceProblemFactory.cs). |
| Messaging và WORM local | [RabbitMQ definitions](../../infra/rabbitmq/definitions.json), [MinIO trong Compose](../../infra/docker-compose.yml). Worker, giao dịch chốt và verifier được nghiệm thu theo kế hoạch sprint. |
