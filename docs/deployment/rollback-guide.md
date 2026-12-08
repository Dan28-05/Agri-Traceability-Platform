# Rollback ứng dụng và khôi phục dữ liệu

## Local

1. Dừng tiến trình ứng dụng đang chạy và ghi lại revision, log, cổng và lỗi quan sát được.
2. Chạy lại bản build từ revision đã kiểm tra với cấu hình local tương thích. Kiểm tra Gateway, route qua proxy và health của các dịch vụ liên quan.
3. Khi khôi phục thử DB, dùng bản sao cô lập, giữ volume và dữ liệu hiện có, kiểm tra sức khỏe rồi đối chiếu số liệu. Thẩm định tác động của migration trước khi chạy lệnh.

## Kế hoạch staging và pilot

> Source: SRS v0.1 (Planned) — NFR-05, NFR-07–NFR-09 và NFR-15.

- Rollback ứng dụng theo image digest và cấu hình đã phê duyệt. Duy trì tương thích schema khi các replica chạy chồng phiên bản. Diễn tập rollback một phát hành lỗi trong 15 phút.
- Phục hồi DB từ backup/PITR tại điểm xác nhận, với RPO ≤ 5 phút và RTO ≤ 2 giờ. Trước khi mở lại phát hành hoặc xuất/bán, đối soát giao dịch có thể thiếu, các chốt/khóa thu hồi, số dư và trạng thái outbox/inbox. Giữ cảnh báo an toàn trong thời gian đối soát.
- Audit đối chiếu checkpoint, chữ ký, object version và watermark sau khi khôi phục. Ghi kết quả, mốc thời gian, người phê duyệt và bằng chứng NFR-05. [Ngưỡng và cách đo](../requirements/non-functional-requirements.md) · [Release gate](../sprints/sprint-10.md)

TBD — cập nhật khi triển khai Sprint 1: quy trình backup/restore thử local và schema baseline. Lệnh rollback của nền tảng, vị trí backup, người trực và kết quả diễn tập staging cần xác nhận trong Sprint 10.
