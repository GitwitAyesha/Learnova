
import logging

import httpx
from fastapi import APIRouter, Depends, HTTPException

from app.core.config import get_settings
from app.core.security import current_user
from app.models import User
from app.schemas import AIChatIn, AIChatOut


router = APIRouter(
    prefix="/api/ai",
    tags=["AI assistant"],
)

logger = logging.getLogger(__name__)


@router.post("/chat", response_model=AIChatOut)
async def chat(
    body: AIChatIn,
    user: User = Depends(current_user),
):
    # STEP 1: GET ENVIRONMENT CONFIGURATION
    settings = get_settings()

    if not settings.ai_api_key:
        raise HTTPException(
            status_code=503,
            detail="AI_API_KEY is not configured",
        )

    # STEP 2: BUILD GEMINI API URL
    url = (
        settings.ai_base_url.rstrip("/")
        + "/chat/completions"
    )

    # STEP 3: PREPARE AI REQUEST
    payload = {
        "model": settings.ai_model,
        "messages": [
            {
                "role": "system",
                "content": (
                    "You are Learnova's helpful AI learning "
                    "assistant for students. "
                    "Explain educational concepts clearly "
                    "using beginner-friendly language. "
                    "Provide complete, well-structured "
                    "answers with useful examples. "
                    "For roadmaps, include clear phases, "
                    "topics, practice tasks and milestones. "
                    "Do not invent real instructor "
                    "availability or booking information. "
                    "Support academic learning without "
                    "facilitating academic dishonesty. "
                    "Finish your answers naturally and "
                    "avoid unnecessarily long introductions."
                ),
            },
            {
                "role": "user",
                "content": body.message,
            },
        ],

        # Increased from 500 to 4096.
        # Helps prevent incomplete long responses.
        "max_tokens": 4096,

        # Reduce thinking-token usage on Gemini 3.
        "reasoning_effort": "low",
    }

    # STEP 4: SEND REQUEST TO GEMINI
    try:
        async with httpx.AsyncClient(
            timeout=90.0
        ) as client:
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

        # STEP 5: HANDLE PROVIDER ERRORS
        if response.status_code >= 400:
            provider_code = "unknown"

            try:
                error_data = response.json()

                error_object = error_data.get(
                    "error", {}
                )

                if isinstance(error_object, dict):
                    provider_code = str(
                        error_object.get(
                            "status",
                            error_object.get(
                                "code", "unknown"
                            ),
                        )
                    )

            except (ValueError, AttributeError):
                pass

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

        # STEP 6: PARSE SUCCESSFUL RESPONSE
        data = response.json()

        choices = data.get("choices", [])

        if not choices:
            raise HTTPException(
                status_code=502,
                detail="Gemini returned no choices",
            )

        choice = choices[0]

        message = choice.get("message", {})

        reply = message.get("content")

        finish_reason = choice.get("finish_reason")

        # STEP 7: CHECK FOR TRUNCATED RESPONSE
        if finish_reason == "length":
            logger.warning(
                "Gemini response was truncated "
                "because the output token limit "
                "was reached"
            )

        if not isinstance(reply, str):
            raise HTTPException(
                status_code=502,
                detail="Gemini returned invalid content",
            )

        reply = reply.strip()

        if not reply:
            raise HTTPException(
                status_code=502,
                detail="Gemini returned an empty response",
            )

        # STEP 8: RETURN RESPONSE TO FLUTTER
        return AIChatOut(
            reply=reply,
        )

    except HTTPException:
        raise

    except httpx.TimeoutException as error:
        logger.error(
            "Gemini request timed out: %s",
            type(error).__name__,
        )

        raise HTTPException(
            status_code=504,
            detail="AI response timed out. Please retry.",
        ) from error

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
            "Gemini response parsing error: %s",
            type(error).__name__,
        )

        raise HTTPException(
            status_code=502,
            detail="Invalid Gemini provider response",
        ) from error
