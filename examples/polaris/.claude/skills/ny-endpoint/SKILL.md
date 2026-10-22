---
name: ny-endpoint
description: Lägg till en endpoint i en befintlig domäntjänst i Polaris – kontrakt först, test sedan, implementation sist. Använd när någon vill bygga, lägga till eller ändra en endpoint under services/<tjänst>/ (rotate, convert, ocr, classify, pii ...). Trigger på "ny endpoint", "lägg till endpoint", "implementera <namn> i <tjänst>".
---

# Ny endpoint i en domäntjänst

> Status: skriven utifrån `rotate`, som är byggd en gång. Mönstren nedan är
> verifierade i `services/documents`. Öppna punkter längst ned.
> Underlag: `docs/friktionslogg.md`.

## Innan du börjar

Läs i den här ordningen:

1. `CLAUDE.md` i reporoten – plattformsreglerna. Utmana dem inte i kod.
2. `services/<tjänst>/CLAUDE.md` – tjänstens egna regler.
3. `docs/prd/<tjänst>.md` – vad endpointen ska göra och vilka gränser som gäller.
4. `services/<tjänst>/openapi.yaml` – kontraktet. Ofta finns operationen redan
   beskriven där; då är den beskrivningen kravet.

Fråga innan du fortsätter om uppgiften kräver något av det som rot-`CLAUDE.md`
listar under "Vad du inte ska göra utan att fråga" (nytt tungt beroende,
persistens, `shared/`, annan orkestrator än Easypanel).

## Steg

### 1. Kontraktet först

Operationen ska finnas i `openapi.yaml` innan någon kod skrivs. Om den redan finns:
läs den och ändra bara om något faktiskt är fel – kontraktet är beslutat.

- `operationId` i camelCase, engelska.
- `description` skrivs för en agent som ska välja endpoint: vad den gör, när den
  ska användas, vad den returnerar.
- Återanvänd `components/responses/*`. Varje endpoint svarar minst
  413, 415, 422, 500, 504.
- Nya fältnamn och felkoder på engelska, snake_case.
- Höj `info.version` (minor för ny endpoint eller nytt valfritt fält) och skriv en post i
  tjänstens `CHANGELOG.md` i samma PR. Brytande ändring kräver ADR (ADR 0021).

### 2. Test före implementation

- Kontraktstestet (`tests/test_contract.py`) ska plocka upp den nya sökvägen
  automatiskt. Verifiera att det gör det.
- Skriv `tests/test_<endpoint>.py` med minst: lyckat fall, fel format (415),
  för stor fil (413), ogiltig begäran (422).
- Fixtures i `tests/fixtures/`, små och utan riktiga personuppgifter.
- Kör testerna och se dem faila av rätt anledning innan du implementerar.

### 3. Router

`api/<endpoint>.py`, en router per endpoint. Routern får bara:

- ta emot och validera request (storlek, format, ömsesidigt uteslutande fält),
- anropa `processing/` eller `engines/`,
- bygga svaret inklusive `meta` och headers.

Ingen affärslogik. Kasta `ApiError` med rätt kod – aldrig `HTTPException` direkt.

### 4. Logik

**Huvudregeln: lägg logiken där den kan testas utan motor.**

Låt inte `processing/`-funktionen anropa motorn. Låt den ta motorns resultat som
argument. Motorn bidrar oftast med något litet – en vinkel, en textsträng, en
etikett – och då kan hela bearbetningen testas med explicita värden, utan attrapp
och utan att `Fake*` behöver växa test-specifika knappar.

```python
# processing/rotate.py – ren, ingen motor, inga HTTP-typer
def apply_rotations(data: bytes, fmt: str, angles: list[int]) -> bytes: ...

# api/rotate.py – hämtar vinklarna från motorn, anropar funktionen ovan
angles = [engine.detect_orientation(image) for image in images]
return angles, apply_rotations(data, fmt, angles)
```

- Deterministisk bearbetning → `processing/`, rena funktioner utan HTTP-typer.
- Behövs en modell, OCR-motor eller extern tjänst → bakom ett `Protocol` i
  `engines/`, vald via `Settings`, aldrig via en import i routern.
- Gemensam filhantering finns redan i `processing/files.py`: `read_upload`
  (chunkad, med tak), `sniff_format` (magiska bytes, inte filnamn), `page_count`,
  `check_page_count`, `render_pages`. Återanvänd – lägg inte kopior per endpoint.

### 5. Montera

Lägg till routern i `main.py` med prefix `/v1/<domän>`.

### 6. Grönt

```bash
uv run pytest
uv run ruff check . && uv run ruff format .
```

### 7. Städa efter dig

- Nytt mönster infört? Uppdatera `services/<tjänst>/CLAUDE.md`.
- Nytt tvärgående beslut? Föreslå en ADR i `docs/adr/`.
- Öppen fråga i PRD:n som blev besvarad? Uppdatera PRD:n.
- Friktion du stötte på? Skriv i `docs/friktionslogg.md`.

## Checklista

- [ ] Operationen finns i `openapi.yaml` med agentläsbar beskrivning
- [ ] `info.version` höjd och `CHANGELOG.md` uppdaterad (ADR 0021)
- [ ] Kontraktstestet täcker sökvägen
- [ ] Enhetstester: lyckat fall + 413 + 415 + 422
- [ ] Fixtures tillagda
- [ ] Router utan affärslogik, kastar `ApiError`
- [ ] Logik i `processing/` eller bakom interface i `engines/`
- [ ] Tempfiler städas även vid fel
- [ ] Inget dokumentinnehåll eller filnamn i loggarna, verifierat med loggtestet i `platform_core.testing` (ADR 0023)
- [ ] `meta` med i svaret
- [ ] Routern monterad i `main.py`
- [ ] `pytest` och `ruff` gröna
- [ ] Tjänstens `CLAUDE.md` uppdaterad vid behov

## Gör inte

- Skriv inte implementationen först och kontraktet efteråt.
- Lägg inte affärslogik i routern.
- Anropa aldrig en modellleverantör direkt från `processing/` eller `api/`.
- Spara ingenting mellan anrop.
- Mocka inte motorer i tester – använd `Fake*`-implementationen.

## Mönster från rotate

Referensimplementation: `services/documents/api/rotate.py`,
`processing/rotate.py`, `processing/files.py`, `tests/test_rotate.py`.

**Timeout (504)** – kör bearbetningen i tråd med tak:

```python
try:
    result = await asyncio.wait_for(
        to_thread.run_sync(lambda: _tungt_arbete(...)),
        timeout=settings.request_timeout_s,
    )
except TimeoutError:
    raise ApiError("timeout", f"Bearbetningen tog längre än {settings.request_timeout_s} s.") from None
```

Observera: väntan avbryts, tråden gör det inte. Arbetet fortsätter i bakgrunden.

**Binärt svar** – ingen `meta` i kroppen, informationen ligger i headers som
kontraktet deklarerar:

```python
return Response(content=output, media_type=files.MEDIA_TYPE[fmt],
                headers={"X-Rotations": ..., "X-Processing-Ms": str(ms)})
```

**Kontraktstestning** – använd `tests/contract_check.py`, skriv inte egna
assertions per endpoint:

```python
assert_matches(response, "/rotate", 200)              # status, content-type, headers
assert_error(response, "/rotate", 415, "unsupported_format")   # + gemensamt felformat
```

**Fixtures** – generera i `conftest.py` (`make_pdf`, `make_image`). Checka inte in
binärer. Men syntetiska fixtures bevisar bara det de är byggda för: en vit JPEG
komprimeras till identiska bytes och dolde att `rotate` kodade om filer den inte
roterade. Har domänen riktiga dokument, lägg en korpus i `tests/corpus/` bakom
`-m integration` – lokal, aldrig incheckad.

**Granska testdatans kvalitet innan den blir facit.** Räkna något enkelt över hela
mängden – bläcktäckning, filstorlek, checksummor. Det avslöjar tomma sidor och
dubbletter på en minut. Ett facit som inte kan skilja rätt svar från fel är värre
än inget facit, för det lyser grönt.

**Validera facit innan du litar på det.** Ett mätvärde som ser ut som en bugg i
koden är ofta en bugg i mätningen. Kör facittestet mot ett känt *felaktigt* svar
och kontrollera att det fäller. Vår första pixeljämförelse sa "31 av 45 avviker"
och pekade ut rätt implementation som trasig.

**Fallgrop** – läs aldrig `app.routes` för att se vad som är implementerat.
Monterade routers ligger inbäddade i `_IncludedRouter` och syns inte där.
Använd `app.openapi()["paths"]`.

**Verifiera mot riktiga motorer utan att installera dem lokalt.** Dockerfile har en
`test`-target med motorerna, dev-beroendena och testerna; korpusen monteras in vid
körning och hamnar aldrig i imagen. Samma kommando fungerar i CI.

```bash
docker build --target test -t <tjänst>:test .
docker run --rm -e OCR_ENGINE=tesseract     -v "$PWD/tests/corpus:/app/tests/corpus:ro" <tjänst>:test
```

**Flytta inte målsnöret till det du råkar mäta.** När en uppmätt siffra missar ett krav
i PRD:n är det kravet som ska stå kvar i testet, markerat `xfail` med en förklaring.
Justerar du budgeten till det uppmätta värdet slutar testet berätta något, och gapet
försvinner ur allas synfält.

### Mönster från classify

Referens: `api/classify.py`, `processing/classify.py`, `engines/classify.py`,
`tests/test_classify.py`, `tests/test_classification_accuracy.py`.

- **Två content-types på samma sökväg.** FastAPI kan inte välja handler på
  Content-Type. Lägg ett dependency som läser `Request`, avgör typ på
  `content-type`-headern och normaliserar till en gemensam indata-dataclass.
  Deklarera båda kropparna i `openapi_extra` så att `app.openapi()` speglar
  kontraktet. Fel Content-Type → 415 med `details.supported`. Ett formulär utan
  filfält kommer som `x-www-form-urlencoded` – behandla det som formulär (422, fil
  saknas), inte som okänt format.
- **Base64 i JSON.** Läs kroppen chunkat med tak `max_file_bytes * 4 // 3 + marginal`
  innan avkodning, mät den avkodade storleken mot `max_file_bytes`, och lägg aldrig
  fältets innehåll i `details` eller loggen (`exc.errors(include_input=False)`).
- **Async motor för HTTP-baserade modeller.** Gör `Protocol`-metoden `async` och
  anropa med httpx. Då avbryter `asyncio.wait_for` anropet på riktigt – tråd-
  mönstret från rotate gör det inte. Rendering körs fortfarande i tråd.
- **Motorn säger "inget svar" med orsak.** Resultat-dataclassen bär
  `classified: bool` och `reason`, så routern kan skilja 504 (`timeout`) från 500
  (`unavailable`, `invalid_output`). Testa alla tre med en stubbmotor.
- **Mät ett anrop mot motorn innan kontraktet låses.** Ett spike-skript på tio
  minuter gav svarstid, tokenkostnad och bekräftade att strukturerat svar fungerar.
  Defaults i `config.py` hämtas därifrån.
- **Facit med eget schema.** Ett dataset ska kännas igen på sina kolumner, inte på
  filnamnet – `corpus_dataset.datasets()` filtrerar på header sedan classify.

## Fortfarande öppet

- ~~`X-Processing-Ms` i middleware~~ Löst av `ConsumerContextMiddleware` (ADR 0012):
  routern sätter headern och vinner, annars sätter middlewaren den.
- Uppladdning i minnet: avgjort för v1, dokumenterat som känd begränsning.
  Ompröva när lastprofilen är känd.
- Motorer utan orienteringsstöd renderas det ändå sidor åt. Behövs en
  förmågeflagga på interfacet?
