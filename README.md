# Mem0 on Render

Deploy the self-hosted [Mem0](https://github.com/mem0ai/mem0) server to Render with one click. Mem0 is a memory layer for AI agents: it extracts facts from conversations, stores them as vectors, and returns the relevant ones when your agent asks.

[![Deploy to Render](https://render.com/images/deploy-to-render-button.svg)](https://render.com/deploy?repo=https://github.com/render-examples/mem0-render)

## What gets deployed

| Resource | Type | Plan | Purpose |
| --- | --- | --- | --- |
| `mem0` | Web service (Docker) | Standard | REST API for your agents and SDKs, with a 1 GB disk for memory history |
| `mem0-dashboard` | Web service (Docker) | Starter | Dashboard for setup, API keys, memories, and request logs |
| `mem0-db` | Render Postgres 17 | Basic 1 GB | Memories (pgvector), users, API keys, and request logs |

## Deploy

1. Click **Deploy to Render**.
2. Enter `OPENAI_API_KEY`. It's required: the default LLM and embedding model are OpenAI models, and the API won't start without it. `ANTHROPIC_API_KEY` and `GOOGLE_API_KEY` are optional.
3. Click **Deploy Blueprint**. The first builds compile both services from source and take several minutes.
4. As soon as `mem0-dashboard` is live, open its URL and create the admin account. **Do this right away:** until an admin exists, whoever opens the dashboard first becomes the admin. After that, sign-up is closed.

## Use the API

Send requests to the `mem0` service URL with an API key in the `X-API-Key` header. Use the generated `ADMIN_API_KEY` from the `mem0` service's **Environment** tab, or create per-user keys in the dashboard.

```sh
curl -X POST https://<your-mem0-service>.onrender.com/memories \
  -H "X-API-Key: $MEM0_API_KEY" -H "Content-Type: application/json" \
  -d '{"messages":[{"role":"user","content":"I am allergic to peanuts."}],"user_id":"alice"}'

curl -X POST https://<your-mem0-service>.onrender.com/search \
  -H "X-API-Key: $MEM0_API_KEY" -H "Content-Type: application/json" \
  -d '{"query":"What should I avoid cooking?","filters":{"user_id":"alice"}}'
```

The full API reference is at `/docs` on the `mem0` service.

## Customize

- **Models:** `MEM0_DEFAULT_LLM_MODEL` (default `gpt-5.4-mini`) and `MEM0_DEFAULT_EMBEDDER_MODEL` (default `text-embedding-3-small`) on the `mem0` service. Upstream's default LLM, `gpt-5-mini`, has been retired by OpenAI, so this template overrides it.
- **Providers:** switch the LLM to Anthropic or Google in the dashboard's settings after adding that provider's key. The embedder must stay on OpenAI or Google. If you change the embedding model after storing memories, existing memories won't match new searches.

## How it works

Both [`api/Dockerfile`](api/Dockerfile) and [`dashboard/Dockerfile`](dashboard/Dockerfile) download Mem0's `server/` directory at a pinned upstream commit and build it. The template builds from source because the published `mem0/mem0-api-server` image hasn't been updated since 2025 and there's no published dashboard image.

The template changes three things in upstream's code:

- **Dashboard-to-API routing:** [`patch-dashboard.mjs`](dashboard/patch-dashboard.mjs) adds a `/backend` route to the dashboard that passes browser requests to the API over Render's private network. The browser only talks to the dashboard's address, so no CORS settings are needed. The build fails if upstream's code has changed and the patch no longer applies.
- **Login rate limit:** [`rate_limit.py`](api/rate_limit.py) counts login and sign-up attempts per client using Render's `True-Client-IP` header. Upstream counts them per connection address, which on Render is a proxy shared by every client, so one person's failed logins would lock everyone out.
- **Startup check:** [`render-start.sh`](api/render-start.sh) stops with a clear message if `OPENAI_API_KEY` is missing, runs database migrations, and starts the API.

To upgrade, set `MEM0_COMMIT` in both Dockerfiles to a newer commit SHA from [upstream `main`](https://github.com/mem0ai/mem0/commits/main) and `MEM0AI_VERSION` in `api/Dockerfile` to the matching [PyPI release](https://pypi.org/project/mem0ai/). Commit and redeploy.

## Notes

- The `mem0` service has a disk, so it runs as one instance, and each deploy has a few seconds of downtime while the old instance stops.
- Telemetry is off (`MEM0_TELEMETRY=false`).
- The logs warn that spaCy isn't installed. That's harmless: spaCy is an optional extra for keyword matching.

## License

This template is MIT licensed. Mem0 is [Apache 2.0 licensed](https://github.com/mem0ai/mem0/blob/main/LICENSE).
