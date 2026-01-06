from fastapi import APIRouter, Request, Form, status, Depends
from fastapi.responses import HTMLResponse, RedirectResponse
from fastapi.templating import Jinja2Templates
import httpx

from .format import format_datetime
from .config import settings
from .requests import get_http_client
from . import errors



templates = Jinja2Templates(directory="templates")
templates.env.filters["format_datetime"] = format_datetime



router = APIRouter(prefix="", tags=["pages"])


@router.get("/", response_class=HTMLResponse)
async def read_root(request: Request, client: httpx.AsyncClient = Depends(get_http_client)):
    """
    Serves the main page with the latest bleeps.
    """
    bleeps = []

    response = await client.get(f"{settings.BACKEND_URL}/posts", params={"limit": 10})
    served_by = response.headers.get("X-Served-By", "unknown")

    if response.status_code == 200:
        bleeps = response.json()
    else:
        raise errors.BackendError("Failed to fetch bleeps from backend.")

    return templates.TemplateResponse(
        "index.html",
        {"request": request, "bleeps": bleeps, "served_by": served_by}
    )


@router.post("/bleep")
async def create_bleep(content: str = Form(), client: httpx.AsyncClient = Depends(get_http_client)):
    """
    Handles the form submission to create a new bleep.
    """

    response = await client.post(f"{settings.BACKEND_URL}/posts", json={"content": content})
    
    if response.status_code != 201:
        raise errors.BackendError("Failed to create bleep in backend.")

    return RedirectResponse(url="/", status_code=status.HTTP_303_SEE_OTHER)