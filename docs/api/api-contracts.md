# Hợp đồng API, sự kiện và tích hợp

> Source: SRS v0.1 (Planned) — §7.1–7.5

Bản máy đọc được hiện có: [External OpenAPI](../../contracts/openapi/external-v1.yaml), [Internal OpenAPI](../../contracts/openapi/internal-v1.yaml), [23 CloudEvents](../../contracts/events/catalog.md), [envelope schema](../../contracts/events/cloudevent-envelope.schema.json). Các bảng bên dưới lưu phạm vi đầy đủ của SRS. Xem [trạng thái API Backend](api-overview.md) khi xác định endpoint đang chạy.

## Quy ước HTTP

Định tuyến và quyền. API nghiệp vụ ngoài hệ thống dùng tiền tố /api/v1. URL trên tem dùng /q/{publicKey} hoặc đường dẫn GS1 Digital Link hợp lệ. API nội bộ dùng /internal/v1, xác thực danh tính workload qua mTLS và token có audience của dịch vụ đích. API nghiệp vụ kiểm tra access token và phạm vi đối tượng ở dịch vụ sở hữu. Với thiết bị, chủ thể xác thực phải khớp deviceId của tài nguyên nạp mẫu. Ngữ cảnh mạng và tổ chức lấy từ quyền đã cấp hoặc binding đã phân giải.

Kiểu dữ liệu. ID nghiệp vụ mới dùng UUID. Số lượng tịnh trong JSON là chuỗi số nguyên gram không dấu, ví dụ "76000". Sai số cân có thể có dấu. Dữ liệu lưu và so sánh bằng số nguyên. Thời điểm dùng RFC 3339, chuẩn hóa UTC. CTE giữ riêng occurredAt và recordedAt. Hàng đợi sự kiện giữ thêm thứ tự theo nguồn để đối soát.

Lệnh ghi. Lệnh tạo tác động mang Idempotency-Key và operationId do bên gọi tạo trước lần gửi đầu tiên. Dịch vụ sở hữu lưu digest của phương thức, tài nguyên, chủ thể và payload chuẩn hóa cùng kết quả. Gửi lại cùng khóa và nội dung trả kết quả hoặc tiến độ đã lưu. Cùng khóa khác nội dung trả 409 IDEMPOTENCY_CONFLICT. Khóa HTTP được tra lại trong tối thiểu 30 ngày. Sổ lệnh của các tác động trọng yếu như biến đổi, chuyển tồn, kích hoạt thu hồi và đính chính tiếp tục giữ operationId theo thời hạn hồ sơ nghiệp vụ.

Phiên bản và phân trang. API lấy tài nguyên có thể trả ETag. Thao tác cập nhật trên phiên bản đã đọc phải gửi If-Match nếu endpoint yêu cầu. Thiếu điều kiện trả 428. Phiên bản đã đổi trả 412. Danh sách phả hệ hoặc phạm vi thu hồi dùng cursor gắn với phạm vi quyền, bộ lọc và snapshot. Mặc định 100 bản ghi, tối đa 500 mỗi trang. Quyền được kiểm tra lại khi truy xuất trang kế tiếp.

Mã phản hồi. 200 cho kết quả truy vấn hoặc lệnh đã đồng bộ, 201 cho tài nguyên vừa tạo, 202 kèm Location và operationId cho công việc đã lưu nhưng còn xử lý. 400 cho request sai cấu trúc, 401 cho xác thực thiếu hoặc sai, 403 cho thao tác bị cấm trên tài nguyên được phép biết, 404 cho tài nguyên không tồn tại hoặc nằm ngoài phạm vi cần che giấu, 409 cho xung đột trạng thái hoặc số dư, 422 cho yêu cầu đúng cấu trúc nhưng trái luật nghiệp vụ, 429 cho quá hạn mức, và 503 cho phụ thuộc tạm thời không sẵn sàng. API dùng Retry-After khi biết thời điểm thử lại.

Timeout và cache. Khi thao tác đột biến mất phản hồi, caller tra kết quả từ dịch vụ sở hữu theo operationId, sau đó mới thử lại cùng khóa. Trạng thái an toàn trong phản hồi QR dùng Cache-Control: no-store. Nếu nguồn hiện hành mất kết nối trong khi đã có cảnh báo thu hồi công bố, Trace giữ cảnh báo đó và ghi rõ trạng thái hiện tại chưa xác minh. Tài nguyên tĩnh và nội dung đã công bố có thể cache theo phiên bản. Mỗi lượt quét vẫn đọc trạng thái an toàn mới từ Lot.

Lỗi dùng application/problem+json. code và correlationId là trường mở rộng của hệ thống. invalidParams, khi có, ghi đường dẫn JSON Pointer và mã lỗi cho từng dòng. RFC 9457 — Problem Details · RFC 9110 — HTTP Semantics

```json
{
  "type": "https://trace.example/problems/mass-balance-violation",
  "title": "Khối lượng vượt dung sai",
  "status": 422,
  "code": "MASS_BALANCE_VIOLATION",
  "detail": "Sai số 101 g vượt dung sai 100 g của chính sách đang áp dụng.",
  "invalidParams": [
    {"pointer": "/outputs/0/quantityG", "code": "MASS_DELTA_OUT_OF_RANGE"}
  ],
  "correlationId": "f71db05c-f526-44f7-a45a-af730e270a58"
}
```

## External API

Các đường dẫn dưới đây tính từ /api/v1 trừ các URL QR ghi rõ. Quyền theo vai trò và tài nguyên kế thừa Phần 2.

| Nhóm / dịch vụ sở hữu | Endpoint chính | Đầu vào, đầu ra và điều kiện quan trọng |
| --- | --- | --- |
| Định danh và phân quyền · Gateway, IdP | GET /me, PUT /access-grants/{grantId} | OIDC qua IdP. /me trả vai trò và cơ sở hiện hành. Cập nhật quyền cần ADM, phạm vi, thời hạn và phiên bản. Quyết định quyền được ghi để hậu kiểm. FR-001. |
| Canh tác · Farm | POST /plots, POST /crop-cycles, POST /crop-cycles/{id}/activities, POST /harvest-dossiers, POST /harvest-dossiers/{id}/submissions, POST /harvest-dossiers/{id}/decisions, GET /harvest-dossiers/{id} | Nộp một phiên bản với danh sách dòng sản lượng và chứng từ. Quyết định gửi APPROVE, RETURN_FOR_CHANGES hoặc REJECT, lý do và If-Match. Sau duyệt, trạng thái tạo lô theo từng dòng có thể còn chờ. FR-002–FR-004, FR-027. |
| Lô và biến đổi · Lot | POST /transformations, GET /lots/{id}, GET /lots/{id}/lineage, POST /lots/{id}/stock-actions | Lệnh biến đổi nhận kind, phiên bản và lượng theo từng đầu vào, lượng đầu ra, hao hụt và tham chiếu cân. 201 trả lô mới, trạng thái bằng chứng và phiên bản. Truy phả hệ hỗ trợ direction=upstream\|downstream và cursor. Hành động tồn phân biệt bán, hoàn trả, hủy theo phạm vi và chứng từ. FR-005, FR-006, FR-011. |
| Vận chuyển · Logistics | POST /shipments, POST /shipments/{id}/manifests, POST /shipments/{id}/reservations, POST /shipments/{id}/departures, POST /shipments/{id}/receipts | Lệnh tham chiếu manifest và các dòng lô, lượng, điểm giao nhận. Kết quả xác nhận chỉ hoàn tất khi đã biết kết quả Lot. Có thể trả 202 khi cần đối soát. Bàn giao thực tế báo muộn dùng loại ghi nhận ngoại lệ, có thời điểm xảy ra và bằng chứng. FR-008–FR-010. |
| Telemetry · Quality | POST /devices/{id}/readings:batch, POST /simulation-runs, GET /simulation-runs/{id} | Tối đa 500 mẫu mỗi batch, 1 MiB mỗi request. Batch đúng schema trả 200 và kết quả từng mẫu ACCEPTED, DUPLICATE, PENDING_ASSIGNMENT, QUARANTINED hoặc REJECTED kèm mã lý do. PENDING_ASSIGNMENT là mẫu đã lưu bền vững. Thiết bị chỉ gửi lại mẫu chưa có xác nhận. FR-012–FR-014. |
| Chất lượng · Quality | GET /excursions/{id}, POST /lots/{id}/quality-decisions | Xem phiên bản sự cố, khoảng thời gian, mẫu nguồn và trạng thái khóa. Quyết định có loại xử lý, phiên bản sự cố hoặc công đoạn, lý do và bằng chứng. Phản hồi tách kết luận QA khỏi kết quả áp dụng tại Lot. FR-007, FR-014, FR-015. |
| Nhãn và truy xuất · Trace | POST /lots/{id}/qr-publications, POST /qr-publications/{id}/decisions, POST /qr-bindings/{id}/reprints, GET /q/{publicKey}, GET /trace/{publicKey}, POST /trace/{publicKey}/questions | Quyết định QR tham chiếu phiên bản lô và nội dung. Phản hồi cấp mới có thể ở trạng thái chờ neo. Trang trình duyệt và JSON trả trạng thái an toàn, thời điểm xác minh và hành trình theo quyền. Endpoint hỏi đáp trả answer, citations, mode hoặc fallback với lý do. FR-016–FR-018, FR-028. |
| Thu hồi · Recall | POST /recalls, POST /recalls/{id}/approval, GET /recalls/{id}/scope, POST /recalls/{id}/recipients/{recipientId}/actions, POST /recalls/{id}/closure | Duyệt lệnh trả 202 và trạng thái kích hoạt. Phạm vi trả phiên bản, lô, vị trí, lượng, tác động đã bán và tình trạng thông báo. Xác nhận gửi phiên bản phạm vi, kết quả, lượng và chứng từ. Đóng có If-Match và căn cứ ngoại lệ nếu cần. FR-019–FR-022. |
| Bằng chứng và đính chính · Audit, dịch vụ sở hữu | POST /audit/verifications, POST /audit/exports, GET /audit/exports/{id}, POST /business-events/{id}/corrections | Xác minh hoặc xuất theo lô, dải sự kiện và phạm vi kiểm toán. File chỉ tải được qua quyền có thời hạn. Yêu cầu đính chính được chuyển tới dịch vụ sở hữu sự kiện gốc, kiểm tra lại quyền và phiên bản ở đích. FR-024–FR-026. |
| Trạng thái lệnh · dịch vụ sở hữu | GET /operations/{operationId} | Gateway định tuyến bằng thông tin định danh lệnh đã được cấp hoặc tham chiếu sở hữu. Trả PENDING, SUCCEEDED, FAILED, kết quả và mã lỗi nếu đã biết. Các bước chờ chất lượng, neo hoặc khoanh vùng có mã trạng thái riêng. FR-029. |
| Mở rộng · Farm, Quality, Trace, Lot | PUT /phi-policies/{id}, POST /certificates, GET /inventory/fefo, GET /quality-risk-rankings, POST /complaints, GET /suppliers/{id}/scorecard, POST /epcis/exports, GET /qr-signals | Chỉ mở tính năng đã bật và cấp quyền. Điểm số, xếp hạng và xuất EPCIS luôn trả phiên bản chính sách, cửa sổ dữ liệu hoặc mốc cắt tương ứng. FR-031–FR-038. |

## Internal Sync API

Đường dẫn tính từ /internal/v1. Các timeout dưới đây là ngân sách một lần gọi trong mạng nội bộ của pilot. Dịch vụ sở hữu và client cùng truyền deadline. Một lần gọi hết hạn không xác định được kết quả commit.

| Bên gọi → đích | Hợp đồng | Ngân sách / phục hồi |
| --- | --- | --- |
| Logistics → Lot | POST /inventory/reservations với lotId, vị trí, khối lượng, manifestVersion và thời hạn. POST /custody-commands với loại DISPATCH, RECEIVE hoặc RECORD_LATE_FACT, có operationId và tham chiếu bàn giao. | 1.500 ms. Trả movementId, lượng và phiên bản khi commit. Timeout kích hoạt tra lệnh. RECORD_LATE_FACT ghi sự kiện thực tế và đưa lượng nhận vào cách ly khi áp dụng, theo BR-007 và BR-016. |
| Quality → Lot | POST /lot-lock-commands với định danh sự cố hoặc quyết định, phạm vi, loại APPLY hoặc LIFT, và operationId. | 1.500 ms. Kết quả nêu khóa đã áp dụng và các khóa còn hiệu lực. Trước khi giải phóng cần đủ quyết định QA và bằng chứng theo hồ sơ công đoạn. Timeout giữ trạng thái chưa xác nhận. |
| Recall → Lot | POST /recall-barrier-commands với caseId, seedLotId, networkId và căn cứ phê duyệt đã kiểm quyền. | 1.500 ms mỗi lần. 200 trả activationPosition, gateVersion, committedAt. Worker Recall phục hồi trạng thái phê duyệt từ DB và tra lại theo khóa. Hiệu lực chốt lấy theo committedAt của Lot. |
| Recall → Lot | POST /recall-cases/{caseId}/scope-runs, GET /recall-cases/{caseId}/scopes/{version} | 1.500 ms để nhận việc hoặc lấy từng trang. Tính phạm vi chạy nền trong Lot. Phiên bản hoàn tất trả mốc dữ liệu, digest, các lô và điểm giữ/nhận. Trong lúc lỗi hoặc tiếp tục xử lý, chốt của vụ vẫn có hiệu lực. |
| Trace → Lot | GET /lots/{id}/safety trả effectiveStatus, lotVersion, evaluatedAt, cờ chốt và tham chiếu thu hồi được phép trả cho Trace. | 350 ms. Đọc nguồn có thẩm quyền. Quá hạn trả trạng thái chưa xác minh cho người quét. Trước khi công bố QR, Trace giữ bản chờ nếu chưa xác minh được điều kiện. |
| Trace → AI | POST /grounded-answers gồm câu hỏi, mã lô, phiên bản công bố và danh sách sourceId được phép. | 1.200 ms. Trả từng câu hoặc đoạn và các mã nguồn. Trace kiểm tra nguồn nằm trong tập được phép. Thiếu nguồn, lỗi hoặc quá hạn chuyển sang FAQ đã duyệt. |
| Mọi dịch vụ gọi lệnh → dịch vụ sở hữu | GET /operations/{operationId} và phép đọc snapshot theo phiên bản đã cấp. | 750 ms. Dùng để phân biệt lệnh đã commit, còn chờ và thất bại. Khi vẫn chưa biết kết quả, client duy trì trạng thái đang đối soát và khóa rủi ro tương ứng. |
| Audit → producer nghiệp vụ | GET /evidence-watermarks/{networkId}, GET /evidence-facts?after={position} | 1.500 ms mỗi trang. Chỉ verifier có quyền mới đọc watermark và các bản ghi thuộc diện bằng chứng. Dữ liệu dùng đối chiếu độc lập và phục hồi chuỗi sự kiện thiếu. |

## Quy ước và ví dụ CloudEvents

Event dùng CloudEvents 1.0 dạng JSON qua RabbitMQ. source, id, type, subject, time, datacontenttype và dataschema là envelope. Tên type có dạng vn.agritrace.<miền>.<TênSựKiện>.v1. Metadata dự án trong data gồm networkId, aggregateVersion, occurredAt và recordedAt. Sự kiện đòi hỏi phụ thuộc liệt kê prerequisiteEventIds. Sự kiện cần kiểm toán có auditSequence liên tục theo producer và mạng, lấy từ giao dịch nguồn. correlationid, causationid và traceparent nối sự kiện với lệnh và trace tương ứng. CloudEvents v1.0.2 · W3C Trace Context

Cột cuối là ví dụ JSON cho phần dữ kiện nghiệp vụ trong data. Các mã ngắn như A1 dùng để nhận diện fixture trong bảng. Mẫu đầy đủ bên dưới dùng UUID ở các trường định danh. Consumer trong bảng là các đăng ký tối thiểu của pilot.

| Sự kiện | Publisher → Consumers | Payload nghiệp vụ mẫu |
| --- | --- | --- |
| HarvestDossierSubmitted | Farm → AI | {"dossierId":"H1","dossierVersion":3,"documentRefs":["DOC9"],"taskKind":"HARVEST_OCR"} |
| HarvestApproved | Farm → Lot, Audit | {"approvalId":"HA1","dossierVersion":3,"plotId":"P1","cropCycleId":"CY1","harvestLines":[{"harvestLineId":"HL1","productCode":"LEAF01","netQuantityG":"60000","firstCustodySiteId":"S1"}]} |
| LotOriginated | Lot → Farm, Trace, Audit | {"lotId":"A","approvalId":"HA1","harvestLineId":"HL1","createdQuantityG":"60000"} |
| TransformationCommitted | Lot → Trace, Audit | {"transformationId":"TR1","kind":"MERGE","inputs":[{"lotId":"A1","quantityG":"40000"},{"lotId":"B","quantityG":"40000"}],"outputs":[{"lotId":"M","quantityG":"80000"}],"measuredLossG":"0","scaleDeltaG":"0"} |
| StockMovementCommitted | Lot → Logistics, Trace, Recall, Audit | {"movementId":"MV1","operationId":"OP1","lotId":"C2","kind":"DISPATCH","fromPosition":"S1","toPosition":"IN_TRANSIT","quantityG":"10000","shipmentId":"SH1","lateFact":false} |
| ManifestPublished | Logistics → Quality, Lot | {"shipmentId":"SH1","manifestVersion":2,"effectiveAt":"2026-12-06T02:00:00Z","assignments":[{"deviceId":"D1","compartmentKey":"COLD1","lotIds":["C2"]}]} |
| HandoverEvidenceRecorded | Logistics → Audit, Recall | {"handoverId":"HO1","shipmentId":"SH1","lotId":"C2","actualQuantityG":"10000","evidenceRef":"POD4","custodyOperationId":"OP2"} |
| QualityExcursionDetected | Quality → Logistics, Recall, Audit | {"excursionId":"EX1","revision":1,"assignmentLotId":"AS1","lotId":"C2","severity":"CRITICAL","startsAt":"2026-12-06T02:00:00Z","endsAt":"2026-12-06T02:15:00Z","evidenceRef":"SER1"} |
| QualityExcursionRevised | Quality → Logistics, Recall, Audit | {"excursionId":"EX1","revision":2,"supersedesRevision":1,"reason":"LATE_READING","evidenceRef":"SER2"} |
| QualityDecisionRecorded | Quality → Audit, Lot | {"decisionId":"QD1","lotId":"C2","kind":"HOLD","policyVersionRef":"QP2","evidenceRef":"EV1"} |
| LotSafetyLockChanged | Lot → Quality, Trace, Recall, Audit | {"lotId":"C2","lockId":"LK1","sourceType":"QUALITY","sourceId":"EX1","status":"APPLIED"} |
| QrPublicationApproved | Trace → Audit | {"bindingId":"QR1","lotId":"C2","publicationVersion":2,"decision":"APPROVED_PENDING_ANCHOR"} |
| QrBindingChanged | Trace → Audit | {"bindingId":"QR1","lotId":"C2","publicationVersion":2,"status":"REPLACED","replacementBindingId":"QR2"} |
| RecallApproved | Recall → Audit | {"caseId":"RC1","seedLotId":"A1","operationId":"OP3","level":"EMERGENCY","evidenceRef":"EV9"} |
| RecallBarrierActivated | Lot → Recall, Audit | {"caseId":"RC1","operationId":"OP3","gateVersion":"19","activationPosition":"3412"} |
| RecallScopeApplied | Lot → Recall, Trace, Audit | {"caseId":"RC1","scopeVersion":1,"lotCommitWatermark":"3480","affectedLotCount":5,"recipientTargetCount":4,"scopeRef":"SC1"} |
| RecallNoticeQueued | Recall → worker thông báo của Recall | {"noticeId":"NT1","caseId":"RC1","scopeVersion":1,"recipientRef":"REC1","channel":"PARTNER_PORTAL"} |
| RecallDispositionRecorded | Recall → Audit | {"actionId":"RA1","caseId":"RC1","scopeVersion":1,"recipientRef":"REC1","lotId":"C1","disposition":"DESTROYED","quantityG":"30000","movementId":"MV5"} |
| RecallClosed | Recall → Trace, Audit | {"caseId":"RC1","scopeVersion":2,"closureId":"CL1","unaccountedQuantityG":"0","closureEvidenceRef":"EV12"} |
| EvidenceAnchored | Audit → dịch vụ nguồn, Trace nếu dữ kiện được phép công bố | {"sourceEventId":"E1","streamId":"AS1","sequenceNo":"57","checkpointNo":"9","objectVersionId":"V3","verifiedAt":"2026-12-06T02:17:00Z"} |
| AuditIntegrityMismatch | Audit → Lot, Trace, Recall, vận hành | {"findingId":"F1","streamId":"AS1","fromSequence":"54","toSequence":"57","reason":"HASH_MISMATCH","affectedSourceEventIds":["E1"]} |
| BusinessEventCorrected | Dịch vụ sở hữu sự kiện gốc → các consumer của sự kiện gốc, Audit | {"originalEventId":"E1","correctionId":"CO1","reasonCode":"MEASURED_QUANTITY_CORRECTION","affectedLotIds":["C2"],"approvedEvidenceRef":"EV22"} |
| AiExtractionCompleted | AI → Farm | {"runId":"AI1","dossierId":"H1","dossierVersion":3,"modelVersion":"ocr-1","fields":[{"name":"certificateCode","value":"CERT42","confidence":0.91,"sourceRef":"DOC9#p1"}]} |

QualityDecisionRecorded và các thông điệp phục hồi có thể kích hoạt đối soát một lệnh đã được gửi đồng bộ. Mọi đường đi dùng cùng định danh quyết định và cùng khóa lệnh ở Lot. EvidenceAnchored là xác nhận lưu giữ, Audit đối soát sự kiện gốc theo nguồn và tránh tái ghi xác nhận của chính mình vào cùng luồng. Telemetry thô vào Quality qua batch API. RabbitMQ chỉ phân phối phát hiện và quyết định chất lượng đã được ghi nhận.

Ví dụ envelope hoàn chỉnh cho biến đổi lô

```json
{
  "specversion": "1.0",
  "id": "ca74d271-37c7-4cdd-adf2-724cba2f16a1",
  "source": "urn:agritrace:lot",
  "type": "vn.agritrace.lot.TransformationCommitted.v1",
  "subject": "transformations/6ed48a95-5355-4323-bfad-93450ce74ad6",
  "time": "2026-12-06T02:04:31Z",
  "datacontenttype": "application/json",
  "dataschema": "https://schemas.trace.example/v1/lot/transformation-committed.json",
  "correlationid": "f71db05c-f526-44f7-a45a-af730e270a58",
  "causationid": "1f782775-1462-4734-88f5-2ae5d86e99a7",
  "traceparent": "00-4bf92f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7-01",
  "data": {
    "networkId": "cb07c82a-34e9-4f41-8ed9-bcd4986c1bb9",
    "aggregateVersion": "1",
    "auditSequence": "57",
    "occurredAt": "2026-12-06T02:03:00Z",
    "recordedAt": "2026-12-06T02:04:31Z",
    "transformationId": "6ed48a95-5355-4323-bfad-93450ce74ad6",
    "kind": "MERGE",
    "siteId": "09f6cabd-b7ed-4914-ab8c-9565d470a1e3",
    "inputs": [
      {"lotId": "6f9267d3-4b9b-4afb-ad58-21d03d1a4fd0", "quantityG": "40000"},
      {"lotId": "66cdb7b2-5510-49a7-826b-89b2ca81fe28", "quantityG": "40000"}
    ],
    "outputs": [
      {"lotId": "b3bc7bf1-70da-4533-b1e1-bff642e41e2b", "quantityG": "80000"}
    ],
    "measuredLossG": "0",
    "scaleDeltaG": "0",
    "policyVersionRef": "mass-leaf-v1",
    "evidenceRef": "weigh-ticket-1042"
  }
}
```

## Idempotency, thứ tự, retry và DLQ

| Mã | Quy tắc xử lý | Kiểm tra thực thi |
| --- | --- | --- |
| INT-01 · Outbox | Ghi dữ liệu và outbox cùng transaction. Relay dùng publisher confirms và phát có xử lý kết quả không định tuyến được. Một thông điệp chỉ được đánh dấu đã phát sau khi broker xác nhận và đường định tuyến hợp lệ. | Dừng relay ngay sau publish và trước khi cập nhật outbox. Lần phát lại giữ nguyên source + id. Consumer chỉ áp dụng một lần. |
| INT-02 · Inbox | Consumer có khóa duy nhất consumer + source + id, ghi inbox cùng thay đổi cục bộ rồi mới ACK. Tác động từ hai event khác nhau cùng một ý định nghiệp vụ tiếp tục được khử trùng theo operationId, phiên bản quyết định hoặc khóa tự nhiên của miền. | Tắt consumer sau commit và trước ACK. Sau khi RabbitMQ phát lại, số dư, khóa, lô và công việc thông báo giữ một tác động. |
| INT-03 · Thứ tự | So sánh aggregateVersion cho projection. Với consumer nhận một phần loại sự kiện, dùng snapshot hoặc prerequisiteEventIds để phục hồi phụ thuộc. Với dải bằng chứng nhận đầy đủ, kiểm tra khoảng trống bằng auditSequence và watermark. | Giao sự kiện biến đổi trước sự kiện tạo lô. Consumer giữ việc chờ, nạp phụ thuộc và áp dụng đúng một lần. Bản cũ không ghi đè bản mới. |
| INT-04 · Retry | Lỗi tạm thời dùng lịch 5 giây, 30 giây, 2 phút, 10 phút và 30 phút sau từng lần thất bại, jitter ±20%. Tối đa 5 lần retry sau lần đầu. Lỗi schema hoặc xung đột nội dung không thể phục hồi tự động được chuyển DLQ ngay. Nghiệp vụ thu hồi còn chờ giữ chốt và dùng tác vụ tra cứu trạng thái riêng. | Dùng đồng hồ ảo để xác minh độ trễ và số lần. Consumer chỉ ACK bản gốc sau khi retry đã được lập lịch bền vững hoặc DLQ đã xác nhận nhận. |
| INT-05 · DLQ | Luồng trọng yếu dùng quorum queues, dead-letter chế độ at-least-once và chế độ overflow reject-publish. DLQ lưu envelope gốc, tên consumer, lý do, số lần và thời điểm. Giữ tối thiểu 30 ngày, kiểm soát quyền replay và cảnh báo vận hành. | Gây lỗi đích DLQ trong test. Thông điệp chưa chuyển thành công vẫn được duy trì ở nguồn hoặc bản ghi retry bền vững. Replay giữ ID sự kiện, có ID phiên replay riêng. |
| INT-06 · Tương thích và truy vết | Thay đổi tương thích bổ sung trường tùy chọn trên v1. Thay đổi phá hợp đồng phát type/schema mới và chạy song song trong thời gian chuyển đổi. Schema được kiểm tra ở producer và consumer. Truy vết giữ correlation và quan hệ nguyên nhân qua broker. | Pipeline chạy kiểm thử hợp đồng v1/v2, kiểm thử access của consumer và kiểm thử truy trace xuyên dịch vụ với cả retry. |

Cấu hình RabbitMQ và hành vi ghi bền được kiểm tra bằng fault injection. Publisher confirm xác nhận tiến độ ở broker. Trạng thái hoàn tất nghiệp vụ được đọc ở dịch vụ sở hữu. RabbitMQ Quorum Queues · RabbitMQ Dead Letter Exchanges
