import httpx
from fastapi import APIRouter, Depends, HTTPException
from app.core.config import get_settings
from app.core.security import current_user
from app.models import User
from app.schemas import AIChatIn, AIChatOut

router = APIRouter(prefix="/api/ai", tags=["AI assistant"])


@router.post("/chat", response_model=AIChatOut)
async def chat(body: AIChatIn, user: User = Depends(current_user)):
    s = get_settings()
    if not s.ai_api_key:
        raise HTTPException(status_code=503, detail="AI_API_KEY is not configured on the backend")
    try:
        async with httpx.AsyncClient(timeout=30) as client:
            response = await client.post(
                f"{s.ai_base_url.rstrip('/')}/chat/completions",
                headers={"Authorization": f"Bearer {s.ai_api_key}"},
                json={"model": s.ai_model, "messages": [
                    {"role": "system", "content": "You are Learnova's helpful learning assistant. Support study planning and tutor discovery. Do not provide completed graded assignments for academic dishonesty. Do not invent available instructors or bookings."},
                    {"role": "user", "content": body.message},
                ], "max_tokens": 500},
            )
            response.raise_for_status()
            reply = response.json()["choices"][0]["message"]["content"]
            return AIChatOut(reply=reply)
    except (httpx.HTTPError, KeyError, IndexError, TypeError) as exc:
        raise HTTPException(status_code=502, detail="AI provider request failed") from exc
