# Mem0 dashboard on Render.
# Builds the dashboard from the same pinned upstream commit as the API.
#
# The browser talks to the API through this service at /backend/*. A Next.js
# rewrite proxies those requests to the API over Render's private network,
# so the dashboard and API share an origin and need no CORS setup.
FROM node:20-alpine AS builder

ARG MEM0_COMMIT=50d6f4435b39a94fcc410fc25b45e237849d3bc5
# host:port of the API service. Render passes service env vars to the build.
ARG API_HOSTPORT

RUN apk add --no-cache libc6-compat && corepack enable
WORKDIR /app
ADD https://codeload.github.com/mem0ai/mem0/tar.gz/${MEM0_COMMIT} /tmp/mem0.tar.gz
RUN tar xzf /tmp/mem0.tar.gz --strip-components=3 -C /app "mem0-${MEM0_COMMIT}/server/dashboard" \
 && rm /tmp/mem0.tar.gz

COPY patch-dashboard.mjs /tmp/patch-dashboard.mjs
RUN test -n "$API_HOSTPORT" || { echo "API_HOSTPORT is not set" >&2; exit 1; } \
 && node /tmp/patch-dashboard.mjs

RUN pnpm install --frozen-lockfile

ENV NEXT_TELEMETRY_DISABLED=1 \
    NEXT_PUBLIC_API_URL=/backend \
    NEXT_PUBLIC_INSTANCE_NAME=Mem0
RUN pnpm run build

FROM node:20-alpine AS runner
WORKDIR /app
ENV NODE_ENV=production \
    NEXT_TELEMETRY_DISABLED=1 \
    HOSTNAME=0.0.0.0

COPY --from=builder --chown=node:node /app/public ./public
COPY --from=builder --chown=node:node /app/.next/standalone ./
COPY --from=builder --chown=node:node /app/.next/static ./.next/static
COPY render-start.sh /usr/local/bin/render-start.sh

USER node
CMD ["sh", "/usr/local/bin/render-start.sh"]
