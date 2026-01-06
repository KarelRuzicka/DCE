from fastapi import Request, status
from fastapi.responses import HTMLResponse
import httpx


class BackendError(Exception):
    """Custom exception for backend errors."""
    pass

async def connect_error_handler(request: Request, exc: httpx.ConnectError):
    return HTMLResponse(
        content="<h1>Service Unavailable</h1><p>Unable to connect to the backend service.</p>",
        status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
    )
    
async def backend_error_handler(request: Request, exc: BackendError):
    return HTMLResponse(
        content=f"<h1>Backend Error</h1><p>{str(exc)}</p>",
        status_code=status.HTTP_502_BAD_GATEWAY,
    )