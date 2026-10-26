# Arkitektur: Polaris

<!--
Utkast skrivet 2026-10-26 för mallen, ur examples/polaris/CLAUDE.md och ADR-referenserna
där. Filen finns inte i Polaris-repot ännu. Den visar formen, med ett ursprungsblock som
säger att ingen har granskat den. Rader med FYLLS I kräver läsning av Polaris-koden.
-->

| Ursprung | |
|---|---|
| Genererad ur commit | ingen, skriven ur `CLAUDE.md` 2026-10-22 |
| Genererad | 2026-10-26, av Claude Code |
| Granskad | nej |
| Gäller release | ingen |

## 1. Syfte och avgränsning

Polaris är Sokigos AI-plattform. Domäntjänster exponerar AI-förmågor via versionerade
HTTP-API:er. Modell-lagret är separat. Kunder når tjänsterna genom en gateway med
API-nyckel per kund. Utanför repot ligger kundernas system som anropar API:erna och
modellleverantörerna bakom LLM-proxyn.

## 2. Komponenter

| Komponent | Ansvar | Teknik | Mapp |
|---|---|---|---|
| gateway | Publik yta. API-nycklar per kund, pass-through till tjänsterna (ADR 0011) | Python 3.12, FastAPI | `services/gateway/` |
| documents | Dokumenttjänsten. Fil in, resultat ut | Python 3.12, FastAPI | `services/documents/` |
| extraction | Extraktionstjänsten | Python 3.12, FastAPI | `services/extraction/` |
| platform_core | Gemensamt ramverk. Felformat, loggning, kundkontext, kontraktstest (ADR 0012) | Python-paket | `shared/platform_core/` |
| LLM-proxy | Modell-lagret. Tjänsten känner ett alias, proxyn väljer leverantör (ADR 0009) | LiteLLM | `infra/litellm/` |
| presidio | FYLLS I: roll i flödet | Container | `infra/presidio/` |
| testbench | Utvecklingsverktyg. Ingår inte i leveransen (ADR 0015) | Python | `tools/testbench/` |

## 3. Gränssnitt

| Gränssnitt | Typ | Autentisering | Kontrakt | Ändrat i denna release |
|---|---|---|---|---|
| `/v1/<domän>/<funktion>` via gateway | HTTP-API | API-nyckel per kund (ADR 0011) | `services/<tjänst>/openapi.yaml` | FYLLS I |
| Tjänsternas interna portar | HTTP, bara inom nätet | Ingen. Nås bara via gateway | samma | FYLLS I |

Tjänsterna är tillståndslösa. Ingenting sparas (rot-`CLAUDE.md`).

## 4. Dataflöden och förtroendegränser

```mermaid
flowchart LR
  kund -->|API-nyckel, fil| gateway
  gateway -->|kundkontext| tjanst[documents / extraction]
  tjanst -->|alias + nyckel| proxy[LLM-proxy]
  proxy -->|prompt med dokumentinnehåll| leverantor[modellleverantör]
```

| Gräns | Kontroll |
|---|---|
| Internet till gateway | API-nyckel, maxstorlek 413, timeout 504, full 503 med `Retry-After` (ADR 0022) |
| Gateway till tjänst | Kundkontext från platform_core. Inga anrop utan gateway |
| Tjänst till LLM-proxy | Alias och nyckel. Provider-specifika parametrar bara i proxyn (ADR 0009) |
| LLM-proxy till leverantör | FYLLS I: vilka leverantörer, var data behandlas |

## 5. Externa tjänster och tredjepartsprodukter

| Tjänst | Används till | Data som skickas | Leverantör | Var den behandlas |
|---|---|---|---|---|
| Modellleverantörer bakom LiteLLM | LLM-formade förmågor | Dokumentinnehåll i prompt | FYLLS I | FYLLS I |
| GHCR | Imagelager | Byggda images | GitHub | FYLLS I |
| Easypanel | Labbmiljö (ADR 0016) | Images, konfiguration | FYLLS I | FYLLS I |

## 6. Drift

Labbet kör på Easypanel (ADR 0016). Produktion planeras på Kubernetes (ADR 0019).
Deploy som kod i `infra/deploy/` (ADR 0018). Övervakning med Grafana (ADR 0028).
Se `docs/drift.md` i Polaris-repot.

## 7. Beslut som format arkitekturen

- ADR 0001: en workflow per tjänst, path-filtrerad.
- ADR 0009: alla LLM-anrop via proxyn.
- ADR 0011: gateway med API-nyckel per kund.
- ADR 0012: platform_core bara för det alla tjänster gör lika.
- ADR 0022: backpressure med 503 och samtidighet per kund.
