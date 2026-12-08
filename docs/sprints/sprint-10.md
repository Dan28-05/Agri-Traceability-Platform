# Sprint 10 — NFR, kiểm thử tải, DR và nghiệm thu pilot

Kế hoạch Backend · Pilot Core Must

> Source: SRS v0.1 (Planned) — §4–5, §7–9 và Phụ lục A. Phân bổ sprint theo [lộ trình dự án](roadmap.md).

## Sprint Goal

Chứng minh tất cả Must qua fixture và phép đo, diễn tập khôi phục và chuẩn bị phát hành pilot đã duyệt.

## DB và ERD

Chạy restore từ bản sao, đối soát Lot, Recall, Audit và các DB sở hữu khác. Ghi RPO/RTO, phiên bản migration, vùng dữ liệu thiếu, đối soát CTE và watermark. [ERD Backend](../architecture/database-design.md)

## External API

Chạy regression toàn bộ External API/QR và đo tải theo §8.1. Đối chiếu lỗi trạng thái QR theo nghiệp vụ, bao gồm kết quả `UNKNOWN`.

## Internal API

Kiểm deadline, timeout/fail-safe, issuer/audience/mTLS, mất một nút broker, failover Lot và rollback canary. [Bảng hợp đồng](../api/api-contracts.md)

## CloudEvents

Hồi quy toàn bộ 23 loại v1 theo catalog, bao gồm khoảng trống, backoff, DLQ/replay, đối soát outbox và consumer contracts. [Catalog v1](../../contracts/events/catalog.md)

## Acceptance Criteria

| FR | UC | AC | NFR |
| --- | --- | --- | --- |
| FR-001–FR-030 (hồi quy) | UC-01–UC-07 | AC-01–AC-13 | NFR-01–NFR-15 |

Chạy đủ AC, báo cáo nền/đỉnh NFR, diễn tập chốt khẩn, DR, canary rollback và bộ bằng chứng bàn giao §9.2. [Bằng chứng nghiệm thu](../acceptance/traceability.md)

## Exit Gate

Chủ nghiệp vụ và QA xác nhận Must; vận hành nộp bài tải/khôi phục; kiểm toán verify gói mẫu; trưởng QA và RC ký diễn tập trước khi triển khai pilot.

Ghi kết quả lệnh kiểm, link review hợp đồng/migration và quyết định nghiệm thu vào hồ sơ sprint khi thực thi.
