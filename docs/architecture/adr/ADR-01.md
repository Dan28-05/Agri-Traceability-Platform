# ADR-01 — Microservices

> Source: SRS v0.1 (Planned) — §3.2

## Quyết định dự kiến trong SRS

Tách tám dịch vụ vì có ba đường tải cần cách ly cụ thể. Telemetry có tải ghi nhiều mẫu và dồn tải sau khi thiết bị nối lại. QR có tải đọc Internet biến động và lịch phát hành riêng. Thu hồi, tồn và giao nhận cần tài nguyên ổn định để xử lý lệnh khẩn cấp. Audit còn cần tách quyền quản trị.

## Phương án đã xem xét và hệ quả

Modular monolith giảm chi phí triển khai ban đầu và dùng được giao dịch nội bộ. Với một deployment và tài nguyên ghi dùng chung, việc nâng cấp AI hoặc dồn mẫu cảm biến vẫn có thể ảnh hưởng đường thu hồi. Bổ sung worker, kho riêng và đơn vị triển khai riêng cho các tải này sẽ dẫn đến phần lớn ranh giới đang đề xuất. Chi phí chấp nhận được là hợp đồng phiên bản, vận hành broker và đối soát giữa dịch vụ.
