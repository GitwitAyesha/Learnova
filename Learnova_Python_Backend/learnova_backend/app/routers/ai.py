
import logging
import httpx

from fastapi import APIRouter, Depends, HTTPException
from app.core.config import get_settings
from app.core.security import current_user
from app.models import User
from app.schemas import AIChatIn, AIChatOut

router = APIRouter(prefix="/api/ai", tags=["AI assistant"])

logger = logging.getLogger(__name__)


@router.post("/chat", response_model=AIChatOut)
async def chat(
    body: AIChatIn,
    user: User = Depends(current_user),
):
    settings = get_settings()

    if not settings.ai_api_key:
        raise HTTPException(
            status_code=503,
            detail="AI_API_KEY is not configured",
        )

    url = (
        settings.ai_base_url.rstrip("/")
        + "/chat/completions"
    )

    payload = {
        "model": settings.ai_model,
        "messages": [
            {
                "role": "system",
                "content": (
                    "You are Learnova's helpful learning "
                    "assistant. Support students with "
                    "learning and study planning."
                ),
            },
            {
                "role": "user",
                "content": body.message,
            },
        ],
        "max_tokens": 500,
    }

    try:
        async with httpx.AsyncClient(timeout=30) as client:
            response = await client.post(
                url,
                headers={
                    "Authorization": (
                        f"Bearer {settings.ai_api_key}"
                    ),
                    "Content-Type": "application/json",
                },
                json=payload,
            )

            if response.status_code >= 400:
                provider_code = "unknown"

                try:
                    error_data = response.json()
                    provider_code = str(
                        error_data.get("error", {}).get(
                            "status", "unknown"
                        )
                    )
                except (ValueError, AttributeError):
                    pass

                # Log status only; never log API keys.
                logger.error(
                    "Gemini provider HTTP %s, code=%s",
                    response.status_code,
                    provider_code,
                )

                raise HTTPException(
                    status_code=502,
                    detail=(
                        "Gemini provider returned HTTP "
                        f"{response.status_code}"
                    ),
                )

            data = response.json()
            reply = data["choices"][0]["message"]["content"]

            return AIChatOut(reply=reply)

    except HTTPException:
        raise

    except httpx.RequestError as error:
        logger.error(
            "Gemini connection failure: %s",
            type(error).__name__,
        )

        raise HTTPException(
            status_code=502,
            detail="Cannot connect to Gemini provider",
        ) from error

    except (ValueError, KeyError, IndexError, TypeError) as error:
        logger.error(
            "Gemini response parsing failure: %s",
            type(error).__name__,
        )

        raise HTTPException(
            status_code=502,
            detail="Invalid Gemini provider response",
        ) from error
