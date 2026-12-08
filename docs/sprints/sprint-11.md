# Sprint 11 — Tính năng mở rộng Should

Kế hoạch Backend · Value-added Should

> Source: SRS v0.1 (Planned) — §4–5, §7–9 và Phụ lục A. Phân bổ sprint theo [lộ trình dự án](roadmap.md).

## Sprint Goal

Phát hành các mở rộng ưu tiên theo cờ tính năng khi đã kiểm được dữ liệu, hợp đồng và quyền.

## DB và ERD

Bổ sung phiên bản chính sách PHI, hiệu lực/thu hồi chứng nhận, dữ liệu hạn dùng và index FEFO, hồ sơ khiếu nại, snapshot/profile EPCIS theo DB sở hữu. [ERD Backend](../architecture/database-design.md)

## External API

`PUT /phi-policies/{id}`, `POST /certificates`, `GET /inventory/fefo`, `POST /complaints` và `POST /epcis/exports`. Kiểm quyền, feature flag và phiên bản dữ liệu.

## Internal API

Đối chiếu PHI với luồng duyệt Farm, FEFO với tồn và trạng thái an toàn Lot, export EPCIS với snapshot đã cấp quyền. Dùng hợp đồng đọc đã duyệt cho mỗi nguồn. [Bảng hợp đồng](../api/api-contracts.md)

## CloudEvents

Giữ tương thích với 23 loại đã chốt. Dùng lại thông điệp theo nghiệp vụ có trong catalog, review schema và consumer khi đề xuất thêm event mở rộng. [Catalog v1](../../contracts/events/catalog.md)

## Acceptance Criteria

| FR | UC | AC | NFR |
| --- | --- | --- | --- |
| FR-031, FR-032, FR-033, FR-035, FR-037 | UC-01, UC-03, UC-05; hồi quy UC-06 | AC-01, AC-11 (hồi quy); bộ mở rộng §9.2 | NFR-05, NFR-10, NFR-11, NFR-15 |

Kiểm PHI nhiều lần xử lý, chứng nhận đổi hiệu lực, thứ tự FEFO khi cùng hạn, khiếu nại chưa xác minh và bộ schema EPCIS theo §9.2. [Bằng chứng nghiệm thu](../acceptance/traceability.md)

## Exit Gate

Mỗi cờ tính năng có dữ liệu và test tương ứng, SRS Should và hồi quy Must được ký trước khi bật.

Ghi kết quả lệnh kiểm, link review hợp đồng/migration và quyết định nghiệm thu vào hồ sơ sprint khi thực thi.
