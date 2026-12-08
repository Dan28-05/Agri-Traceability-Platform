# Yêu cầu sản phẩm · Pilot truy xuất nguồn gốc nông sản

> Source: SRS v0.1 (Planned) — §1

## Hiện trạng và điểm nghẽn

| Điểm nghẽn cần kiểm chứng khi khảo sát | Tác động nghiệp vụ | Yêu cầu đối với hệ thống |
| --- | --- | --- |
| Nhà vườn, cơ sở sơ chế và nhà bán lẻ dùng mã lô cục bộ hoặc bảng tính riêng. | Chứng từ có thể cho biết ai bán hàng, nhưng đội QA mất thời gian xác định đúng vùng trồng và đợt thu hoạch. | Định danh lô xuyên suốt, lưu mã đối tác theo phạm vi và ghi nhận sự kiện tại từng điểm giao nhận. |
| Sau gộp, sơ chế và chia quy cách, mã trên thùng thành phẩm có thể mất liên kết với lô đầu vào. | Không khoanh được phạm vi ảnh hưởng khi kiểm nghiệm phát hiện một lô nguyên liệu có vấn đề. | Lưu từng quan hệ đầu vào–biến đổi–đầu ra, lượng thực tế, hao hụt và người xác nhận. |
| Bàn giao hàng và dữ liệu điều kiện bảo quản đến qua các kênh khác nhau. | Hàng đã nhập kho trong khi nhiệt độ chuyến đi còn thiếu hoặc cảnh báo đến muộn. | Liên kết lô với chuyến, khoang và khoảng thời gian. Tách xác nhận đã nhận hàng khỏi quyết định cho phép bán hoặc chuyển tiếp. |
| Tem QR chứa nội dung tĩnh, còn chứng nhận và tình trạng thu hồi thay đổi theo thời gian. | Người quét có thể thấy thông tin hết hiệu lực. Tem bị sao chép vẫn có thể trỏ đến một lô có thật. | QR dẫn đến hồ sơ có kiểm soát công bố, đọc trạng thái thu hồi hiện hành và ghi nhận dấu hiệu sao chép ở mức phù hợp với loại tem. |
| Bản ghi có thể được sửa trực tiếp hoặc hồ sơ cũ bị thất lạc. | Kiểm toán viên khó phân biệt đính chính hợp lệ với sửa hoặc xóa trái phép. | Ghi đính chính bằng sự kiện mới, lưu checkpoint đã ký và xác minh độc lập lịch sử đã chốt. |

Đây là các giả thuyết khảo sát của dự án. Đội BA kiểm chứng chúng bằng chứng từ thực tế và một cuộc diễn tập thu hồi trước pilot. FAO ước tính hao hụt toàn cầu của nhóm rau quả năm 2023 là 25,4% từ sau thu hoạch qua các khâu trước bán lẻ. Số liệu này mô tả bối cảnh ngành. Baseline của pilot sẽ lấy từ dữ liệu của các đơn vị tham gia. FAO Food Loss Index

## Mục tiêu, KPI và chủ sở hữu

| Mã | Mục tiêu | KPI pilot và cách đo | Chủ sở hữu nghiệp vụ |
| --- | --- | --- | --- |
| BO-01 | Truy được nguồn gốc và lịch sử của lô đã phân phối. | 100% lô xuất thử có chuỗi bằng chứng về nguồn và các lần biến đổi. Ít nhất 99% sự kiện truy xuất trọng yếu có đủ trường bắt buộc theo mẫu trong 30 ngày pilot. | Trưởng QA |
| BO-02 | Khoanh vùng và thu hồi nhanh. | Trong diễn tập với tối đa 10.000 lô và 100.000 liên kết phả hệ, khóa xuất bán trong tối đa 15 giây kể từ lúc phê duyệt lệnh trên hệ thống khỏe mạnh. Trong tối đa 5 phút, lập danh sách lô và điểm nhận, đạt 100% độ bao phủ so với bộ dữ liệu đối chứng. | Chỉ huy thu hồi |
| BO-03 | Phát hiện sai lệch điều kiện bảo quản trước khi hàng tiếp tục lưu thông. | Ít nhất 95% vi phạm đã được cài vào dữ liệu mô phỏng phát cảnh báo trong 2 phút sau khi hệ thống nhận đủ mẫu xác lập vi phạm. Đo riêng độ trễ từ thời điểm xảy ra đến thời điểm nhận, bao gồm chuyến mất kết nối. | Trưởng QA và vận tải |
| BO-04 | Cung cấp lịch sử có thể xác minh độc lập. | Phát hiện 100% ca chỉnh sửa, xóa, đảo thứ tự hoặc cắt đuôi thuộc bộ thử có checkpoint đối chứng. Phát cảnh báo trong 5 phút kể từ khi ca kiểm tra bắt đầu. | Kiểm toán nội bộ |
| BO-05 | Giảm công việc kiểm duyệt thủ công và cung cấp thông tin QR đáng tin cậy. | Giảm ít nhất 25% trung vị thời gian xử lý hồ sơ có AI hỗ trợ trên hai nhóm hồ sơ cùng độ phức tạp. 100% câu trả lời QR được chấp nhận trong tập kiểm thử có căn cứ được công bố. Không có quyết định duyệt tự động do AI. | QA và chủ sản phẩm |
| BO-06 | Giảm hao hụt và cải thiện đối soát nhà cung cấp. | Khi bật nhóm mở rộng, đo giá trị hàng hủy do quá hạn trên mỗi tấn nhập. Mục tiêu giảm 10% tương đối so với bốn tuần đối chứng có cùng cơ cấu hàng. Theo dõi riêng chênh lệch bàn giao và thời gian xử lý khiếu nại. | Vận hành bán lẻ |

## Phạm vi pilot

| Trong phạm vi | Ngoài phạm vi pilot |
| --- | --- |
| Quản lý tổ chức, cơ sở, vùng trồng, mùa vụ, nhật ký canh tác và kiểm duyệt thu hoạch. | Quản trị tài chính, kế toán, đặt hàng, thanh toán, tối ưu tuyến đường và thay thế ERP, WMS hoặc POS. |
| Tạo lô gốc, sơ chế, gộp, tách, ghi hao hụt, tồn theo điểm giữ hàng và lịch sử bàn giao. | Truy xuất từng đơn vị bán lẻ bằng serial đại trà. Pilot lấy lô làm đơn vị truy xuất và thu hồi. |
| Theo dõi chuyến, khoang và chỉ số nhiệt độ hoặc độ ẩm theo hồ sơ bảo quản. Mô phỏng vi phạm, mất kết nối, dữ liệu trùng và đến muộn. | Cung cấp thiết bị thật, chứng nhận hiệu chuẩn cảm biến, điều khiển kho lạnh hoặc phương tiện. |
| Phát hành QR, truy ngược cho người tiêu dùng và đối tác, truy xuôi để thu hồi, xác nhận cách ly, hoàn trả, hủy hoặc đã bán. | Điều phối công việc thu gom vật lý và tự động nộp báo cáo vào hệ thống của cơ quan quản lý. |
| Lưu bằng chứng chống sửa, xuất hồ sơ kiểm toán, AI hỗ trợ kiểm duyệt và giải đáp thông tin đã công bố. | AI phê duyệt hồ sơ, kết luận an toàn thực phẩm, quyết định thu hồi hoặc thay thế kiểm nghiệm. |
| Các tính năng mở rộng gồm kiểm soát PHI, chứng nhận, FEFO, dự báo rủi ro bảo quản, khiếu nại, điểm nhà cung cấp và trao đổi EPCIS. | Chứng nhận tuân thủ theo từng thị trường, triển khai blockchain liên doanh nghiệp và chia sẻ dữ liệu giữa các mạng truy xuất độc lập. |

## Giả định vận hành và chuẩn truy xuất

Phạm vi hàng hóa. Pilot phục vụ rau ăn lá và trái cây tươi quản lý theo khối lượng tịnh. Mốc thiết kế ban đầu là 5 vùng trồng, 2 cơ sở sơ chế, 3 đơn vị vận tải và 30 điểm phân phối trong một mạng truy xuất. Một lô có thể có số dư ở nhiều điểm giữ hàng.

Điều kiện vận hành. Kênh hiện trường có thể lưu bản nháp offline. Xác nhận xuất bán, xuất kho hoặc giao để chuyển tiếp cần quyết định trực tuyến từ hệ thống. Đối tác tham gia phải đưa điểm kiểm tra này vào quy trình quét hoặc tích hợp POS/WMS. Khi mất kết nối, đối tác chuyển hàng sang khu chờ xác minh.

Dữ liệu hiện trường. Bản ghi có thể được nhập sau khi sự việc xảy ra. Hệ thống lưu thời điểm xảy ra, thời điểm tiếp nhận và thứ tự commit riêng. Một báo cáo giao nhận đến muộn vẫn có thể được ghi nhận như sự kiện thực tế và bổ sung vào hồ sơ thu hồi.

Hồ sơ chính sách. QA sở hữu ngưỡng nhiệt độ, độ ẩm, thời gian vi phạm, dung sai cân và điều kiện phát hành hàng theo mặt hàng, công đoạn và thời gian hiệu lực. Giá trị dùng trong ví dụ là fixture kiểm thử. PHI được dẫn chiếu từ nhãn hoặc hồ sơ áp dụng cho đúng sản phẩm, cây trồng và thị trường. Kết quả kiểm tra thời gian cách ly và kết quả kiểm nghiệm dư lượng là hai bằng chứng riêng. FAO về pre-harvest interval

Chuẩn truy xuất. Hệ thống xác định Critical Tracking Events (CTE) tại thu hoạch, biến đổi, xuất, nhận và xử lý thu hồi. Key Data Elements (KDE) của mỗi sự kiện gồm đối tượng, bên thực hiện, nơi xảy ra, thời điểm, công đoạn và các tham chiếu liên kết. Dùng định danh nội bộ bắt buộc, thêm định danh GS1 khi đã được cấp và xác thực. GS1 Global Traceability Standard · ISO 22005:2007

## Truy vết

[RBAC](rbac-matrix.md) · [Luật nghiệp vụ](business-rules.md) · [FR](functional-requirements.md) · [NFR](non-functional-requirements.md) · [Use case](use-cases.md) · [Nghiệm thu](../acceptance/traceability.md)
