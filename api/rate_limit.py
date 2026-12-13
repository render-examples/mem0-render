"""Per-IP rate limiting for the auth endpoints.

Replaces upstream's rate_limit.py. Upstream keys limits on the TCP peer
address, which on Render is a proxy shared by every client, so one user's
failed logins would lock out everyone. Render's edge sets True-Client-IP to
the real client address and overwrites any value the client sends.
"""

from slowapi import Limiter
from slowapi.util import get_remote_address
from starlette.requests import Request


def client_ip(request: Request) -> str:
    return request.headers.get("true-client-ip") or get_remote_address(request)


limiter = Limiter(key_func=client_ip)
