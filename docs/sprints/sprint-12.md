# Sprint 12 — Tính năng mở rộng Could

Kế hoạch Backend · Value-added Could

> Source: SRS v0.1 (Planned) — §4–5, §7–9 và Phụ lục A. Phân bổ sprint theo [lộ trình dự án](roadmap.md).

## Sprint Goal

Đánh giá giá trị của xếp hạng rủi ro, điểm nhà cung cấp và tín hiệu QR với dữ liệu đủ chất lượng và cơ chế tắt riêng.

## DB và ERD

Lưu cửa sổ và phiên bản mô hình/chính sách xếp hạng. Tách dữ kiện tín hiệu QR khỏi dữ liệu công bố; lưu dữ liệu tổng hợp có giới hạn và truy vết. [ERD Backend](../architecture/database-design.md)

## External API

`GET /quality-risk-rankings`, `GET /suppliers/{id}/scorecard`, `GET /qr-signals`. Yêu cầu quyền và cờ bật theo tính năng, kèm phiên bản hoặc cửa sổ số liệu.

## Internal API

Đối soát nguồn Quality/AI/Trace theo quyền và quota. Tín hiệu chỉ chuyển vào hàng kiểm tra, quyết định QA tiếp tục được ghi ở miền sở hữu. [Bảng hợp đồng](../api/api-contracts.md)

## CloudEvents

Xem xét nhu cầu bổ sung schema cho luồng mở rộng qua INT-06, kiểm tương thích v1 và giữ catalog baseline để hồi quy. [Catalog v1](../../contracts/events/catalog.md)

## Acceptance Criteria

| FR | UC | AC | NFR |
| --- | --- | --- | --- |
| FR-034, FR-036, FR-038 | UC-03, UC-05 (luồng liên quan) | AC-09, AC-13 (hồi quy); bộ mở rộng §9.2 | NFR-10, NFR-11, NFR-13, NFR-14, NFR-15 |

Đối chứng xếp hạng theo thời gian, kiểm cỡ mẫu tối thiểu của scorecard, và phân biệt sao chép QR với nhiều lượt quét hợp lệ. [Bằng chứng nghiệm thu](../acceptance/traceability.md)

## Exit Gate

Có báo cáo đánh giá dữ liệu, độ hữu ích và sai số, test quyền riêng tư và phương án vô hiệu hóa từng cờ độc lập.

Ghi kết quả lệnh kiểm, link review hợp đồng/migration và quyết định nghiệm thu vào hồ sơ sprint khi thực thi.
