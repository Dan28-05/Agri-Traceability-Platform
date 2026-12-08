# Sprint 4 — Vận tải, Đặt giữ & Bàn giao (`UC-03` phần vận chuyển)

> **Phạm vi:** Backend · Pilot Core (`Must`) · **FE song hành:** FE Sprint 3 (Màn hình Sơ chế/Biến đổi lô, Phả hệ & Tồn kho)  
> **Trạng thái:** PLANNED — **Owner:** Solo Dev — **Dates:** `<YYYY-MM-DD → YYYY-MM-DD>`  
> **Source:** SRS v0.1 (Planned) — §4–6, §7.2–7.4 (`UC-03`, `BR-008`, `BR-009`) · [Lộ trình tổng](roadmap.md)

## 1. Sprint Goal
Triển khai trọn vẹn service `Logistics` và đồng bộ chuyển quyền giữ hàng với `LotLineage`: lập chuyến, quản lý phiên bản manifest & khoảng gán thiết bị, đặt giữ lượng có thời hạn, xác nhận xuất/nhận (đủ/thiếu/thừa/cách ly), hỗ trợ bàn giao báo muộn và tự đối soát an toàn khi mất phản hồi timeout.

## 2. Entry Checklist
- [ ] Sprint 3 hoàn tất (`LotLineage` đã chạy xanh tồn kho, phả hệ và cổng an toàn)
- [ ] Cắm `BuildingBlocks` (SQL Migration, Auth/RBAC, Outbox/Inbox, Service JWT client) vào `Logistics`

## 3. Bảng Task chi tiết

| ID | Tên Task | Nơi làm chính | Xong khi nào (Acceptance Criteria) | Trạng thái |
|---|---|---|---|---|
| **S4-01** | Migration DB `logistics_db` & `reservation` tại `lot_db` | `Logistics`, `LotLineage` | Tạo `shipment`, `manifest_version`, `manifest_line`, `handover` ở `logistics_db` và `reservation` ở `lot_db`; chạy sạch trên DB mới | TODO |
| **S4-02** | Internal API đặt giữ & chuyển quyền giữ hàng tại `Lot` | `LotLineage` | Chạy được `POST /internal/v1/inventory/reservations` và `POST /internal/v1/custody-commands` (`DISPATCH`, `RECEIVE`, `RECORD_LATE_FACT`) với Service JWT, `operationId` và timeout 1.500 ms | TODO |
| **S4-03** | Job tự động giải phóng lượng đặt giữ hết hạn | `LotLineage` | `BackgroundService` định kỳ tìm `reservation` quá `expires_at` đang `ACTIVE`, trả lượng `reserved_g` về khả dụng và chuyển trạng thái `EXPIRED` | TODO |
| **S4-04** | API lập chuyến & phát hành phiên bản Manifest | `Logistics` | Chạy được `POST /api/v1/shipments` và `POST /api/v1/shipments/{id}/manifests`; sửa lô hoặc thiết bị khi chuyến chạy tự tăng `manifestVersion` + mốc hiệu lực mới và phát `ManifestPublished.v1` | TODO |
| **S4-05** | API đặt giữ & xác nhận xuất kho (`departures`) | `Logistics` | `POST .../reservations` và `POST .../departures` gọi đồng bộ sang `Lot`; chỉ đổi trạng thái chuyến sang `DISPATCHED` khi Lot commit thành công; khi timeout trả `202` và tra lại theo `operationId` | TODO |
| **S4-06** | API xác nhận bàn giao (`receipts`) & báo muộn (`RECORD_LATE_FACT`) | `Logistics` | `POST .../receipts` xử lý đủ 5 nhánh: nhận đủ, nhận thiếu (giữ chênh lệch đối soát), nhận thừa (vào ngoại lệ), từ chối, nhận cách ly; hỗ trợ báo muộn; phát `HandoverEvidenceRecorded.v1` | TODO |
| **S4-07** | Đồng bộ sự kiện `StockMovementCommitted` & cập nhật OpenAPI | `Logistics`, `contracts/` | `Logistics` lắng nghe `StockMovementCommitted.v1` để đối soát tiến độ giao nhận; cập nhật đầy đủ endpoint vào `external-v1.yaml` và `internal-v1.yaml` | TODO |
| **S4-08** | Integration Tests giao nhận, timeout & bàn giao báo muộn | `backend/tests/` | Pass test: đặt giữ → xuất → nhận đủ/thiếu/thừa/cách ly, hết hạn đặt giữ, giả lập timeout giữa `Logistics → Lot` vẫn đối soát đúng bằng `operationId`, và bàn giao báo muộn không mất tồn | TODO |

## 4. Mô tả chi tiết từng Task

* **S4-01 — Migration SQL (`002_logistics_domain.sql` & `004_lot_reservations.sql`):**
  * `logistics_db`: tạo 4 bảng theo ERD A.11 (`shipment`, `manifest_version`, `manifest_line`, `handover` có `custody_command_ref` để đối soát `operationId`).
  * `lot_db`: tạo bảng `reservation` theo ERD A.10.
* **S4-02 — Internal API trên `LotLineage` (`FR-009`, `FR-010`, `BR-006`, `BR-008`):**
  * `POST /internal/v1/inventory/reservations`: kiểm tra tồn khả dụng + cổng an toàn, cộng `reserved_g` (chưa chuyển quyền giữ hàng).
  * `POST /internal/v1/custody-commands`:
    * `DISPATCH`: trừ tồn tại cơ sở nguồn, chuyển lượng vào vị trí `IN_TRANSIT:<shipmentId>`, ghi `stock_movement`.
    * `RECEIVE`: trừ `IN_TRANSIT`, cộng vào cơ sở đích (hoặc `quarantined_g` nếu đang có khóa an toàn / thiếu bằng chứng bảo quản).
    * `RECORD_LATE_FACT`: ghi nhận bàn giao đã xảy ra trong quá khứ (`occurredAt` < `recordedAt`), đưa vào khu cách ly nếu có chốt/khóa thu hồi.
* **S4-03 — Giải phóng Reservation hết hạn:**
  * Tránh trường hợp đặt giữ xong hủy chuyến làm "chết" tồn kho khả dụng (`BR-006`).
* **S4-04 — Chuyến & Phiên bản Manifest (`FR-008`):**
  * Phân quyền `DISP` lập chuyến, gán lô vào khoang (`compartmentKey`), gán thiết bị cảm biến theo khoảng hiệu lực (`validFrom` → `validUntil`) và hồ sơ bảo quản.
  * Mỗi lần phát manifest ghi outbox `vn.agritrace.logistics.ManifestPublished.v1` (để `Quality` ở Sprint 5 gắn mẫu cảm biến đúng khoang & khoảng thời gian).
* **S4-05 — Đặt giữ & Xuất hàng (`FR-009`):**
  * Tạo `operationId` cố định trước khi gọi `Lot`. Nếu gọi bị timeout (quá 1.500 ms), lưu trạng thái `RECONCILING` và trả HTTP `202` kèm `operationId` để worker/caller gọi `GET /internal/v1/operations/{operationId}` kiểm tra kết quả trước khi thử lại — tuyệt đối không trừ tồn 2 lần.
* **S4-06 — Bàn giao & Ngoại lệ (`FR-010`, `BR-008`):**
  * Phân quyền `DRV` / `RET` / `PROC` đúng điểm giao nhận; yêu cầu bằng chứng bàn giao (`evidenceRef`).
  * Nhận thiếu: ghi nhận lượng thực nhận, giữ phần chênh lệch ở trạng thái `DISCREPANCY_OPEN`.
  * Nhận thừa: ghi phần thừa vào hồ sơ ngoại lệ (chưa cộng vào tồn khả dụng cho đến khi xác minh nguồn).
* **S4-07 & S4-08 — Đối soát & Kiểm thử:**
  * Viết test giả lập mất phản hồi HTTP ở `POST /internal/v1/custody-commands` sau khi `Lot` đã commit để chứng minh `Logistics` tra lại `operationId` và khớp 100% số dư nguồn/đang đi/đích.

## 5. Không làm trong Sprint này (Out of Scope)
* Chưa nhận số đo cảm biến hay phát hiện vi phạm nhiệt/ẩm (để Sprint 5).
* Chưa tính năng xếp hạng rủi ro chuyến bằng AI (để Sprint 12 — `Could`).
* Chưa có định vị GPS/tối ưu tuyến đường (ngoài phạm vi Pilot).

## 6. Hợp đồng & Truy vết SRS
* **DB/ERD:** `SHIPMENT`, `MANIFEST_VERSION`, `MANIFEST_LINE`, `HANDOVER` (`logistics_db`); `RESERVATION`, `STOCK_MOVEMENT` (`lot_db`).
* **External API:** `POST /api/v1/shipments`, `POST .../manifests`, `POST .../reservations`, `POST .../departures`, `POST .../receipts`.
* **Internal API:** `POST /internal/v1/inventory/reservations`, `POST /internal/v1/custody-commands`, `GET /internal/v1/operations/{operationId}`.
* **CloudEvents:** `vn.agritrace.logistics.ManifestPublished.v1`, `vn.agritrace.logistics.HandoverEvidenceRecorded.v1`, `vn.agritrace.lot.StockMovementCommitted.v1`.

| FR | UC | AC | NFR |
| --- | --- | --- | --- |
| FR-008, FR-009, FR-010, FR-030 | UC-03 (vận chuyển), UC-06/07 (giao nhận) | AC-07, AC-08 (phần giao nhận) | NFR-05, NFR-06, NFR-12 |

## 7. Exit Gate & Lệnh kiểm chứng (DoD)
- [ ] `dotnet build backend/AgriTrace.sln --no-restore --nologo -m:1 -nr:false` — PASS
- [ ] `dotnet test backend/AgriTrace.sln --no-build` — Pass đủ test xuất/nhận đủ-thiếu-thừa-cách ly, timeout recovery & báo muộn
- [ ] Cập nhật OpenAPI Sprint 4 (`external-v1.yaml` & `internal-v1.yaml`) cho FE Sprint 4
- [ ] Ghi review/retro vào `.aidlc/artifacts/sprint-4/review-retro.md`
