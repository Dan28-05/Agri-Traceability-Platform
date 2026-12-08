# Kế hoạch 12 Sprint Backend

Đây là kế hoạch Backend của [lộ trình dùng chung](roadmap.md). Sprint 1–10 hoàn thành Pilot Core Must, Sprint 11 triển khai Should và Sprint 12 triển khai Could.

> Source: SRS v0.1 (Planned) — §4–5, §7–9 và Phụ lục A cho mã truy vết, hợp đồng, dữ liệu và nghiệm thu.

Kế hoạch 12 Sprint dùng cho triển khai theo miền. `.aidlc/config.yaml` ghi cadence gốc 3 sprint. Khi báo cáo theo AIDLC, lưu bằng chứng theo các cổng thiết kế, xác minh và phát hành áp dụng cho từng đợt.

| Sprint | Mục tiêu | Exit gate chính |
| ---: | --- | --- |
| 1 | [Hạ tầng, định danh và giao tiếp tin cậy](sprint-1.md) | Có lệnh build/test chạy trên CI, migration bootstrap trên DB sạch, cấu hình auth/hợp đồng đã review và log chứng minh các điểm gãy publish/ACK. |
| 2 | [Canh tác, duyệt thu hoạch và lô gốc](sprint-2.md) | Có bằng chứng đối soát hồ sơ → quyết định → dòng duyệt → lô → số dư, PK/UK đã kiểm và hợp đồng nộp/duyệt khớp thao tác. |
| 3 | [Biến đổi, phả hệ và tồn theo lô](sprint-3.md) | Đối soát lượng đầu vào/ra/hao hụt, không tồn âm hay chu trình trên fixture. Có bằng chứng replay không làm tăng số dư và contract test trả lỗi. |
| 4 | [Vận tải, đặt giữ và bàn giao](sprint-4.md) | Các nhánh mất phản hồi, giao lặp và báo muộn có dấu vết theo `operationId`; review test đối soát số dư và điểm nhận. |
| 5 | [Chất lượng, telemetry và mô phỏng](sprint-5.md) | Bằng chứng mẫu đã báo lưu có bản ghi bền, dedup chính xác và mọi quyết định tra được cả kết luận QA lẫn kết quả áp dụng tại Lot. |
| 6 | [Audit, checkpoint WORM, đính chính và DLQ](sprint-6.md) | Verifier độc lập xác minh gói thử, kiểm việc đọc lại object/checkpoint và watermark. Lưu bằng chứng fault injection cho WORM, signer, consumer và DLQ. |
| 7 | [Trace Portal và phát hành QR](sprint-7.md) | Có bằng chứng công bố và thu hồi quyền, kiểm cache và trạng thái `UNKNOWN`, bộ contract nội bộ của Trace → Lot tích hợp được. |
| 8 | [Thu hồi khẩn cấp và đối soát phạm vi](sprint-8.md) | Chứng minh không có lệnh bị khóa được commit sau mốc chốt, tái lập phạm vi và thông báo, đo baseline T0 → chốt/phạm vi theo NFR-04. |
| 9 | [AI Advisory cho hồ sơ và hỏi đáp QR](sprint-9.md) | Kiểm có bằng chứng quota/timeout/fallback, kiểm không rò rỉ prompt/dữ liệu và trace kết quả theo `modelVersion` cho cả hai luồng. |
| 10 | [NFR, kiểm thử tải, DR và nghiệm thu pilot](sprint-10.md) | Chủ nghiệp vụ và QA xác nhận Must; vận hành nộp bài tải/khôi phục; kiểm toán verify gói mẫu; trưởng QA và RC ký diễn tập trước khi triển khai pilot. |
| 11 | [Tính năng mở rộng Should](sprint-11.md) | Mỗi cờ tính năng có dữ liệu và test tương ứng, SRS Should và hồi quy Must được ký trước khi bật. |
| 12 | [Tính năng mở rộng Could](sprint-12.md) | Có báo cáo đánh giá dữ liệu, độ hữu ích và sai số, test quyền riêng tư và phương án vô hiệu hóa từng cờ độc lập. |

- Chốt DB và chủ sở hữu migration theo Sprint. Giữ migration đã áp dụng và kiểm trên DB thử tương thích. [Thiết kế dữ liệu](../architecture/database-design.md)
- Review OpenAPI/CloudEvents với FE và consumer. Ghi bằng chứng thực thi và review/retro theo [quy trình repo](../../.aidlc/lifecycles/05-sprint-delivery.md). Dùng cổng hợp đồng, migration và phê duyệt tương ứng từng thay đổi.
- TBD — chủ dự án xác nhận người phụ trách, lịch và nguồn lực. [Hướng dẫn kiểm thử](../development/testing-guide.md)
