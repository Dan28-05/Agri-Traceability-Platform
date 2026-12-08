# Kế hoạch Sprint Frontend (React PWA)

> **Nhịp triển khai:** Đi sau Backend **1 sprint** (Frontend bắt đầu ở **Sprint 2** sau khi BE chốt xong Gateway, Keycloak OIDC và API nền ở Sprint 1).  
> **Stack:** React + TypeScript + Vite + Tailwind CSS / shadcn/ui + PWA (IndexedDB offline draft)  
> **Nguồn dùng chung:** [Lộ trình tổng](roadmap.md) · [API Contracts](../api/api-contracts.md) · [OpenAPI External](../../contracts/openapi/external-v1.yaml) · [RBAC](../requirements/rbac-matrix.md)

## 1. Bảng ghép nhịp BE ↔ FE

| Nhịp FE | Chạy song hành với | Mục tiêu chính của Frontend | Vai trò / Cổng | API BE đã sẵn sàng từ |
|---|---|---|---|---|
| **FE-1** | BE Sprint 2 | Khởi tạo React PWA, đăng nhập Keycloak OIDC, layout & phân quyền route theo 12 vai trò (`GET /me`), màn hình quản trị quyền `ADM` | Toàn bộ vai trò / `ADM` | BE Sprint 1 |
| **FE-2** | BE Sprint 3 | Màn hình vùng trồng, mùa vụ, nhật ký canh tác có **lưu nháp offline (IndexedDB)** & đồng bộ lại; nộp & QA duyệt thu hoạch bằng checklist thủ công | `FARM`, `QA` | BE Sprint 2 |
| **FE-3** | BE Sprint 4 | Màn hình biến đổi lô (`MERGE`/`SPLIT`/`PROCESS`) kiểm tra dung sai cân tức thì, sơ đồ cây phả hệ 2 chiều (interactive graph) & ghi nhận bán/hủy/hoàn trả | `PROC`, `RET`, `QA` | BE Sprint 3 |
| **FE-4** | BE Sprint 5 | Màn hình lập chuyến, phiên bản manifest, gán khoang/thiết bị, xác nhận xuất/nhận hàng (đủ/thiếu/thừa/cách ly) & hiển thị trạng thái `Đang đối soát` khi timeout | `DISP`, `DRV`, `PROC`, `RET` | BE Sprint 4 |
| **FE-5** | BE Sprint 6 | Giao diện chạy bộ mô phỏng cảm biến (seed), biểu đồ nhiệt/ẩm & dải vi phạm/khoảng trống dữ liệu, màn hình QA quyết định cách ly/giải phóng (tách kết luận QA vs trạng thái khóa Lot) | `QA`, `DISP` | BE Sprint 5 |
| **FE-6** | BE Sprint 7 | Cổng Kiểm toán (`AUD`): xác minh dải bằng chứng, xem diff trước/sau đính chính, tải gói kiểm toán; Cổng Vận hành (`SRE`): theo dõi lag, xem & replay DLQ, rà soát CTE thiếu trường | `AUD`, `SRE`, `QA` | BE Sprint 6 |
| **FE-7** | BE Sprint 8 | **Trang quét QR công khai (`/q/{publicKey}`)** (ưu tiên cảnh báo thu hồi đầu trang, xử lý `Chưa xác minh được trạng thái hiện tại` khi timeout), màn hình cấp/in lại/thay tem QR & Cổng truy ngược đối tác đăng nhập | `PUB`, `RET`, `PROC`, `QA` | BE Sprint 7 |
| **FE-8** | BE Sprint 9 | **Trung tâm chỉ huy Thu hồi (`RC`)**: phê duyệt thường/khẩn cấp (step-up auth), theo dõi tiến độ chốt mạng & bản đồ phạm vi lan truyền, màn hình điểm nhận khai báo cách ly/trả/hủy/đã bán & bảng đối soát đóng vụ | `RC`, `QA`, `RET`, `PROC` | BE Sprint 8 |
| **FE-9** | BE Sprint 10 | Tích hợp UI AI: hiển thị gợi ý OCR kèm trích nguồn & độ tin cậy cạnh form duyệt thu hoạch (không tự ghi đè, fallback thủ công mượt) + hộp **Hỏi đáp tiếng Việt có nguồn** trên trang QR (fallback FAQ) | `QA`, `PUB` | BE Sprint 9 |
| **FE-10** | *(Hoàn tất Pilot)* | Tối ưu hiệu năng trang QR mobile (LCP/Core Web Vitals), kiểm thử offline PWA trên thiết bị thật, E2E Playwright phủ luồng `UC-01`–`UC-07`, kiểm tra a11y & bảo mật giao diện | Toàn hệ thống | BE Sprint 10 |
| **FE-11** | BE Sprint 12 *(hoặc sau Pilot)* | Giao diện nhóm mở rộng **`Should`**: cảnh báo mốc PHI, quản lý chứng nhận & nhắc gia hạn, danh sách xuất kho FEFO + ô nhập lý do chọn ngoài FEFO, form gửi/xử lý khiếu nại từ QR, màn hình xuất EPCIS | `FARM`, `QA`, `PROC`, `RET`, `PUB` | BE Sprint 11 |
| **FE-12** | *(Sau BE Sprint 12)* | Giao diện nhóm mở rộng **`Could`**: bảng xếp hạng rủi ro chuyến/lô kèm yếu tố giải thích, thẻ điểm nhà cung cấp 90 ngày (40/30/30) & màn hình điều tra tín hiệu nghi sao chép tem QR | `QA`, `DISP` | BE Sprint 12 |

---

## 2. Task chi tiết cho 2 nhịp Frontend đầu tiên (FE-1 & FE-2)

### FE-1 — Khung React PWA, OIDC & Phân quyền UI *(chạy cùng BE Sprint 2)*

| ID | Tên Task | Nơi làm chính | Xong khi nào (Acceptance Criteria) | Trạng thái |
|---|---|---|---|---|
| **FE1-01** | Khởi tạo dự án React + TypeScript + Vite + Tailwind + shadcn/ui | `frontend/` | Chạy được `npm run dev`, `npm run build`, ESLint & TypeScript strict 0 lỗi | TODO |
| **FE1-02** | Cấu hình API Client, Correlation ID & xử lý lỗi RFC 9457 | `frontend/src/api/` | Tự gắn Bearer token + `Idempotency-Key` cho lệnh ghi; hiển thị thông báo lỗi đọc từ `detail`/`invalidParams` và mã `correlationId` | TODO |
| **FE1-03** | Tích hợp đăng nhập/đăng xuất Keycloak OIDC (`agritrace-web`) | `frontend/src/auth/` | Đăng nhập qua Keycloak local thành công, tự refresh token, gọi `GET /api/v1/me` nạp vai trò & cơ sở | TODO |
| **FE1-04** | Dựng App Shell & Route Guard theo 12 vai trò RBAC | `frontend/src/layouts/` | Ẩn menu không thuộc quyền; vào thẳng URL trái quyền chuyển trang `403`; hỗ trợ chuyển ngữ cảnh cơ sở | TODO |
| **FE1-05** | Màn hình Quản trị quyền cơ bản (`ADM` — `PUT /access-grants`) | `frontend/src/pages/admin/` | `ADM` xem/cập nhật phạm vi quyền và thời hạn; các vai trò khác không thấy và bị chặn | TODO |

### FE-2 — Canh tác, Bản nháp Offline PWA & Duyệt Thu hoạch *(chạy cùng BE Sprint 3)*

| ID | Tên Task | Nơi làm chính | Xong khi nào (Acceptance Criteria) | Trạng thái |
|---|---|---|---|---|
| **FE2-01** | Cấu hình PWA Service Worker & kho lưu nháp IndexedDB | `frontend/src/offline/` | Tắt mạng trình duyệt vẫn mở được form nhập nhật ký canh tác, lưu bản nháp cục bộ có nhãn `Chưa đồng bộ` | TODO |
| **FE2-02** | Cơ chế tự đồng bộ khi có mạng (kèm `Idempotency-Key`) | `frontend/src/offline/` | Bật mạng lại gửi bản nháp lên `POST /crop-cycles/{id}/activities` giữ nguyên `occurredAt`, chỉ đổi sang `Đã xác nhận` khi server trả `201` | TODO |
| **FE2-03** | Màn hình quản lý Vùng trồng, Mùa vụ & Nhật ký (`FARM`) | `frontend/src/pages/farm/` | Tạo vùng trồng, tạo mùa vụ, ghi nhật ký kèm chứng từ và lọc theo cơ sở | TODO |
| **FE2-04** | Màn hình tạo & nộp hồ sơ thu hoạch (`FARM`) | `frontend/src/pages/farm/` | Nhập sản lượng gram theo từng dòng, đính kèm tài liệu, nộp phiên bản mới và xem trạng thái `Đã duyệt / Đang tạo lô / Đã tạo lô` | TODO |
| **FE2-05** | Màn hình QA duyệt / trả bổ sung / từ chối hồ sơ (`QA`) | `frontend/src/pages/qa/` | Hiển thị chứng từ + checklist thủ công (không phụ thuộc AI), gửi kèm `If-Match` version; thông báo rõ nếu bị chặn tự duyệt (SoD) hoặc xung đột phiên bản (`412`) | TODO |

## 3. Quy tắc kiểm chứng Frontend (DoD chung)
- [ ] `npm run lint` & `npm run typecheck` — 0 lỗi
- [ ] `npm run build` — build production sạch
- [ ] Kiểm thử giao diện thực tế bằng Chrome DevTools / Playwright trên cả luồng thành công và luồng lỗi (`401`/`403`/`412`/`422`/mất mạng)
- [ ] Tài liệu thiết kế chi tiết cập nhật tại [frontend-architecture.md](../architecture/frontend-architecture.md), [offline-pwa.md](../architecture/offline-pwa.md) và [design-system.md](../design/design-system.md)
