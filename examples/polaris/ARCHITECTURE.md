# Arkitektur: Polaris

<!--
Nuläget, inte målbilden. Målbilden står i docs/losningsforslag.md. Filen är repots
bidrag till CRA:s tekniska dokumentation (bilaga VII p. 2a) och indata till
riskbedömningen. Utkastet är skrivet av agenten ur kod och konfiguration. En namngiven
person granskar. Uppdateras vid varje release, se docs/release.md.
Källor: infra/compose/docker-compose.yml, infra/litellm/config.yaml, infra/presidio/,
services/*/src/*/api/ och engines/, infra/gateway/README.md, docs/drift.md, docs/adr/.
-->

| Ursprung | |
|---|---|
| Genererad ur commit | `25033ef` |
| Genererad | 2026-10-27, av Claude Code |
| Granskad | nej |
| Gäller release | ingen, testtagg `documents-v0.0.1-test` |

## 1. Syfte och avgränsning

Polaris är Sokigos AI-plattform. Domäntjänster exponerar AI-förmågor för dokument via
versionerade HTTP-API:er. Kunder når tjänsterna genom en gateway med API-nyckel per
kund. Modell-lagret är separat bakom en LLM-proxy. Tjänsterna är tillståndslösa: fil in,
resultat ut, ingenting sparas (ADR 0004).

Utanför repot: kundernas system som anropar API:erna, GPU-noderna som kör modellerna,
och Groq som extern modellleverantör för smoke-test.

## 2. Komponenter

| Komponent | Ansvar | Teknik | Mapp |
|---|---|---|---|
| gateway | Publik yta. API-nyckel per kund, rate limit, pass-through till tjänsterna (ADR 0011) | Python 3.12, FastAPI | `services/gateway/` |
| documents | Dokumenttjänsten: classify, convert, fields, ocr, pii detect och mask, rotate, split | Python 3.12, FastAPI | `services/documents/` |
| extraction | Extraktion av text och struktur ur dokument (ADR 0010) | Python 3.12, FastAPI | `services/extraction/` |
| platform_core | Gemensamt ramverk: felformat, loggning, kundkontext, kontraktstest (ADR 0012) | Python-paket | `shared/platform_core/` |
| presidio | PII-motor. Presidio analyzer med KB-BERT som NER-modell, svenska recognizers (ADR 0014, 0031) | Container, egen image | `infra/presidio/` |
| docling-serve | Inferenscontainer för extraktion. Byggs inte av oss (ADR 0027) | `ghcr.io/docling-project/docling-serve-cpu` | `infra/compose/` |
| LLM-proxy | Modell-lagret. Tjänsten känner ett alias, proxyn väljer nod och leverantör (ADR 0009) | LiteLLM, Postgres för nycklar och förbrukning | `infra/litellm/` |
| övervakning | Prometheus, Alertmanager, Loki, Alloy, Grafana (ADR 0028) | Containrar, profil `observability` | `infra/compose/`, `infra/observability/` |
| testbench | Utvecklingsverktyg. Bara i testmiljön, ingår inte i leveransen (ADR 0015, 0017) | Python | `tools/testbench/` |

## 3. Gränssnitt

| Gränssnitt | Typ | Autentisering | Kontrakt | Ändrat i denna release |
|---|---|---|---|---|
| `/v1/<domän>/<funktion>` via gateway, port 8080 | HTTP-API, synkront | `Authorization: Bearer <kundnyckel>`. Nyckelhashar i `tenants.yaml` | `services/<tjänst>/openapi.yaml`, serveras på `/openapi.yaml` | – |
| `/metrics`, `/ready` på gateway | HTTP, drift | `OPS_TOKEN` eller CIDR-lista | – | – |
| documents, extraction, presidio, docling-serve, litellm | HTTP inom projektets nät | Ingen. Får aldrig publiceras, kundkontexten i `X-Consumer-*` kan annars förfalskas (ADR 0011) | samma | – |

Gränser per anrop: maxstorlek ger 413, timeout ger 504, tjänsten full ger 503 med
`Retry-After` (ADR 0022). API:et versioneras i sökvägen med livscykel enligt ADR 0021.

## 4. Dataflöden och förtroendegränser

```mermaid
flowchart LR
  kund -->|Bearer-nyckel, dokument| gateway
  gateway -->|X-Consumer-*, dokument| documents
  gateway -->|X-Consumer-*, dokument| extraction
  documents -->|text| presidio
  extraction -->|dokument| docling[docling-serve]
  documents -->|alias + nyckel, bild eller text| litellm[LLM-proxy]
  litellm -->|prompt| ollama[Ollama på WS-1142, internt]
  litellm -->|prompt| vllm[vLLM på DGX, internt]
  litellm -->|prompt, bara smoke-test| groq[Groq, extern]
  litellm --> db[(litellm-db: nycklar, förbrukning)]
```

| Gräns | Vad som passerar | Kontroll |
|---|---|---|
| Internet till gateway | Kundens dokument | Bearer-nyckel, rate limit per kund, maxstorlek, timeout, backpressure (ADR 0022) |
| Gateway till tjänst | Dokument plus kundkontext | Bara på internt nät. Header-kontrakt enligt ADR 0011 |
| Tjänst till LLM-proxy | Bild eller text ur dokumentet | Alias och tjänstens nyckel. Leverantörsnycklar finns bara i proxyn |
| LLM-proxy till intern nod | Prompt med dokumentinnehåll | Inom Sokigos nät, via VPN lokalt |
| LLM-proxy till Groq | Prompt med dokumentinnehåll | Eget team `pilot-external` med budgettak. Bara offentlig korpus. Tagg `external` |
| Tjänst till presidio | Text för PII-analys | Internt nät. Modellen hämtas vid build, containern går offline |

Lagring: tjänsterna sparar inget. `litellm-db` sparar nycklar och förbrukning per team,
inte prompter. Loki sparar loggar. Loggar får aldrig innehålla dokumentinnehåll,
extraherad text eller PII-värden (ADR 0023), och `platform_core` har ett test för det.

## 5. Externa tjänster och tredjepartsprodukter

| Tjänst | Används till | Data som skickas | Leverantör | Var den behandlas |
|---|---|---|---|---|
| Groq | Alias `classify-vision-groq`, smoke-test mot offentlig korpus | Bilder ur dokument i prompt | Groq Inc. | USA. Att bekräfta |
| GHCR | Imagelager för alla egna images | Byggda images | GitHub | EU eller USA. Att bekräfta |
| docling-serve | Extraktionsmotor, körs som egen container | Inget lämnar nätet | Docling-projektet, IBM | Internt |
| KB-BERT, spaCy sv | NER-modeller i presidio, hämtas vid build | Inget lämnar nätet | KBLab, Explosion | Internt |
| Qwen-modeller | Vision och klassificering via Ollama och vLLM | Inget lämnar nätet | Alibaba, öppna vikter | Internt |
| Easypanel | Driftpanel i labbet (ADR 0016) | Konfiguration, miljövariabler | Easypanel | Egen VM |

Ollama på WS-1142 och vLLM på DGX är Sokigos egna noder, inte externa tjänster.

## 6. Drift

Labbet `ai-platform-lab` kör i Easypanel på en VM i Proxmox i ett eget Lab-nät, inte
nåbart från internet (ADR 0016, `docs/drift.md`). Bara gatewayen nås utifrån, på
publicerad port med HTTP inom Lab-nätet. Images byggs i CI och pushas till GHCR; labbet
får ny tagg som PR och deployas vid merge (ADR 0018). Produktion är inte uppsatt och
planeras på Kubernetes som SaaS hostad av Sokigo (ADR 0019). Övervakning enligt ADR 0028.

## 7. Beslut som format arkitekturen

- ADR 0002: en container per domän.
- ADR 0003 och 0009: modellinterface och LLM-proxy. Tjänster anropar aldrig en leverantör direkt.
- ADR 0004: synkrona, tillståndslösa endpoints.
- ADR 0005: OpenAPI som kontrakt, skrivs före koden.
- ADR 0011: egen gateway som pass-through, kundkontext i headers, tjänster publiceras aldrig.
- ADR 0014 och 0031: PII-motor i egen container med KB-BERT.
- ADR 0019: Sokigo hostar plattformen som SaaS.
- ADR 0022: backpressure med 503 och samtidighet per kund.
- ADR 0023: vad som aldrig får loggas.
- ADR 0027: docling-serve som inferenscontainer.
