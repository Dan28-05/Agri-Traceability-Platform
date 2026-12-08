# Lộ trình 12 Sprint Agri-Traceability

Sprint 1–10 xây và nghiệm thu **Pilot Core (`Must`)**. Sprint 11 triển khai nhóm **`Should`**. Sprint 12 triển khai nhóm **`Could`**.  
**Nhịp phối hợp BE ↔ FE:** Backend đi trước **1 sprint** (FE khởi tạo từ Sprint 2 sau khi BE chốt xong Gateway, Keycloak và nền tảng ở Sprint 1).

> Source: SRS v0.1 (Planned) — §4–5 và §8–9. Sprint 1–5 (BE) và FE-1..FE-2 đã bung **Task Backlog chi tiết**; Sprint 6–12 giữ ở mức High-level Charter và bung task trước khi bắt đầu từng sprint theo chuẩn Agile.

| Sprint | Phạm vi | Backend (chi tiết) | Frontend (đi sau 1 nhịp) | FR | UC | AC | NFR |
| ---: | --- | --- | --- | --- | --- | --- | --- |
| **1** | Must (Pilot Core) | [Hạ tầng, định danh & giao tiếp tin cậy](sprint-1.md) *(đã có bảng task S1-01..09)* | *(Chuẩn bị thiết kế — chờ BE chốt Gateway & Keycloak)* | FR-001, FR-029, FR-030 | UC-01, UC-04 | AC-11, AC-12 (nền) | NFR-06, NFR-10, NFR-12, NFR-15 |
| **2** | Must (Pilot Core) | [Canh tác, duyệt thu hoạch & lô gốc](sprint-2.md) *(đã có bảng task S2-01..08)* | [FE-1: Khung React PWA, OIDC & RBAC UI](frontend-sprints.md) | FR-002–FR-004, FR-030 | UC-01 | AC-01, AC-11 | NFR-05, NFR-10, NFR-12 |
| **3** | Must (Pilot Core) | [Biến đổi, phả hệ & tồn theo lô](sprint-3.md) *(đã có bảng task S3-01..07)* | [FE-2: Canh tác, Offline Draft PWA & Duyệt thu hoạch](frontend-sprints.md) | FR-005–FR-007, FR-011, FR-030 | UC-02, UC-07 | AC-02, AC-03, AC-11 | NFR-05, NFR-06 |
| **4** | Must (Pilot Core) | [Vận tải, đặt giữ & bàn giao](sprint-4.md) *(đã có bảng task S4-01..08)* | [FE-3: Biến đổi lô, đồ thị Phả hệ & Tồn kho](frontend-sprints.md) | FR-008–FR-010, FR-030 | UC-03, UC-06, UC-07 | AC-07, AC-08 (giao nhận) | NFR-05, NFR-06, NFR-12 |
| **5** | Must (Pilot Core) | [Chất lượng, telemetry & mô phỏng](sprint-5.md) *(đã có bảng task S5-01..08)* | [FE-4: Vận chuyển, Manifest & Bàn giao](frontend-sprints.md) | FR-007, FR-012–FR-015, FR-030 | UC-03 | AC-04 | NFR-02, NFR-03, NFR-05, NFR-11, NFR-13 |
| **6** | Must (Pilot Core) | [Audit, checkpoint WORM, đính chính & DLQ](sprint-6.md) | [FE-5: Biểu đồ Telemetry, Mô phỏng & QA Quyết định](frontend-sprints.md) | FR-023–FR-026, FR-029, FR-030 | UC-04 | AC-05, AC-06, AC-12 | NFR-06, NFR-09, NFR-11, NFR-12, NFR-15 |
| **7** | Must (Pilot Core) | [Trace Portal & phát hành QR](sprint-7.md) | [FE-6: Cổng Kiểm toán (AUD) & Vận hành DLQ (SRE)](frontend-sprints.md) | FR-016–FR-018, FR-021 (Trace) | UC-02, UC-05 | AC-05, AC-09, AC-11, AC-13 (Trace) | NFR-01, NFR-10, NFR-11, NFR-13 |
| **8** | Must (Pilot Core) | [Thu hồi khẩn cấp & đối soát phạm vi](sprint-8.md) | [FE-7: Trang quét QR công khai & Cổng Đối tác](frontend-sprints.md) | FR-019–FR-022, FR-029, FR-030 | UC-06, UC-07 | AC-07, AC-08, AC-09, AC-10 | NFR-04, NFR-05, NFR-07, NFR-12 |
| **9** | Must (Pilot Core) | [AI Advisory cho hồ sơ & hỏi đáp QR](sprint-9.md) | [FE-8: Trung tâm Chỉ huy Thu hồi (RC) & Đối soát](frontend-sprints.md) | FR-027, FR-028 | UC-01, UC-05 | AC-01, AC-09, AC-13 | NFR-10, NFR-11, NFR-13, NFR-14 |
| **10** | Must (Pilot Core) | [NFR, kiểm thử tải, DR & nghiệm thu pilot](sprint-10.md) | [FE-9: UI Gợi ý AI OCR & Hỏi đáp QR có nguồn](frontend-sprints.md) | FR-001–FR-030 (hồi quy) | UC-01–UC-07 | AC-01–AC-13 | NFR-01–NFR-15 |
| **11** | Should | [Tính năng mở rộng Should](sprint-11.md) | [FE-10: Hardening PWA, E2E Pilot & Tối ưu QR](frontend-sprints.md) | FR-031, FR-032, FR-033, FR-035, FR-037 | UC-01, UC-03, UC-05, UC-06 | AC-01, AC-11 + mở rộng §9.2 | NFR-05, NFR-10, NFR-11, NFR-15 |
| **12** | Could | [Tính năng mở rộng Could](sprint-12.md) | [FE-11 / FE-12: UI Mở rộng Should & Could](frontend-sprints.md) | FR-034, FR-036, FR-038 | UC-03, UC-05 | AC-09, AC-13 + mở rộng §9.2 | NFR-10, NFR-11, NFR-13, NFR-14, NFR-15 |

[Truy vết nghiệm thu §9.2](../acceptance/traceability.md) · [NFR và hồ sơ tải](../requirements/non-functional-requirements.md) · [Kế hoạch Backend](README.md) · [Kế hoạch Frontend](frontend-sprints.md)
