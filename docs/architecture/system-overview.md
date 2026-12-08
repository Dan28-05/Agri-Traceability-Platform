# Tổng quan hệ thống và ranh giới miền

> Source: SRS v0.1 (Planned) — §3.1, §3.3–3.4

## Tám bounded contexts và quyền sở hữu dữ liệu

Đề xuất tám microservices triển khai độc lập. Ranh giới giao dịch quan trọng nhất nằm ở Lot and Lineage. Dịch vụ này sở hữu cả tồn theo lô, phả hệ và chốt an toàn. Nhờ đó, một lần gộp lô, xác nhận xuất hoặc mở chốt thu hồi có thể được quyết định bằng giao dịch cục bộ, kể cả khi các dịch vụ đang xử lý sự kiện ở tốc độ khác nhau.

| Bounded Context / Microservice | Dữ liệu có thẩm quyền | Ranh giới và lý do tách |
| --- | --- | --- |
| Farm Compliance · miền hỗ trợ | Plot, CropCycle, FarmActivity, HarvestApproval, Certificate, phiên bản chính sách PHI | Vòng đời mùa vụ, hồ sơ đầu vào và kiểm duyệt thay đổi theo loại cây và yêu cầu thị trường. Phát sự kiện thu hoạch đã duyệt để tạo lô gốc. |
| Lot and Lineage · miền lõi | Lot, LotBalance, Transformation, đầu vào/đầu ra phả hệ, StockMovement, Reservation, trạng thái an toàn và phạm vi thu hồi đã áp dụng | Gộp, tách, tồn khả dụng, chuyển quyền giữ hàng và khóa an toàn cùng chịu các bất biến khối lượng và đồng thời. Giữ các bất biến đó trong một DB. |
| Logistics · miền hỗ trợ | Shipment, Compartment, manifest, lịch trình, dự định bàn giao và bằng chứng giao nhận | Điều phối chuyến và tài xế có vòng đời riêng. Lot xác nhận phần thay đổi tồn và bên giữ hàng. Logistics duy trì tiến độ thực thi và đối soát khi chưa có kết quả từ Lot. |
| Quality and Telemetry · miền hỗ trợ | DeviceAssignment, Reading, QualityProfile, Excursion, Inspection, khiếu nại và quyết định chất lượng | Luồng ghi cảm biến cao và có thể đến muộn. Dịch vụ đánh giá quy tắc, lưu quyết định QA và yêu cầu Lot áp dụng khóa hoặc giải phóng có kiểm soát. |
| Trace Portal · miền hỗ trợ | QrBinding, phiên bản công bố và bản chiếu hành trình công khai/đối tác | Lưu lượng công khai tăng đột biến theo đợt in tem hoặc chiến dịch. Bản chiếu phục vụ truy ngược. Trạng thái an toàn hiện hành lấy trực tiếp từ Lot. |
| Recall · miền lõi | RecallCase, lệnh đã phê duyệt, phạm vi phiên bản, thông báo, xác nhận, xử lý và đối soát vụ việc | Quy trình ứng cứu, liên lạc và đóng hồ sơ độc lập với ghi tồn. Lấy phạm vi phả hệ và điểm giữ hàng từ Lot. Duy trì trách nhiệm và bằng chứng theo từng bên nhận. |
| Audit Evidence · miền dùng chung | LedgerEntry, SignedCheckpoint, mismatch, kết quả verify và gói kiểm toán | Ranh giới tin cậy, vòng đời lưu giữ và quyền quản trị riêng. Gián đoạn ghi bằng chứng được xử lý bằng trạng thái chờ kiểm toán tại miền nghiệp vụ. |
| AI Advisory · miền hỗ trợ | Kết quả trích xuất, phiên bản mô hình, bộ đánh giá, kết quả dự báo và nguồn trích dẫn | Tải suy luận, chi phí và chu kỳ phát hành mô hình khác tải giao dịch. Nhận đầu vào giới hạn và trả khuyến nghị có căn cứ cho dịch vụ gọi. |

## Context map và Database-per-Service

Context map. Farm là nguồn của hồ sơ thu hoạch đã duyệt. Lot là nguồn của lô, phả hệ, tồn và khóa an toàn. Logistics gửi yêu cầu ghi nhận chuyển giao cho Lot, đồng thời phát manifest để Quality gắn dữ liệu cảm biến. Quality gửi quyết định áp dụng hoặc gỡ khóa qua hợp đồng của Lot. Recall sở hữu lệnh nghiệp vụ và yêu cầu Lot thực thi chốt. Trace tổng hợp các sự kiện đã được công bố. Audit kiểm chứng các sự kiện cần lưu bằng chứng. Farm và Quality nhận gợi ý AI qua sự kiện. Trace gọi AI cho phiên hỏi đáp tùy chọn.

Database-per-Service. Từng service có database, database principal, migration và quyền backup riêng. Có thể đặt một số database trên cùng cụm PostgreSQL trong pilot. Cụm ghi telemetry và tải đọc QR có quota và pool riêng để giữ tài nguyên cho giao dịch lô. Dịch vụ dùng ID tham chiếu và phiên bản hợp đồng khi nhận dữ liệu từ miền khác. Mọi khóa ngoại và join nghiệp vụ trực tiếp nằm trong database của chủ sở hữu. Keycloak, API Gateway, RabbitMQ và nền tảng giám sát là hạ tầng dùng chung.

## Cơ chế nhất quán, phục hồi và toàn vẹn

Giao dịch lô và giao nhận. Khi gộp hoặc tách, Lot khóa số dư đầu vào theo thứ tự lotId, kiểm tra quyền giữ hàng, phiên bản, khối lượng và trạng thái an toàn. Cùng giao dịch đó, dịch vụ trừ đầu vào, tạo đầu ra và cạnh phả hệ, rồi ghi outbox. Logistics lập yêu cầu giữ lượng có thời hạn và gọi xác nhận xuất tại thời điểm bàn giao. Lot trả cùng kết quả cho lần gửi lại cùng khóa và cùng nội dung. Khi timeout, Logistics tra trạng thái lệnh trước khi tiếp tục. Nếu đã xảy ra bàn giao vật lý, hệ thống đối soát bằng sự kiện nghiệp vụ mới. Khi hàng đến nơi, hàng có thể được ghi nhận trong kho chờ, sau đó QA mới quyết định giải phóng dựa trên bằng chứng chất lượng.

Thu hồi và thao tác đồng thời. Recall giữ hồ sơ ở PENDING_ACTIVATION cho đến khi Lot xác nhận mở chốt. Trong pilot, Lot dùng chốt theo mạng truy xuất trong giai đoạn chưa khoanh đủ phạm vi. Giao dịch ghi gộp, tách, xuất, bán hoặc xác nhận chuyển giao kiểm tra chốt dưới khóa chia sẻ. Giao dịch mở chốt lấy khóa độc quyền theo cùng thứ tự khóa. Thao tác đã commit trước chốt được tính vào phạm vi truy xuôi và danh sách điểm nhận. Thao tác đến sau chốt bị từ chối. Khi Lot đã tính, ghi và xác nhận khóa theo từng lô, chốt tạm mới được dỡ. Chốt của các vụ chồng lấn được quản lý độc lập. Nếu Lot chưa phản hồi, giao diện báo lệnh chưa được xác nhận và kích hoạt quy trình liên lạc khẩn. Các điểm mất kết nối áp dụng chế độ dừng giao hoặc bán theo quy trình vận hành.

Xử lý sự kiện. Producer ghi miền nghiệp vụ và outbox cùng giao dịch rồi gửi theo cơ chế at least once. Consumer ghi inbox cùng tác động cục bộ, sau đó mới ACK. Dùng eventId để khử trùng, aggregateVersion để kiểm soát thứ tự và tham chiếu phụ thuộc khi cần. Người nhận giữ thông điệp thiếu phiên bản hoặc thiếu đối tượng tiên quyết trong hàng chờ có giới hạn. Retry có backoff và jitter. Thông điệp vượt ngân sách retry vào DLQ, có cảnh báo và công cụ replay giữ nguyên eventId. Tác vụ gọi ngoài dùng cùng khóa nghiệp vụ hoặc tra kết quả trước khi gửi lại. Sự cố broker giữ cho outbox tiếp tục tích lũy trong giới hạn dung lượng đã cấu hình.

Bằng chứng chống sửa. Sự kiện quan trọng có payload chuẩn hóa, nguồn, phiên bản lược đồ, thời điểm thực tế, thời điểm ghi nhận và mã đính chính nếu có. Audit cấp số thứ tự liên tục theo stream của mạng và tính hash bao phủ cả payload, số thứ tự và hash trước đó. Checkpoint định kỳ ký dải thứ tự, hash cuối và hash checkpoint trước. Manifest tham chiếu phiên bản object đã được khóa lưu giữ. Kết quả ANCHORED chỉ được trả sau khi đọc lại và xác minh thành công. Verifier đối chiếu sổ với checkpoint, bản ghi nguồn và watermark do từng producer công bố để phát hiện cả trường hợp mất đoạn cuối hoặc thiếu sự kiện từ nguồn. Cần giữ lịch sử khóa công khai để xác minh sau khi luân chuyển khóa. Bằng chứng chưa được neo giữ trạng thái chờ. Nếu mất cả dữ liệu nguồn lẫn bản sao độc lập trước lần đối chiếu đầu tiên, khả năng xác định chính xác bản ghi đã mất bị giới hạn.

AI và quan sát. Job trích xuất hồ sơ chạy bất đồng bộ để QA có thể duyệt thủ công khi dịch vụ AI lỗi. Hỏi đáp QR có timeout riêng và dùng FAQ đã duyệt khi thiếu nguồn hoặc quá hạn phản hồi. Mọi lệnh và sự kiện xuyên dịch vụ mang mã tương quan. Dashboard theo dõi độ trễ outbox, độ trễ bản chiếu, DLQ, tuổi checkpoint, mẫu cảm biến đến muộn và thời gian mở chốt thu hồi. Cảnh báo định tuyến đến chủ dịch vụ và người trực theo mức độ.

## Sơ đồ và quyết định

Cạnh liền biểu diễn gọi đồng bộ hoặc truy cập kho dữ liệu của chủ sở hữu. Cạnh chấm biểu diễn sự kiện hoặc telemetry. Các dịch vụ đăng ký sự kiện theo hợp đồng, vì vậy bus trong sơ đồ thể hiện kết nối hạ tầng dùng chung. Khối Mermaid được kiểm tra cú pháp cùng bộ sơ đồ tại Phần 6. Mermaid Flowchart Syntax

[Sơ đồ Mermaid](architecture-diagram.md) · [ADR](adr/README.md) · [API nội bộ](../api/api-contracts.md#internal-sync-api)
