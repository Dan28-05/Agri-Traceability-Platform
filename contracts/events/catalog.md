# Event Catalog (SRS Mục 7.4 — CloudEvents 1.0)

Tất cả sự kiện phát lên exchange `agritrace.events` (RabbitMQ topic exchange) với routing key trùng với trường `type`.

| Event Type | Publisher | Consumers |
| :--- | :--- | :--- |
| `vn.agritrace.farm.HarvestDossierSubmitted.v1` | Farm Compliance | AI Advisory |
| `vn.agritrace.farm.HarvestApproved.v1` | Farm Compliance | Lot and Lineage, Audit Evidence |
| `vn.agritrace.lot.LotOriginated.v1` | Lot and Lineage | Farm Compliance, Trace Portal, Audit Evidence |
| `vn.agritrace.lot.TransformationCommitted.v1` | Lot and Lineage | Trace Portal, Audit Evidence |
| `vn.agritrace.lot.StockMovementCommitted.v1` | Lot and Lineage | Logistics, Trace Portal, Recall, Audit Evidence |
| `vn.agritrace.logistics.ManifestPublished.v1` | Logistics | Quality and Telemetry, Lot and Lineage |
| `vn.agritrace.logistics.HandoverEvidenceRecorded.v1` | Logistics | Audit Evidence, Recall |
| `vn.agritrace.quality.QualityExcursionDetected.v1` | Quality and Telemetry | Logistics, Recall, Audit Evidence |
| `vn.agritrace.quality.QualityExcursionRevised.v1` | Quality and Telemetry | Logistics, Recall, Audit Evidence |
| `vn.agritrace.quality.QualityDecisionRecorded.v1` | Quality and Telemetry | Audit Evidence, Lot and Lineage |
| `vn.agritrace.lot.LotSafetyLockChanged.v1` | Lot and Lineage | Quality, Trace Portal, Recall, Audit Evidence |
| `vn.agritrace.trace.QrPublicationApproved.v1` | Trace Portal | Audit Evidence |
| `vn.agritrace.trace.QrBindingChanged.v1` | Trace Portal | Audit Evidence |
| `vn.agritrace.recall.RecallApproved.v1` | Recall | Audit Evidence |
| `vn.agritrace.lot.RecallBarrierActivated.v1` | Lot and Lineage | Recall, Audit Evidence |
| `vn.agritrace.lot.RecallScopeApplied.v1` | Lot and Lineage | Recall, Trace Portal, Audit Evidence |
| `vn.agritrace.recall.RecallNoticeQueued.v1` | Recall | Recall Notification Worker |
| `vn.agritrace.recall.RecallDispositionRecorded.v1` | Recall | Audit Evidence |
| `vn.agritrace.recall.RecallClosed.v1` | Recall | Trace Portal, Audit Evidence |
| `vn.agritrace.audit.EvidenceAnchored.v1` | Audit Evidence | Producer nguồn, Trace Portal |
| `vn.agritrace.audit.AuditIntegrityMismatch.v1` | Audit Evidence | Lot, Trace Portal, Recall, SRE |
| `vn.agritrace.common.BusinessEventCorrected.v1` | Dịch vụ sở hữu | Consumer của sự kiện gốc, Audit Evidence |
| `vn.agritrace.ai.AiExtractionCompleted.v1` | AI Advisory | Farm Compliance |
