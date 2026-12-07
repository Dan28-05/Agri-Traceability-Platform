from typing import Literal
from uuid import UUID

from pydantic import BaseModel, Field


class GroundedAnswerRequest(BaseModel):
    lot_id: UUID
    publication_version: int = Field(ge=1)
    question: str = Field(min_length=1, max_length=1000)
    allowed_source_ids: list[str] = Field(default_factory=list)


class Citation(BaseModel):
    source_id: str
    excerpt: str


class GroundedAnswerResponse(BaseModel):
    mode: Literal["GROUNDED", "FALLBACK"]
    answer: str
    citations: list[Citation] = Field(default_factory=list)
    model_version: str
    fallback_reason: str | None = None


class ExtractionJobRequest(BaseModel):
    dossier_id: UUID
    dossier_version: int = Field(ge=1)
    document_refs: list[str] = Field(min_length=1)
    task_kind: Literal["HARVEST_OCR"] = "HARVEST_OCR"


class ExtractionJobAccepted(BaseModel):
    run_id: UUID
    status: Literal["QUEUED"] = "QUEUED"
    model_version: str
