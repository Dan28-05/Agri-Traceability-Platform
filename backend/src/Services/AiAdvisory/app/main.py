from datetime import datetime, timezone
from uuid import uuid4

from fastapi import FastAPI, Header, Response

from app.config import settings
from app.schemas import (
    ExtractionJobAccepted,
    ExtractionJobRequest,
    GroundedAnswerRequest,
    GroundedAnswerResponse,
)

app = FastAPI(
    title="AgriTrace AI Advisory Service",
    version="0.1.0",
    description="OCR extraction, grounded QR Q&A (BR-021), and cold-chain risk ranking (FR-027, FR-028, FR-034).",
)


@app.get("/health/live")
def health_live() -> dict:
    return {
        "status": "LIVE",
        "service": settings.service_name,
        "timestampUtc": datetime.now(timezone.utc).isoformat(),
    }


@app.get("/health/ready")
def health_ready() -> dict:
    return {
        "status": "READY",
        "service": settings.service_name,
        "database": "ai_db",
        "timestampUtc": datetime.now(timezone.utc).isoformat(),
    }


@app.get("/api/v1/ai/info")
def service_info(
    response: Response,
    x_correlation_id: str | None = Header(default=None),
) -> dict:
    correlation_id = x_correlation_id or str(uuid4())
    response.headers["X-Correlation-Id"] = correlation_id
    return {
        "serviceName": settings.service_name,
        "boundedContext": "AI Advisory (Support Domain)",
        "databaseOwner": "ai_db",
        "functionalRequirements": ["FR-027", "FR-028", "FR-034"],
        "correlationId": correlation_id,
    }


@app.post("/internal/v1/grounded-answers", response_model=GroundedAnswerResponse)
def grounded_answers(payload: GroundedAnswerRequest) -> GroundedAnswerResponse:
    """SRS 7.3 & BR-021: Chi tra loi dua tren allowed_source_ids, luon fallback an toan khi thieu can cu."""
    return GroundedAnswerResponse(
        mode="FALLBACK",
        answer="Chua co du lieu xac minh tu mo hinh AI. Vui long xem thong tin nguon goc da cong bo tren trang QR.",
        citations=[],
        model_version=settings.model_version,
        fallback_reason="AI_PIPELINE_NOT_IMPLEMENTED_YET",
    )


@app.post("/internal/v1/extractions", response_model=ExtractionJobAccepted, status_code=202)
def enqueue_extraction(payload: ExtractionJobRequest) -> ExtractionJobAccepted:
    """SRS FR-027: Nhan tac vu trich xuat chung tu bat dong bo."""
    return ExtractionJobAccepted(
        run_id=uuid4(),
        model_version=settings.model_version,
    )
