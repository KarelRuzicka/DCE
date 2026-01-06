from contextlib import asynccontextmanager
from fastapi import FastAPI
from fastapi.staticfiles import StaticFiles
import httpx

from . import pages
from . import errors



@asynccontextmanager
async def lifespan(app: FastAPI):
    app.state.client = httpx.AsyncClient()
    yield
    await app.state.client.aclose()


app = FastAPI(
    title="Bleeper App",
    description="A simple microblogging app built with FastAPI.",
    version="1.0.0",
    lifespan=lifespan
)


app.mount("/static", StaticFiles(directory="static"), name="static")

app.add_exception_handler(httpx.ConnectError, errors.connect_error_handler) # pyright: ignore[reportArgumentType]
app.add_exception_handler(errors.BackendError, errors.backend_error_handler)  # pyright: ignore[reportArgumentType]

app.include_router(pages.router)






