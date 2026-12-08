# Tổng quan bảo mật và lưu giữ

> Source: SRS v0.1 (Planned) — §2.2, §3.2–3.3, §7.1 và §8.2

## Biên tin cậy

Gateway xác thực danh tính. Mỗi dịch vụ tự kiểm tra vai trò và thuộc tính tài nguyên gồm networkId, organizationId, cơ sở, chuyến hoặc quan hệ giao nhận. Quyền theo đối tác chỉ bao phủ lô và trường dữ liệu liên quan đến giao dịch được cấp.

Hệ thống dùng danh tính riêng cho thiết bị, gateway, từng dịch vụ và verifier kiểm toán. ADM có quyền quản lý tài khoản. SRE có quyền kỹ thuật theo phạm vi và thời hạn được cấp. Việc tái xử lý thông điệp vẫn chịu các luật idempotency và quyền quyết định của miền nghiệp vụ.

Dữ liệu QR công khai theo danh sách trường được duyệt. Hồ sơ kiểm toán, vị trí nội bộ chi tiết, danh tính người lao động và dữ liệu thương mại được cấp quyền theo từng mục đích.

Định tuyến và quyền. API nghiệp vụ ngoài hệ thống dùng tiền tố /api/v1. URL trên tem dùng /q/{publicKey} hoặc đường dẫn GS1 Digital Link hợp lệ. API nội bộ dùng /internal/v1, xác thực danh tính workload qua mTLS và token có audience của dịch vụ đích. API nghiệp vụ kiểm tra access token và phạm vi đối tượng ở dịch vụ sở hữu. Với thiết bị, chủ thể xác thực phải khớp deviceId của tài nguyên nạp mẫu. Ngữ cảnh mạng và tổ chức lấy từ quyền đã cấp hoặc binding đã phân giải.

## QR, WORM và vòng đời dữ liệu

| Mã | Kiểm soát và tiêu chí nghiệm thu |
| --- | --- |
| BR-012 | Phát hành QR. Một binding đang hoạt động trỏ tới đúng một lô. QR của lô đã có định danh GS1 hợp lệ dùng cấu trúc GS1 Digital Link với GTIN và batch/lot. Lô dùng định danh nội bộ nhận URL HTTPS có mã ngẫu nhiên duy nhất. In lại dùng binding hiện tại, trừ khi có quyết định thay mã. Mã cũ hiển thị trạng thái đã thay hoặc thu hồi mã. |
| BR-013 | Truy ngược và công bố. Phả hệ công bố xuất phát từ phiên bản đã duyệt và được cung cấp theo danh sách trường của vai trò. Trạng thái thu hồi, cách ly và tình trạng xác minh phải lấy từ nguồn có thẩm quyền. Khi nguồn trạng thái không sẵn sàng, hiển thị Chưa xác minh được trạng thái hiện tại và đánh dấu thời điểm của các dữ kiện đã xác minh trước đó. |
| BR-018 | Sổ và đính chính. Ghi bằng chứng cho thu hoạch đã duyệt, tạo lô, biến đổi, bàn giao, QA release/hold, phát hành hoặc thay QR, thu hồi, đính chính và xử lý cuối. Dịch vụ nguồn giữ phiên bản gốc. Bản đính chính nêu sự kiện được thay thế về mặt nghiệp vụ, lý do, chênh lệch và người phê duyệt. |
| BR-019 | Neo và phát hiện can thiệp. Đối chiếu khoảng số thứ tự, hash, chữ ký, phiên bản object, checkpoint tiền nhiệm và watermark. Với chu kỳ pilot một phút, checkpoint quá hạn hai chu kỳ phải phát cảnh báo. Các sự kiện cần neo mới vào PENDING_ANCHOR khi kho hoặc signer lỗi. Phát hiện sai lệch thì giữ bằng chứng quan sát được và đánh dấu phạm vi ảnh hưởng là chưa xác minh. |
| BR-022 | Quyền riêng tư và lưu giữ. Trang QR công khai dùng danh sách trường được duyệt. Gói WORM dùng mã tham chiếu thay cho thông tin định danh trực tiếp. Đề xuất pilot giữ dữ liệu cảm biến thô 30 ngày và bằng chứng nghiệp vụ 5 năm theo chính sách được duyệt. Đoạn telemetry liên quan sự cố được trích, lập digest và lưu cùng bằng chứng. |
| NFR-09 | Checkpoint theo chu kỳ 60 giây. p95 từ lúc ghi bằng chứng đến khi neo ≤ 120 giây khi khỏe. Thiếu checkpoint quá hai chu kỳ phát cảnh báo. Phát hiện 100% trong bộ thử sửa, xóa, đảo thứ tự và cắt đuôi đã có checkpoint đối chứng, trong 5 phút kể từ khi verifier bắt đầu kiểm tra phạm vi thử. Kiểm tra đoạn mới và watermark định kỳ, quét lại các dải đang lưu ít nhất hằng ngày. |
| NFR-11 | 0 token, tọa độ chi tiết, danh tính lao động hoặc dữ liệu thương mại ngoài danh sách được phép trong bộ kiểm thử QR, log và prompt AI. Telemetry thô mà không thuộc bằng chứng sự cố được xóa theo chính sách 30 ngày, hoàn tất trong 24 giờ sau mốc đến hạn. Bằng chứng pilot giữ 5 năm theo chính sách đã duyệt, tính cả chỉ thị lưu giữ đặc biệt khi áp dụng. |

Thiết kế bằng chứng lưu bản ghi chuẩn hóa và checkpoint đã ký ở kho Object Lock thuộc tài khoản độc lập. Xem [ADR-02](../architecture/adr/ADR-02.md) và [quy trình kiểm toán](../requirements/use-cases.md#uc-04--neo-bằng-chứng-xác-minh-toàn-vẹn-và-đính-chính).

## Vận hành và rủi ro

[Mô hình xác thực và phân quyền](authentication-authorization.md) · [Sổ rủi ro pilot](../acceptance/risk-register.md) ·

## Hiện trạng bootstrap trong mã Backend

| Biên tin cậy | Cấu hình và hiện trạng |
|---|---|
| Người dùng/QR → Gateway → API | [Gateway](../../backend/src/Gateway/AgriTrace.Gateway/Program.cs) khởi tạo YARP, middleware correlation và lỗi. Authz nghiệp vụ ở Gateway/API thuộc kế hoạch Sprint 1. |
| Định danh | [Keycloak realm](../../infra/keycloak/agritrace-realm.json) có 12 role và 2 client local (gritrace-web, gritrace-gateway). |
| DB và broker | [Docker Compose](../../infra/docker-compose.yml) công bố cổng local; PostgreSQL init khai báo 8 DB & principal theo service. |
| Audit/WORM | `minio-init` bootstrap bucket có Object Lock và retention mặc định 1825 ngày; signer, verifier và checkpoint thuộc Sprint 6. |
