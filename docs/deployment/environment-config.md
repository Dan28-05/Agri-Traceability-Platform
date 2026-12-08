# Cấu hình môi trường Backend

## Local Development

| Nguồn | Nhóm khóa | Mục đích |
|---|---|---|
| [Compose env mẫu](../../infra/.env.example) | `POSTGRES_USER`, `POSTGRES_PASSWORD`, `RABBITMQ_USER`, `RABBITMQ_PASS`, `KEYCLOAK_ADMIN`, `KEYCLOAK_ADMIN_PASSWORD`, `MINIO_ROOT_USER`, `MINIO_ROOT_PASSWORD` | Giá trị khởi tạo hạ tầng local qua `infra/.env`. |
| [Gateway appsettings](../../backend/src/Gateway/AgriTrace.Gateway/appsettings.json) | `Urls`, `ReverseProxy:Routes`, `ReverseProxy:Clusters`, `Keycloak:Authority`, `Keycloak:Audience` | Bind listener, phân tuyến và thông tin IdP. Khi cần override trong .NET, dùng `__` cho từng cấp cấu hình. |
| [Service appsettings mẫu](../../backend/src/Services/FarmCompliance/AgriTrace.FarmCompliance.Api/appsettings.json) | `Urls`, `ConnectionStrings:Default`, `RabbitMq:*`, `Keycloak:Authority`, `Otlp:Endpoint` | Cấu hình khai báo theo dịch vụ. Vòng đời kết nối phụ thuộc phần đăng ký runtime. |
| [AI settings](../../backend/src/Services/AiAdvisory/app/config.py) | `AI_SERVICE_NAME`, `AI_DATABASE_URL`, `AI_RABBITMQ_URL`, `AI_GROUNDED_ANSWER_TIMEOUT_MS`, `AI_MODEL_VERSION` | Pydantic nạp từ môi trường hoặc `.env` tại thư mục làm việc của dịch vụ. |

Dùng các cổng trong [Compose](../../infra/docker-compose.yml) và [bảng setup](../development/setup-guide.md) để đối chiếu xung đột local. Giữ giá trị bí mật ở file env cục bộ hoặc secret store tương ứng.

TBD — cập nhật khi triển khai Sprint 1: quản lý cấu hình staging, secret store, owner luân chuyển và cách cấp danh tính workload. Cấu hình production phải khớp với nền tảng phát hành đã duyệt.
