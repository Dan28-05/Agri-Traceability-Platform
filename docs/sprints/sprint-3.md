# Sprint 3 — Biến đổi Lô, Phả hệ & Tồn kho Bán lẻ (`UC-02` lõi)

> **Phạm vi:** Backend · Pilot Core (`Must`) · **FE song hành:** FE Sprint 2 (Màn hình Canh tác, Offline Draft & Duyệt Thu hoạch)  
> **Trạng thái:** PLANNED — **Owner:** Solo Dev — **Dates:** `<YYYY-MM-DD → YYYY-MM-DD>`  
> **Source:** SRS v0.1 (Planned) — §4–6, §7, §9 (`UC-02`, `AC-02`, `AC-03`) · [Lộ trình tổng](roadmap.md)

## 1. Sprint Goal
Hoàn thiện bộ lõi nghiệp vụ của `LotLineage`: thực hiện gộp (`MERGE`), tách (`SPLIT`), sơ chế (`PROCESS`) đảm bảo **bảo toàn khối lượng theo dung sai cân**, khóa đồng thời không bị âm tồn hay deadlock, truy vấn phả hệ hai chiều có phân trang snapshot, ghi nhận bán/hủy/hoàn trả và tính trạng thái cổng an toàn theo nhiều nguồn khóa.

## 2. Entry Checklist
- [ ] Sprint 2 hoàn tất (`lot` và `lot_balance` đã tạo được lô gốc từ `HarvestApproved`)
- [ ] Đóng băng quy tắc tính khối lượng gram (`BR-004`), DAG (`BR-005`) và cổng an toàn (`BR-007`)

## 3. Bảng Task chi tiết

| ID | Tên Task | Nơi làm chính | Xong khi nào (Acceptance Criteria) | Trạng thái |
|---|---|---|---|---|
| **S3-01** | Migration DB lõi `LotLineage` (`003_lot_core.sql`) | `LotLineage` | Tạo đủ bảng `transformation`, `transform_input`, `transform_output`, `stock_movement`, `lot_safety_lock`, `network_gate` (nền khóa) kèm index cho truy vấn phả hệ | TODO |
| **S3-02** | Bộ tính Cổng an toàn & quản lý Khóa đa nguồn (`LOT_SAFETY_LOCK`) | `LotLineage` | Tính đúng trạng thái an toàn theo thứ tự ưu tiên (thu hồi → chốt mạng → cách ly → chờ QA/bằng chứng → đủ điều kiện); gỡ 1 khóa không làm mất hiệu lực khóa từ nguồn khác | TODO |
| **S3-03** | API biến đổi lô `POST /api/v1/transformations` (`MERGE`/`SPLIT`/`PROCESS`) | `LotLineage` | Khóa dòng `lot_balance` theo thứ tự `lotId` tăng dần; kiểm tra `BR-004` (dung sai cân 100 g fixture) & `BR-005`; commit tồn + lô mới + phả hệ + outbox `TransformationCommitted.v1` trong 1 transaction | TODO |
| **S3-04** | API xem chi tiết lô & truy vấn phả hệ hai chiều | `LotLineage` | Chạy được `GET /api/v1/lots/{id}` (kèm số dư, trạng thái tồn & cổng an toàn) và `GET /api/v1/lots/{id}/lineage?direction=upstream|downstream` bằng Recursive CTE + phân trang cursor theo snapshot | TODO |
| **S3-05** | API giao dịch tồn `POST /api/v1/lots/{id}/stock-actions` | `LotLineage` | Hỗ trợ phân phối tiếp, ghi bán, tiêu hủy, hoàn trả theo điểm giữ hàng; kiểm tra cổng an toàn trước khi bán; hoàn trả không vượt lượng đã bán; tự đóng/mở lại `ACTIVE ↔ CLOSED`; phát `StockMovementCommitted.v1` | TODO |
| **S3-06** | Chuẩn bị Fixture Phả hệ §6.3 (cây `A → A1/A2 + B → M → P → C1/C2`) | `backend/tests/` | Có hàm seed tái lập đúng cây phả hệ 76 kg thành phẩm (50 kg kho, 10 kg đang đi, 16 kg đã bán, 4 kg hao hụt) dùng chung cho test Sprint 3 & Sprint 8 | TODO |
| **S3-07** | Integration Tests cho `AC-02`, `AC-03` & kiểm thử đồng thời | `backend/tests/` | Pass `AC-02` (97900 g → `201`, 97899 g → `422` nguyên tồn 100000 g), `AC-03` (2 lệnh tranh 40000 g trên 50000 g → đúng 1 commit, retry trả cùng `lotId`), 0 tồn âm / 0 chu trình | TODO |

## 4. Mô tả chi tiết từng Task

* **S3-01 — Migration SQL `lot_db`:**
  * Tạo 6 bảng theo ERD A.10. Bổ sung `CHECK (physical_g >= 0 AND reserved_g >= 0 AND quarantined_g >= 0 AND reserved_g + quarantined_g <= physical_g)` để DB tự bảo vệ không bao giờ âm tồn khả dụng.
  * Thêm index trên `transform_input(lot_id)` (duyệt xuôi) và `transform_output(transformation_id)` (duyệt ngược).
* **S3-02 — Cổng an toàn hiệu lực (`FR-007` lõi, `BR-007`):**
  * Tách rõ **vòng đời tồn** (`REGISTERED` / `ACTIVE` / `CLOSED`) và **trạng thái an toàn hiệu lực** (tính động từ tất cả khóa đang hoạt động trong `lot_safety_lock` và trạng thái chờ bằng chứng/QA).
  * Phát sự kiện `vn.agritrace.lot.LotSafetyLockChanged.v1` mỗi khi áp/gỡ khóa.
* **S3-03 — Biến đổi `MERGE`/`SPLIT`/`PROCESS` (`FR-005`, `BR-004`, `BR-005`):**
  * Kiểm tra quyền `PROC` tại cơ sở giữ hàng + `Idempotency-Key`.
  * Khóa `SELECT ... FROM lot_balance WHERE lot_id = ANY(@sortedLotIds) ORDER BY lot_id FOR UPDATE` để tránh deadlock khi 2 lệnh tranh nhau.
  * Công thức `BR-004`: `chênh lệch = tổng đầu vào − tổng đầu ra − hao hụt đã ghi`; nếu `|chênh lệch| > dung sai` (fixture 100 g) thì trả `422 MASS_BALANCE_VIOLATION` kèm `invalidParams`, không tạo dữ liệu dở dang.
  * Cho phép tiêu thụ một phần đầu vào (phần dư giữ nguyên mã lô cũ).
* **S3-04 — Truy vấn Phả hệ hai chiều (`FR-006`):**
  * Dùng PostgreSQL `WITH RECURSIVE` trên `transform_input` / `transform_output` kèm bảo vệ chống lặp.
  * Gộp nút lô xuất hiện qua nhiều đường dẫn khi thống kê, vẫn giữ danh sách đường dẫn để giải trình.
  * Cursor gắn chặt `networkId`, bộ lọc và `snapshotCommitPosition` để chặn truy cập chéo mạng (`AC-11`).
* **S3-05 — Giao dịch tồn (`FR-011`, `BR-006`, `BR-007`):**
  * Khi ghi bán/phân phối: bắt buộc qua cổng an toàn (từ chối nếu có khóa thu hồi/cách ly).
  * Khi ghi hoàn trả: bắt buộc tham chiếu giao dịch bán gốc, cộng lại lượng chưa hoàn vào `quarantined_g` (khu cách ly) và mở lại trạng thái `ACTIVE` nếu lô đang `CLOSED`.
* **S3-06 & S3-07 — Fixture §6.3 & Tests `AC-02`, `AC-03`:**
  * Viết test đa luồng (`Task.WhenAll`) bắn đồng thời 2 lệnh tranh chấp số dư theo `AC-03` và test biên dung sai 100 g / 101 g theo `AC-02`.

## 5. Không làm trong Sprint này (Out of Scope)
* Chưa làm đặt giữ vận chuyển (`RESERVATION`) và bàn giao giao nhận (để Sprint 4).
* Chưa làm khóa chốt mạng thu hồi (`RECALL_BARRIER`) và khoanh vùng thu hồi (để Sprint 8).
* Chưa làm đề xuất xuất kho FEFO (để Sprint 11 — `Should`).

## 6. Hợp đồng & Truy vết SRS
* **DB/ERD:** `TRANSFORMATION`, `TRANSFORM_INPUT`, `TRANSFORM_OUTPUT`, `STOCK_MOVEMENT`, `LOT_SAFETY_LOCK` (`lot_db`).
* **External API:** `POST /api/v1/transformations`, `GET /api/v1/lots/{id}`, `GET /api/v1/lots/{id}/lineage`, `POST /api/v1/lots/{id}/stock-actions`.
* **CloudEvents:** `vn.agritrace.lot.TransformationCommitted.v1`, `vn.agritrace.lot.StockMovementCommitted.v1`, `vn.agritrace.lot.LotSafetyLockChanged.v1`.

| FR | UC | AC | NFR |
| --- | --- | --- | --- |
| FR-005, FR-006, FR-007 (phần Lot), FR-011, FR-030 | UC-02 (lõi), UC-07 (tồn) | AC-02, AC-03, AC-11 (cursor) | NFR-05, NFR-06 |

## 7. Exit Gate & Lệnh kiểm chứng (DoD)
- [ ] `dotnet build backend/AgriTrace.sln --no-restore --nologo -m:1 -nr:false` — PASS
- [ ] `dotnet test backend/AgriTrace.sln --no-build` — Pass đủ `AC-02`, `AC-03`, kiểm thử đồng thời 0 tồn âm / 0 chu trình
- [ ] Cập nhật OpenAPI Sprint 3 vào `contracts/openapi/external-v1.yaml` cho FE Sprint 3
- [ ] Ghi review/retro vào `.aidlc/artifacts/sprint-3/review-retro.md`
