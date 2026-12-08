# Sprint 6 — Audit, checkpoint WORM, đính chính và DLQ

Kế hoạch Backend · Pilot Core Must

> Source: SRS v0.1 (Planned) — §4–5, §7–9 và Phụ lục A. Phân bổ sprint theo [lộ trình dự án](roadmap.md).

## Sprint Goal

Tạo và kiểm chứng bằng chứng độc lập với dữ liệu nguồn, giữ quy trình đính chính và replay có truy vết.

## DB và ERD

Thêm `AUDIT_STREAM`, `AUDIT_ENTRY`, `CHECKPOINT`. Dùng khóa ghép stream/sequence, lưu canonical payload, hash trước, chữ ký và object version; luồng đính chính giữ tham chiếu về sự kiện nguồn. [ERD Backend](../architecture/database-design.md)

## External API

`POST /audit/verifications`, `POST /audit/exports`, `GET /audit/exports/{id}`, `POST /business-events/{id}/corrections`. Kiểm quyền và thời hạn tải gói bằng chứng.

## Internal API

Audit verifier đọc watermark và facts của producer qua `/internal/v1/evidence-watermarks/{networkId}` và `/internal/v1/evidence-facts?after={position}`. [Bảng hợp đồng](../api/api-contracts.md)

## CloudEvents

`vn.agritrace.audit.EvidenceAnchored.v1`, `vn.agritrace.audit.AuditIntegrityMismatch.v1`, `vn.agritrace.common.BusinessEventCorrected.v1`. Kiểm DLQ/retention và replay giữ event ID. [Catalog v1](../../contracts/events/catalog.md)

## Acceptance Criteria

| FR | UC | AC | NFR |
| --- | --- | --- | --- |
| FR-023–FR-026, FR-029, FR-030 | UC-04 | AC-05, AC-06, AC-12 | NFR-06, NFR-09, NFR-11, NFR-12, NFR-15 |

AC-05 giữ `PENDING_ANCHOR` khi WORM gián đoạn; AC-06 phát hiện sai lệch trên fixture; AC-12 kiểm replay sau khi phục hồi điều kiện tiên quyết. [Bằng chứng nghiệm thu](../acceptance/traceability.md)

## Exit Gate

Verifier độc lập xác minh gói thử, kiểm việc đọc lại object/checkpoint và watermark. Lưu bằng chứng fault injection cho WORM, signer, consumer và DLQ.

Ghi kết quả lệnh kiểm, link review hợp đồng/migration và quyết định nghiệm thu vào hồ sơ sprint khi thực thi.
