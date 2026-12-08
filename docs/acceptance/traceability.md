# Truy vết nghiệm thu và bằng chứng bàn giao

> Source: SRS v0.1 (Planned) — §9.2

[13 kịch bản Gherkin](acceptance-criteria.feature) · [NFR và quy tắc đo](../requirements/non-functional-requirements.md) · [Sổ rủi ro](risk-register.md)

| Miền hoặc mục tiêu | Kịch bản trọng điểm | Bằng chứng bổ sung để ký nghiệm thu |
| --- | --- | --- |
| Quyền, canh tác và tạo lô · FR-001–FR-004, BO-01 | AC-01, AC-11 | Ma trận thử từng vai trò, kiểm thử người nộp tự duyệt bị chặn, hồ sơ offline, xung đột phiên bản và nguồn tạo của từng lô. |
| Biến đổi và tồn · FR-005–FR-007, FR-011 | AC-02, AC-03, AC-05, AC-07, AC-10, AC-12 | Báo cáo tồn nguồn, đang đi và đích. Truy ngược đủ đầu vào, xác nhận trả hàng không vượt lượng đã bán, báo cáo NFR-05. |
| Giao nhận và bảo quản · FR-008–FR-010, FR-012–FR-015, BO-03 | AC-04, AC-07, AC-08 | Bằng chứng nhận thiếu/thừa, gán thiết bị có hiệu lực theo thời gian, tái lập seed của mô phỏng, độ trễ mẫu và khóa. Đo NFR-02, NFR-03. |
| QR và AI · FR-016–FR-018, FR-027, FR-028, BO-05 | AC-01, AC-05, AC-09, AC-11, AC-13 | In lại, thay mã, xem quyền công khai/đối tác, bộ câu hỏi có nguồn và báo cáo thời gian duyệt. Đo NFR-01, NFR-14. |
| Thu hồi · FR-019–FR-022, BO-02 | AC-07–AC-10 | Diễn tập thu hồi với bên gửi, giữ và nhận hàng. Kiểm chốt chồng lấn, thông báo thất bại, thay đổi phạm vi sau bàn giao muộn và đo NFR-04. |
| Kiểm toán, giao tiếp và CTE · FR-023–FR-026, FR-029, FR-030, BO-04 | AC-05, AC-06, AC-12 | Gói verify bằng khóa công khai, thử đính chính hợp lệ từng miền, replay DLQ, kiểm tra đủ KDE và báo cáo khôi phục. Đo NFR-06–NFR-12, NFR-15. |
| Mở rộng · FR-031–FR-038, BO-06 | Bộ nghiệm thu tương ứng khi tính năng được bật | Fixture PHI nhiều lần xử lý, chứng nhận đổi hiệu lực, cùng hạn FEFO, đối chứng dự báo, khiếu nại chưa xác minh, cỡ mẫu điểm nhà cung cấp, bộ JSON Schema EPCIS và trường hợp QR nhiều lượt quét hợp lệ. |

Điều kiện đề xuất phát hành pilot. Chủ nghiệp vụ và QA xác nhận các yêu cầu Must qua kịch bản hoặc bằng chứng bổ sung. Vận hành cung cấp kết quả bài tải và bài khôi phục. Kiểm toán xác minh được gói bằng chứng mẫu. Trưởng QA và chỉ huy thu hồi ký kết quả diễn tập, bao gồm hành vi dừng giao hoặc bán khi đối tác mất kết nối. Khi một kiểm thử Must chưa đạt, ghi mã yêu cầu, dữ liệu tái hiện, kết quả thực tế, người xử lý và điều kiện kiểm thử lại. Các mục Should và Could có thể phát hành theo đợt sau khi đạt bộ nghiệm thu tương ứng.
