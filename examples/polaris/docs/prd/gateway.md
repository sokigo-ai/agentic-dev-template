# PRD: Gatewayen

*Utkast v0.1 – 2026-09-14 · Ägare: AI-gruppen · Status: Utkast*

Beslutet att bygga gatewayen själva och hur kunder identifieras står i ADR 0011. Det
här dokumentet beskriver vad som ska byggas i v1.

## 1. Syfte

Gatewayen är plattformens enda publika yta. Den tar emot alla anrop, avgör vilken kund
som anropar, sätter kundens identitet på anropet och skickar det oförändrat vidare till
rätt tjänst. Syftet är att tjänsterna aldrig ska behöva veta hur en kund autentiseras,
och att varje anrop – och därmed varje kostnad – ska gå att härleda till en kund.

Gatewayen är en plattformscontainer, inte en domäntjänst. Den innehåller ingen
affärslogik och tolkar aldrig innehållet i ett anrop.

## 2. Anropare

- **Verksamhetssystem** som anropar REST-API:et med en API-nyckel per kund.
- **MCP-servern** (lösningsförslaget §7), som vidarebefordrar MCP-klienters anrop.
- **Interna system och team**, med samma nyckelmodell men klass `internal`.

Anroparen håller sin nyckel hemlig och skickar den som `Authorization: Bearer`.

## 3. Omfattning

| Endpoint | Funktion | In | Ut |
|---|---|---|---|
| `ANY /v1/{domän}/{sökväg}` | Pass-through till tjänsten som äger domänen | vad som helst, strömmat | tjänstens svar, strömmat |
| `GET /health` | Liveness | – | status |
| `GET /ready` | Readiness – kundregister laddat, upstreams konfigurerade och varje tjänst redo enligt sitt eget `/ready` (`upstream_status`). Driftendpoint: betrott nät eller ops-token, annars 404 (SOK-197) | – | status |
| `GET /metrics` | Prometheus-mätvärden, intern. Driftendpoint som `/ready` | – | text |
| `GET /docs/{domän}` | Swagger över tjänstens handskrivna kontrakt, hämtat från tjänsten; "Try it out" går via gatewayen med nyckel | – | HTML |
| `GET /openapi/{domän}.json` | Tjänstens app-schema med gatewayens bearer-schema tillagt | – | JSON |
| `GET /openapi.yaml`, `GET /changelog.md` | Gatewayens eget kontrakt och changelog, öppna (SOK-217) | – | YAML, Markdown |
| `GET /v1/{domän}/openapi.yaml`, `GET /v1/{domän}/changelog.md` | Tjänstens kontrakt och changelog, serverade av tjänsten genom pass-through med nyckel (SOK-217) | – | YAML, Markdown |

Routing: `/v1/documents/*` → dokumenttjänsten, `/v1/extraction/*` → extraktionstjänsten.
En ny tjänst är en rad i konfigurationen och får automatiskt `/docs/<domän>`. Sökvägen
måste efter normalisering (`..`, `.`, URL-kodade varianter) fortfarande ligga under
`/v1/<domän>/`, annars 404 `not_found` – tjänsternas rot-endpoints nås aldrig genom gatewayen.

`/health`, `/metrics`, `/docs/*` och `/openapi/*` står utanför kontraktet. Dokumentationen
kan stängas av med `EXPOSE_SERVICE_DOCS=false` i drift, eftersom tjänsternas kontrakt
annars är läsbara utan nyckel.

## 4. Utanför omfattning (v1)

- Månadskvot per kund. Fältet finns i kundregistret men enforceras inte förrän räknaren
  kan delas mellan instanser (Redis).
- TLS-terminering. Sköts av ingress eller reverse proxy i driftmiljön.
- OAuth2 och andra autentiseringsmetoder än API-nyckel.
- Admin-API för att skapa och rotera nycklar. Kunder läggs till via PR.
- Lagring av användningsdata. Gatewayen loggar och exponerar mätvärden; den lagrar inget.
- Omskrivning av svar, caching, retry mot tjänsten.
- MCP-servern själv (egen PRD).

## 5. Funktionella krav

### Autentisering

- Nyckel läses ur `Authorization: Bearer ak_<key_id>_<secret>`. Saknad, felformad,
  okänd eller utgången nyckel → 401 `unauthorized`. Svaret säger inte vilket.
- Uppslag på `key_id`, jämförelse av SHA-256 i konstant tid.
- En kund med `routes` satt får bara anropa de domänerna; annan domän → 403 `forbidden`.
- Okänd domän → 404 `not_found`.

### Identitetsheaders

- Gatewayen tar bort klientens `Authorization` och sätter `X-Consumer-Id`,
  `X-Consumer-Class`, `X-Consumer-Data-Tags` enligt ADR 0011. Klienten kan inte sätta
  dessa själv – inkommande `X-Consumer-*` skrivs över.
- `X-Request-Id` tas från klienten om den finns och är giltig, annars genereras en.
  Den skickas till tjänsten och returneras på svaret, även vid fel från gatewayen.
- `X-Forwarded-For` sätts. Hop-by-hop-headers (`Connection`, `Transfer-Encoding`,
  `Keep-Alive` m.fl.) tas bort i båda riktningarna.

### Strömning

- Request-body strömmas till tjänsten utan att läsas in i minnet. Svaret strömmas
  tillbaka på samma sätt. Gatewayens minnesanvändning ska vara oberoende av
  filstorlek.
- Metod, sökväg, query-string, `Content-Type` och `Content-Length` vidarebefordras
  oförändrade.

### Gränser

- Kropp över `MAX_BODY_BYTES` (default 25 MB) → 413 `payload_too_large`. Med
  `Content-Length` avvisas anropet innan någon byte skickas vidare; utan (chunkad
  kropp) räknas bytes under strömningen och kroppen bryts vid taket. Gränsen ligger över
  tjänsternas (20 MB) så att en fil som är för stor för tjänsten får tjänstens 413 med
  tjänstens felkod.
- Fler anrop än `rate_limit_per_minute` för en kund → 429 `rate_limited` med
  `Retry-After`. Räknaren är per instans i v1.
- Fler samtidiga anrop än `max_concurrent` (default 10) för en kund → 429 `rate_limited`
  med `Retry-After: 1` och `details.max_concurrent` (ADR 0022). Skyddar rättvisan mellan
  kunder; tjänstens eget 503 skyddar dess minne. Per instans i v1.
- En deprecierad major (`DEPRECATIONS`, ADR 0021) ger `Deprecation`, `Sunset` och `Link`
  på alla svar, även gatewayens egna fel; dagen efter sunset 410 `gone` utan att tjänsten
  anropas (SOK-279).
- Tjänsten svarar inte inom `UPSTREAM_TIMEOUT_S` (default 90 s) → 504 `upstream_timeout`.
  Tjänsten går inte att nå → 502 `upstream_unavailable`.

### Felformat

Alla fel från gatewayen följer plattformens format
`{"error": {"code", "message", "details"}}`. Fel från tjänsten passerar oförändrade.

### Observabilitet

- En loggrad per anrop: `request_id`, `consumer`, `consumer_class`, `route`, `method`,
  `status`, `duration_ms`, `upstream_ms`. Aldrig body, aldrig nyckel, aldrig filnamn.
- `/metrics`: `gateway_requests_total{consumer, route, status}` och
  `gateway_request_duration_seconds{route}`.

## 6. Icke-funktionella krav

| Krav | Mål v1 |
|---|---|
| Overhead per anrop, exkl. nät | < 10 ms p50 |
| Minne | konstant oavsett filstorlek; mäts med 20 MB uppladdning |
| Max body | 25 MB (→ 413) |
| Timeout mot tjänst | 90 s (→ 504) |
| Samtidiga anrop | begränsas av tjänsterna, inte av gatewayen |
| Hemligheter | inga nycklar i klartext i fil, image eller logg |
| Kallstart | < 2 s |

## 7. Tekniska förutsättningar

- FastAPI, Python 3.12, uv, en container (samma skal som `services/documents`).
- httpx `AsyncClient`, delad över appens livstid, med `stream=True` i båda riktningarna.
- Kundregister `infra/gateway/tenants.yaml` bakom `TenantStore` (ADR 0011).
- Rate limit bakom ett `RateLimiter`-interface med in-memory-implementation först.
- `prometheus-client` för `/metrics`. Inget annat nytt beroende.
- Compose: gatewayen på port 8080, dokumenttjänsten når den via tjänstenamnet.

## 8. Leveransordning

1. Kontrakt (`openapi.yaml`), felkoder, header-kontrakt
2. Tjänsteskal: app, Dockerfile, `/health`, `/ready`, loggning, CI, compose
3. Kundregister: datamodell, `FileTenantStore`, nyckelverifiering, CLI för nyckelgenerering
4. Pass-through med strömning och identitetsheaders
5. Rate limit, storleksgräns, 502/504
6. `/metrics` och loggrad per anrop

## 9. Klart när

- Ett anrop mot `/v1/documents/rotate` via gatewayen med giltig nyckel ger samma svar
  som direkt mot tjänsten, och tjänstens logg visar rätt `X-Consumer-Id` och `X-Request-Id`.
- Utan nyckel: 401 i gemensamt felformat. 61 anrop på en minut: 429 med `Retry-After`.
- En 20 MB fil passerar utan att gatewayens minne stiger med filstorleken.
- Kontraktstest, enhetstester, `ruff` och `docker build` gröna i CI.
- `infra/gateway/README.md` beskriver hur en kund läggs till och hur en nyckel roteras.

## 10. Öppna frågor

- Ska MCP-servern vidarebefordra MCP-klientens plattformsnyckel, eller ha en egen
  nyckel per deployment? Avgör om MCP-trafik bokförs per kund eller som en konsument.
- ~~Ska `X-Request-Id` från klienten accepteras som den är?~~ **Ja, 2026-09-14:**
  accepteras om det är 1–128 tecken ur `A-Za-z0-9._-`, annars genereras ett. Kan
  stängas av med `TRUST_CLIENT_REQUEST_ID=false`. Kollisioner är klientens ansvar.
- När flyttar rate limit-räknaren till Redis – vid andra instansen, eller redan när
  månadskvot ska enforceras?
- ~~Ska gatewayen exponera tjänsternas kontrakt?~~ **Ja, 2026-09-24 (SOK-217):** varje
  tjänst serverar sitt handskrivna `openapi.yaml` och sin `CHANGELOG.md` på
  `/v1/<domän>/openapi.yaml` och `/v1/<domän>/changelog.md`, genom gatewayen med nyckel.
  Gatewayens eget kontrakt är öppet på `/openapi.yaml` och renderas på `/docs`. Swagger
  för tjänsterna (`/docs/<domän>`) renderar sedan 2026-09-24 tjänstens handskrivna
  kontrakt, inte appschemat, och stängs av i drift med `EXPOSE_SERVICE_DOCS=false` så
  länge kontrakten inte ska vara läsbara utan nyckel; MCP-adaptern läser yaml-filen.
- ~~Versionering och livscykel för kontrakten.~~ **ADR 0021, 2026-09-24:** major per
  tjänst i sökvägen, tolv månaders stödperiod, changelog per tjänst publicerad bredvid
  kontraktet. Gatewayen sätter `Deprecation` och `Sunset` på svar från deprecierad major.
