# Sprint 9 — AI Advisory cho hồ sơ và hỏi đáp QR

Kế hoạch Backend · Pilot Core Must

> Source: SRS v0.1 (Planned) — §4–5, §7–9 và Phụ lục A. Phân bổ sprint theo [lộ trình dự án](roadmap.md).

## Sprint Goal

Đưa trích xuất hồ sơ và hỏi đáp có nguồn vào tích hợp mà vẫn giữ quyết định của QA và quyền công bố ở miền sở hữu.

## DB và ERD

Thêm `AI_MODEL`, `AI_RUN` và tham chiếu nguồn ở AI DB. Lưu phiên bản mô hình, tiến độ và căn cứ. Farm giữ lịch sử quyết định QA. [ERD Backend](../architecture/database-design.md)

## External API

`POST /trace/{publicKey}/questions`, cùng trạng thái gợi ý hồ sơ trong API Farm. FE nhận `mode`, `answer`, `citations` và lý do fallback.

## Internal API

`POST /internal/v1/grounded-answers` với phiên bản công bố, danh sách sourceId được phép và ngân sách 1200 ms. Tác vụ trích xuất chạy nền có đường vào đã chốt từ hợp đồng Farm → AI. [Bảng hợp đồng](../api/api-contracts.md)

## CloudEvents

Tiêu thụ `vn.agritrace.farm.HarvestDossierSubmitted.v1` và phát `vn.agritrace.ai.AiExtractionCompleted.v1`. [Catalog v1](../../contracts/events/catalog.md)

## Acceptance Criteria

| FR | UC | AC | NFR |
| --- | --- | --- | --- |
| FR-027, FR-028 | UC-01, UC-05 | AC-01, AC-09, AC-13 | NFR-10, NFR-11, NFR-13, NFR-14 |

Dừng AI để kiểm QA thủ công và QR fallback. Chặn nguồn ngoài tập được phép, đo thời gian duyệt và tỷ lệ câu trả lời có nguồn theo NFR-14. [Bằng chứng nghiệm thu](../acceptance/traceability.md)

## Exit Gate

Kiểm có bằng chứng quota/timeout/fallback, kiểm không rò rỉ prompt/dữ liệu và trace kết quả theo `modelVersion` cho cả hai luồng.

Ghi kết quả lệnh kiểm, link review hợp đồng/migration và quyết định nghiệm thu vào hồ sơ sprint khi thực thi.
