# Mem0 REST API on Render.
# Builds the self-hosted server from a pinned upstream commit, because the
# published mem0/mem0-api-server image hasn't been updated since 2025.
#
# To upgrade: set MEM0_COMMIT to a newer commit SHA from
# https://github.com/mem0ai/mem0/commits/main and MEM0AI_VERSION to the
# matching release from https://pypi.org/project/mem0ai/, then redeploy.
FROM python:3.12-slim

ARG MEM0_COMMIT=50d6f4435b39a94fcc410fc25b45e237849d3bc5
ARG MEM0AI_VERSION=2.2.1

ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PIP_NO_CACHE_DIR=1

WORKDIR /app
ADD https://codeload.github.com/mem0ai/mem0/tar.gz/${MEM0_COMMIT} /tmp/mem0.tar.gz
RUN tar xzf /tmp/mem0.tar.gz --strip-components=2 -C /app "mem0-${MEM0_COMMIT}/server" \
 && rm -rf /tmp/mem0.tar.gz /app/dashboard \
 && echo "mem0ai==${MEM0AI_VERSION}" > /tmp/constraints.txt \
 && pip install -r requirements.txt -c /tmp/constraints.txt

# Rate-limit by the real client IP instead of Render's proxy address.
COPY rate_limit.py /app/rate_limit.py
COPY render-start.sh /usr/local/bin/render-start.sh
RUN chmod +x /usr/local/bin/render-start.sh

CMD ["render-start.sh"]
