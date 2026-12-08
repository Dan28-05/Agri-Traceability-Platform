# ADR-05 — AI hỗ trợ quyết định

> Source: SRS v0.1 (Planned) — §3.2

## Quyết định dự kiến trong SRS

Dùng OCR và bộ trích xuất trường cho hồ sơ. Dùng truy xuất nội dung đã duyệt, câu trả lời có nguồn và fallback định sẵn cho QR. Dự báo rủi ro là tính năng mở rộng, bắt đầu bằng mô hình có thể giải thích và đánh giá trên dữ liệu theo thời gian.

## Phương án đã xem xét và hệ quả

Nhập tay là fallback đầy đủ cho QA. FAQ cố định là baseline để đo giá trị của hỏi đáp. LLM đọc trực tiếp mọi tài liệu hoặc tự quyết định trạng thái hàng khó kiểm soát quyền dữ liệu, độ chính xác và thời gian phản hồi. AI triển khai riêng, bật theo tính năng và có thể quay lại phiên bản đã duyệt. NIST AI Risk Management Framework
