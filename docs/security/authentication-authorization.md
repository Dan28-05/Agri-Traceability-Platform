# Xác thực, phân quyền và danh tính workload

> Source: SRS v0.1 (Planned) — §2.1–2.2, ADR-06, §7.1 và NFR-10

## Danh tính và kiểm tra tài nguyên

Keycloak là IdP dự kiến qua OIDC. API Gateway xác thực access token, dịch vụ sở hữu quyết định quyền trên tài nguyên. Người quét QR nhận dữ liệu công khai theo binding đã phân giải và danh sách trường được duyệt.

Gateway xác thực danh tính. Mỗi dịch vụ tự kiểm tra vai trò và thuộc tính tài nguyên gồm networkId, organizationId, cơ sở, chuyến hoặc quan hệ giao nhận. Quyền theo đối tác chỉ bao phủ lô và trường dữ liệu liên quan đến giao dịch được cấp.

Hệ thống dùng danh tính riêng cho thiết bị, gateway, từng dịch vụ và verifier kiểm toán. ADM có quyền quản lý tài khoản. SRE có quyền kỹ thuật theo phạm vi và thời hạn được cấp. Việc tái xử lý thông điệp vẫn chịu các luật idempotency và quyền quyết định của miền nghiệp vụ.

Định tuyến và quyền. API nghiệp vụ ngoài hệ thống dùng tiền tố /api/v1. URL trên tem dùng /q/{publicKey} hoặc đường dẫn GS1 Digital Link hợp lệ. API nội bộ dùng /internal/v1, xác thực danh tính workload qua mTLS và token có audience của dịch vụ đích. API nghiệp vụ kiểm tra access token và phạm vi đối tượng ở dịch vụ sở hữu. Với thiết bị, chủ thể xác thực phải khớp deviceId của tài nguyên nạp mẫu. Ngữ cảnh mạng và tổ chức lấy từ quyền đã cấp hoặc binding đã phân giải.

## Step-up và phân tách nhiệm vụ

Người lập hồ sơ không được tự duyệt phiên bản hồ sơ đó, kể cả khi có nhiều vai trò. Quy trình thu hồi thông thường dùng người đề xuất và người phê duyệt riêng. Với nguy cơ cấp bách, RC được kích hoạt chốt khẩn cấp sau xác thực tăng cường, ghi lý do và chuyển cho người có thẩm quyền khác hậu kiểm trong 24 giờ. Chốt có hiệu lực ngay khi dịch vụ quản lý lô xác nhận commit.

Lệnh thu hồi khẩn cấp của RC và cấp quyền đặc quyền của ADM yêu cầu xác thực tăng cường. Kiểm thử cả quyền được cấp, quyền bị từ chối và truy cập chéo mạng qua tài nguyên đơn, cursor và export.

| Mã | Kiểm soát và tiêu chí nghiệm thu |
| --- | --- |
| BR-001 | Danh tính và phân quyền. Áp dụng từ chối mặc định. Quyền thao tác phụ thuộc vào vai trò và phạm vi tài nguyên. Quyền nộp hồ sơ và quyền duyệt cùng phiên bản phải thuộc hai người khác nhau. Ngoại lệ khẩn cấp chỉ áp dụng cho vai trò RC theo mục 2.2. |
| NFR-10 | 100% đường ghi nghiệp vụ kiểm tra vai trò và phạm vi tài nguyên. 0 truy cập chéo mạng thành công trong bộ kiểm thử cả đọc trực tiếp, cursor và export. TLS 1.2 trở lên cho lưu lượng truyền, mTLS cho workload nội bộ và xác thực tăng cường cho lệnh thu hồi khẩn hoặc cấp quyền đặc quyền. |

[Ma trận đủ 12 vai trò](../requirements/rbac-matrix.md) ·

## Hiện trạng cấu hình Backend

[Keycloak realm](../../infra/keycloak/agritrace-realm.json) có client public `agritrace-web` và `agritrace-gateway` (service account). [AgriTraceRoles.cs](../../backend/src/BuildingBlocks/AgriTrace.BuildingBlocks/Security/AgriTraceRoles.cs) đã định nghĩa đủ 12 mã role; [Gateway](../../backend/src/Gateway/AgriTrace.Gateway/Program.cs) và [Farm API](../../backend/src/Services/FarmCompliance/AgriTrace.FarmCompliance.Api/Program.cs) ở mức bootstrap (middleware JWT/OIDC và policy RBAC sẽ kích hoạt trong Sprint 1).
