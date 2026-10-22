# Polaris – instruktioner för Claude Code

Detta är monorepot för **Polaris**, Sokigos AI-plattform: en uppsättning domäntjänster
som exponerar AI-förmågor via versionerade HTTP-API:er, med ett separat modell-lager och
MCP-stöd. Polaris är namnet i dokumentation, samtal, Linear, compose och testbänken.
Beslut 2026-09-24: GitHub-repot `sokigo-ai/ai-platform`, image-sökvägarna i GHCR och
Easypanel-projektet `ai-platform-lab` behåller sina namn tills produktionsklustret sätts
upp (ADR 0019) – då byts repot till `polaris`, images byggs under det namnet och klustret
får namnet från start. Att döpa om dem i labbet vore att bygga om labbet två gånger.
LiteLLM-teamet `ai-platform` byts när nycklarna ändå roteras. Mappar och tjänster
(`services/documents`, `gateway`) behåller sina namn.

Läs `docs/losningsforslag.md` för helhetsbilden och `docs/adr/` för beslut som redan är tagna.
Utmana inte tagna beslut i kod – föreslå en ny ADR om något behöver ändras.

## Repostruktur

```
docs/              lösningsförslag, ADR:er, PRD:er
services/<namn>/   en domäntjänst per mapp, egen Dockerfile och CLAUDE.md
shared/platform_core/  plattformens gemensamma ramverk: felformat, loggning,
                   kundkontext, kontraktstest-hjälpare (ADR 0012)
infra/compose/     docker-compose för lokal utveckling
infra/gateway/     gatewayens kundregister – mall och README (ADR 0011)
infra/litellm/     LLM-proxyns konfiguration (modell-lagret, docs/llm-proxy.md)
infra/deploy/      deploy som kod: miljöbeskrivningar, Easypanel-adapter, kontroll (ADR 0018)
infra/base-images/ gemensamma basimages
tools/<namn>/      utvecklingsverktyg som körs bredvid plattformen men inte ingår i den,
                   t.ex. testbänken (ADR 0015). Får aldrig bli beroende för en tjänst.
```

## Arkitekturregler

- En container per domäntjänst. Flera endpoints per tjänst är normalt.
- Tjänster anropar aldrig en modellleverantör direkt. Allt går via ett interface i
  `engines/` med utbytbara implementationer, valda via konfiguration. LLM-formade
  förmågor går dessutom via LLM-proxyn (ADR 0009): tjänsten känner ett alias och en
  nyckel, proxyn väljer server och leverantör. Provider-specifika parametrar hör hemma
  i `infra/litellm/config.yaml`, inte i tjänsten.
- API:et versioneras i sökvägen: `/v1/<domän>/<funktion>`.
- `openapi.yaml` i varje tjänst är kontraktet. Ändra kontraktet först, koden sedan.
- Endpoints är tillståndslösa: fil in, resultat ut, ingenting sparas.
- Synkrona anrop med tydliga gränser (maxstorlek → 413, timeout → 504, tjänsten full →
  503 med `Retry-After`, ADR 0022).
- Gemensamt felformat: `{"error": {"code": "...", "message": "...", "details": {...}}}`.

## Teknikval

- Python 3.12, FastAPI, Pydantic v2, uv för beroenden
- Tester med pytest; kontraktstester verifierar svar mot `openapi.yaml`
- Strukturerad loggning i JSON (structlog), inga print-anrop
- Docker: slimmad Python-basimage, non-root user, inga hemligheter i image
- Konfiguration via miljövariabler, läses med pydantic-settings

## Konventioner

- Svenska i dokumentation och kommentarer riktade till teamet, engelska i kod,
  identifierare, API-fält och felkoder.
- Typannoteringar överallt. `ruff` för lint och format.
- En router per endpoint i `api/`. Ingen affärslogik i routers – den ligger i
  `processing/` eller `engines/`.
- Skriv testet mot kontraktet innan implementationen när en ny endpoint läggs till.
- Commits på engelska, imperativ form: `Add rotate endpoint`.

## Arbetsflöde i git

Vi är flera som arbetar i repot. `main` ska alltid gå att bygga och deploya.

- **Arbeta alltid i en feature-branch.** Committa aldrig direkt på `main`, inte ens
  små ändringar. Skapa branchen från senaste `main` innan arbetet börjar:
  `git checkout main && git pull && git checkout -b feature/<namn>`.
- Branchnamn: `feature/<kort-namn>` för ny funktionalitet, `fix/<kort-namn>` för
  buggfixar, `docs/<kort-namn>` för ren dokumentation. Gemener, bindestreck, engelska.
- En branch per uppgift. En endpoint, en buggfix, ett beslut – inte flera i samma.
- In i `main` via pull request på GitHub. `uv run pytest` och `uv run ruff check .` ska
  vara gröna innan PR:en öppnas. Ingen egen merge utan granskning.
- CI (`.github/workflows/<tjänst>.yml`) kör samma kontroller plus `docker build` på varje
  PR, path-filtrerat per tjänst (ADR 0001). Röd CI = inte redo för granskning. På `main`
  pushas imagen dessutom till GHCR; labbet får den nya taggen som en PR från `bump-lab` och
  deployas när den mergas (ADR 0018, `infra/deploy/README.md`).
- Pusha branchen tidigt och ofta, så att arbetet syns och inte bara finns lokalt.
- Committa aldrig `.env`, nycklar eller `tests/corpus/`. De är gitignorerade – håll dem så.
  Enda undantaget är facit utan dokumentinnehåll (sidintervall, typer), uttryckligen
  vitlistat i `tests/corpus/.gitignore` med motivering (beslut 2026-09-17).
- Uppstår ett tvärgående beslut under arbetet: föreslå en ADR i samma branch.

## Vanliga kommandon

```bash
# lokal utveckling av dokumenttjänsten
cd services/documents
uv sync
uv run uvicorn documents.main:app --reload --port 8001
uv run pytest
uv run ruff check . && uv run ruff format .

# allt via compose
docker compose -f infra/compose/docker-compose.yml up --build

# med LLM-proxyn (docs/llm-proxy.md, infra/litellm/README.md)
docker compose -f infra/compose/docker-compose.yml --profile llm-proxy up --build

# med övervakningen: Grafana på :3001 (ADR 0028, infra/observability/README.md)
docker compose -f infra/compose/docker-compose.yml --profile observability up --build
```

## Vad du inte ska göra utan att fråga

- Införa nya tunga beroenden (ML-ramverk, OCR-motorer) – de påverkar image-storlek
  och basimage.
- Lägga till persistens (databas, filsystem, cache) – tjänsterna är tillståndslösa.
- Lägga till något i `shared/platform_core` som inte *alla* tjänster måste göra
  lika. Tröskeln är att minst två tjänster redan gör samma sak (ADR 0012).
  Domänlogik, tjänstens mätvärden och dess `Settings` hör inte hemma där.
- Lägga till manifest för någon annan orkestrator än Kubernetes (produktion, ADR 0019)
  och Easypanel (labbet, ADR 0016, `docs/drift.md`). Ett byte kräver ny ADR.