# Bề mặt API của Backend

## Điểm vào có trong mã

| Thành phần | Host port local | HTTP |
|---|---:|---|
| Gateway | 5000 | `GET /health/live` và các tuyến proxy YARP |
| Farm Compliance | 5001 | `GET /api/v1/farm/info` |
| Lot and Lineage | 5002 | `GET /api/v1/lot/info` |
| Logistics | 5003 | `GET /api/v1/logistics/info` |
| Quality and Telemetry | 5004 | `GET /api/v1/quality/info` |
| Trace Portal | 5005 | `GET /api/v1/trace/info` |
| Recall | 5006 | `GET /api/v1/recall/info` |
| Audit Evidence | 5007 | `GET /api/v1/audit/info` |
| AI Advisory | 5008 | `GET /api/v1/ai/info`, `POST /internal/v1/grounded-answers`, `POST /internal/v1/extractions` |

Bảy dịch vụ .NET dùng chung `GET /health/live` và `GET /health/ready`; OpenAPI sinh từ mã được bật trong môi trường Development. AI cung cấp hai điểm health tương tự. Grounded answers hiện trả `FALLBACK` cố định. Extraction hiện trả HTTP 202 và sinh `run_id`; persistence, queue và worker còn thuộc kế hoạch. [Bootstrap .NET](../../backend/src/BuildingBlocks/AgriTrace.BuildingBlocks/Web/ServiceBootstrapExtensions.cs) · [FastAPI app](../../backend/src/Services/AiAdvisory/app/main.py)

Gateway có tuyến cấu hình cho các nhóm đường dẫn nghiệp vụ và `/q/{**publicKey}`. Đối chiếu phương thức ở dịch vụ đích trước khi sử dụng. `/internal/v1` thuộc giao tiếp giữa workload. [Cấu hình YARP](../../backend/src/Gateway/AgriTrace.Gateway/appsettings.json)

## Hợp đồng và hiện trạng

> Source: SRS v0.1 (Planned) — §7.

Xem [hợp đồng đầy đủ](../api/api-contracts.md). Tệp OpenAPI tĩnh hiện khai báo 7 thao tác external và 6 internal. Mã FastAPI có handler cho `grounded-answers` với fallback bootstrap. Handler nghiệp vụ của các nhóm còn lại và các hợp đồng định nghĩa trong SRS cần được bổ sung theo kế hoạch sprint. Lệnh `POST /internal/v1/extractions` có trong mã AI nhưng chưa được khai báo trong bản OpenAPI nội bộ tĩnh.
