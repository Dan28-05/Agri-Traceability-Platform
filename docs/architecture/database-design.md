# Thiết kế dữ liệu Backend

## ERD logic của tám cơ sở dữ liệu

> Source: SRS v0.1 (Planned) — §6.4 và Phụ lục A.10–A.11. Các khối Mermaid dưới đây là thiết kế logic.

Các sơ đồ thể hiện quan hệ logic của tám miền dữ liệu. PK, FK và UK được thực thi trong database của chủ sở hữu. Tham chiếu đến dịch vụ khác được truyền qua ID và phiên bản hợp đồng. Ví dụ, RECALL_ITEM.affectedLotRef chứa ID do Lot cấp, còn quan hệ giữa RECALL_ITEM và RECALL_RECIPIENT nằm hoàn toàn trong Recall DB.

## A.10 ERD của Lot, Recall và Audit


Lot DB sở hữu các bảng từ LOT đến RECALL_BARRIER. Phả hệ lưu cạnh hai phía của TRANSFORMATION. Tra ngược từ lô đầu ra qua TRANSFORM_OUTPUT rồi tìm các đầu vào. Truy xuôi từ TRANSFORM_INPUT qua phép biến đổi đến các đầu ra. NETWORK_GATE cung cấp điểm khóa giao dịch. RECALL_BARRIER lưu chốt đang chạy theo từng vụ.

Recall DB sở hữu RECALL_CASE, RECALL_SCOPE, RECALL_ITEM, RECALL_RECIPIENT và RECALL_ACTION. Mỗi phiên bản phạm vi giữ mốc dữ liệu do Lot xác nhận, lượng dự kiến và bằng chứng đường lan truyền. Các phản hồi đã xác minh được đối chiếu với phần phạm vi thay đổi khi mở phiên bản mới.

Audit DB sở hữu AUDIT_STREAM, AUDIT_ENTRY và CHECKPOINT. Khóa ghép streamId + sequenceNo định vị một bản ghi. Checkpoint trỏ đến đúng phiên bản object đã khóa và phiên bản khóa ký. Checkpoint nhịp giám sát có thể dùng cùng hash cuối khi chưa có sự kiện mới.

Ràng buộc triển khai. Lot áp dụng unique theo cặp harvestApprovalRef + harvestLineRef đối với lô gốc và kiểm tra số dư khả dụng trong giao dịch. Các nhóm lượng đặt giữ và cách ly dùng để tính tồn khả dụng phải loại trừ nhau. Khi khóa ảnh hưởng lượng đang đặt giữ, Lot cập nhật trạng thái đặt giữ và cách ly trong cùng giao dịch. Mốc khoanh vùng là mốc dữ liệu Lot đã xác nhận theo snapshot giao dịch. Recall dùng khóa ngoại ghép từ một hành động xử lý về đúng bộ caseId + scopeVersion + affectedLotRef + recipientRef. Audit lưu canonicalPayload dưới dạng byte chuẩn hóa dùng để kiểm tra hash.

```mermaid
erDiagram
    LOT ||--o{ LOT_BALANCE : "có số dư"
    LOT ||..o{ RESERVATION : "được đặt giữ"
    LOT ||..o{ STOCK_MOVEMENT : "có dịch chuyển"
    LOT ||--o{ TRANSFORM_INPUT : "tham gia đầu vào"
    TRANSFORMATION ||--|{ TRANSFORM_INPUT : "tiêu thụ"
    TRANSFORMATION ||..|{ TRANSFORM_OUTPUT : "tạo đầu ra"
    LOT ||--o| TRANSFORM_OUTPUT : "được tạo từ"
    LOT ||..o{ LOT_SAFETY_LOCK : "chịu khóa"

    RECALL_CASE ||--o{ RECALL_SCOPE : "có phiên bản phạm vi"
    RECALL_SCOPE ||--|{ RECALL_ITEM : "chứa lô ảnh hưởng"
    RECALL_ITEM ||--o{ RECALL_RECIPIENT : "giao việc cho điểm nhận"
    RECALL_RECIPIENT ||..o{ RECALL_ACTION : "ghi nhận xử lý"

    AUDIT_STREAM ||--o{ AUDIT_ENTRY : "nối bản ghi"
    AUDIT_STREAM ||--o{ CHECKPOINT : "chốt theo kỳ"

    LOT {
        uuid lotId PK
        uuid networkId
        uuid harvestApprovalRef
        uuid harvestLineRef
        string productCode
        bigint createdQuantityG
        string lifecycleState
        bigint version
    }
    LOT_BALANCE {
        uuid lotId PK, FK
        string positionKey PK
        string positionType
        bigint physicalG
        bigint reservedG
        bigint quarantinedG
    }
    RESERVATION {
        uuid reservationId PK
        uuid lotId FK
        string positionKey
        uuid shipmentRef
        bigint quantityG
        timestamp expiresAt
        string status
    }
    STOCK_MOVEMENT {
        uuid movementId PK
        uuid lotId FK
        string fromPositionKey
        string toPositionKey
        uuid shipmentRef
        string movementType
        bigint quantityG
        timestamp occurredAt
        bigint commitPosition
    }
    TRANSFORMATION {
        uuid transformationId PK
        uuid networkId
        string transformationType
        bigint measuredLossG
        bigint signedScaleDeltaG
        string lossReason
        string policyVersionRef
        timestamp occurredAt
        bigint commitPosition
    }
    TRANSFORM_INPUT {
        uuid transformationId PK, FK
        uuid lotId PK, FK
        bigint quantityG
    }
    TRANSFORM_OUTPUT {
        uuid lotId PK, FK
        uuid transformationId FK
        bigint quantityG
    }
    LOT_SAFETY_LOCK {
        uuid lockId PK
        uuid lotId FK
        string sourceType
        uuid sourceRef
        string lockScope
        string status
        timestamp appliedAt
        timestamp liftedAt
    }
    NETWORK_GATE {
        uuid networkId PK
        bigint gateVersion
    }
    RECALL_BARRIER {
        uuid caseRef PK
        uuid networkId FK
        bigint activationPosition
        string status
    }
    NETWORK_GATE ||..o{ RECALL_BARRIER : "quản lý chốt từng vụ"

    RECALL_CASE {
        uuid caseId PK
        uuid networkId
        uuid seedLotRef
        uuid activationCommandId UK
        string status
    }
    RECALL_SCOPE {
        uuid caseId PK, FK
        bigint scopeVersion PK
        bigint lotCommitWatermark
    }
    RECALL_ITEM {
        uuid caseId PK, FK
        bigint scopeVersion PK, FK
        uuid affectedLotRef PK
        string lineageProofRef
    }
    RECALL_RECIPIENT {
        uuid caseId PK, FK
        bigint scopeVersion PK, FK
        uuid affectedLotRef PK, FK
        uuid recipientRef PK
        bigint expectedQuantityG
        string acknowledgementState
    }
    RECALL_ACTION {
        uuid actionId PK
        uuid caseId FK
        bigint scopeVersion FK
        uuid affectedLotRef FK
        uuid recipientRef FK
        string disposition
        bigint quantityG
        string evidenceRef
    }
    AUDIT_STREAM {
        uuid streamId PK
        uuid networkId UK
        bigint lastSequence
        string lastHash
    }
    AUDIT_ENTRY {
        uuid streamId PK, FK
        bigint sequenceNo PK
        uuid sourceEventId UK
        string previousHash
        string entryHash
        bytes canonicalPayload
        uuid correctionOfEventRef
        timestamp recordedAt
    }
    CHECKPOINT {
        uuid streamId PK, FK
        bigint checkpointNo PK
        bigint fromSequence
        bigint toSequence
        string headHash
        string previousCheckpointHash
        string signingKeyVersion
        bytes signature
        string objectKey
        string objectVersionId
        string status
    }
```

## A.11 ERD của Farm, Logistics, Quality, Trace và AI

Farm DB giữ vùng trồng, mùa vụ, nhật ký và phiên bản hồ sơ thu hoạch. Khóa ghép của HARVEST_LINE là nguồn để Lot khử trùng tạo lô gốc.

Logistics DB giữ phiên bản manifest đã phát hành và hồ sơ bàn giao. custodyCommandRef phục vụ đối soát kết quả chuyển tồn ở Lot.

Quality DB giữ mẫu đo của từng thiết bị một lần. ASSIGNMENT_LOT liên kết lô với khoảng phơi nhiễm và hồ sơ chất lượng, vì nhiều lô trong cùng khoang có thể có ngưỡng khác nhau. SENSOR_READING.assignmentId có thể để trống trong lúc chờ đối chiếu manifest.

Trace DB giữ bản chiếu, bản công bố và lịch sử binding. Ràng buộc unique có điều kiện đảm bảo mỗi lô chỉ có một binding đang hoạt động.

AI DB giữ phiên bản mô hình, nguồn của tác vụ và kết quả có trích dẫn. Quyết định QA được lưu tại miền có quyền phê duyệt tương ứng.

Chi tiết khi chuyển sang schema vật lý. Mỗi DB nghiệp vụ triển khai outbox và inbox cục bộ theo hợp đồng sự kiện. Với bảng telemetry phân vùng theo thời gian, khóa nhận diện deviceRef + readingId cần được bảo đảm trên toàn cửa sổ hỗ trợ gửi lại. Có thể thực thi khóa này bằng bảng khử trùng riêng trong Quality DB và commit cùng lần lưu mẫu. Các quyết định chất lượng và phiên bản sự cố lưu tham chiếu bằng chứng để tái lập trạng thái đã dùng tại thời điểm phát hành.

```mermaid
erDiagram
    FARM_PLOT ||..o{ FARM_CYCLE : "có mùa vụ"
    FARM_CYCLE ||..o{ FARM_ACTIVITY : "có tác nghiệp"
    FARM_CYCLE ||..o{ HARVEST_APPROVAL : "có hồ sơ thu hoạch"
    HARVEST_APPROVAL ||--|{ HARVEST_LINE : "duyệt sản lượng"

    SHIPMENT ||--o{ MANIFEST_VERSION : "có phiên bản"
    MANIFEST_VERSION ||--|{ MANIFEST_LINE : "liệt kê hàng"
    SHIPMENT ||..o{ HANDOVER : "có lần bàn giao"

    QUALITY_PROFILE ||..o{ ASSIGNMENT_LOT : "áp dụng theo mặt hàng"
    DEVICE_ASSIGNMENT ||..o{ ASSIGNMENT_LOT : "xác định lô trong khoang"
    DEVICE_ASSIGNMENT |o..o{ SENSOR_READING : "gắn mẫu hợp lệ"
    ASSIGNMENT_LOT ||..o{ QUALITY_EXCURSION : "phát hiện sự cố"

    TRACE_VIEW ||--o{ PUBLICATION : "có nội dung công bố"
    TRACE_VIEW ||..o{ QR_BINDING : "cấp mã theo lô"
    AI_MODEL ||..o{ AI_RUN : "thực hiện suy luận"

    FARM_PLOT {
        uuid plotId PK
        uuid organizationId
        string plotCode
    }
    FARM_CYCLE {
        uuid cropCycleId PK
        uuid plotId FK
        string productCode
    }
    FARM_ACTIVITY {
        uuid activityId PK
        uuid cropCycleId FK
        timestamp occurredAt
        string activityKind
        string evidenceRef
    }
    HARVEST_APPROVAL {
        uuid approvalId PK
        uuid cropCycleId FK
        uuid dossierId
        bigint dossierVersion
        string decision
        uuid reviewerRef
    }
    HARVEST_LINE {
        uuid approvalId PK, FK
        uuid harvestLineId PK
        bigint netQuantityG
        timestamp harvestedAt
    }
    SHIPMENT {
        uuid shipmentId PK
        uuid networkId
        string status
    }
    MANIFEST_VERSION {
        uuid shipmentId PK, FK
        bigint manifestVersion PK
        timestamp effectiveAt
    }
    MANIFEST_LINE {
        uuid shipmentId PK, FK
        bigint manifestVersion PK, FK
        uuid lineId PK
        uuid lotRef
        string compartmentKey
        bigint plannedQuantityG
    }
    HANDOVER {
        uuid handoverId PK
        uuid shipmentId FK
        uuid lotRef
        uuid custodyCommandRef
        string evidenceRef
        bigint actualQuantityG
    }
    QUALITY_PROFILE {
        uuid profileVersionId PK
        string productCode
        jsonb thresholds
        timestamp effectiveAt
    }
    DEVICE_ASSIGNMENT {
        uuid assignmentId PK
        uuid deviceRef
        uuid shipmentRef
        bigint manifestVersionRef
        string compartmentKey
        timestamp validFrom
        timestamp validUntil
    }
    ASSIGNMENT_LOT {
        uuid assignmentLotId PK
        uuid assignmentId FK
        uuid lotRef
        uuid profileVersionId FK
        timestamp exposureFrom
        timestamp exposureUntil
    }
    SENSOR_READING {
        uuid deviceRef PK
        uuid readingId PK
        uuid assignmentId FK
        timestamp measuredAt
        timestamp receivedAt
        decimal temperatureC
        decimal humidityPct
    }
    QUALITY_EXCURSION {
        uuid excursionId PK
        uuid assignmentLotId FK
        bigint revision
        timestamp startsAt
        timestamp endsAt
        string severity
        string lotLockStatus
    }
    TRACE_VIEW {
        uuid lotRef PK
        bigint lotVersion
        jsonb lineageProjection
    }
    PUBLICATION {
        uuid lotRef PK, FK
        bigint publicationVersion PK
        jsonb approvedFields
        uuid evidenceEventRef
    }
    QR_BINDING {
        uuid bindingId PK
        uuid lotRef FK
        string publicKey UK
        string status
    }
    AI_MODEL {
        uuid modelVersionId PK
        string artifactRef
        string approvalStatus
    }
    AI_RUN {
        uuid runId PK
        uuid modelVersionId FK
        string taskKind
        string sourceVersionRef
        jsonb resultAndCitations
        string status
    }
```

### Phân vùng telemetry và khóa xuyên partition

> Source: SRS v0.1 (Planned) — §6.4.2, BR-022 và NFR-11.

Phân vùng `SENSOR_READING` theo thời gian. Bảo đảm thiết bị gửi lại cùng `(deviceRef, readingId)` chỉ lưu một lần trong toàn cửa sổ gửi lại, kể cả khi hai lần gửi trỏ vào hai partition. Một phương án là bảng dedup riêng có khóa ghép này và commit cùng bản ghi cảm biến. `assignmentId` có thể rỗng trong lúc đối chiếu manifest. Chính sách pilot giữ mẫu thô 30 ngày và trích riêng đoạn sự cố có digest sang bằng chứng lưu giữ.

## Schema kỹ thuật có trong repo

| Database | Dịch vụ sở hữu | DDL trong repo |
| --- | --- | --- |
| `farm_db` | Farm Compliance | [Migration](../../backend/src/Services/FarmCompliance/AgriTrace.FarmCompliance.Api/Migrations/001_outbox_inbox_idempotency.sql) |
| `lot_db` | Lot and Lineage | [Migration](../../backend/src/Services/LotLineage/AgriTrace.LotLineage.Api/Migrations/001_outbox_inbox_idempotency.sql) |
| `logistics_db` | Logistics | [Migration](../../backend/src/Services/Logistics/AgriTrace.Logistics.Api/Migrations/001_outbox_inbox_idempotency.sql) |
| `quality_db` | Quality and Telemetry | [Migration](../../backend/src/Services/QualityTelemetry/AgriTrace.QualityTelemetry.Api/Migrations/001_outbox_inbox_idempotency.sql) |
| `trace_db` | Trace Portal | [Migration](../../backend/src/Services/TracePortal/AgriTrace.TracePortal.Api/Migrations/001_outbox_inbox_idempotency.sql) |
| `recall_db` | Recall | [Migration](../../backend/src/Services/Recall/AgriTrace.Recall.Api/Migrations/001_outbox_inbox_idempotency.sql) |
| `audit_db` | Audit Evidence | [Migration](../../backend/src/Services/AuditEvidence/AgriTrace.AuditEvidence.Api/Migrations/001_outbox_inbox_idempotency.sql) |
| `ai_db` | AI Advisory | [Migration](../../backend/src/Services/AiAdvisory/migrations/001_outbox_inbox.sql) |

PostgreSQL 17 local dùng [init-dbs.sql](../../infra/postgres/init-dbs.sql) để khởi tạo 8 DB dịch vụ và DB riêng cho Keycloak. Kiểm tra migration tại DB của từng dịch vụ. Tham chiếu qua ranh giới dịch vụ dùng ID nghiệp vụ và hợp đồng, còn FK chỉ nằm trong DB của chủ sở hữu.

| Bảng kỹ thuật | Khóa và ràng buộc hiện có |
| --- | --- |
| `outbox_events` | `event_id UUID` là PK. Dữ liệu dùng `JSONB`. Chỉ mục partial trên `recorded_at` của sự kiện chưa có `published_at`. |
| `inbox_events` | PK ghép `(consumer_name, source, event_id)`. |
| `idempotency_records` | `operation_id UUID` là PK, lưu `request_digest`, mã HTTP, JSON kết quả, thời điểm tạo và hết hạn. Tệp SQL của 7 dịch vụ C# có bảng này. |

TBD — cập nhật khi triển khai Sprint 1: cơ chế chạy migration, kết quả tạo schema trên DB sạch và quy ước phiên bản. DDL nghiệp vụ tiếp tục theo Sprint sở hữu từng miền. Lịch partition, chính sách giữ dữ liệu có cấu hình và cách thực thi khóa dedup xuyên partition được xác nhận ở Sprint 5.
