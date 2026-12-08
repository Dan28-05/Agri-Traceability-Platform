# ADR-04 — Backend, dữ liệu và kênh sử dụng

> Source: SRS v0.1 (Planned) — §3.2

## Quyết định dự kiến trong SRS

Dùng Java/Spring Boot cho bảy dịch vụ nghiệp vụ, Python/FastAPI cho AI, PostgreSQL cho dữ liệu có chủ sở hữu, React PWA cho hiện trường và cổng QR. Phả hệ dùng hai tập cạnh đầu vào/đầu ra có chỉ mục và truy vấn đệ quy cho pilot.

## Phương án đã xem xét và hệ quả

DB đồ thị chuyên dụng thuận tiện nếu đồ thị tăng sâu hoặc cần phân tích đặc thù. Đưa phả hệ sang DB riêng ngay sẽ tạo bài toán commit kép với tồn. Nếu pilot vượt ngưỡng truy vấn, bổ sung projection đồ thị dành cho đọc. PWA giảm công sức phát hành trên nhiều loại thiết bị. Ứng dụng native phù hợp hơn khi cần đồng bộ nền hoặc tích hợp máy quét chuyên dụng.

## Quyết định cập nhật cho Backend hiện tại

Bảy dịch vụ nghiệp vụ chạy ASP.NET Core .NET 9. Gateway chạy ASP.NET Core .NET 9 với YARP. AI Advisory dùng Python và FastAPI. Đây là stack của workspace hiện tại và là lựa chọn áp dụng cho tài liệu, build và triển khai Backend. Quyết định về ranh giới miền, PostgreSQL và hợp đồng giao tiếp tiếp tục được truy vết theo SRS.

Căn cứ: [Backend README](../../../backend/README.md), [solution](../../../backend/AgriTrace.sln), [framework](../../../backend/Directory.Build.props), [Gateway project](../../../backend/src/Gateway/AgriTrace.Gateway/AgriTrace.Gateway.csproj), [AI manifest](../../../backend/src/Services/AiAdvisory/pyproject.toml), [cấu hình kiến trúc](../../../.aidlc/config.yaml).

Hợp đồng REST, CloudEvents và thiết kế sở hữu dữ liệu vẫn là căn cứ tích hợp giữa BE và FE. Dùng smoke test, contract test và so sánh migration khi kiểm chứng thay đổi. Mọi đề xuất đổi runtime tiếp theo cần ADR riêng và bằng chứng tương thích.

TBD — chủ dự án xác nhận người duyệt, ngày và liên kết quyết định nếu cần chốt baseline chính thức.
