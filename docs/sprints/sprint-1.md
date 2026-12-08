# Sprint 1 — Hạ tầng, Định danh & Giao tiếp Tin cậy

> **Phạm vi:** Backend · Pilot Core (`Must`) · **Nhịp:** BE đi trước FE 1 sprint (FE khởi tạo từ Sprint 2)  
> **Trạng thái:** READY — **Owner:** Solo Dev — **Dates:** `<YYYY-MM-DD → YYYY-MM-DD>`  
> **Source:** SRS v0.1 (Planned) — §2, §3.3, §4.2, §7.1–7.5 · [Lộ trình tổng](roadmap.md)

## 1. Sprint Goal
Bật chạy thật hạ tầng Docker, gắn đăng nhập Keycloak/RBAC vào Gateway & service, xây bộ thư viện dùng chung (`SQL Migration + Outbox/Inbox + Idempotency + Operation Status`) trong `BuildingBlocks`, và chứng minh chạy thật một luồng sự kiện có chịu lỗi giữa `Gateway + FarmCompliance → RabbitMQ → LotLineage`.

## 2. Entry Checklist
- [ ] Hạ tầng local chạy được lệnh `docker compose --env-file infra/.env -f infra/docker-compose.yml up -d`
- [ ] `dotnet build backend/AgriTrace.sln --no-restore --nologo -m:1 -nr:false` PASS (0 lỗi)
- [ ] Đã chốt 4 quyết định kiến trúc Sprint 1: SQL migration tuần tự + Npgsql/Dapper; Keycloak OIDC/RBAC + Service JWT cho `/internal/v1` (mTLS thật ở Sprint 10); Vertical Slice chứng minh trên cặp `FarmCompliance → LotLineage`

## 3. Bảng Task chi tiết

| ID | Tên Task | Nơi làm chính | Xong khi nào (Acceptance Criteria) | Trạng thái |
|---|---|---|---|---|
| **S1-01** | Bật hạ tầng local & kiểm tra kết nối thật | `infra/`, `BuildingBlocks` | Postgres (8 DB), RabbitMQ, Keycloak, MinIO, OTel chạy khỏe; `/health/ready` ở Farm & Lot kiểm tra được DB + RabbitMQ thật | TODO |
| **S1-02** | Bộ chạy SQL Migration tuần tự (DbUp/Npgsql) | `BuildingBlocks`, `Farm`, `Lot` | Khởi chạy app tự áp `001_outbox_inbox_idempotency.sql` trên DB sạch, chạy lại lần 2 không lỗi, tạo đúng 3 bảng kỹ thuật | TODO |
| **S1-03** | Gắn xác thực Keycloak OIDC/JWT vào Gateway & API | `Gateway`, `BuildingBlocks` | Request không token hoặc token sai trả `401` (RFC 9457); token hợp lệ từ Keycloak đọc được `sub`, `roles`, `networkId`, `organizationId` | TODO |
| **S1-04** | Phân quyền RBAC, phạm vi tài nguyên & chặn tự duyệt (SoD) | `BuildingBlocks`, `Gateway` | Có `GET /api/v1/me` và `PUT /api/v1/access-grants/{grantId}` (chỉ `ADM`); truy cập sai role/sai mạng trả `403`/`404` kèm `correlationId` và ghi log từ chối | TODO |
| **S1-05** | Bảo vệ tuyến nội bộ `/internal/v1` bằng Service JWT | `BuildingBlocks`, `Gateway` | Gateway chặn client ngoài gọi thẳng `/internal/v1`; chỉ workload có Service JWT đúng `audience` mới gọi được | TODO |
| **S1-06** | Chuẩn hóa `Idempotency-Key`, `ETag`/`If-Match` & `GET /operations/{id}` | `BuildingBlocks` | Gửi trùng khóa + trùng body trả lại kết quả cũ; trùng khóa + khác body trả `409 IDEMPOTENCY_CONFLICT`; thiếu `If-Match` trả `428`, lệch version trả `412` | TODO |
| **S1-07** | Xây thư viện Outbox Relay + Inbox chống trùng (RabbitMQ) | `BuildingBlocks` | Lưu nghiệp vụ + `outbox_events` trong cùng 1 transaction Postgres; worker đọc outbox bắn CloudEvents 1.0 (publisher confirms); consumer ghi `inbox_events` rồi mới ACK | TODO |
| **S1-08** | Cấu hình Retry backoff, DLQ & công cụ Replay giữ `eventId` | `BuildingBlocks`, `infra/rabbitmq` | Lỗi tạm retry tối đa 5 lần (5s/30s/2m/10m/30m + jitter); quá hạn đẩy sang `agritrace.dlq`; replay lại sự kiện vào `Lot` không tạo tác động trùng | TODO |
| **S1-09** | Chứng minh end-to-end & tạo project Test + CI nền | `backend/tests/`, `.github/workflows/` | Có test tự động chứng minh: (1) auth/cross-network bị chặn (`AC-11` nền), (2) tắt worker sau publish hoặc consumer trước ACK vẫn chỉ áp dụng 1 lần (`INT-01/02`), CI chạy được `dotnet build` & `dotnet test` | TODO |

## 4. Mô tả chi tiết từng Task (Dễ hiểu — làm theo thứ tự)

* **S1-01 — Hạ tầng & Readiness thật:**
  * Thêm NuGet `Npgsql`, `Dapper`, `RabbitMQ.Client`, `Microsoft.AspNetCore.Authentication.JwtBearer`, `OpenTelemetry.*` vào `backend/Directory.Packages.props`.
  * Nâng cấp `/health/ready` (từ bootstrap tĩnh sang kiểm tra thật `SELECT 1` trên Postgres và kết nối mở tới RabbitMQ) cho `FarmCompliance` và `LotLineage`.
* **S1-02 — SQL Migration Runner:**
  * Viết helper trong `BuildingBlocks` (dùng `DbUp` hoặc Npgsql runner với bảng `schema_migrations`) tự quét và chạy theo thứ tự file `.sql` trong thư mục `Migrations/`.
  * Test trên `farm_db` và `lot_db` trống: kiểm tra có đủ `outbox_events`, `inbox_events`, `idempotency_records`.
* **S1-03 — Keycloak OIDC/JWT:**
  * Bật `AddAuthentication().AddJwtBearer()` trong `Gateway` và `BuildingBlocks` trỏ về `infra/keycloak/agritrace-realm.json`.
  * Map claims `roles` (12 vai trò từ `AgriTraceRoles.cs`), `network_id`, `organization_id`, `site_ids` vào `ICurrentUserContext`.
* **S1-04 — RBAC, Resource Scope, SoD & Access API:**
  * Xây dựng helper kiểm tra quyền tại service (`RequireRole`, `RequireNetworkScope`, `EnsureNotSameActor` cho luật tách nhiệm vụ SoD).
  * Tạo `GET /api/v1/me` (trả user hiện tại, vai trò, phạm vi cơ sở) và `PUT /api/v1/access-grants/{grantId}` (chỉ role `ADM`, lưu lịch sử thay đổi quyền để hậu kiểm).
* **S1-05 — Bảo mật `/internal/v1`:**
  * Gateway không public tuyến `/internal/v1/*` ra ngoài.
  * Tạo policy `InternalWorkload` kiểm tra Service JWT (Keycloak client credentials) khớp đúng `aud` của service đích + truyền `X-Correlation-Id`, `traceparent` và timeout deadline.
* **S1-06 — Idempotency, ETag & Operation Status:**
  * Tạo middleware/filter đọc header `Idempotency-Key` (UUID), băm chuẩn hóa request (`request_digest`) và lưu vào `idempotency_records`.
  * Hỗ trợ `ETag`/`If-Match` chuẩn RFC 9110 (`428` khi thiếu, `412` khi version cũ) và endpoint `GET /api/v1/operations/{operationId}` (trả `PENDING`/`SUCCEEDED`/`FAILED`).
* **S1-07 — Outbox Relay & Consumer Inbox:**
  * Viết `IOutboxWriter` (ghi `outbox_events` trong cùng `NpgsqlTransaction` với dữ liệu nghiệp vụ) + `BackgroundService` quét outbox phát lên exchange `agritrace.events` bằng publisher confirms.
  * Viết `InboxConsumerBase` kiểm tra PK `(consumer_name, source, event_id)` trong cùng transaction xử lý, commit xong mới gửi `BasicAck`.
* **S1-08 — Retry, DLQ & Replay:**
  * Áp dụng lịch retry cho lỗi tạm (`5s, 30s, 2m, 10m, 30m ±20%`); lỗi schema/xung đột đẩy thẳng DLQ `agritrace.dlq`.
  * Viết endpoint/command replay DLQ (quyền `SRE`) giữ nguyên `source + id` gốc và gắn `replayRunId` vào trace.
* **S1-09 — Test tự động & CI:**
  * Tạo project `backend/tests/AgriTrace.Platform.Tests` (xUnit) kiểm chứng `INT-01` (dừng relay trước khi đánh dấu published), `INT-02` (dừng consumer sau commit trước ACK), `AC-11` (chặn truy cập chéo mạng) và OpenTelemetry trace xuyên broker.
  * Cập nhật workflow CI chạy `dotnet build` và `dotnet test`.

## 5. Không làm trong Sprint này (Out of Scope)
* Chưa code màn hình Frontend React PWA (bắt đầu ở Sprint 2 sau khi chốt Gateway & Keycloak).
* Chưa code nghiệp vụ vùng trồng, thu hoạch, biến đổi lô, vận chuyển, telemetry, QR, thu hồi hay AI.
* Chưa cắm DB/Outbox vào 5 service còn lại (`Logistics`, `Quality`, `Trace`, `Recall`, `Audit`) — mỗi service sẽ cắm khi tới sprint sở hữu.
* Chưa triển khai chứng chỉ mTLS thật giữa các container (dùng Service JWT + audience ở local, nâng lên mTLS ở Sprint 10).

## 6. Hợp đồng & Truy vết SRS
* **DB/ERD:** `outbox_events`, `inbox_events`, `idempotency_records`, `access_grants` (Farm/Lot/Auth). Xem [ERD Backend](../architecture/database-design.md).
* **External API:** `GET /api/v1/me`, `PUT /api/v1/access-grants/{grantId}`, `GET /api/v1/operations/{operationId}`, `/health/live`, `/health/ready`.
* **Internal API:** `GET /internal/v1/operations/{operationId}` + chuẩn Service JWT / deadline. Xem [API Contracts](../api/api-contracts.md).
* **CloudEvents:** Envelope v1 + sự kiện fixture kiểm chứng `INT-01..06` trên `agritrace.events` & `agritrace.dlq`. Xem [Event Catalog](../../contracts/events/catalog.md).

| FR | UC | AC | NFR |
| --- | --- | --- | --- |
| FR-001, FR-029 (khung), FR-030 (metadata chuẩn) | UC-01, UC-04 (nền tảng) | AC-11, AC-12 (nền tảng) | NFR-06, NFR-10, NFR-12, NFR-15 |

## 7. Exit Gate & Lệnh kiểm chứng (DoD)
- [ ] `docker compose --env-file infra/.env -f infra/docker-compose.yml up -d` — toàn bộ 8 container healthy
- [ ] `dotnet build backend/AgriTrace.sln --no-restore --nologo -m:1 -nr:false` — 0 Error
- [ ] `dotnet test backend/AgriTrace.sln --no-build` — toàn bộ test `INT-01/02`, RBAC/SoD, Idempotency PASS
- [ ] `python .aidlc/scripts/validate_template.py` — PASS
- [ ] Ghi kết quả kiểm chứng & retrospective vào `.aidlc/artifacts/sprint-1/review-retro.md`
