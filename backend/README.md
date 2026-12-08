# Agri Traceability Backend (`backend/`)

Hệ thống backend microservices phục vụ **Truy xuất nguồn gốc nông sản** (bám sát đặc tả SRS v0.1), nằm trong Monorepo `agri-traceability` cùng `frontend/`, `docs/`, `contracts/` và `infra/`.

> **Ghi chú công nghệ (Cập nhật ADR-04):** 7 dịch vụ nghiệp vụ và API Gateway sử dụng **.NET 9 (ASP.NET Core + YARP)**; dịch vụ AI (`ai-advisory`) sử dụng **Python + FastAPI**. Hạ tầng dùng chung gồm PostgreSQL (Database-per-Service), RabbitMQ (Quorum Queues + DLQ), Keycloak (OIDC/RBAC), MinIO (S3 Object Lock WORM cho local) và OpenTelemetry stack.

## Bản đồ dịch vụ & Cổng (Local Dev)

| Thành phần | Công nghệ | Port | Database sở hữu | Phạm vi SRS |
| :--- | :--- | :---: | :--- | :--- |
| **API Gateway** (`AgriTrace.Gateway`) | .NET 9 / YARP | `5000` | — | Định tuyến `/api/v1/*`, `/q/{publicKey}`, OIDC, Correlation ID |
| **Farm Compliance** | .NET 9 | `5001` | `farm_db` | FR-002, FR-003, FR-027, FR-031, FR-032 |
| **Lot and Lineage** *(Miền lõi)* | .NET 9 | `5002` | `lot_db` | FR-004–FR-007, FR-009–FR-011, FR-015, FR-020, FR-033 |
| **Logistics** | .NET 9 | `5003` | `logistics_db` | FR-008–FR-010 |
| **Quality and Telemetry** | .NET 9 | `5004` | `quality_db` | FR-007, FR-012–FR-015, FR-034–FR-036 |
| **Trace Portal** | .NET 9 | `5005` | `trace_db` | FR-016–FR-018, FR-021, FR-028, FR-037, FR-038 |
| **Recall** *(Miền lõi)* | .NET 9 | `5006` | `recall_db` | FR-019–FR-022 |
| **Audit Evidence** | .NET 9 | `5007` | `audit_db` + S3 Lock | FR-023–FR-026 |
| **AI Advisory** | Python / FastAPI | `5008` | `ai_db` | FR-027, FR-028, FR-034 |

## Cấu trúc thư mục

```text
agri-traceability-backend/
├── AgriTrace.sln
├── Directory.Build.props / Directory.Packages.props
├── contracts/                  # Hợp đồng OpenAPI (/api/v1, /internal/v1) & CloudEvents 1.0
├── infra/                      # Docker Compose, init 8 DBs, Keycloak realm, RabbitMQ, Observability
└── src/
    ├── BuildingBlocks/         # AgriTrace.BuildingBlocks (chỉ chứa kỹ thuật dùng chung)
    ├── Gateway/                # AgriTrace.Gateway (YARP)
    └── Services/               # 7 .NET microservices + 1 FastAPI service (AiAdvisory)
```

## Khởi chạy nhanh (Local)

### 1. Chạy hạ tầng dùng chung
```bash
cd ../infra
cp .env.example .env
docker compose up -d
```
Các giao diện quản trị local:
- **RabbitMQ Management:** `http://localhost:15672` (`agritrace` / `agritrace_dev`)
- **Keycloak Admin:** `http://localhost:8080` (`admin` / `admin`)
- **MinIO Console (S3 Object Lock):** `http://localhost:9001` (`minioadmin` / `minioadmin123`)
- **Grafana:** `http://localhost:3000` (`admin` / `admin`)
- **Prometheus:** `http://localhost:9090`

### 2. Build toàn bộ giải pháp .NET
```bash
dotnet restore AgriTrace.sln
dotnet build AgriTrace.sln
```

### 3. Chạy thử Gateway hoặc từng service .NET
```bash
dotnet run --project src/Gateway/AgriTrace.Gateway
dotnet run --project src/Services/LotLineage/AgriTrace.LotLineage.Api
```

### 4. Chạy dịch vụ AI (FastAPI)
```bash
cd src/Services/AiAdvisory
python -m venv .venv
.venv/Scripts/pip install -r requirements.txt
.venv/Scripts/uvicorn app.main:app --host 0.0.0.0 --port 5008 --reload
```
