from __future__ import annotations

import base64
import io
from dataclasses import dataclass
from typing import Optional

from PIL import Image, ImageOps

from .openai_client import ImageGenerationResult, OpenAIClient
from .schemas import AIMode, AIJobOptions


ID_TEMPLATE_MAP: dict[str, tuple[int, int, str]] = {
    "KR_ID_35x45": (1050, 1350, "white"),
    "US_PASSPORT_2x2": (1200, 1200, "white"),
    "EU_PASSPORT_35x45": (1050, 1350, "white"),
    "JP_ID_30x40": (900, 1200, "white"),
    "IN_PASSPORT_35x45": (1050, 1350, "white"),
    "BR_PASSPORT_50x70": (1500, 2100, "white"),
}


@dataclass
class PipelineResult:
    output_bytes: bytes
    output_suffix: str
    input_tokens: int
    output_tokens: int


class ModePipeline:
    def __init__(self, openai_client: OpenAIClient) -> None:
        self.openai = openai_client

    async def run(
        self,
        mode: AIMode,
        source_bytes: bytes,
        prompt: Optional[str],
        options: AIJobOptions,
    ) -> PipelineResult:
        if mode == AIMode.id_photo:
            return await self._id_photo_pipeline(source_bytes, prompt, options)

        if mode == AIMode.headshot:
            final_prompt = self._headshot_prompt(prompt, preserve_identity=options.preserve_identity)
            response = await self.openai.edit_image(
                image_bytes=source_bytes,
                prompt=final_prompt,
                size=options.size,
                quality=options.quality,
                background=options.background,
            )
            return self._from_generation_response(response, suffix=".png")

        if mode == AIMode.style:
            final_prompt = self._style_prompt(
                prompt,
                options.style_preset,
                preserve_identity=options.preserve_identity,
            )
            response = await self.openai.edit_image(
                image_bytes=source_bytes,
                prompt=final_prompt,
                size=options.size,
                quality=options.quality,
                background=options.background,
            )
            return self._from_generation_response(response, suffix=".png")

        if mode == AIMode.product:
            return await self._product_pipeline(source_bytes, prompt, options)

        if mode == AIMode.cleanup:
            final_prompt = self._cleanup_prompt(prompt, preserve_identity=options.preserve_identity)
            response = await self.openai.edit_image(
                image_bytes=source_bytes,
                prompt=final_prompt,
                size=options.size,
                quality=options.quality,
                background=options.background,
            )
            return self._from_generation_response(response, suffix=".png")

        raise ValueError(f"Unsupported mode: {mode}")

    async def _product_pipeline(
        self,
        source_bytes: bytes,
        prompt: Optional[str],
        options: AIJobOptions
    ) -> PipelineResult:
        stage1_prompt = (
            "Remove the background from this product image, preserve realistic edges, "
            "keep product shape exact, output clean transparent PNG."
        )
        stage1 = await self.openai.edit_image(
            image_bytes=source_bytes,
            prompt=stage1_prompt,
            size=options.size,
            quality=options.quality,
            background="transparent",
        )

        background_style = (options.product_background_style or "white").lower().strip()
        if background_style == "transparent":
            return self._from_generation_response(stage1, suffix=".png")

        stage1_bytes = base64.b64decode(stage1.image_base64, validate=False)
        stage2_prompt = self._product_background_prompt(prompt, background_style)
        stage2 = await self.openai.edit_image(
            image_bytes=stage1_bytes,
            prompt=stage2_prompt,
            size=options.size,
            quality=options.quality,
            background="opaque",
        )

        combined_input = stage1.input_tokens + stage2.input_tokens
        combined_output = stage1.output_tokens + stage2.output_tokens
        return self._from_generation_response(stage2, suffix=".png", force_input=combined_input, force_output=combined_output)

    async def _id_photo_pipeline(
        self,
        source_bytes: bytes,
        prompt: Optional[str],
        options: AIJobOptions
    ) -> PipelineResult:
        base = self._build_id_photo_base(source_bytes, options)
        base_bytes = self._encode_png(base)

        refine_prompt = (
            prompt
            or "Create a compliant ID/passport style portrait. Maintain true identity and natural skin texture. "
            "Keep neutral expression, no beauty exaggeration, plain background, sharp edges around hair and shoulders."
        )
        refined = await self.openai.edit_image(
            image_bytes=base_bytes,
            prompt=refine_prompt,
            size=options.size,
            quality=options.quality,
            background="opaque",
        )
        refined_bytes = base64.b64decode(refined.image_base64, validate=False)
        enforced = self._enforce_id_template_size(refined_bytes, options)
        normalized = base64.b64encode(enforced).decode("utf-8")
        return self._from_generation_response(
            ImageGenerationResult(
                image_base64=normalized,
                input_tokens=refined.input_tokens,
                output_tokens=refined.output_tokens,
            ),
            suffix=".png",
        )

    def _build_id_photo_base(self, source_bytes: bytes, options: AIJobOptions) -> Image.Image:
        template_key = options.id_template or self._default_template_by_country(options.country_code)
        width, height, bg = ID_TEMPLATE_MAP.get(template_key, ID_TEMPLATE_MAP["US_PASSPORT_2x2"])

        source = Image.open(io.BytesIO(source_bytes)).convert("RGB")
        target = Image.new("RGB", (width, height), color=bg)

        # Center crop with headroom ratio. Keeps output deterministic and low-cost before AI refinement.
        source_ratio = source.width / max(source.height, 1)
        target_ratio = width / max(height, 1)

        if source_ratio > target_ratio:
            crop_h = source.height
            crop_w = int(crop_h * target_ratio)
        else:
            crop_w = source.width
            crop_h = int(crop_w / target_ratio)

        left = max(0, (source.width - crop_w) // 2)
        top = max(0, int((source.height - crop_h) * 0.35))
        if top + crop_h > source.height:
            top = max(0, source.height - crop_h)

        crop = source.crop((left, top, left + crop_w, top + crop_h))
        fitted = ImageOps.fit(crop, (width, height), method=Image.Resampling.LANCZOS)
        target.paste(fitted, (0, 0))
        return target

    def _default_template_by_country(self, country_code: Optional[str]) -> str:
        code = (country_code or "").upper().strip()
        if code == "KR":
            return "KR_ID_35x45"
        if code in {"DE", "FR", "ES", "IT", "NL", "EU"}:
            return "EU_PASSPORT_35x45"
        if code == "JP":
            return "JP_ID_30x40"
        if code == "IN":
            return "IN_PASSPORT_35x45"
        if code == "BR":
            return "BR_PASSPORT_50x70"
        return "US_PASSPORT_2x2"

    def _from_generation_response(
        self,
        response: ImageGenerationResult,
        suffix: str,
        force_input: Optional[int] = None,
        force_output: Optional[int] = None,
    ) -> PipelineResult:
        output = base64.b64decode(response.image_base64, validate=False)
        return PipelineResult(
            output_bytes=output,
            output_suffix=suffix,
            input_tokens=force_input if force_input is not None else response.input_tokens,
            output_tokens=force_output if force_output is not None else response.output_tokens,
        )

    def _headshot_prompt(self, custom_prompt: Optional[str], preserve_identity: bool) -> str:
        if custom_prompt:
            return custom_prompt
        base = (
            "Professional headshot, natural skin texture, realistic lighting, clean background, "
            "preserve identity, shoulders visible, sharp eyes, no heavy retouch artifacts."
        )
        if preserve_identity:
            base += " Keep face shape, eye distance, and unique features unchanged."
        return base

    def _style_prompt(self, custom_prompt: Optional[str], style_preset: Optional[str], preserve_identity: bool) -> str:
        if custom_prompt:
            return custom_prompt
        preset = (style_preset or "cinematic").lower()
        identity_clause = " Preserve facial identity and core geometry." if preserve_identity else ""
        if preset == "vintage":
            return "Apply refined vintage portrait styling with subtle grain and natural skin fidelity." + identity_clause
        if preset == "social":
            return "Apply modern social-ready style, crisp contrast, vivid but natural color, clean skin detail." + identity_clause
        if preset == "editorial":
            return "Apply magazine editorial portrait tone with polished lighting and realistic texture." + identity_clause
        if preset == "dreamy":
            return "Apply dreamy portrait style with soft glow, gentle highlights, and realistic skin detail." + identity_clause
        return "Apply cinematic portrait style with balanced color grading and realistic skin texture." + identity_clause

    def _cleanup_prompt(self, custom_prompt: Optional[str], preserve_identity: bool) -> str:
        if custom_prompt:
            return custom_prompt
        identity_clause = " Keep identity-defining face features unchanged." if preserve_identity else ""
        return (
            "Remove distracting or unwanted objects naturally and rebuild missing background detail seamlessly. "
            "Keep perspective, lighting direction, and color consistency realistic." + identity_clause
        )

    def _product_background_prompt(self, custom_prompt: Optional[str], background_style: str) -> str:
        if custom_prompt:
            return custom_prompt
        if background_style == "lifestyle":
            return (
                "Place the product in a minimal lifestyle scene with realistic soft daylight and subtle contact shadow. "
                "Do not alter product geometry, logos, text, or color accuracy."
            )
        if background_style == "soft_gray":
            return (
                "Place the product on a clean soft gray studio background with subtle realistic shadow. "
                "Do not alter product geometry, logos, text, or color accuracy."
            )
        return (
            "Place the product on a clean white studio background with subtle natural shadow. "
            "Do not alter product geometry, logos, text, or color accuracy."
        )

    def _enforce_id_template_size(self, image_bytes: bytes, options: AIJobOptions) -> bytes:
        template_key = options.id_template or self._default_template_by_country(options.country_code)
        width, height, _ = ID_TEMPLATE_MAP.get(template_key, ID_TEMPLATE_MAP["US_PASSPORT_2x2"])
        source = Image.open(io.BytesIO(image_bytes)).convert("RGB")
        fitted = ImageOps.fit(source, (width, height), method=Image.Resampling.LANCZOS)
        return self._encode_png(fitted)

    def _encode_png(self, image: Image.Image) -> bytes:
        buf = io.BytesIO()
        image.save(buf, format="PNG")
        return buf.getvalue()
