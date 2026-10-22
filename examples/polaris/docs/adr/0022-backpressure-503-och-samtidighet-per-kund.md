# ADR 0022 – Backpressure: tjänsten svarar 503 när den är full, gatewayen räknar samtidiga anrop per kund

**Status:** Föreslagen · **Datum:** 2026-09-24 · **Utvidgar:** ADR 0004 (gränserna 413 och
504 får en tredje: 503), ADR 0011 (gatewayens last-skydd får en andra dimension utöver anrop
per minut), ADR 0012 (`platform_core` får middlewaren). Besvarar Linear SOK-213.

## Kontext

Dokumenttjänsten hade ingen gräns för hur många anrop den bearbetar samtidigt. Det
implicita taket var anyios trådpool (40) och därefter containerns minne. SOK-192
(pixeltak) och SOK-193 (kroppstak) begränsade kostnaden *per anrop*, men inte *antalet*:
med 80 MP-taket kan ett anrop fortfarande kosta ~0,6 GB i toppen (pixmap 240 MB,
Tesseracts kopia 320 MB, filen), och sex sådana samtidigt räcker för att en 3 GB-container
OOM-dödas. Tjänsten svarade aldrig "full" – den blev långsam, sedan 504 från gatewayen,
sedan omstart. Ett tungt anrop från en kund slog ut tjänsten för alla.

Gatewayen räknar anrop per minut per kund (ADR 0011), men 60 anrop per minut som var och
en tar 30 s är 30 samtidiga. Hastighet och samtidighet är olika gränser.

ADR 0019 ger produktion minst två repliker per tjänst och Redis för räknare över repliker.

## Beslut

- **Varje tjänst har ett samtidighetstak och svarar 503 direkt när det är nått.** Ingen
  kö: ett anrop som inte får plats avvisas innan kroppen läses, med `Retry-After` och
  plattformens felformat. Felkoden är tjänstens (`overloaded` i dokumenttjänsten) och står
  i kontraktet, enligt ADR 0005. Taket är per replik: det skyddar just den containerns
  minne, och sätts från `MAX_CONCURRENT_REQUESTS × toppminne per anrop ≤ containergräns`.
  Startvärde 8 för dokumenttjänsten; det riktiga värdet mäts i labbet under last och
  skrivs in i `docs/drift.md`.
- **Middlewaren bor i `platform_core`** (`ConcurrencyLimitMiddleware`), ren ASGI som
  `BodyLimitMiddleware`: räknar pågående anrop vid scope-start och släpper när svaret är
  helt skickat. Tjänsten ger taket och felet; paketet äger formatet. Avsteg från ADR 0012:s
  tröskel "två tjänster gör redan samma sak": dokumenttjänsten är första konsument,
  extraktionen (ADR 0010) nästa, och 503-beteendet ska vara *lika* i alla tjänster –
  det är precis det slags plattformsregel paketet finns för.
- **`/health`, `/ready`, `/openapi.json` och `/docs` undantas** från taket. HEALTHCHECK får
  aldrig se 503 från en tjänst som är full men frisk, och readiness mäter beroenden, inte
  last.
- **Gatewayen räknar samtidiga anrop per kund** utöver anrop per minut. `Tenant` får
  `max_concurrent` (default 10). Överskridet ger 429 `rate_limited` med `Retry-After` och
  `details.max_concurrent` – samma kod som hastighetsgränsen, eftersom det för kunden är
  samma sak: "du anropar för mycket". Räknaren ligger bakom samma Protocol-mönster som
  `RateLimiter`, in-memory per instans nu, Redis samtidigt som rate limit (SOK-209, ADR 0019).
- **Gatewayen släpper tjänstens 503 igenom oförändrat** och gör inga omförsök. Klienten
  får `Retry-After` från tjänsten och avgör själv. Med flera repliker (ADR 0019) är det
  ingressens sak att prova nästa replik; det tas i Kubernetes-ADR:n.
- **Uppladdningar strömmas inte till disk.** Filen är max 20 MB, pixmapen upp till
  240 MB: att bygga om `processing/` från `bytes` till sökvägar sparar under tio procent av
  toppminnet. Beslut 2026-09-24 att stryka punkten ur SOK-213.

## Alternativ som förkastades

| Alternativ | Varför inte |
|---|---|
| Kö med väntetid innan 503 | Jämnar ut toppar, men döljer överlast tills gatewayens 90 s slår till. Klienten kan själv vänta `Retry-After` |
| Krympa anyios trådpool | Köar i stället för att avvisa, och ger ingen signal. Trådpoolen är dessutom inte det enda som kostar minne |
| Kostnadsviktade tokens per anrop (pixlar som vikt) | Bättre än en räknare – ett A4-ark och ett A1-ark kostar inte lika – men mer att förklara och mäta. Omprövas om labbmätningen visar att räknaren tvingar taket orimligt lågt |
| Separata pooler för tunga (rotate/ocr/pii/convert) och lätta (classify/split) endpoints | classify/split kostar lite minne men håller platsen länge mot proxyn. Riskerar att tränga ut övriga. Införs om mätningen visar det; inte i v1 |
| Bara gatewayens räknare per kund | Skyddar rättvisan mellan kunder, inte tjänstens minne. En kund med hög gräns kan fortfarande fylla tjänsten |
| Ny felkod i gatewayen för samtidighet | För kunden är det samma åtgärd som vid 429 på hastighet. Enum:et hålls kort |

## Konsekvenser

- Dokumenttjänstens kontrakt får `overloaded` → 503 med `Retry-After` på alla endpoints.
  `MAX_CONCURRENT_REQUESTS` (8) och `OVERLOADED_RETRY_AFTER_S` (2) i `Settings`.
- Rot-`CLAUDE.md`:s arkitekturregel "maxstorlek → 413, timeout → 504" får "full → 503".
- Gatewayens kundregister får `max_concurrent`; ADR 0011:s datamodell utvidgas (fältet är
  valfritt med default, inga befintliga filer behöver ändras).
- Labbet: lasttest med testbänken (N samtidiga A1-`rotate`) efter deploy, containerns
  toppminne in i `docs/drift.md` "Målbild", och taket justeras därefter. Tills dess är 8
  aritmetik, inte mätning.
- Övervakning (SOK-198): antal 503 per tjänst är det första larmet att sätta – det är
  signalen "fler repliker eller mindre per anrop".
