# Triển khai Backend

## Local

[Docker Compose](../../infra/docker-compose.yml) khai báo hạ tầng local. Dockerfile của các thành phần .NET dùng runtime ASP.NET và bind cổng 8080 bên trong container. AI Advisory công bố cổng 5008. Các lệnh chạy Gateway, dịch vụ .NET và AI trên host nằm trong [thiết lập local](../development/setup-guide.md).

1. Đặt các biến local theo [bảng cấu hình](environment-config.md).
2. Chạy `docker compose --env-file infra/.env -f infra/docker-compose.yml config --services` rồi khởi động hạ tầng bằng lệnh trong setup.
3. Kiểm tra `docker compose --env-file infra/.env -f infra/docker-compose.yml ps` và trạng thái tác vụ init MinIO. Nếu cần xác minh retention, đọc lại policy bucket đích.
4. Chạy ứng dụng, thực hiện smoke Gateway và từng dịch vụ. Kiểm tra `X-Correlation-Id`, log khởi động và các cổng đang dùng.

## Staging và Pilot

> Source: SRS v0.1 (Planned) — ADR-06, NFR-06–NFR-09, NFR-12 và NFR-15.

Mục tiêu là OCI containers trên nền tảng quản lý, canary có kiểm tra tương thích, dashboard và cảnh báo, bài tải, failover, restore và diễn tập rollback. Chuẩn bị image theo commit, bản hợp đồng đã review, backup phục hồi được, smoke sau phát hành và điều kiện dừng canary. [NFR và hồ sơ tải](../requirements/non-functional-requirements.md) · [Rollback và khôi phục](rollback-guide.md)

TBD — cập nhật khi triển khai Sprint 1: pipeline package/publish, môi trường staging, registry và người phụ trách. Lệnh production, ngưỡng dừng canary, kênh cảnh báo và phê duyệt phát hành được chốt khi diễn tập Sprint 10.
