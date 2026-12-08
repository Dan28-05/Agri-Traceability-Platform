# Sprint 2 — Canh tác, Duyệt Thu hoạch & Khởi tạo Lô gốc (`UC-01`)

> **Phạm vi:** Backend · Pilot Core (`Must`) · **FE song hành:** FE Sprint 1 (Khung PWA + Đăng nhập Keycloak)  
> **Trạng thái:** PLANNED — **Owner:** Solo Dev — **Dates:** `<YYYY-MM-DD → YYYY-MM-DD>`  
> **Source:** SRS v0.1 (Planned) — §4–5, §6.4, §7, §9 (`UC-01`, `AC-01`) · [Lộ trình tổng](roadmap.md)

## 1. Sprint Goal
Cho phép nhà vườn (`FARM`) tạo vùng trồng, mùa vụ, ghi nhật ký (hỗ trợ đồng bộ từ bản nháp offline) và nộp hồ sơ thu hoạch; cán bộ `QA` độc lập duyệt/trả bổ sung/từ chối bằng checklist thủ công; khi duyệt xong thì `LotLineage` tự động tạo đúng **1 lô gốc duy nhất** cho mỗi dòng thu hoạch kể cả khi sự kiện bị giao lặp.

## 2. Entry Checklist
- [ ] Sprint 1 hoàn tất (Keycloak OIDC, RBAC/SoD, Outbox/Inbox, SQL Migration runner chạy xanh)
- [ ] Đóng băng hợp đồng OpenAPI các endpoint Farm & sự kiện `HarvestApproved`, `LotOriginated`

## 3. Bảng Task chi tiết

| ID | Tên Task | Nơi làm chính | Xong khi nào (Acceptance Criteria) | Trạng thái |
|---|---|---|---|---|
| **S2-01** | Migration DB nghiệp vụ cho `farm_db` & `lot_db` | `FarmCompliance`, `LotLineage` | Tạo đủ bảng `farm_plot`, `farm_cycle`, `farm_activity`, `harvest_approval`, `harvest_line` và `lot`, `lot_balance` có UK `(harvest_approval_ref, harvest_line_ref)` | TODO |
| **S2-02** | API quản lý vùng trồng, mùa vụ & nhật ký canh tác | `FarmCompliance` | Chạy được `POST /api/v1/plots`, `POST /api/v1/crop-cycles`, `POST /api/v1/crop-cycles/{id}/activities`; giữ riêng `occurredAt` (giờ thực tế) và `recordedAt` (giờ đồng bộ) | TODO |
| **S2-03** | API tạo, nộp phiên bản & xem hồ sơ thu hoạch | `FarmCompliance` | Chạy được `POST /api/v1/harvest-dossiers`, `POST .../submissions`, `GET .../harvest-dossiers/{id}`; mỗi lần nộp tạo phiên bản cố định kèm `ETag`, phát `HarvestDossierSubmitted.v1` | TODO |
| **S2-04** | API QA duyệt / trả bổ sung / từ chối hồ sơ (có SoD) | `FarmCompliance` | `POST /api/v1/harvest-dossiers/{id}/decisions` bắt buộc `If-Match`; chặn người nộp tự duyệt (`403`); duyệt thành công commit quyết định + outbox `HarvestApproved.v1` trong 1 transaction | TODO |
| **S2-05** | Consumer tạo lô gốc idempotent từ `HarvestApproved` | `LotLineage` | Nhận `HarvestApproved.v1`, tạo 1 lô gốc (`REGISTERED → ACTIVE`) + tồn ban đầu `lot_balance` tại cơ sở đầu tiên cho mỗi dòng thu hoạch; phát `LotOriginated.v1` | TODO |
| **S2-06** | Đồng bộ trạng thái "đã tạo lô" ngược lại `Farm` | `FarmCompliance` | Consumer nhận `LotOriginated.v1`, gắn `lotId` vào từng `harvest_line` để màn hình hồ sơ biết dòng nào đang tạo / đã tạo xong lô | TODO |
| **S2-07** | Chuẩn hóa CTE/KDE & cập nhật OpenAPI `external-v1.yaml` | `contracts/`, `Farm`, `Lot` | Mọi sự kiện thu hoạch/tạo lô có đủ trường CTE/KDE (`FR-030`); cập nhật đầy đủ schema của Sprint 2 vào `contracts/openapi/external-v1.yaml` | TODO |
| **S2-08** | Viết Integration Tests kịch bản `AC-01` & `AC-11` | `backend/tests/` | Pass kịch bản `AC-01` (nộp 60000 g, AI tắt, QA duyệt thủ công, broker gửi lặp `HarvestApproved` 3 lần → đúng 1 quyết định & 1 lô 60000 g) và test chặn tự duyệt/truy cập chéo mạng | TODO |

## 4. Mô tả chi tiết từng Task

* **S2-01 — Migration SQL (`002_farm_domain.sql` & `002_lot_origin.sql`):**
  * Ở `farm_db`: tạo 5 bảng theo ERD A.11 (`farm_plot`, `farm_cycle`, `farm_activity`, `harvest_approval`, `harvest_line`) + bảng `harvest_dossier` lưu phiên bản nộp và trạng thái tạo lô.
  * Ở `lot_db`: tạo `lot` (có `UNIQUE(harvest_approval_ref, harvest_line_ref)`) và `lot_balance` (PK `(lot_id, position_key)`, khối lượng lưu `BIGINT` đơn vị gram không âm).
* **S2-02 — Vùng trồng, mùa vụ, nhật ký (`FR-002`):**
  * Kiểm tra quyền `FARM` đúng cơ sở được giao; hỗ trợ `Idempotency-Key` để khi PWA hiện trường đồng bộ bản nháp offline bị rớt mạng gửi lại không bị tạo trùng.
* **S2-03 — Nộp hồ sơ thu hoạch (`FR-003`):**
  * Validate khối lượng dạng chuỗi số nguyên gram dương (`"60000"`), khoảng thu hoạch hợp lệ và danh sách chứng từ bắt buộc theo cấu hình.
  * Khi nộp thành công: tăng `dossierVersion`, trả `ETag`, ghi outbox `vn.agritrace.farm.HarvestDossierSubmitted.v1` (Sprint 9 AI sẽ tiêu thụ; hiện tại chưa có AI vẫn chạy bình thường).
* **S2-04 — Quyết định của QA (`FR-003`, `BR-001`, `BR-002`):**
  * Bắt buộc header `If-Match` khớp `dossierVersion` đang xem (tránh 2 QA duyệt chồng lên nhau).
  * Kiểm tra `reviewerId != submitterId` (SoD). Hỗ trợ 3 quyết định: `APPROVE`, `RETURN_FOR_CHANGES` (kèm lý do), `REJECT`.
  * Nếu `APPROVE`: commit quyết định + `harvest_line` + outbox `vn.agritrace.farm.HarvestApproved.v1` trong cùng transaction.
* **S2-05 — Consumer `LotLineage` tạo lô gốc (`FR-004`, `BR-003`):**
  * Tiêu thụ `HarvestApproved.v1` qua `InboxConsumerBase`.
  * Nếu sự kiện đến lặp (kể cả khác `eventId` nhưng cùng `harvestApprovalId + harvestLineId`), trả lại đúng `lotId` đã tạo mà không cộng dồn số dư.
  * Khởi tạo `lot_balance` tại `firstCustodySiteId` với `physical_g = created_quantity_g`, phát `vn.agritrace.lot.LotOriginated.v1`.
* **S2-06 — Cập nhật ngược `Farm`:**
  * `FarmCompliance` lắng nghe `LotOriginated.v1` để cập nhật `lot_id` liên kết cho từng `harvest_line` (khi chưa nhận được event thì hiển thị trạng thái `APPROVED_CREATING_LOTS`).
* **S2-07 & S2-08 — Contract & Test `AC-01`:**
  * Cập nhật đường dẫn & schema Sprint 2 trong `contracts/openapi/external-v1.yaml`.
  * Viết test tự động chạy trên Postgres + RabbitMQ (Docker) chứng minh đủ `AC-01` và `AC-11`.

## 5. Không làm trong Sprint này (Out of Scope)
* Chưa gọi OCR / AI Advisory trích xuất chứng từ (để Sprint 9; QA duyệt bằng checklist thủ công).
* Chưa kiểm tra chính sách PHI (BVTV) hay quản lý vòng đời chứng nhận (để Sprint 11 — `Should`).
* Chưa triển khai gộp/tách/sơ chế lô (để Sprint 3).

## 6. Hợp đồng & Truy vết SRS
* **DB/ERD:** `FARM_PLOT`, `FARM_CYCLE`, `FARM_ACTIVITY`, `HARVEST_APPROVAL`, `HARVEST_LINE` (`farm_db`); `LOT`, `LOT_BALANCE` (`lot_db`).
* **External API:** `POST /api/v1/plots`, `POST /api/v1/crop-cycles`, `POST /api/v1/crop-cycles/{id}/activities`, `POST /api/v1/harvest-dossiers`, `POST .../submissions`, `POST .../decisions`, `GET /api/v1/harvest-dossiers/{id}`.
* **CloudEvents:** `vn.agritrace.farm.HarvestDossierSubmitted.v1`, `vn.agritrace.farm.HarvestApproved.v1`, `vn.agritrace.lot.LotOriginated.v1`.

| FR | UC | AC | NFR |
| --- | --- | --- | --- |
| FR-002, FR-003, FR-004, FR-030 | UC-01 | AC-01, AC-11 | NFR-05, NFR-10, NFR-12 |

## 7. Exit Gate & Lệnh kiểm chứng (DoD)
- [ ] `dotnet build backend/AgriTrace.sln --no-restore --nologo -m:1 -nr:false` — PASS
- [ ] `dotnet test backend/AgriTrace.sln --no-build` — Pass đủ `AC-01` (60000 g + giao lặp 3 lần) & chặn tự duyệt
- [ ] `python .aidlc/scripts/verify_contracts.py --base-ref HEAD` — không có thay đổi phá vỡ migration
- [ ] Đóng băng OpenAPI Sprint 2 cho FE dùng ở FE Sprint 2; ghi review/retro vào `.aidlc/artifacts/sprint-2/review-retro.md`
