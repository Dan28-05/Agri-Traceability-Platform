# ADR-03 — Đồng bộ và bất đồng bộ

> Source: SRS v0.1 (Planned) — §3.2

## Quyết định dự kiến trong SRS

REST đồng bộ cho thao tác cần biết ngay kết quả của chủ sở hữu, gồm xác nhận xuất, mở chốt và đọc trạng thái an toàn. RabbitMQ cho phân phối sự kiện, tác vụ AI, ghi bằng chứng và cập nhật bản chiếu. Dùng transactional outbox/inbox và process manager lưu trạng thái cho giao nhận, thu hồi.

## Phương án đã xem xét và hệ quả

Chuỗi REST cho mọi bước sẽ khuếch đại lỗi và độ trễ. Event-only có thể để quầy bán dùng bản chiếu đã chậm hơn lệnh thu hồi. Với RabbitMQ, cấu hình publisher confirms, quorum queues và dead-letter có xác nhận cho luồng trọng yếu. Kafka phù hợp hơn khi cần replay dài hạn và nhiều luồng phân tích độc lập. Pilot giữ nhật ký nguồn cần thiết cho replay và ưu tiên quản lý hàng đợi theo tác vụ. RabbitMQ Quorum Queues
