# Polaris

Monorepo för **Polaris**, Sokigos AI-plattform. Repot heter `ai-platform` tills
produktionsklustret sätts upp (rot-`CLAUDE.md`, ADR 0019); mappar och tjänster behåller
sina namn.
Se `docs/losningsforslag.md` för arkitektur och `docs/prd/` för respektive tjänst.

## Kom igång

```bash
cd services/documents
uv sync
uv run uvicorn documents.main:app --reload --port 8001
```

Öppna http://localhost:8001/docs för API-dokumentationen.

## Struktur

| Mapp | Innehåll |
|---|---|
| `docs/` | lösningsförslag, ADR:er, PRD:er |
| `services/documents/` | dokumenttjänsten (första tjänsten) |
| `services/gateway/` | gatewayen – publik yta, API-nycklar per kund, pass-through (ADR 0011) |
| `infra/compose/` | docker-compose för lokal utveckling |
| `infra/gateway/` | gatewayens kundregister (mall + README) |
| `infra/litellm/` | LLM-proxyns konfiguration (LiteLLM, profil `llm-proxy`) |
| `infra/base-images/` | gemensamma basimages |
| `.github/` | CI-workflow per tjänst och PR-mall |

Tjänster utvecklas med Claude Code – se `CLAUDE.md` på rot och i varje tjänst.
