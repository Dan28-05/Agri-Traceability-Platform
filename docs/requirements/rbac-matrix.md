# Tác nhân, ma trận RBAC và phân tách nhiệm vụ

> Source: SRS v0.1 (Planned) — §2.1–2.2

## Danh mục 12 vai trò

| Mã vai trò | Tác nhân | Nhu cầu và phạm vi dữ liệu |
| --- | --- | --- |
| FARM | Nhà vườn, hợp tác xã | Ghi vùng trồng, mùa vụ, tác nghiệp và sản lượng. Giải trình hồ sơ thuộc cơ sở được giao. |
| QA | Cán bộ chất lượng, an toàn thực phẩm | Kiểm duyệt, quản lý chính sách, xem bằng chứng trong mạng được giao, đặt cách ly và quyết định xử lý chất lượng. |
| PROC | Nhân viên sơ chế và kho | Cân nhận, gộp, tách, ghi hao hụt và yêu cầu cấp nhãn trong cơ sở được giao. |
| DISP | Điều phối vận tải | Lập chuyến, gán khoang và thiết bị, theo dõi hành trình hoặc điều phối xử lý giao nhận. |
| DRV | Tài xế, nhân viên giao nhận | Xác nhận công đoạn và cung cấp bằng chứng trên chuyến đang được phân công. |
| RET | Kho phân phối, cửa hàng, đối tác bán lẻ | Nhận hàng, tra cứu lô thuộc giao dịch, ghi bán hoặc cách ly, đối soát thu hồi tại điểm của mình. |
| RC | Chỉ huy thu hồi | Phê duyệt lệnh khẩn cấp, theo dõi phạm vi ảnh hưởng, công bố thông báo và đóng hồ sơ. |
| AUD | Kiểm toán viên, cơ quan kiểm tra được cấp quyền | Xem theo hồ sơ và thời hạn được cấp, xuất bằng chứng, kiểm tra chữ ký và lịch sử đính chính. |
| ADM | Quản trị định danh và phân quyền | Quản lý tài khoản, vai trò, tổ chức, cơ sở và phạm vi uỷ quyền. |
| SRE | Đội vận hành nền tảng | Theo dõi dịch vụ, xử lý DLQ, đối soát bằng chứng kỹ thuật và khôi phục theo runbook đã duyệt. |
| PUB | Người tiêu dùng | Quét QR, xem nguồn gốc đã công bố, nhận cảnh báo và gửi phản ánh tối thiểu. |
| DEV | Thiết bị hoặc bộ mô phỏng | Gửi số đo theo định danh thiết bị, chuyến và khoảng gán được cấp. |

Chủ sản phẩm phê duyệt phạm vi và KPI. Chủ dữ liệu từng đơn vị xác nhận thông tin được chia sẻ. Đội QA kiểm thử nghiệm thu sử dụng danh tính thử riêng để kiểm chứng cả quyền được cấp lẫn quyền bị từ chối.

## Ma trận quyền

R xem · W lập hoặc cập nhật trong phạm vi · A phê duyệt hoặc thực thi quyết định · S nộp/gửi · X xuất bằng chứng · O vận hành kỹ thuật · — từ chối. Dấu * chỉ phạm vi giới hạn theo giao dịch, điểm nhận hoặc hồ sơ được giao.

| Phân hệ hoặc hành động | FARM | QA | PROC | DISP | DRV | RET | RC | AUD | ADM | SRE | PUB | DEV |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Vùng trồng, mùa vụ, nhật ký | RW | R | R* | — | — | — | R* | RX* | — | — | — | — |
| Hồ sơ thu hoạch, PHI, chứng nhận | RWS | RWA | R* | — | — | R* | R* | RX* | — | — | — | — |
| Tạo đề nghị biến đổi, nhập cân và hao hụt | R* | R | RW | — | — | R* | R* | RX* | — | — | — | — |
| Kiểm tra và quyết định phát hành lô | R* | RA | RS | R* | — | R* | R* | RX* | — | — | — | — |
| Lập chuyến, gán khoang và thiết bị | — | R | R* | RW | R* | R* | R* | RX* | — | — | — | — |
| Xác nhận xuất, nhận hoặc ghi bán | — | R | RW* | R | RS* | RW* | R* | RX* | — | — | — | — |
| Nạp số đo và xem sự cố bảo quản | — | R | R* | R | R* | R* | R* | RX* | — | O | — | S |
| Chính sách chất lượng, cách ly và xử lý | R* | RWA | RS* | RS* | S* | RS* | R | RX* | — | — | — | — |
| Cấp nhãn QR và duyệt nội dung công bố | R* | RA | RS | — | — | R* | R | RX* | — | — | — | — |
| Xem hồ sơ QR và hỏi đáp | R* | R | R* | R* | — | R* | R | RX* | — | — | R* | — |
| Lập hồ sơ, phát lệnh và đóng thu hồi | R* | RWS | R* | R* | R* | R* | RWA | RX* | — | — | R* | — |
| Xác nhận cách ly, trả hàng, hủy hoặc đã bán | R* | RA | RS* | RS* | S* | RS* | RA | RX* | — | — | — | — |
| Khiếu nại và điểm nhà cung cấp | RS* | RWA | S* | S* | — | RS* | R* | RX* | — | — | S* | — |
| Bằng chứng và kiểm tra toàn vẹn | — | R* | — | — | — | — | R* | RX* | — | O | — | — |
| Cấp quyền và vận hành nền tảng | — | — | — | — | — | — | — | R* | RW | O | — | — |

## Phạm vi tài nguyên và phân tách nhiệm vụ

Gateway xác thực danh tính. Mỗi dịch vụ tự kiểm tra vai trò và thuộc tính tài nguyên gồm networkId, organizationId, cơ sở, chuyến hoặc quan hệ giao nhận. Quyền theo đối tác chỉ bao phủ lô và trường dữ liệu liên quan đến giao dịch được cấp.

Người lập hồ sơ không được tự duyệt phiên bản hồ sơ đó, kể cả khi có nhiều vai trò. Quy trình thu hồi thông thường dùng người đề xuất và người phê duyệt riêng. Với nguy cơ cấp bách, RC được kích hoạt chốt khẩn cấp sau xác thực tăng cường, ghi lý do và chuyển cho người có thẩm quyền khác hậu kiểm trong 24 giờ. Chốt có hiệu lực ngay khi dịch vụ quản lý lô xác nhận commit.

Hệ thống dùng danh tính riêng cho thiết bị, gateway, từng dịch vụ và verifier kiểm toán. ADM có quyền quản lý tài khoản. SRE có quyền kỹ thuật theo phạm vi và thời hạn được cấp. Việc tái xử lý thông điệp vẫn chịu các luật idempotency và quyền quyết định của miền nghiệp vụ.

Dữ liệu QR công khai theo danh sách trường được duyệt. Hồ sơ kiểm toán, vị trí nội bộ chi tiết, danh tính người lao động và dữ liệu thương mại được cấp quyền theo từng mục đích.

[Xác thực và phân quyền](../security/authentication-authorization.md)
