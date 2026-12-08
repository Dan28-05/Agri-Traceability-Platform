# Thiết lập Backend local

## Công cụ

| Thành phần | Yêu cầu | Căn cứ |
|---|---|---|
| Gateway và 7 dịch vụ C# | .NET SDK 9.x, framework `net9.0` | [Solution](../../backend/AgriTrace.sln), [thuộc tính build](../../backend/Directory.Build.props) |
| AI Advisory | Python 3.12 trở lên | [pyproject.toml](../../backend/src/Services/AiAdvisory/pyproject.toml) |
| Hạ tầng local | Docker Engine và Compose V2 trở lên | [Compose](../../infra/docker-compose.yml), gồm PostgreSQL 17, RabbitMQ 4, Keycloak 26, MinIO và bộ quan sát |
| Gói .NET | NuGet Central Package Management | [Danh mục gói](../../backend/Directory.Packages.props) |

## Chạy trên PowerShell

Chạy từ thư mục gốc Monorepo `agri-traceability/`. Tạo `infra/.env` từ [tệp mẫu](../../infra/.env.example) nếu chưa có, sau đó thiết lập giá trị chỉ dành cho local theo [bảng cấu hình](../deployment/environment-config.md). Lệnh `up` có thể tải image và khởi tạo database/volume local. Lệnh `dotnet restore` và lệnh `pip` cài các dependency của dự án.

```powershell
if (-not (Test-Path infra/.env)) { Copy-Item infra/.env.example infra/.env }
docker compose --env-file infra/.env -f infra/docker-compose.yml config --services
docker compose --env-file infra/.env -f infra/docker-compose.yml up -d
docker compose --env-file infra/.env -f infra/docker-compose.yml ps
dotnet restore backend/AgriTrace.sln
dotnet build backend/AgriTrace.sln --no-restore
```

Compose hiện mô tả hạ tầng. Chạy Gateway và dịch vụ .NET trong các cửa sổ PowerShell riêng. Ví dụ chạy Farm Compliance với Gateway.

```powershell
dotnet run --project backend/src/Gateway/AgriTrace.Gateway --no-build
dotnet run --project backend/src/Services/FarmCompliance/AgriTrace.FarmCompliance.Api --no-build
```

AI Advisory chạy từ thư mục của dịch vụ để nạp đúng module và `.env` local. Không cần kích hoạt virtualenv để chạy các lệnh dưới đây.

```powershell
Set-Location backend/src/Services/AiAdvisory
python -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
.\.venv\Scripts\python.exe -m uvicorn app.main:app --host 127.0.0.1 --port 5008
```

## Xác nhận điểm vào

| Thành phần | HTTP local | Kết quả theo mã |
|---|---|---|
| Gateway | `GET http://localhost:5000/health/live` | HTTP 200, `status=LIVE` |
| Farm Compliance | `GET http://localhost:5001/api/v1/farm/info` | HTTP 200, thông tin context và `X-Correlation-Id` |
| Farm qua Gateway | `GET http://localhost:5000/api/v1/farm/info` | Kết quả Farm khi Gateway và Farm đều đang chạy |
| Các dịch vụ còn lại | Lot 5002, Logistics 5003, Quality 5004, Trace 5005, Recall 5006, Audit 5007, AI 5008 | `GET /health/live` theo từng dịch vụ |

Dịch vụ C# và AI hiện trả `/health/ready` từ dữ liệu bootstrap. TBD — cập nhật khi triển khai Sprint 1: readiness xác minh kết nối PostgreSQL và RabbitMQ, cách áp migration và dữ liệu seed cho môi trường tích hợp.
