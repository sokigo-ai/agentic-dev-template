# Friktionslogg

Löpande anteckningar under bygget av plattformens första tjänst. Syftet är att
samla underlag till `.claude/skills/ny-endpoint` och `.claude/skills/ny-tjanst`:
vad var oklart, vad fick uppfinnas på plats, vad borde ha varit en mall.

Skriv kort. En rad räcker. Datum + var friktionen fanns + vad som saknades.

---

## 2026-09-09 – innan rotate

Från genomgång av det befintliga skalet, före första endpointen:

- **Kontraktet är redan skrivet för alla fem endpoints.** Bra för `rotate`, men
  det betyder att skillen `ny-endpoint` inte får anta att steg 1 alltid är att
  skriva kontraktet från noll – ofta är det "läs den beskrivning som redan finns".
- **`main.py` har routers utkommenterade** som lista över vad som ska byggas.
  Fungerar som att-göra-lista men går sönder tyst om någon glömmer avkommentera.
  Öppen fråga: bättre mönster för att montera routers?
- **`test_contract.py` markerar oimplementerade sökvägar som xfail.** Elegant –
  kontraktet får gå före koden utan röda tester. Det här mönstret ska in i
  `ny-tjanst`-skillen som en del av tjänsteskalet.
- **Kontraktstestet verifierar bara att sökvägen finns**, inte att svaret matchar
  schemat. Den delen får skrivas under `rotate` och är sannolikt det mest
  återanvändbara som kommer ut av arbetet.
- **`rotate` returnerar binärt svar, inte JSON.** `Meta`-modellen passar inte –
  informationen ligger i headers (`X-Rotations`, `X-Processing-Ms`) i stället.
  Kontraktet och tjänstens `CLAUDE.md` säger "varje svar har `meta`". De två
  reglerna krockar. Behöver redas ut under implementationen.
- **`OcrEngine.detect_orientation` finns redan i interfacet**, men `FakeOcrEngine`
  returnerar alltid 0. Ett test mot Fake kan alltså inte visa att rotation
  faktiskt sker. Behöver antingen en Fake som kan styras per test, eller en
  ren `processing`-funktion som testas utan motor.
- **`rotate` ligger före `ocr` i leveransordningen** men beror enligt PRD:n på
  OCR-motorns orienteringsdetektion. Ordningen håller bara om Fake-motorn
  räcker för att bli klar. Att bekräfta.
- **`tests/fixtures/` är tom** – bara en README. Första endpointen får skapa
  fixturerna. Hur de genereras (script? incheckade binärer?) blir ett beslut som
  hör hemma i skillen.

## 2026-09-09 – under rotate

**Beslut som togs**

- `FakeOcrEngine` görs *inte* styrbar. Rotationslogiken ligger i stället i
  `processing/rotate.py` som tar vinklarna som argument, och testas med explicita
  vinklar utan motor. Motorn bidrar med fyra möjliga heltal per sida – det behöver
  ingen attrapp. Mönstret: **lägg logiken där den kan testas utan motor.**
- Binära svar har ingen `meta`. Kontraktet vinner över tjänstens `CLAUDE.md`
  (ADR 0005); formuleringen ändrad till "varje JSON-svar har `meta`".
- Fixtures genereras i minnet i `conftest.py` i stället för att checkas in.
  `tests/fixtures/` reserveras för riktiga avidentifierade dokument till
  integrationstester.
- Dokument som inte går att öppna → 422 `invalid_request`, inte 500. Det är ett
  problem med indata och anroparen ska inte försöka igen.

**Buggar i skalet som rotate avslöjade**

- `test_contract.py` läste `app.routes` för att se vad som var implementerat. I den
  här FastAPI-versionen ligger monterade routers inbäddade i `_IncludedRouter` och
  syns inte där – testet xfailade *varje* sökväg, även byggda. Grönt av fel skäl.
  Fixat med `app.openapi()["paths"]`. Detta hade dolt sig hela vägen till
  produktion. Måste med i `ny-tjanst`-skillen som en del av tjänsteskalet.
- Ingen generisk exception-handler fanns. Ett oväntat fel gav FastAPI:s standardsvar,
  inte plattformens felformat. Tillagd i `main.py`.

**Öppna frågor som uppstod**

- ~~För många sidor: egen felkod?~~ **Avgjort 2026-09-09: nej.** 413
  `file_too_large` med `details.pages` räcker, enum:et i kontraktet hålls kort.
- ~~Uppladdning i minnet?~~ **Avgjort 2026-09-09: minne tills vidare**, men
  dokumenterat som känd begränsning i `services/documents/CLAUDE.md`. Räkna med
  50–60 MB per samtidigt anrop vid maxstorlek, upp till 40 trådar → ~2 GB tak.
- `asyncio.wait_for` avbryter väntan men inte tråden. Vid timeout returneras 504
  medan arbetet fortsätter i bakgrunden. Acceptabelt nu, men fel mönster om
  tunga OCR-anrop ska kunna avbrytas på riktigt.
- Alla sidor renderas till PNG för att fråga motorn om orientering, även när
  motorn är `fake` och alltid svarar 0. Ren spillarbetstid. Behöver motorn kunna
  säga "jag stödjer inte orienteringsdetektion"?
- `X-Processing-Ms` sätts manuellt i routern. Med fem endpoints blir det fem
  kopior – kandidat för middleware när `convert` byggs.

## 2026-09-09 – korpus för riktiga dokument

- **Den syntetiska fixturen dolde en defekt.** En vit JPEG komprimeras till
  identiska bytes av samma encoder, så testet "0 grader ändrar ingenting" var grönt.
  Med en brusig bild: 25 459 byte in, 11 991 byte ut, pixelavvikelse 90. `rotate`
  försämrar alltså JPEG-filer den inte roterar. Lärdomen till skillen: syntetiska
  fixtures bevisar bara det de är byggda för, och en fixture som är trivialt
  komprimerbar bevisar ingenting om komprimering.
- `tests/corpus/` upplagd för riktiga dokument. Självignorerande `.gitignore`,
  `.dockerignore` tillagd (saknades helt – `.venv/` låg i build-kontexten).
- `pytest` deselekterar nu `integration` som default, så snabba sviten förblir
  deterministisk. `pytest -m integration` kör korpusen.
- Verifierat att korpustestet faktiskt kör: 4 genererade dokument → 8 gröna
  tester. Ett test som aldrig körts är inget test.

## 2026-09-09 – korpusen kom in

