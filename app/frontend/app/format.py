from datetime import datetime


def format_datetime(value: str):
    if not value:
        return ""
    try:
        dt = datetime.fromisoformat(value)
        return dt.strftime("%b %d, %Y at %I:%M %p")
    except ValueError:
        return value