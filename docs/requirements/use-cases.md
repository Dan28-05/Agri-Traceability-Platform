# Đặc tả use case

> Source: SRS v0.1 (Planned) — §5

Các luồng dùng mã yêu cầu và luật nghiệp vụ ở Phần 4. Giao diện và kiểm thử phân biệt ba mốc gồm lệnh đã commit, bằng chứng đã neo và hàng đủ điều kiện cho thao tác kế tiếp. Ví dụ, phép tách có thể đã tạo đủ lô con trong khi việc xuất hàng vẫn chờ xác minh bằng chứng.

[Sơ đồ tổng quát](../architecture/architecture-diagram.md#a2-use-case-tổng-quát)

## UC-01 — Ghi nhật ký, duyệt thu hoạch và tạo lô gốc

| Hạng mục | Đặc tả |
| --- | --- |
| UC-ID / tác nhân | UC-01 · Chính: FARM, QA. Hỗ trợ: Farm Compliance, AI Advisory, Lot and Lineage, Audit Evidence. |
| Kích hoạt | Nhà vườn nộp sản lượng thực tế của một đợt thu hoạch để QA duyệt. |
| Tiền điều kiện | Vùng trồng và mùa vụ thuộc phạm vi nhà vườn. Hồ sơ có thời điểm thu hoạch, khối lượng tịnh theo dòng, cơ sở giữ hàng đầu tiên và chứng từ bắt buộc. Người duyệt có phạm vi tương ứng và khác người nộp. |
| Luồng chính | 1. FARM ghi nhật ký và nộp hồ sơ. Farm lưu phiên bản đã nộp cùng tác vụ trích xuất AI trong outbox, rồi trả mã hồ sơ và phiên bản.<br>2. AI trả giá trị đề xuất, vị trí nguồn và độ tin cậy. Farm hiển thị gợi ý trên đúng phiên bản chứng từ.<br>3. QA kiểm tra hồ sơ và gửi quyết định kèm phiên bản đang xem. Nếu PHI đã bật, màn hình thể hiện mốc sớm nhất và từng lần xử lý có đóng góp vào kết quả kiểm tra.<br>4. Farm ghi quyết định và sự kiện HarvestApproved trong cùng giao dịch.<br>5. Lot tạo một lô gốc cho mỗi dòng đã duyệt, khởi tạo tồn ở cơ sở đầu tiên và trả liên kết lô qua sự kiện. Các điều kiện phát hành hàng tiếp tục được theo dõi trên lô. |
| Luồng thay thế | Nếu hồ sơ cần bổ sung, QA chỉ rõ trường và chứng từ cần cập nhật. Lần nộp lại tạo phiên bản mới có liên kết với bản trước. Nếu thời điểm thu hoạch sớm hơn mốc PHI hoặc nguồn chính sách chưa xác minh, QA xử lý hồ sơ theo BR-023 trước khi phát hành. |
| Ngoại lệ phân tán | Nếu hiện trường mất mạng, hồ sơ giữ trạng thái bản nháp cục bộ đến khi máy chủ xác nhận phiên bản. Nếu AI timeout, lỗi hoặc trả kết quả cho phiên bản cũ, QA dùng chứng từ gốc và checklist thủ công. Nếu hai người cùng duyệt, Farm chỉ áp dụng quyết định hợp lệ đầu tiên cho phiên bản đang chờ. Nếu RabbitMQ phát lặp, lô gốc được tìm lại bằng harvestApprovalId + harvestLineId. Nếu Lot chưa xử lý xong, hồ sơ hiển thị đã duyệt, đang tạo lô. |
| Hậu điều kiện | Hồ sơ được duyệt có đúng một lô gốc trên mỗi dòng đủ điều kiện. Hồ sơ bị trả hoặc từ chối giữ lịch sử và lý do. Quyết định thu hoạch và sự kiện tạo lô có mã tham chiếu kiểm toán. |
| Truy vết | FR-001–FR-004, FR-023, FR-027, FR-029, FR-030, FR-031 khi bật · BR-001–BR-003, BR-007, BR-018–BR-021, BR-023. |

## UC-02 — Gộp, sơ chế, tách lô và phát hành QR

| Hạng mục | Đặc tả |
| --- | --- |
| UC-ID / tác nhân | UC-02 · Chính: PROC, QA. Hỗ trợ: Lot and Lineage, Audit Evidence, Trace Portal. |
| Kích hoạt | Cơ sở sơ chế hoàn tất cân và cần ghi nhận phép biến đổi, sau đó phát hành tem cho lô đầu ra đủ điều kiện. |
| Tiền điều kiện | PROC được cấp quyền tại cơ sở giữ hàng. Đầu vào có tồn khả dụng, phiên bản lô và bằng chứng bắt buộc. Lệnh chứa loại biến đổi, lượng sử dụng từng đầu vào, lượng đầu ra, hao hụt, chứng từ cân và khóa idempotency. |
| Luồng chính | 1. Lot kiểm tra chốt mạng, khóa số dư đầu vào theo thứ tự xác định và kiểm tra lại phiên bản, quyền giữ hàng, dung sai và điều kiện an toàn.<br>2. Lot commit lượng tiêu thụ, lô đầu ra, cạnh phả hệ và outbox trong cùng giao dịch. Trả transformationId, danh sách lotId đầu ra và trạng thái bằng chứng.<br>3. Audit neo sự kiện biến đổi theo UC-04. Trace cập nhật dữ kiện có thể đưa vào bản công bố.<br>4. PROC đề nghị cấp tem. QA duyệt binding, phiên bản công bố và bằng chứng chất lượng tương ứng. Trace ghi quyết định phát hành để Audit neo.<br>5. Sau khi nhận xác nhận neo, Trace kiểm tra trạng thái hiện hành tại Lot rồi kích hoạt binding nếu đủ điều kiện. QR trỏ đến đúng lô và phiên bản nội dung được duyệt. Quyền xuất và bán tiếp tục được Lot kiểm tra tại giao dịch tương ứng. |
| Luồng thay thế | Phép biến đổi có thể tiêu thụ một phần đầu vào. Phần còn lại giữ mã lô và số dư tại điểm hiện tại. Sai số cân trong dung sai được ghi có dấu. In lại tem dùng binding hiện có. Thay mã tạo binding mới theo quyết định đã duyệt và giữ trạng thái mã cũ để người quét nhận biết. |
| Ngoại lệ phân tán | Nếu hai lệnh tranh cùng số dư, Lot đánh giá lệnh đến sau trên dữ liệu đã commit. Lệnh thất bại trả xung đột theo dòng, giữ nguyên tồn và phả hệ. Nếu phản hồi commit bị mất, client tra cứu hoặc gửi lại cùng khóa lệnh. Nếu broker, KMS hoặc kho bằng chứng gián đoạn, phép biến đổi đã commit vẫn có thể đối soát và các lô đầu ra chờ bằng chứng. Nếu khóa an toàn xuất hiện trong lúc chờ phát hành QR, Trace giữ binding ở trạng thái chờ xử lý. |
| Hậu điều kiện | Mọi lô đầu ra có một phép tạo xác định. Tồn và phả hệ nhất quán. Binding hoạt động có một lô đích và một phiên bản công bố, với lịch sử in lại hoặc thay mã tra cứu được. |
| Truy vết | FR-005–FR-007, FR-016, FR-023, FR-029, FR-030 · BR-004–BR-007, BR-012, BR-018–BR-020. |

## UC-03 — Giám sát chuyến và xử lý vi phạm bảo quản

| Hạng mục | Đặc tả |
| --- | --- |
| UC-ID / tác nhân | UC-03 · Chính: DISP, DRV, QA, DEV. Tham gia: PROC, RET. Hỗ trợ: Logistics, Quality and Telemetry, Lot and Lineage. |
| Kích hoạt | Điều phối chuẩn bị chuyến có yêu cầu theo dõi điều kiện bảo quản. |
| Tiền điều kiện | Manifest có phiên bản, lô, lượng, khoang, điểm giao nhận và thiết bị theo khoảng hiệu lực. Quality có hồ sơ bảo quản từng mặt hàng. Mỗi thiết bị có danh tính và quyền gửi dữ liệu. |
| Luồng chính | 1. Logistics lập manifest và đặt giữ lượng. Tại bàn giao xuất, Lot xác nhận chuyển lượng sang vị trí đang vận chuyển nếu cổng an toàn cho phép.<br>2. Bộ mô phỏng gửi batch số đo. Quality trả kết quả từng phần tử, khử trùng theo deviceId + readingId và lưu cả giờ đo lẫn giờ nhận.<br>3. Quality gắn mẫu theo khoang và khoảng gán tại thời điểm đo, rồi đánh giá riêng theo hồ sơ của từng lô có mặt trong khoang.<br>4. Với vi phạm nghiêm trọng, Quality ghi sự cố và gửi lệnh đặt khóa cho Lot. Màn hình tách đã phát hiện vi phạm khỏi Lot đã xác nhận khóa.<br>5. Điểm nhận ghi lượng thực nhận. Lượng bị khóa hoặc thiếu bằng chứng vào khu chờ. QA xem dữ kiện, chọn cách ly tiếp, kiểm nghiệm, giải phóng hoặc xử lý và ký quyết định. |
| Luồng thay thế | Fixture rau lá có số đo trên 8°C mỗi phút từ 09:00 đến 09:15 thì thỏa điều kiện thời lượng 15 phút của BR-010. Khoảng trống lớn hơn 2 phút ngắt đoạn liên tục và tạo cảnh báo thiếu dữ liệu. Nếu thiết bị được thay lúc 09:12, mẫu đo lúc 09:11 vẫn thuộc khoảng gán cũ dù được gửi sau 09:12. |
| Ngoại lệ phân tán | Nếu manifest đến sau số đo, lưu số đo hợp lệ theo thiết bị ở trạng thái chờ đối chiếu và đánh giá lại khi có khoảng gán. Nếu ID trùng nhưng giá trị khác, giữ bằng chứng xung đột để xác minh. Nếu phản hồi lệnh khóa bị mất, Quality tra trạng thái theo khóa lệnh và báo chưa xác nhận khi chưa có kết quả. Nếu mẫu đến muộn xác lập vi phạm sau khi hàng đã giao tiếp, Quality cập nhật phiên bản sự cố và chuyển danh sách điểm nhận tiềm năng cho QA đánh giá thu hồi. |
| Hậu điều kiện | Có thể tái lập thời gian vi phạm từ mẫu và phiên bản chính sách đã dùng. Số dư thực nhận và trạng thái đủ điều kiện bán được ghi riêng. Bàn giao thiếu, thừa, muộn hoặc mất kết nối có hồ sơ đối soát. |
| Truy vết | FR-007–FR-015, FR-029, FR-030 · BR-006–BR-011, BR-014, BR-016, BR-018, BR-020, BR-022. |

## UC-04 — Neo bằng chứng, xác minh toàn vẹn và đính chính

| Hạng mục | Đặc tả |
| --- | --- |
| UC-ID / tác nhân | UC-04 · Chính: AUD khi xác minh hoặc xuất hồ sơ. Tham gia: SRE, chủ dữ liệu và người phê duyệt đính chính. Hỗ trợ: các producer nghiệp vụ, Audit Evidence, KMS, kho WORM. |
| Kích hoạt | Producer commit sự kiện thuộc diện lưu bằng chứng, verifier chạy theo lịch, hoặc kiểm toán viên yêu cầu xác minh một lô hay dải sự kiện. |
| Tiền điều kiện | Sự kiện nguồn có ID, phiên bản schema, chủ thể, đối tượng, giờ xảy ra và giờ ghi nhận. Producer có watermark dùng cho đối soát. Verifier có quyền đọc object đã khóa và truy cập khóa công khai tương ứng. |
| Luồng chính | 1. Audit khử trùng theo ID nguồn, chuẩn hóa payload và append bản ghi duy nhất theo thứ tự của stream.<br>2. Audit lập checkpoint chứa dải số thứ tự, hash cuối và hash checkpoint liền trước. KMS ký checkpoint. Bản ghi và manifest được lưu dưới dạng object có phiên bản được khóa giữ.<br>3. Audit đọc lại và xác minh object trước khi phát EvidenceAnchored cho các ID sự kiện thuộc checkpoint.<br>4. Verifier đối chiếu chữ ký, chuỗi hash, dải thứ tự, phiên bản object và watermark nguồn. Kết quả có phạm vi, thời điểm xác minh và mã tra cứu.<br>5. AUD có thể xuất gói hồ sơ gồm sự kiện gốc, đính chính, checkpoint và manifest trong phạm vi được cấp. |
| Luồng thay thế | Khi phát hiện dữ liệu nghiệp vụ sai và đủ căn cứ đính chính, chủ dữ liệu lập bản mới tham chiếu bản gốc, có lý do và phê duyệt. Dịch vụ sở hữu đánh giá ảnh hưởng lên tồn, phả hệ, QR hoặc thu hồi, sau đó phát sự kiện điều chỉnh. Ví dụ, sửa lượng đã cân phải kiểm tra lại bảo toàn khối lượng và các đơn vị đã nhận hàng. |
| Ngoại lệ phân tán | Sự kiện lặp giữ nguyên một bản ghi và một vị trí trong stream. Nếu KMS hoặc WORM lỗi, Audit giữ PENDING_ANCHOR, thử lại và cảnh báo sau hai chu kỳ checkpoint pilot. Nếu thấy hash lệch, thiếu bản ghi hoặc checkpoint bất thường, verifier giữ bằng chứng quan sát được, mở sự cố và đánh dấu phạm vi cần xác minh lại. Nếu watermark nguồn báo cao hơn dải đã đối soát, Audit truy tìm bản ghi thiếu trước khi xác nhận hồ sơ đầy đủ. |
| Hậu điều kiện | Từng sự kiện có trạng thái bằng chứng truy vấn được. Hồ sơ xuất giúp người có thẩm quyền xác minh độc lập lịch sử đã neo. Sự kiện gốc, đính chính và tác động điều chỉnh truy vết được theo mã. |
| Truy vết | FR-023–FR-026, FR-029, FR-030 · BR-001, BR-018–BR-020, BR-022, BR-027. |

## UC-05 — Truy ngược bằng QR và hỏi đáp có căn cứ

| Hạng mục | Đặc tả |
| --- | --- |
| UC-ID / tác nhân | UC-05 · Chính: PUB, đối tác đã đăng nhập. Hỗ trợ: Trace Portal, Lot and Lineage, AI Advisory. |
| Kích hoạt | Người dùng quét tem QR hoặc mở URL đã lưu. |
| Tiền điều kiện | Mã QR thuộc miền dịch vụ. Với đối tác, tài khoản có quyền hợp lệ đối với giao dịch chứa lô. Hỏi đáp sử dụng tập dữ kiện được duyệt cho đúng lô, phiên bản và phạm vi người hỏi. |
| Luồng chính | 1. Trace giải mã binding, xác định lô và bản công bố.<br>2. Trace hỏi Lot về trạng thái an toàn hiện hành rồi đặt cảnh báo thu hồi hoặc cách ly ở đầu trang khi có khóa áp dụng. Cảnh báo dùng nội dung được duyệt.<br>3. Trace hiển thị vùng trồng, thời điểm thu hoạch, các mốc biến đổi và bàn giao theo quyền. Đối tác có thể xem chi tiết phả hệ và chứng từ trong phạm vi giao dịch của mình.<br>4. Khi có câu hỏi, Trace gửi câu hỏi cùng tập dữ kiện giới hạn cho AI. Câu trả lời đạt yêu cầu dẫn đến từng trường hoặc tài liệu công bố làm căn cứ. |
| Luồng thay thế | Với mã đã thay hoặc vô hiệu hóa, hiển thị trạng thái và hành động được phép từ hồ sơ binding cũ. Khi chốt mạng đang khoanh vùng và lô chưa được xác nhận thuộc phạm vi, hiển thị thông báo đang xác minh. Khi lô đã có khóa thu hồi theo vụ việc, hiển thị cảnh báo của lô ngay cả khi nội dung công bố chi tiết đang cập nhật. |
| Ngoại lệ phân tán | Khi Lot không phản hồi, trang hiển thị Chưa xác minh được trạng thái hiện tại. Dữ kiện nguồn gốc trước đó được ghi rõ thời điểm xác minh. Nếu AI timeout, trích dẫn không khớp hoặc câu hỏi vượt phạm vi, Trace dùng FAQ đã duyệt hoặc thông báo chưa có dữ kiện. Với mã không hợp lệ, trang hiển thị thông báo tra cứu thất bại và hướng dẫn đối chiếu mã in. |
| Hậu điều kiện | Kết quả hiển thị đúng phạm vi quyền. Cảnh báo an toàn vẫn xuất hiện khi AI gián đoạn. Câu trả lời và mã nguồn dữ kiện có thể đối chiếu trong kiểm thử. |
| Truy vết | FR-006, FR-016–FR-018, FR-021, FR-028 · BR-001, BR-012–BR-016, BR-021, BR-022. |

## UC-06 — Kích hoạt và khoanh vùng thu hồi khẩn cấp

| Hạng mục | Đặc tả |
| --- | --- |
| UC-ID / tác nhân | UC-06 · Chính: RC. Tham gia: QA, điểm giữ hoặc đã nhận hàng. Hỗ trợ: Recall, Lot and Lineage, Trace Portal, Audit Evidence. |
| Kích hoạt | QA hoặc RC có bằng chứng về một lô nghi vấn từ kiểm nghiệm, sự cố vận chuyển hoặc phản ánh đã xác minh. |
| Tiền điều kiện | Có lô nghi vấn, mạng truy xuất, nguyên nhân, mức độ, bằng chứng và người phê duyệt hợp lệ. Lệnh khẩn dùng xác thực tăng cường, có lý do và người hậu kiểm theo mục 2.2. |
| Luồng chính | 1. Recall lưu lệnh đã duyệt với PENDING_ACTIVATION và khóa lệnh ổn định.<br>2. Lot nhận lệnh, lấy khóa độc quyền của chốt mạng và commit chốt. Giao dịch xuất, bán hoặc biến đổi đã commit trước mốc này được đưa vào dữ liệu khoanh vùng. Lệnh ghi đến sau phải kiểm tra chốt đang mở.<br>3. Từ lô nghi vấn, Lot duyệt toàn bộ hậu duệ, gộp lô trùng qua nhiều đường và lấy các vị trí đang giữ, đang vận chuyển hoặc từng nhận hàng. Phiên bản phạm vi gắn với mốc dữ liệu đã đối soát.<br>4. Lot ghi khóa theo từng lô. Chốt tạm của vụ việc chỉ được kết thúc sau khi bộ khóa và phạm vi đã được xác nhận đầy đủ.<br>5. Recall nhận phạm vi, mở đầu việc tại từng điểm nhận và gửi cảnh báo. Trace hiển thị trạng thái từ Lot trong lúc bản chiếu cập nhật. Sự kiện kích hoạt và thay đổi phạm vi được chuyển cho Audit.<br>6. Chuyển sang UC-07 để nhận xác nhận và số liệu xử lý. |
| Luồng thay thế | Nếu một vụ khác đang mở trong cùng mạng, Lot theo dõi chốt và khóa riêng theo từng vụ. Lô đã bán hết vẫn được đưa vào phạm vi tác động. Các nhánh cùng tham gia một mẻ gộp được đánh dấu phục vụ điều tra. Chỉ mở rộng phạm vi sang phần độc lập khi có căn cứ phù hợp. |
| Ngoại lệ phân tán | Nếu mất phản hồi từ Lot, Recall tra kết quả theo khóa lệnh. Khi chưa biết kết quả, màn hình giữ PENDING_ACTIVATION và hiển thị quy trình liên lạc khẩn. Nếu tác vụ khoanh vùng dừng giữa chừng, chốt tạm giữ hiệu lực và có thể tiếp tục từ công việc đã ghi. Nếu có báo cáo giao nhận muộn, hệ thống cập nhật phiên bản phạm vi và gửi phần thay đổi đến điểm liên quan. |
| Hậu điều kiện | Có thời điểm kích hoạt đối soát được, danh sách lô ảnh hưởng, bằng chứng đường lan truyền và đầu việc theo điểm nhận. Thất bại của dịch vụ gửi thông báo được theo dõi riêng với hiệu lực khóa tại Lot. |
| Truy vết | FR-006, FR-009–FR-011, FR-017, FR-019–FR-023, FR-029 · BR-001, BR-006–BR-008, BR-013–BR-020. |

## UC-07 — Xác nhận cách ly, đối soát và đóng thu hồi

| Hạng mục | Đặc tả |
| --- | --- |
| UC-ID / tác nhân | UC-07 · Chính: RET, PROC, RC. Tham gia: DRV, QA, AUD. Hỗ trợ: Recall, Lot and Lineage, Audit Evidence. |
| Kích hoạt | Điểm nhận nhận nhiệm vụ thu hồi có phiên bản phạm vi và lượng dự kiến. |
| Tiền điều kiện | Người phản hồi được cấp quyền tại điểm giữ hàng hoặc chuyến được giao. Có mã vụ việc, lô, điểm nhận và phiên bản áp dụng. |
| Luồng chính | 1. Điểm nhận xác nhận đã tiếp nhận thông báo, kiểm đếm và ghi lượng được cách ly, đã trả, đã hủy, đã bán hoặc còn chưa xác định.<br>2. Recall đối chiếu với lịch sử bàn giao và tồn đã ghi. Mỗi lượng chỉ thuộc một kết quả tại thời điểm cắt dữ liệu. Ví dụ, lượng chuyển từ cách ly sang hủy được tính trong nhóm đã hủy.<br>3. QA hoặc RC xác minh bằng chứng xử lý theo quyền. Giao dịch trả hoặc hủy vật lý được Lot xác nhận bằng mã dịch chuyển.<br>4. RC duyệt đối soát và đóng hồ sơ khi đủ điều kiện. Các lô chưa thể xử lý dứt điểm phải có lý do, bằng chứng và người chấp nhận rủi ro được ủy quyền.<br>5. Recall lưu hồ sơ kết thúc để kiểm toán và giữ lịch sử cảnh báo. Việc đưa hàng trở lại lưu thông cần các quyết định xử lý và QA riêng theo BR-017. |
| Luồng thay thế | Khi hàng đã bán, cửa hàng khai lượng theo lô và chứng từ tổng hợp. Nếu đối tác trả lượng đang cách ly về kho trung tâm, điểm gửi và điểm nhận đối soát theo cùng mã dịch chuyển để nhận diện cùng một lượng hàng. |
| Ngoại lệ phân tán | Gửi lại cùng mã xác nhận giữ nguyên một tác động. Nếu phạm vi thay đổi trong lúc điểm nhận đang khai, Recall giữ bằng chứng đã nộp, chỉ ra phần chênh lệch với phiên bản mới và yêu cầu xác nhận bổ sung cho phần thay đổi. Khi chứng từ hủy đã nộp nhưng Lot chưa xác nhận dịch chuyển, hệ thống ghi rõ chờ đối soát lượng. |
| Hậu điều kiện | Mỗi điểm nhận có kết quả và bằng chứng theo phiên bản phạm vi. Vụ việc có thể đóng khi chênh lệch đã được giải quyết hoặc xử lý theo ngoại lệ có thẩm quyền. Khóa còn hiệu lực tiếp tục được thực thi sau khi đóng hồ sơ. |
| Truy vết | FR-010, FR-011, FR-021–FR-026, FR-029 · BR-001, BR-008, BR-016–BR-020, BR-022. |
