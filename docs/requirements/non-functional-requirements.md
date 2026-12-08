# Yêu cầu phi chức năng

> Source: SRS v0.1 (Planned) — §8.1–8.2

## Hồ sơ tải và quy tắc đo

Đây là các ngưỡng đề xuất để nghiệm thu pilot. Môi trường thử giữ cấu hình mạng, database, broker, số replica và quota tương đương cấu hình phát hành. Tập dữ liệu có 10.000 lô, 100.000 liên kết phả hệ, 30 điểm phân phối và cả lô đã bán hoặc đóng tồn. Bộ mô phỏng tạo tối đa 3.000 định danh thiết bị với nhịp trung bình 30 giây cho hồ sơ tải nền.

Chạy tải điển hình trong 60 phút, gồm 100 lượt QR/giây và 100 mẫu telemetry/giây. Bơm hai đợt đỉnh đồng thời, mỗi đợt 5 phút, ở 300 lượt QR/giây và 1.000 mẫu/giây. Telemetry fixture chứa 5% mẫu gửi lặp và 5% mẫu đảo thứ tự. Mô phỏng kích hoạt một vụ thu hồi trong thời gian tải đỉnh.

Đồng hồ đo độ trễ API bắt đầu khi Gateway nhận đủ request và kết thúc khi Gateway trả hết response. QR tính cả lần đọc trạng thái Lot. Độ trễ cảnh báo bắt đầu khi lưu mẫu cuối cùng đủ để xác lập vi phạm và được báo cùng độ trễ ngoài hiện trường.

Phần trăm lỗi dùng mẫu số là số request hợp lệ trong phạm vi tải đã khai báo. Với chỉ tiêu khả dụng của chức năng trạng thái an toàn QR, kết quả UNKNOWN hoặc hết hạn được tính là lỗi chức năng, kể cả khi trang HTML trả 200. Trong test chịu lỗi, hành vi hiển thị UNKNOWN đúng thiết kế được nghiệm thu riêng.

So sánh độ trễ và số lượng theo đồng hồ máy chủ đã đồng bộ. Mốc thu hồi T0 là lúc Recall commit quyết định phê duyệt. Mốc khóa là giờ commit tại Lot. Thời gian khoanh vùng tính đến khi phạm vi và khóa theo lô đã được xác nhận tại Lot.

## Ngưỡng và cách nghiệm thu

| Mã | Hạng mục | Ngưỡng đạt và cách nghiệm thu |
| --- | --- | --- |
| NFR-01 | Độ trễ và thông lượng QR | Dưới tải nền và tải đỉnh, p95 ≤ 600 ms, p99 ≤ 1.500 ms cho lượt QR hợp lệ trên luồng chính. Tỷ lệ lỗi chức năng ≤ 0,1% trong bài đo khỏe mạnh. So sánh báo cáo Gateway với số trạng thái có thẩm quyền đã trả. |
| NFR-02 | Tiếp nhận telemetry | Chịu 100 mẫu/giây tải nền và 1.000 mẫu/giây trong 5 phút. Với batch ≤ 500 mẫu, p95 phản hồi ≤ 800 ms, p99 ≤ 2 giây. Sau đối soát, 100% mẫu đã báo lưu có bản ghi bền vững và 0 tác động trùng. Hàng chờ đánh giá trở về mức tải nền trong 10 phút sau khi hết đỉnh. |
| NFR-03 | Cảnh báo chất lượng | Ít nhất 95% ca vi phạm mô phỏng phát cảnh báo trong 120 giây từ lúc lưu đủ mẫu theo BR-010, đo trên tối thiểu 100 ca phân bổ giữa tải nền và tải đỉnh. Báo cáo riêng độ trễ dữ liệu đến muộn, thời gian đợi khóa và thời gian khóa có hiệu lực. |
| NFR-04 | Thu hồi khẩn cấp | Trong môi trường khỏe mạnh và hồ sơ tải §8.1, chốt Lot có hiệu lực trong 15 giây từ T0. Trong 5 phút từ T0, tạo được phạm vi lô và điểm nhận có độ bao phủ 100% với fixture đối chứng, áp dụng đủ khóa theo lô. Kiểm thử tối thiểu 10 lần, gồm lượt đang có tải đỉnh. |
| NFR-05 | Nhất quán tồn, phả hệ và thu hồi | Trên tối thiểu 10.000 lệnh thử có đồng thời, timeout và gửi lại: 0 tồn âm, 0 chu trình, 0 tác động lặp và 0 lệnh xuất/bán bị khóa được commit sau mốc chốt. Sau khi phạm vi hoàn tất, lô ngoài phạm vi được đánh giá theo các khóa khác của chính nó. |
| NFR-06 | Eventual consistency | Khi broker và consumer khỏe: p95 outbox đến lúc áp dụng projection ≤ 5 giây, p99 ≤ 30 giây. Sau broker gián đoạn 10 phút ở tải nghiệp vụ pilot, chạy đối soát và kéo lag về dưới 30 giây trong 15 phút kể từ lúc broker hoạt động. Đối chiếu 100% sự kiện đã commit trong cửa sổ gián đoạn. |
| NFR-07 | Độ sẵn sàng và failover cục bộ | SLO theo tháng 99,9% riêng cho QR có trạng thái xác minh được và cho API Lot xử lý lệnh hợp lệ. Mất 1 node RabbitMQ trong cụm 3 node hoặc mất primary Lot trong cấu hình replica đồng bộ phục hồi phục vụ trong 60 giây ở bài thử tương ứng, với 0 giao dịch trọng yếu đã xác nhận bị mất trong kịch bản mất một node. Khi thiếu quorum hoặc nguồn trạng thái, luồng an toàn chuyển sang trạng thái chờ hoặc từ chối. |
| NFR-08 | Khôi phục sau thảm họa | Mục tiêu RPO ≤ 5 phút cho DB nghiệp vụ và RTO ≤ 2 giờ để phục hồi API và dữ liệu tại điểm khôi phục, tối thiểu ở chế độ an toàn. Sau phục hồi, khóa các thao tác phát hành hoặc xuất/bán cho đến khi đối soát vùng dữ liệu có thể thiếu và các lệnh thu hồi. Diễn tập restore và xác minh bằng chứng ít nhất mỗi quý. |
| NFR-09 | Neo và xác minh bằng chứng | Checkpoint theo chu kỳ 60 giây. p95 từ lúc ghi bằng chứng đến khi neo ≤ 120 giây khi khỏe. Thiếu checkpoint quá hai chu kỳ phát cảnh báo. Phát hiện 100% trong bộ thử sửa, xóa, đảo thứ tự và cắt đuôi đã có checkpoint đối chứng, trong 5 phút kể từ khi verifier bắt đầu kiểm tra phạm vi thử. Kiểm tra đoạn mới và watermark định kỳ, quét lại các dải đang lưu ít nhất hằng ngày. |
| NFR-10 | Bảo mật truy cập | 100% đường ghi nghiệp vụ kiểm tra vai trò và phạm vi tài nguyên. 0 truy cập chéo mạng thành công trong bộ kiểm thử cả đọc trực tiếp, cursor và export. TLS 1.2 trở lên cho lưu lượng truyền, mTLS cho workload nội bộ và xác thực tăng cường cho lệnh thu hồi khẩn hoặc cấp quyền đặc quyền. |
| NFR-11 | Riêng tư và lưu giữ | 0 token, tọa độ chi tiết, danh tính lao động hoặc dữ liệu thương mại ngoài danh sách được phép trong bộ kiểm thử QR, log và prompt AI. Telemetry thô mà không thuộc bằng chứng sự cố được xóa theo chính sách 30 ngày, hoàn tất trong 24 giờ sau mốc đến hạn. Bằng chứng pilot giữ 5 năm theo chính sách đã duyệt, tính cả chỉ thị lưu giữ đặc biệt khi áp dụng. |
| NFR-12 | Observability | 100% lệnh biến đổi, kích hoạt thu hồi và phát hiện sai lệch thử nghiệm có correlationId, trace hoặc liên kết trace đến MQ, phiên bản và kết quả. Cảnh báo outbox sang DLQ, chốt thu hồi bị treo hoặc watermark bằng chứng tụt gửi đến đúng nhóm trực trong 60 giây kể từ khi vượt ngưỡng cảnh báo. Kiểm tra bằng ít nhất 1 lỗi dựng sẵn mỗi loại. |
| NFR-13 | Cô lập tải và mở rộng | Khi tăng tải đồng thời theo §8.1, có thể tăng replica Trace Gateway/backend và consumer Quality độc lập. Duy trì NFR-01, NFR-02, NFR-04 với quota đã khai báo. Dừng toàn bộ replica AI 15 phút để xác nhận luồng QA thủ công, thu hồi và trạng thái QR vẫn đạt các điều kiện nghiệp vụ. |
| NFR-14 | Tính hữu ích và giới hạn AI | Trên tối thiểu 100 hồ sơ so sánh có độ phức tạp tương đương, trung vị thời gian duyệt giảm 25% khi có gợi ý. Trên tối thiểu 100 câu hỏi được gắn nhãn, 100% câu trả lời công khai được chấp nhận có nguồn hợp lệ, 0 gợi ý chuyển khóa hoặc tự duyệt. Với tập câu hỏi có dữ kiện công bố và đủ nguồn, tối thiểu 80% được trả lời có căn cứ để đo độ bao phủ. Hỏi đáp trả lời hoặc fallback p95 ≤ 1.800 ms. |
| NFR-15 | Khả năng kiểm chứng và triển khai | 100% event schema v1 và endpoint đường trọng yếu có contract test. Thay đổi domain service triển khai canary, giữ tương thích với consumer phiên bản đang phục vụ trong thời gian nâng cấp. Diễn tập rollback một phát hành gây lỗi trong 15 phút với số dư và khóa thu hồi đối soát đạt NFR-05. |

Hồ sơ đo phải lưu phiên bản build, cấu hình tải, cửa sổ đo, mốc thời gian, log/trace đã lọc và kết quả đối soát. Các ngưỡng trên là tiêu chí nghiệm thu đề xuất. Báo cáo kiểm thử hiệu năng, bảo mật và phục hồi sẽ được lập khi có hệ thống chạy thử. OpenTelemetry Signals
