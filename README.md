# Agri-Traceability Platform

Hệ thống **Truy xuất nguồn gốc nông sản** theo kiến trúc **Microservices + Event-Driven + Tamper-Evident Audit + AI Advisory**, hỗ trợ theo dõi chuỗi cung ứng từ vùng trồng, sơ chế/gộp/tách lô, giám sát bảo quản lạnh bằng telemetry, phát hành tem QR (GS1 Digital Link) đến kích hoạt và khoanh vùng thu hồi khẩn cấp.

## Kiến trúc & Công nghệ

| Thành phần | Công nghệ | Vai trò |
|---|---|---|
| **API Gateway** | ASP.NET Core .NET 9 + YARP | Điểm vào thống nhất (`/api/v1`, `/q/{publicKey}`), correlation ID, proxy tuyến nghiệp vụ |
| **7 Core Microservices** | ASP.NET Core .NET 9 (`backend/AgriTrace.sln`) | `FarmCompliance`, `LotLineage`, `Logistics`, `QualityTelemetry`, `TracePortal`, `Recall`, `AuditEvidence` |
| **AI Advisory Service** | Python 3.12 + FastAPI | Trích xuất OCR chứng từ thu hoạch (bất đồng bộ) & hỏi đáp QR tiếng Việt có căn cứ + fallback FAQ |
| **Frontend (PWA)** | React + TypeScript + Vite (Planned) | Cổng nghiệp vụ hiện trường (offline draft), Cổng đối tác, Trang quét QR công khai |
| **Data & Messaging** | PostgreSQL 17 (Database-per-Service), RabbitMQ 4 (Quorum Queues / DLQ, CloudEvents 1.0) | Transactional Outbox/Inbox, Idempotency, phân vùng telemetry |
| **Security & Audit** | Keycloak 26 (OIDC/RBAC), MinIO / S3 Object Lock (WORM), KMS | Phân quyền 12 vai trò + SoD, chuỗi hash SHA-256 (JCS), checkpoint có chữ ký |
| **Observability** | OpenTelemetry Collector, Prometheus, Grafana, Loki, Tempo | Trace xuyên dịch vụ, giám sát lag Outbox/DLQ và cảnh báo |

## Cấu trúc Monorepo

```text
agri-traceability/
├── .aidlc/              # Khung quy trình AI-DLC, approval gates, policies & scripts kiểm tra
├── .agents/             # Agent skills dùng chung cho toàn dự án
├── .github/workflows/   # CI workflows (scaffold audit & contract/migration verification)
├── backend/             # Solution .NET 9 (Gateway + 7 services + BuildingBlocks) & AI FastAPI
├── frontend/            # Ứng dụng React PWA (cổng nghiệp vụ, đối tác, trang quét QR)
├── contracts/           # Nguồn chuẩn OpenAPI 3.1 (external/internal) & CloudEvents 1.0 catalog
├── infra/               # Docker Compose hạ tầng local (PostgreSQL, RabbitMQ, Keycloak, MinIO, OTel)
└── docs/                # Toàn bộ tài liệu dự án: SRS/PRD, kiến trúc, ERD, bảo mật, nghiệm thu & 12 Sprint
```

## Tài liệu dự án

Xem mục lục đầy đủ tại [**`docs/README.md`**](docs/README.md):
- **Yêu cầu & Nghiệp vụ:** [PRD](docs/requirements/PRD.md) · [RBAC](docs/requirements/rbac-matrix.md) · [28 Luật nghiệp vụ](docs/requirements/business-rules.md) · [FR-001..038](docs/requirements/functional-requirements.md) · [NFR-01..15](docs/requirements/non-functional-requirements.md) · [Use Cases](docs/requirements/use-cases.md)
- **Kiến trúc & Dữ liệu:** [Tổng quan hệ thống](docs/architecture/system-overview.md) · [11 Sơ đồ Mermaid](docs/architecture/architecture-diagram.md) · [ERD 8 Database](docs/architecture/database-design.md) · [ADR-01..06](docs/architecture/adr/README.md)
- **Hợp đồng giao tiếp:** [API & Integration Contracts](docs/api/api-contracts.md) · [OpenAPI External](contracts/openapi/external-v1.yaml) · [CloudEvents Catalog](contracts/events/catalog.md)
- **Kế hoạch triển khai:** [Lộ trình 12 Sprint](docs/sprints/roadmap.md) · [Sprint Backend](docs/sprints/README.md) · [Kịch bản Gherkin AC-01..13](docs/acceptance/acceptance-criteria.feature)

## Khởi chạy nhanh (Local)

Xem hướng dẫn chi tiết tại [docs/development/setup-guide.md](docs/development/setup-guide.md):

```powershell
# 1. Khởi chạy hạ tầng (PostgreSQL, RabbitMQ, Keycloak, MinIO, OTel, Prometheus, Grafana)
if (-not (Test-Path infra/.env)) { Copy-Item infra/.env.example infra/.env }
docker compose --env-file infra/.env -f infra/docker-compose.yml up -d

# 2. Build Backend .NET 9
dotnet restore backend/AgriTrace.sln
dotnet build backend/AgriTrace.sln --no-restore

# 3. Kiểm tra khung AIDLC
python .aidlc/scripts/validate_template.py
```
