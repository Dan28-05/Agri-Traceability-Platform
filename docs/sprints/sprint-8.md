# Sprint 8 — Thu hồi khẩn cấp và đối soát phạm vi

Kế hoạch Backend · Pilot Core Must

> Source: SRS v0.1 (Planned) — §4–5, §7–9 và Phụ lục A. Phân bổ sprint theo [lộ trình dự án](roadmap.md).

## Sprint Goal

Bảo đảm Lot xác nhận chốt trước khi hiển thị thu hồi có hiệu lực, áp khóa đúng phạm vi và đối soát lượng trước khi đóng.

## DB và ERD

Lot giữ `NETWORK_GATE`, `RECALL_BARRIER`, `LOT_SAFETY_LOCK`. Recall giữ case/scope/item/recipient/action, với khóa ghép case, phiên bản, lô, điểm nhận. Tách chốt các vụ chồng lấn. [ERD Backend](../architecture/database-design.md)

## External API

Tạo, duyệt, tra phạm vi, ghi hành động tại điểm nhận và đóng vụ việc. Trả HTTP 202 cho kích hoạt đang chờ, dùng If-Match khi đóng và bước hậu kiểm RC theo SoD.

## Internal API

`POST /internal/v1/recall-barrier-commands`, các API `/internal/v1/recall-cases/{caseId}/scope-runs` và `/scopes/{version}` trên cùng tài nguyên. Tra lệnh sau timeout, giữ chốt tới khi mọi khóa phạm vi đã được xác nhận. [Bảng hợp đồng](../api/api-contracts.md)

## CloudEvents

`vn.agritrace.recall.RecallApproved.v1`, `vn.agritrace.lot.RecallBarrierActivated.v1`, `vn.agritrace.lot.RecallScopeApplied.v1`, `vn.agritrace.recall.RecallNoticeQueued.v1`, `vn.agritrace.recall.RecallDispositionRecorded.v1`, `vn.agritrace.recall.RecallClosed.v1`. [Catalog v1](../../contracts/events/catalog.md)

## Acceptance Criteria

| FR | UC | AC | NFR |
| --- | --- | --- | --- |
| FR-019–FR-022, FR-029, FR-030 | UC-06, UC-07 | AC-07, AC-08, AC-09, AC-10 | NFR-04, NFR-05, NFR-07, NFR-12 |

Diễn tập fixture A1, lệnh xuất cạnh tranh, worker dừng sau commit, chốt chồng lấn, cảnh báo QR, giao nhận muộn và đối soát lượng đã hủy để tránh tính trùng. [Bằng chứng nghiệm thu](../acceptance/traceability.md)

## Exit Gate

Chứng minh không có lệnh bị khóa được commit sau mốc chốt, tái lập phạm vi và thông báo, đo baseline T0 → chốt/phạm vi theo NFR-04.

Ghi kết quả lệnh kiểm, link review hợp đồng/migration và quyết định nghiệm thu vào hồ sơ sprint khi thực thi.
