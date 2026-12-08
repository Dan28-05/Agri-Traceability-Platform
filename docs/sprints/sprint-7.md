# Sprint 7 — Trace Portal và phát hành QR

Kế hoạch Backend · Pilot Core Must

> Source: SRS v0.1 (Planned) — §4–5, §7–9 và Phụ lục A. Phân bổ sprint theo [lộ trình dự án](roadmap.md).

## Sprint Goal

Quản lý công bố và lịch sử QR; xác minh trạng thái tại Lot mỗi lượt quét và chỉ trả trường đã được duyệt.

## DB và ERD

Thêm `TRACE_VIEW`, `PUBLICATION`, `QR_BINDING`. Dùng unique cho public key và constraint có điều kiện cho binding hoạt động của lô, giữ lịch sử thay mã. [ERD Backend](../architecture/database-design.md)

## External API

Luồng tạo và duyệt công bố, `POST /qr-bindings/{id}/reprints`, `GET /q/{publicKey}` và `GET /trace/{publicKey}`. Xác minh quyền đối tác theo giao dịch.

## Internal API

`GET /internal/v1/lots/{id}/safety` với ngân sách 350 ms. Giữ hồ sơ chờ nếu chưa xác minh đủ điều kiện; QR dùng `no-store` cho trạng thái động. [Bảng hợp đồng](../api/api-contracts.md)

## CloudEvents

`vn.agritrace.trace.QrPublicationApproved.v1`, `vn.agritrace.trace.QrBindingChanged.v1`; nhận neo bằng chứng và thay đổi an toàn theo catalog. [Catalog v1](../../contracts/events/catalog.md)

## Acceptance Criteria

| FR | UC | AC | NFR |
| --- | --- | --- | --- |
| FR-016–FR-018, FR-021 (phần Trace) | UC-02, UC-05 | AC-05, AC-09, AC-11, AC-13 (phần Trace) | NFR-01, NFR-10, NFR-11, NFR-13 |

Kiểm QR chờ neo, in lại/thay mã, projection cũ và nguồn Lot gián đoạn. Giữ cảnh báo đã công bố, gắn thời điểm xác minh, kiểm không lộ trường ngoài phạm vi. [Bằng chứng nghiệm thu](../acceptance/traceability.md)

## Exit Gate

Có bằng chứng công bố và thu hồi quyền, kiểm cache và trạng thái `UNKNOWN`, bộ contract nội bộ của Trace → Lot tích hợp được.

Ghi kết quả lệnh kiểm, link review hợp đồng/migration và quyết định nghiệm thu vào hồ sơ sprint khi thực thi.
