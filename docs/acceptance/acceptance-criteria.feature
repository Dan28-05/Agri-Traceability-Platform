# Source: SRS v0.1 (Planned) — §9.1
# Đối chiếu §9.2 trong traceability.md.
# Các mã AC dùng trong báo cáo nghiệm thu. Mỗi scenario khởi tạo lại fixture và dùng thời gian ảo khi kiểm tra timeout, retry hoặc dữ liệu đến muộn. Kịch bản tiêm lỗi ghi hoặc xóa lịch sử chỉ chạy trên bản sao dữ liệu thử nghiệm. Kịch bản Gherkin cung cấp hợp đồng hành vi cho QA gắn step definitions.
Feature: Nghiệm thu SRS truy xuất nguồn gốc nông sản

  @AC-01 @UC-01 @BO-01
  Scenario: Duyệt thủ công khi AI lỗi và sự kiện duyệt bị giao lặp
    Given nhà vườn đã nộp hồ sơ phiên bản 3 với một dòng thu hoạch 60000 gram hợp lệ
    And dịch vụ AI không phản hồi và cán bộ QA độc lập có đủ chứng từ gốc
    When cán bộ QA duyệt bằng checklist thủ công
    And broker giao cùng sự kiện HarvestApproved ba lần
    Then hồ sơ phiên bản 3 có đúng một quyết định APPROVE
    And đúng một lô gốc có 60000 gram tại cơ sở đầu tiên
    And mỗi lần xử lý lặp liên kết lại cùng mã lô gốc

  @AC-02 @UC-02 @BO-01
  Scenario Outline: Phép gộp tôn trọng biên dung sai cân
    Given hai lô đầu vào có lần lượt 60000 và 40000 gram đủ điều kiện
    And hồ sơ cân đặt dung sai 100 gram và hao hụt đo được 2000 gram
    When nhân viên yêu cầu gộp toàn bộ thành một lô đầu ra "<luong>" gram
    Then API trả mã HTTP "<http>"
    And số lô đầu ra mới cùng số phép biến đổi đã commit đều bằng "<soBanGhi>"
    And tổng tồn còn lại tại hai lô đầu vào là "<tonConLai>" gram

    Examples:
      | luong | http | soBanGhi | tonConLai |
      | 97900 | 201  | 1        | 0         |
      | 97899 | 422  | 0        | 100000    |

  @AC-03 @UC-02 @BO-01
  Scenario: Hai lệnh tranh số dư cùng phiên bản lô
    Given lô S có 50000 gram khả dụng và không có khóa
    When hai lệnh hợp lệ song song cùng yêu cầu dùng 40000 gram của lô S
    And bên gọi gửi lại lệnh đã thành công với cùng khóa và nội dung
    Then đúng một phép biến đổi có kết quả đã commit
    And lệnh tranh chấp bị từ chối theo phiên bản hoặc số dư
    And lô S còn 10000 gram và lần gửi lại trả cùng mã lô đầu ra

  @AC-04 @UC-03 @BO-03
  Scenario: Mẫu muộn xác lập vi phạm cho đúng lô trong khoang
    Given một khoang có lô X dùng hồ sơ nhiệt độ lớn hơn 8 độ C trong 15 phút
    And có số đo 9 độ C mỗi phút từ 09:00 đến 09:15 trừ 09:07 và 09:08
    And lô Y ở khoang khác có dữ liệu đạt ngưỡng
    When thiết bị gửi muộn hai mẫu còn thiếu
    And thiết bị gửi lặp mẫu 09:08 với cùng ID và nội dung
    Then Quality xác lập một sự cố nghiêm trọng 15 phút cho lô X
    And thứ tự xử lý dùng giờ đo và mẫu lặp không tăng số bản ghi
    And Lot xác nhận đúng một khóa tương ứng cho X và không áp khóa đó lên Y

  @AC-05 @UC-02 @UC-04 @BO-04
  Scenario: Kho WORM gián đoạn sau khi biến đổi đã commit
    Given phép tách đã commit hai lô đầu ra và outbox
    And KMS ký được nhưng kho WORM tạm thời không ghi được
    When nhân viên yêu cầu phát hành lô con có yêu cầu bằng chứng
    Then bằng chứng lô con ở trạng thái PENDING_ANCHOR và yêu cầu chưa được phát hành
    And hệ thống giữ đúng hai lô đầu ra và không chạy lại phép tách
    When kho WORM phục hồi và nhận lại cùng bản ghi nguồn
    Then mỗi sự kiện có đúng một kết quả neo đã xác minh trong nghiệp vụ
    And lô chỉ đủ điều kiện phát hành sau khi các điều kiện QA và khóa hiện hành cũng đạt

  @AC-06 @UC-04 @BO-04
  Scenario Outline: Phát hiện can thiệp lịch sử đã có checkpoint đối chứng
    Given bản sao thử nghiệm có dải sự kiện đã được ký và neo tới chỉ số 57
    And bản checkpoint và object độc lập vẫn truy cập được
    When bộ thử tạo thay đổi "<thayDoi>" trên bản sao sổ
    And verifier kiểm tra dải bị ảnh hưởng
    Then verifier tạo phát hiện toàn vẹn trong 5 phút kể từ lúc bắt đầu kiểm tra
    And gói kiểm toán nêu dải đã ảnh hưởng và checkpoint bị đối chiếu
    And hệ thống giữ bằng chứng quan sát được để điều tra

    Examples:
      | thayDoi                             |
      | sửa khối lượng của bản ghi 56       |
      | xóa bản ghi 55 ở giữa dải           |
      | hoán đổi số thứ tự bản ghi 54 và 55 |
      | cắt bỏ bản ghi cuối có chỉ số 57    |

  @AC-07 @UC-06 @BO-02
  Scenario: Thu hồi A1 đúng phả hệ và xử lý xuất hàng cạnh tranh với chốt
    Given fixture phả hệ A1 ở mục 6.3 với 50 kg tại kho và 16 kg đã bán
    And lệnh xuất 10 kg của C2 tới Z đã commit ngay trước chốt thu hồi
    When chỉ huy phê duyệt thu hồi A1 và Lot commit chốt
    And một lệnh xuất mới từ C1 yêu cầu commit sau chốt
    Then lệnh xuất mới bị từ chối và số dư của C1 giữ nguyên
    And phạm vi gồm chính xác A1, M, P, C1 và C2
    And báo cáo 76 kg thành phẩm gồm 50 kg tại kho, 10 kg đang đi và 16 kg đã bán
    And A2 ở ngoài phạm vi theo bằng chứng và B được ghi là lô liên quan

  @AC-08 @UC-06 @BO-02
  Scenario: Mất phản hồi mở chốt và worker khoanh vùng dừng giữa chừng
    Given Recall đã lưu mã lệnh phê duyệt và Lot đã commit chốt
    And phản hồi mở chốt bị mất trước khi Recall ghi nhận
    When worker Recall tra lại theo khóa lệnh
    And worker khoanh vùng bị dừng rồi tiếp tục
    Then Recall nhận lại cùng thời điểm kích hoạt và cùng mã chốt
    And chốt vẫn có hiệu lực cho đến khi tất cả khóa theo lô của phạm vi đã commit
    And cùng vụ việc có đúng một lần kích hoạt và không tạo việc thông báo lặp cho cùng phiên bản

  @AC-09 @UC-05 @BO-02 @BO-05
  Scenario Outline: Cảnh báo QR dùng trạng thái có thẩm quyền khi projection cũ và AI lỗi
    Given trang công bố QR có dữ kiện đã xác minh trước đó
    And bản công bố hiện tại chưa có cảnh báo thu hồi
    And bản chiếu chưa nhận được thay đổi thu hồi và AI không phản hồi
    When người tiêu dùng quét QR và truy vấn Lot cho kết quả "<ketQuaLot>"
    Then cảnh báo đầu trang là "<canhBao>"
    And khu vực hỏi đáp dùng fallback đã duyệt hoặc báo thiếu dữ kiện

    Examples:
      | ketQuaLot | canhBao                                  |
      | RECALLED  | Lô thuộc phạm vi thu hồi                 |
      | TIMEOUT   | Chưa xác minh được trạng thái hiện tại   |

  @AC-10 @UC-07 @BO-02
  Scenario: Đối soát đóng vụ việc không đếm trùng lượng đã hủy
    Given điểm nhận có nghĩa vụ đối soát 30000 gram
    And điểm nhận đã cách ly đủ 30000 gram rồi gửi chứng từ hủy cho cùng lượng
    When chỉ huy yêu cầu đóng trước khi Lot xác nhận giao dịch hủy
    Then hệ thống giữ trạng thái chờ đối soát lượng
    When Lot xác nhận giao dịch hủy và chỉ huy gửi yêu cầu đóng hợp lệ
    Then 30000 gram chỉ được tính ở nhóm đã hủy trong tổng đối soát cuối
    And hồ sơ được đóng và chỉ thị khóa còn hiệu lực vẫn được giữ

  @AC-11 @UC-05 @BO-04
  Scenario: Chặn truy cập tài nguyên không thuộc quyền đối tác
    Given đối tác thuộc mạng N1 có quyền đọc một lô trong giao dịch được cấp
    And đối tác có một ID lô và cursor hợp lệ về cú pháp thuộc mạng N2
    When đối tác yêu cầu hồ sơ nội bộ bằng ID hoặc tiếp tục phân trang bằng cursor đó
    Then dịch vụ từ chối cả hai truy vấn và không trả dữ liệu hoặc metadata của mạng N2
    And yêu cầu từ chối có mã tương quan để đối soát

  @AC-12 @UC-02 @BO-01 @BO-04
  Scenario: Sự kiện lỗi thứ tự vào DLQ rồi được replay sau khi có phụ thuộc
    Given sự kiện TransformationCommitted có tham chiếu lô đầu vào chưa có ở projection
    And đồng hồ thử nghiệm có thể tiến qua lịch retry đã cấu hình
    When consumer xử lý hết ngân sách retry trong lúc chưa có dữ kiện nguồn
    Then thông điệp vào DLQ và vẫn giữ nguyên định danh nguồn
    When dữ kiện đầu vào được khôi phục và vận hành replay cùng sự kiện hai lần
    Then projection áp dụng đúng một phép biến đổi
    And trace của lần replay liên kết được với sự kiện và lý do lỗi ban đầu

  @AC-13 @UC-05 @BO-05
  Scenario: Từ chối nguồn AI nằm ngoài bản công bố được phép
    Given QR trỏ tới bản công bố phiên bản 2 có nguồn được duyệt S1
    And AI đề xuất câu trả lời có trích dẫn tới tài liệu nội bộ S9
    When Trace kiểm tra các trích dẫn trước khi hiển thị
    Then câu trả lời đề xuất bị loại và người quét nhận fallback đã duyệt
    And nội dung, đường dẫn và mã tài liệu S9 không xuất hiện trong phản hồi công khai
