# Quy ước mã Backend

| Chủ đề | Quy ước có căn cứ trong repo |
|---|---|
| Định dạng | UTF-8, LF, newline cuối tệp. Dùng 4 dấu cách cho C# và Python, 2 ở mặc định. [.editorconfig](../../.editorconfig) |
| C# | `AgriTrace.<Context>.Api`; entrypoint Minimal API trong `Program.cs`; bật nullable, implicit usings và deterministic build. [Thuộc tính build](../../backend/Directory.Build.props) |
| Ranh giới | Mỗi dịch vụ giữ logic miền và migration của DB mình sở hữu. `BuildingBlocks` chứa mã kỹ thuật dùng chung như correlation, Problem Details, envelope và tên role. [BuildingBlocks](../../backend/src/BuildingBlocks/AgriTrace.BuildingBlocks/) |
| Phiên bản dependency | .NET tập trung tại `Directory.Packages.props`. AI đối chiếu giới hạn dependency ở `pyproject.toml` và cách cài từ `requirements.txt`. |
| HTTP | Gateway và dịch vụ .NET dùng correlation middleware chung. Với lỗi nghiệp vụ cần cấu trúc thống nhất, sử dụng `AgriTraceProblemFactory` tại call site phù hợp. [Factory](../../backend/src/BuildingBlocks/AgriTrace.BuildingBlocks/Errors/AgriTraceProblemFactory.cs) |
| Python | FastAPI dùng `app/main.py` cho HTTP, `schemas.py` cho DTO và `config.py` cho cấu hình. [AI Advisory](../../backend/src/Services/AiAdvisory/app/) |
| SQL | Giữ migration theo thư mục từng dịch vụ. Tệp `001_outbox_inbox*` đang có mô tả các bảng kỹ thuật. DDL bổ sung đi qua quy trình review migration trước khi áp dụng vào môi trường chung. |

TBD — cập nhật khi triển khai Sprint 1: lệnh lint/format bắt buộc trong CI, quy ước đặt tên migration nghiệp vụ và phần phân tầng khi có implementation đầu tiên.
