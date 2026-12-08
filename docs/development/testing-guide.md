# Kiểm thử Backend

## Lệnh và bằng chứng của lần cập nhật tài liệu

Chạy từ thư mục gốc Monorepo `agri-traceability/`.

| Phạm vi | Lệnh hoặc phép kiểm | Kết quả |
|---|---|---|
| Thành phần .NET | `dotnet sln backend/AgriTrace.sln list` | 9 project gồm Gateway, 7 API và BuildingBlocks. |
| Build .NET | `dotnet build backend/AgriTrace.sln --no-restore --nologo -m:1 -nr:false` | Exit 0, 0 warning và 0 error với NuGet assets có sẵn. Lệnh mặc định chạy song song trả exit 1 trong môi trường kiểm tra. |
| Compose | `docker compose --env-file infra/.env.example -f infra/docker-compose.yml config --services` | Exit 0, 8 mục Compose. Kiểm tra cấu hình. |
| Smoke .NET | Chạy DLL Debug của Gateway và Farm trên hai cổng loopback tạm, cấu hình đích YARP trỏ đúng cổng Farm | Gateway `/health/live`, Farm `/health/ready` và `/api/v1/farm/info` qua Gateway đều HTTP 200. Phản hồi proxy có `X-Correlation-Id`. |
| AIDLC | `python .aidlc/scripts/validate_template.py` | Exit 0, các tệp bắt buộc và định dạng adapter hợp lệ. |

Hướng dẫn tái hiện smoke với các cổng local mặc định nằm ở [thiết lập local](setup-guide.md). `/health/ready` hiện dùng dữ liệu bootstrap. Bài smoke xác nhận routing và điểm HTTP, còn kiểm tra phụ thuộc thật nằm trong kế hoạch tích hợp.

## Kiểm thử nghiệp vụ và CI

- TBD — cập nhật khi triển khai Sprint 1: test project .NET, bộ pytest cho AI, lệnh CI chạy build/test, kiểm chứng PostgreSQL/RabbitMQ, OIDC và contract baseline. Các bài unit, integration, E2E và tải chưa được chạy trong lần cập nhật này.
- [Quality Audit](../../.github/workflows/quality-audit.yml) chạy xác minh bộ khung. [Strict Verification](../../.github/workflows/aidlc-gate-verification.yml) kích hoạt thủ công và gọi script so sánh hợp đồng/migration. Workflow chưa có bước native build/test.

> Source: SRS v0.1 (Planned) — §8–9.

Dùng [AC-01–AC-13](../acceptance/acceptance-criteria.feature), [bảng truy vết](../acceptance/traceability.md) và [NFR-01–NFR-15](../requirements/non-functional-requirements.md) để xây step definitions, fixture và bài tải khi luồng tương ứng được triển khai.
