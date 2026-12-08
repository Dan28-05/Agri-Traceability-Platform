# Tài liệu dự án Agri-Traceability

Nguồn sự thật duy nhất (Single Source of Truth) cho toàn bộ Monorepo `agri-traceability` — bao gồm đặc tả nghiệp vụ SRS v0.1, hợp đồng API/Event, kiến trúc hệ thống, tài liệu kỹ thuật Backend và tài liệu thiết kế Frontend.

## 1. Nghiệp vụ & Yêu cầu (Chung)

- [PRD — Mục tiêu BO-01..06 & Phạm vi Pilot](requirements/PRD.md)
- [12 Vai trò, Ma trận RBAC & Phân tách nhiệm vụ (SoD)](requirements/rbac-matrix.md)
- [28 Luật nghiệp vụ (`BR-001` → `BR-028`)](requirements/business-rules.md)
- [Yêu cầu chức năng (`FR-001` → `FR-038`, MoSCoW)](requirements/functional-requirements.md)
- [Yêu cầu phi chức năng (`NFR-01` → `NFR-15`) & Hồ sơ tải](requirements/non-functional-requirements.md)
- [Đặc tả Use Case chi tiết (`UC-01` → `UC-07`)](requirements/use-cases.md)

## 2. Kiến trúc, Dữ liệu & Bảo mật

- [Tổng quan 8 Bounded Contexts & Cơ chế chịu lỗi](architecture/system-overview.md)
- [Bộ 11 Sơ đồ hệ thống (Mermaid)](architecture/architecture-diagram.md)
- [Quyết định kiến trúc (`ADR-01` → `ADR-06`)](architecture/adr/README.md)
- [Thiết kế dữ liệu Backend (ERD 8 DB & Outbox/Inbox)](architecture/database-design.md)
- [Mẫu thiết kế Backend](architecture/design-patterns.md)
- [Tổng quan bảo mật](security/security-overview.md) · [Xác thực & phân quyền](security/authentication-authorization.md)

## 3. Hợp đồng giao tiếp (API & Events)

- [Hợp đồng API, Internal Sync & INT-01..06](api/api-contracts.md)
- [Bề mặt API hiện có trong mã Backend](api/api-overview.md)
- [OpenAPI External v1](../contracts/openapi/external-v1.yaml) · [OpenAPI Internal v1](../contracts/openapi/internal-v1.yaml)
- [CloudEvents Catalog (23 sự kiện)](../contracts/events/catalog.md) · [Envelope Schema](../contracts/events/cloudevent-envelope.schema.json)

## 4. Nghiệm thu & Quản lý rủi ro

- [13 Kịch bản Gherkin (`AC-01` → `AC-13`)](acceptance/acceptance-criteria.feature)
- [Bảng truy vết nghiệm thu §9.2](acceptance/traceability.md)
- [Sổ rủi ro (`R-01` → `R-13`)](acceptance/risk-register.md)

## 5. Kế hoạch 12 Sprint & Phê duyệt

- [Lộ trình tổng thể 12 Sprint](sprints/roadmap.md)
- [Kế hoạch 12 Sprint Backend (`sprint-1` → `sprint-12`)](sprints/README.md)
- [Kế hoạch Sprint Frontend](sprints/frontend-sprints.md)
- [Hồ sơ phê duyệt](approvals/README.md)

## 6. Phát triển & Vận hành

- **Backend:** [Thiết lập local](development/setup-guide.md) · [Quy ước mã](development/coding-conventions.md) · [Kiểm thử](development/testing-guide.md) · [Đóng góp](development/contribution-guide.md) · [Triển khai](deployment/deployment-guide.md) · [Cấu hình môi trường](deployment/environment-config.md) · [Khôi phục](deployment/rollback-guide.md)
- **Frontend (React PWA):** [Kiến trúc FE](architecture/frontend-architecture.md) · [Offline PWA](architecture/offline-pwa.md) · [OIDC/RBAC UI](architecture/auth-rbac-ui.md) · [Design System](design/design-system.md) · [User Flows](design/user-flows.md) · [Setup FE](development/frontend-setup-guide.md) · [Conventions FE](development/frontend-coding-conventions.md) · [Testing FE](development/frontend-testing-guide.md)
