# Extraktionstjänsten – instruktioner för Claude Code

Läs först `../../CLAUDE.md` (plattformsregler), `../../docs/prd/extraktionstjanst.md`
(krav) och ADR 0027 (docling-serve som inferenscontainer). Kontraktet är `openapi.yaml`
i denna mapp – ändra det före koden.

## Vad tjänsten gör

En tillståndslös endpoint under `/v1/extraction/`: `document` – dokument in, Markdown ut,
med `parts[]` per del. Därtill `formats`, `openapi.yaml` och `changelog.md` på samma
prefix. Grovjobbet gör **docling-serve i egen inferenscontainer** (ADR 0027); den här
tjänsten är en tunn klient som äger gränser, backpressure, formatbestämning, felformat
och svarets form. Den bär varken torch, modellvikter eller LibreOffice.

## Struktur

```
src/extraction/
  main.py            skapar FastAPI-appen, monterar routers; loggning, kundkontext,
                     felhanterare och /metrics kommer från platform_core (ADR 0012, 0028)
  config.py          Settings (pydantic-settings); motorvalet är Literal så att ett
                     felstavat värde stoppar starten
  readiness.py       check_dependencies: docling-serves /ready när den motorn är vald –
                     tjänstens /ready speglar inferenscontainerns
  errors.py          tjänstens felkoder; ApiError ärver platform_core (ADR 0012)
  models.py          Pydantic-scheman: Meta, Part, ExtractRequest/Response, Formats
  api/               en router per endpoint, ingen affärslogik här
    health.py          /health (liveness) och /ready (docling-serve, 503 om nere)
    docs.py            /docs – Swagger över det handskrivna kontraktet (utanför kontraktet)
    contract.py        /openapi.yaml och /changelog.md ur imagen
    document.py        klar – multipart eller JSON (dependency normaliserar), formatbestämning
                       före motorn, opakt filnamn till motorn, parts[], timeout → 504
    formats.py         klar – stödda format ur processing/formats.FORMATS
  processing/        ren logik utan HTTP
    formats.py         klar – magic bytes → ZIP-katalog/OLE2-strömmar → textheuristik;
                       SUPPORTED är v1:s formatlista, FORMATS svaret på /formats
    files.py           read_upload, read_body_capped, check_size – inläsning med tak
    forms.py           decode_base64, form_str
    mail.py            msg_to_eml (python-oxmsg → RFC 822), attachments(eml) – bilagornas
                       namn (v1.1: innehåll)
    markdown.py        parse_page_range, split_pages (sidräkning på PAGE_BREAK), assemble, truncate
  engines/           interfaces + implementationer mot motorer
    extract.py         klar – ExtractEngine (Protocol, async), FakeExtractEngine,
                       DoclingServeEngine (httpx, delad klient som PiiEngine, hela
                       kontraktsmappningen i _interpret)
tests/
  conftest.py        syntetiska dokument i minnet: magic bytes, OOXML/ODF-zip, eml
  contract_check.py  binder platform_core.testing.Contract till openapi.yaml
  test_contract.py   varje sökväg i kontraktet finns i appen; felkoderna matchar
  test_health.py     /health, /ready mot docling-serve, cache, uppstartslogg
  test_formats.py    formatbestämning, OLE2 via stubbad olefile
  test_document.py   endpointen med fake-motor: kontraktet, felklasserna, parts, sidor
  test_docling_serve_engine.py  _interpret-mappningen, formuläret, ingen feltext i loggen
  test_log_content.py ADR 0023: inget innehåll, inget filnamn i loggen
  test_metrics.py    /metrics: prefix, endpoint-mall, felkod, 503 räknas, ingen kund i etiketterna
  test_corpus.py     integration: hela korpusen mot riktig docling-serve, utfall per format
  corpus/            lokal korpus – checkas aldrig in (C:\code\korpus\nova-bygglov)
```

## Regler för den här tjänsten

- **Formatet avgörs ur innehållet, aldrig ur filnamnet.** 37 % av handlingarna i Nova
  saknar ändelse. Magic bytes först; OLE2 (`.msg`/`.doc`/`.xls` delar signatur) särskiljs
  via strömmarna. Det vi inte stödjer avvisas med 415 *före* anrop till docling-serve.
- **`.msg` skrivs om till `.eml`** i tjänsten (`processing/mail.py`, `python-oxmsg`)
  innan den skickas: docling-serve skickar hälften av `.msg`-filerna till Excel-backenden
  annars. `meta.input_format` är fortfarande `msg`; bilagorna listas ur den omskrivna
  filen. Mätt 8 av 8 (2026-09-25). En `.msg` som inte går att läsa ger 422 med
  `details.reason: msg_unreadable`.
- **Docling-serve får ett opakt filnamn** (`<request_id>.<ext>`): den loggar filnamn på
  INFO, och våra filnamn är personuppgifter (ADR 0023). Anroparens filnamn ekas bara
  tillbaka i `meta.filename`.
- **Kontraktsmappningen sitter i `DoclingServeEngine`, ingen annanstans.** Docling-serve
  svarar `200` med `status` i kroppen för nästan allt: `skipped` → 415, `failure` → 500,
  HTTP 504 → 504. Feltexten är enda diskriminatorn och får bara tolkas där.
- **Gränser före uppladdning.** `BodyLimitMiddleware` ger 413 innan kroppen läses;
  docling-serve svarar på storlek först efter mottagning.
- **Samtidighetstaket är tjänstens enda köskydd.** Docling-serves lokala motor köar
  obegränsat utan 503; `MAX_CONCURRENT_REQUESTS` = dess antal arbetare.
- **Timeout befriar klienten, inte arbetaren.** Docling-serve avbryter inte vid
  frånkoppling. 504 efter `REQUEST_TIMEOUT_S`; `MAX_SYNC_WAIT` i docling-serve ligger över.
- Logga aldrig dokumentinnehåll, extraherad text eller filnamn. Logga `request_id`,
  format, sidantal, tid, felkod, `parts`-antal.
- Tester använder alltid `FakeExtractEngine`; integrationstester mot docling-serve och
  korpusen markeras `@pytest.mark.integration`.
- Logiken läggs så att den kan testas utan motor: `processing/`-funktioner tar motorns
  svar som argument i stället för att anropa motorn själva.

## Arbetssätt vid ny endpoint

1. Lägg till operationen i `openapi.yaml` med beskrivning skriven för en agent.
2. Skriv kontraktstest och minst ett enhetstest med fake-motor, samt loggtest (ADR 0023).
3. Implementera router → processing/engine.
4. Kör `uv run pytest && uv run ruff check .`.

## Avgränsning (ADR 0027)

- `.doc`, `.xls`, `.ppt`, `.rtf` → 415. Kräver LibreOffice i docling-serve-imagen.
- `.dwg` och annan CAD → 415.
- **Mejlbilagor (v1.1):** varje bilaga går genom samma regler som ett fristående dokument
  och blir en egen del i `parts[]` – `ok`, `skipped` (format, pixelfilter
  `MIN_IMAGE_PIXELS`, arkiv, storlek) eller `failed` (motorn; `meta.status: partial`).
  Tak `MAX_ATTACHMENTS` → 413. En tidsgräns för hela trädet. Ett mejl i mejlet ger bara
  sin brödtext – ingen rekursion djupare än en nivå. `include_attachments=false` ger
  bara namnen.

## Kommandon

```bash
uv sync
uv run uvicorn extraction.main:app --reload --port 8002
uv run pytest                       # snabb svit, integrationstester deselekteras
uv run ruff check . && uv run ruff format .
docker build -f services/extraction/Dockerfile -t extraction:dev ../..   # från tjänstens mapp

# mot docling-serve lokalt (infra/compose: docling-serve, eller egen container på :5001)
EXTRACT_ENGINE=docling_serve DOCLING_SERVE_URL=http://localhost:5001 uv run uvicorn extraction.main:app --port 8002
```

## Beroenden och varför

- `httpx` – async klient mot docling-serve, delad för processens livstid
- `structlog` – JSON-loggning via platform_core
- `olefile` – särskiljer OLE2-formaten (`.msg`/`.doc`/`.xls`) på strömnamnen, ren Python
- `python-oxmsg` – läser Outlook `.msg` (MAPI) för omskrivningen till `.eml`, ren Python
  på olefile; samma bibliotek Docling själv använder

## Uppmätt

Docling-serve-cpu v1.35.0 (docling 2.130.0), hela korpusen (212 filer), 2026-09-25:
p50 1,05 s, p90 4,1 s, max 20 s, ingen över 60 s; minne 1,37–2,56 GiB med två arbetare,
ingen läcka. Detaljer i `spikes/docling-extraction/DOCLING-SERVE.md`.
