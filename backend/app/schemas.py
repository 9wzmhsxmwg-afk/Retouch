from __future__ import annotations

import datetime as dt
from enum import Enum
from typing import Optional

from pydantic import BaseModel, Field


class AIMode(str, Enum):
    headshot = "headshot"
    style = "style"
    product = "product"
    id_photo = "id_photo"
    cleanup = "cleanup"


class JobStatus(str, Enum):
    queued = "queued"
    processing = "processing"
    completed = "completed"
    failed = "failed"
    blocked = "blocked"
    canceled = "canceled"


class AIJobOptions(BaseModel):
    size: str = "1024x1024"
    quality: str = "medium"
    background: str = "opaque"
    country_code: Optional[str] = None
    id_template: Optional[str] = None
    style_preset: Optional[str] = None
    product_background_style: Optional[str] = None
    preserve_identity: bool = True


class AIJobCreateRequest(BaseModel):
    mode: AIMode
    source_image_base64: str = Field(min_length=20)
    prompt: Optional[str] = None
    options: AIJobOptions = Field(default_factory=AIJobOptions)


class AIJobCreateResponse(BaseModel):
    job_id: str
    status: JobStatus
    estimated_input_tokens: int
    estimated_output_tokens: int
    estimated_cost_usd: float


class AIJobResponse(BaseModel):
    job_id: str
    mode: AIMode
    status: JobStatus
    progress_message: Optional[str] = None
    error_message: Optional[str] = None
    safety_block_reason: Optional[str] = None
    result_image_base64: Optional[str] = None
    created_at: dt.datetime
    updated_at: dt.datetime


class HealthResponse(BaseModel):
    ok: bool
    environment: str
    queue_depth: int


class IDTemplatePreset(BaseModel):
    id: str
    title: str
    width_px: int
    height_px: int
    background: str


class PresetsResponse(BaseModel):
    id_photo_templates: list[IDTemplatePreset]
