# ADR-06 — Triển khai và quan sát

> Source: SRS v0.1 (Planned) — §3.2

## Quyết định dự kiến trong SRS

Dùng OCI containers trên managed container platform, Keycloak với OIDC, API Gateway/WAF và OpenTelemetry. Dùng Prometheus/Grafana cho metrics, Loki cho log, Tempo cho trace. Nền tảng tham chiếu có thể dùng dịch vụ quản lý PostgreSQL và object storage.

## Phương án đã xem xét và hệ quả

Kubernetes tự quản phù hợp khi tổ chức đã có đội platform và quy trình vận hành chuẩn hóa. Managed containers giảm gánh nặng vận hành pilot. Log ứng dụng phục vụ điều tra lỗi. Bằng chứng nghiệp vụ lưu theo ADR-02 và có vòng đời riêng. OpenTelemetry Signals
