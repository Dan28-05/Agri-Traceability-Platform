# Sprint 5 — Chất lượng, Telemetry & Bộ Mô phỏng Cảm biến (`UC-03` phần bảo quản)

> **Phạm vi:** Backend · Pilot Core (`Must`) · **FE song hành:** FE Sprint 4 (Màn hình Vận chuyển, Manifest & Bàn giao)  
> **Trạng thái:** PLANNED — **Owner:** Solo Dev — **Dates:** `<YYYY-MM-DD → YYYY-MM-DD>`  
> **Source:** SRS v0.1 (Planned) — §4–6, §7.2–7.4, §9 (`UC-03`, `AC-04`, `BR-009`–`BR-011`) · [Lộ trình tổng](roadmap.md)

## 1. Sprint Goal
Triển khai trọn vẹn service `QualityTelemetry`: nhận batch số đo cảm biến có khử trùng xuyên partition, cung cấp bộ mô phỏng cảm biến tái lập bằng seed, đánh giá vi phạm nhiệt/ẩm theo **giờ đo thực tế** (kể cả mẫu đến muộn & khoảng trống dữ liệu), tự động gửi lệnh khóa chất lượng sang `Lot` và cho `QA` ra quyết định xử lý chất lượng.

## 2. Entry Checklist
- [ ] Sprint 4 hoàn tất (`Logistics` đã phát `ManifestPublished.v1` chứa thông tin khoang, lô và khoảng gán thiết bị)
- [ ] Cắm `BuildingBlocks` (SQL Migration, Auth/RBAC, Outbox/Inbox, Service JWT client) vào `QualityTelemetry`

## 3. Bảng Task chi tiết

| ID | Tên Task | Nơi làm chính | Xong khi nào (Acceptance Criteria) | Trạng thái |
|---|---|---|---|---|
| **S5-01** | Migration DB `quality_db` có phân vùng & bảng khử trùng | `QualityTelemetry` | Tạo `quality_profile`, `device_assignment`, `assignment_lot`, `sensor_reading` (partition theo ngày/tháng), `sensor_reading_dedup(device_ref, reading_id)` và `quality_excursion` | TODO |
| **S5-02** | Consumer nhận `ManifestPublished` & quản lý hồ sơ chất lượng | `QualityTelemetry` | Nhận `ManifestPublished.v1`, cập nhật lịch sử gán thiết bị (`validFrom`–`validUntil`) & ánh xạ từng lô trong khoang với `quality_profile`; đối chiếu lại các mẫu đang `PENDING_ASSIGNMENT` | TODO |
| **S5-03** | API nạp batch số đo `POST /api/v1/devices/{id}/readings:batch` | `QualityTelemetry` | Giới hạn ≤ 500 mẫu & ≤ 1 MiB; kiểm khớp danh tính `DEV` với `deviceId`; trả kết quả từng phần tử (`ACCEPTED`, `DUPLICATE`, `PENDING_ASSIGNMENT`, `QUARANTINED`, `REJECTED`); phát hiện xung đột giá trị cùng ID và lệch giờ tương lai > 5 phút | TODO |
| **S5-04** | Bộ mô phỏng cảm biến có seed (`POST/GET /simulation-runs`) | `QualityTelemetry` | Giả lập được đủ 5 kịch bản: nhiệt cao/thấp, độ ẩm lệch, mất kết nối, gửi trùng, gửi đảo thứ tự; lưu tham số + `seed` để QA chạy lại ra đúng kết quả cũ | TODO |
| **S5-05** | Động cơ đánh giá vi phạm nhiệt/ẩm, khoảng trống & mẫu muộn | `QualityTelemetry` | Sắp xếp & tính theo `measuredAt` (không theo giờ nhận); phát hiện vi phạm > 8°C liên tục ≥ 15 phút (`BR-010`, khoảng cách tối đa 2 phút/mẫu), cảnh báo thiếu dữ liệu > 2 giờ; mẫu muộn cập nhật `revision` sự cố thay vì nhân đôi cảnh báo; phát `QualityExcursionDetected`/`Revised.v1` | TODO |
| **S5-06** | Internal API khóa/gỡ khóa chất lượng (`Quality ↔ Lot`) | `LotLineage`, `QualityTelemetry` | `Lot` mở `POST /internal/v1/lot-lock-commands` (`APPLY`/`LIFT`); `Quality` tự gọi khi có vi phạm nghiêm trọng, xử lý timeout bằng trạng thái `PENDING_CONFIRMATION` + đối soát `operationId`, và liệt kê điểm nhận tiềm năng nếu lô đã đi tiếp | TODO |
| **S5-07** | API xem sự cố & QA ra quyết định chất lượng | `QualityTelemetry` | Chạy được `GET /api/v1/excursions/{id}` và `POST /api/v1/lots/{id}/quality-decisions` (cách ly/giải phóng/hạ cấp/hủy kèm lý do & bằng chứng); tách riêng kết luận QA với trạng thái khóa thực tế tại Lot; phát `QualityDecisionRecorded.v1` | TODO |
| **S5-08** | Integration Tests `AC-04`, đo baseline `NFR-02/03` & cập nhật OpenAPI | `backend/tests/`, `contracts/` | Pass kịch bản `AC-04` (khoang có lô X > 8°C từ 09:00–09:15 thiếu 09:07 & 09:08 rồi gửi muộn + gửi lặp 09:08 → 1 sự cố 15 phút, khóa đúng lô X, không khóa lô Y); cập nhật OpenAPI | TODO |

## 4. Mô tả chi tiết từng Task

* **S5-01 — Migration SQL `quality_db` (`002_quality_telemetry.sql`):**
  * Tạo 5 bảng nghiệp vụ theo ERD A.11 + bảng `sensor_reading_dedup` có PK `(device_ref, reading_id)` kèm hash giá trị đo (commit cùng transaction với `sensor_reading` để chống trùng kể cả khi mẫu đến trễ rơi vào partition khác).
  * Tạo bảng `quality_decision` lưu kết luận QA riêng biệt với trạng thái áp khóa tại Lot.
* **S5-02 — Gắn Manifest & Đối chiếu mẫu chờ (`FR-008`, `BR-009`):**
  * Một khoang có thể chở nhiều lô với ngưỡng nhiệt khác nhau (`assignment_lot` liên kết mỗi lô với `quality_profile` riêng).
  * Thay thiết bị lúc 09:12 chỉ ảnh hưởng khoảng mới — mẫu đo lúc 09:11 gửi lúc 09:13 vẫn gắn về khoảng cũ.
* **S5-03 — Batch Telemetry Ingest (`FR-012`, `BR-009`, `BR-020`):**
  * Bắt buộc kiểm tra token `DEV` khớp đúng `deviceId` trên URL.
  * Cùng `(deviceId, readingId)` + cùng giá trị → trả `DUPLICATE` (không tăng bản ghi).
  * Cùng `(deviceId, readingId)` + khác giá trị → trả `QUARANTINED` và đưa vào hàng chờ xác minh xung đột.
  * `measuredAt` vượt giờ server > 5 phút → trả `QUARANTINED` chờ xác minh.
* **S5-04 — Bộ mô phỏng cảm biến (`FR-013`):**
  * Cho phép QA gọi `POST /api/v1/simulation-runs` tạo kịch bản mô phỏng bắn batch trực tiếp vào pipeline thật (dùng chung đường nhận với thiết bị thật để kiểm chứng đúng thực tế).
* **S5-05 — Đánh giá vi phạm & Mẫu muộn (`FR-014`, `BR-010`, `BR-011`):**
  * Khi nhận mẫu đến muộn, tính lại cửa sổ quanh `measuredAt` của lô bị ảnh hưởng.
  * Nếu sự cố đã tồn tại, tăng `revision` và phát `QualityExcursionRevised.v1` (không tạo cảnh báo trùng).
* **S5-06 — Khóa chất lượng sang `Lot` (`FR-015`):**
  * `LotLineage` thực thi `POST /internal/v1/lot-lock-commands` (timeout 1.500 ms), ghi vào `lot_safety_lock` với `source_type = 'QUALITY'`, `source_ref = excursionId/decisionId`.
  * Lệnh `LIFT` chỉ được chấp nhận khi có `decisionId` hợp lệ của QA kèm bằng chứng.
* **S5-07 & S5-08 — Quyết định QA & Kiểm thử `AC-04`:**
  * Viết test tự động chạy đúng dữ liệu `AC-04` (09:00–09:15, 9°C, thiếu & gửi muộn 09:07/09:08, gửi lặp 09:08, lô Y ở khoang khác không bị khóa) và đo thử tốc độ ingest batch 500 mẫu (`NFR-02`).

## 5. Không làm trong Sprint này (Out of Scope)
* Chưa kết nối thiết bị IoT thật hay hiệu chuẩn phần cứng (ngoài phạm vi Pilot).
* Chưa làm job xóa telemetry thô sau 30 ngày (triển khai ở Sprint 10).
* Chưa làm khiếu nại khách hàng (`FR-035`), điểm nhà cung cấp (`FR-036`) hay dự báo rủi ro AI (`FR-034`) — để Sprint 11–12.

## 6. Hợp đồng & Truy vết SRS
* **DB/ERD:** `QUALITY_PROFILE`, `DEVICE_ASSIGNMENT`, `ASSIGNMENT_LOT`, `SENSOR_READING` (partitioned), `QUALITY_EXCURSION` (`quality_db`); `LOT_SAFETY_LOCK` (`lot_db`).
* **External API:** `POST /api/v1/devices/{id}/readings:batch`, `POST /api/v1/simulation-runs`, `GET /api/v1/simulation-runs/{id}`, `GET /api/v1/excursions/{id}`, `POST /api/v1/lots/{id}/quality-decisions`.
* **Internal API:** `POST /internal/v1/lot-lock-commands`, `GET /internal/v1/operations/{operationId}`.
* **CloudEvents:** `vn.agritrace.logistics.ManifestPublished.v1`, `vn.agritrace.quality.QualityExcursionDetected.v1`, `vn.agritrace.quality.QualityExcursionRevised.v1`, `vn.agritrace.quality.QualityDecisionRecorded.v1`, `vn.agritrace.lot.LotSafetyLockChanged.v1`.

| FR | UC | AC | NFR |
| --- | --- | --- | --- |
| FR-007 (QA), FR-012, FR-013, FR-014, FR-015, FR-030 | UC-03 | AC-04 | NFR-02, NFR-03, NFR-05, NFR-11, NFR-13 |

## 7. Exit Gate & Lệnh kiểm chứng (DoD)
- [ ] `dotnet build backend/AgriTrace.sln --no-restore --nologo -m:1 -nr:false` — PASS
- [ ] `dotnet test backend/AgriTrace.sln --no-build` — Pass đủ `AC-04`, test dedup xuyên partition & test khóa/gỡ khóa `Quality ↔ Lot`
- [ ] Cập nhật OpenAPI Sprint 5 (`external-v1.yaml` & `internal-v1.yaml`) cho FE Sprint 5
- [ ] Ghi review/retro vào `.aidlc/artifacts/sprint-5/review-retro.md`
