# Architecture Decision Records

En ADR per beslut, numrerade i ordning. Format: kontext, beslut, konsekvenser.
Ett beslut ändras genom en ny ADR som ersätter den gamla – redigera aldrig historiken.

| Nr | Titel | Status |
|---|---|---|
| 0001 | Monorepo för plattformen | Beslutad |
| 0002 | En container per domäntjänst | Beslutad |
| 0003 | Modeller anropas via internt interface | Beslutad |
| 0004 | Synkrona, tillståndslösa endpoints med gränser | Beslutad |
| 0005 | OpenAPI-kontraktet är sanningen; MCP härleds från det | Beslutad |
| 0006 | Presidio för PII-detektion, ingen maskering i v1 | Föreslagen |
| 0007 | Vision-modell via Ollama för dokumentklassificering | Beslutad; motorvalet ersatt av 0009 |
| 0008 | Fil som base64 i JSON vid sidan av multipart | Beslutad |
| 0009 | LLM-proxy som modell-lager för LLM-förmågor | Föreslagen; pilot i drift, default byts efter ommätning |
| 0010 | Extraktionstjänsten som egen container, split på beroendevikt | Beslutad; öppna punkten om två vägar till text avgjord i 0024; biblioteksvalet ersatt av 0027 |
| 0011 | Egen FastAPI-gateway som pass-through, med kundidentitet från dag ett | Beslutad |
| 0012 | `shared/platform_core` för koden som redan är kopierad | Föreslagen |
| 0013 | OCR-textigenkänning som avbrytbar subprocess bakom asynkront interface | Föreslagen |
| 0014 | PII-motorn körs som egen CPU-inferenscontainer bakom `PiiEngine` | Föreslagen |
| 0015 | Testbänken som egen container under `tools/`, utanför tjänstelagret | Föreslagen |
| 0016 | Easypanel på egen maskin som driftmiljö, med images från GHCR | Föreslagen; gäller labbet, produktion i 0019 |
| 0017 | Testbänken i testmiljön, utan korpus och genom gatewayen | Föreslagen |
| 0018 | Deploy som kod: en image, en miljöbeskrivning per miljö, en adapter per plattform | Föreslagen |
| 0019 | Sokigo hostar plattformen som SaaS i Sokigo IT:s Kubernetes-kluster | Föreslagen |
| 0020 | Generell plattform med domänprofil: bygglov är första profilen | Föreslagen |
| 0021 | API-versionering och livscykel: major per tjänst, tolv månaders stödperiod | Föreslagen |
| 0022 | Backpressure: tjänsten svarar 503 när den är full, gatewayen räknar samtidiga anrop per kund | Föreslagen |
| 0023 | Vad som aldrig får loggas: innehåll är förbjudet, strukturerat resultat tillåtet, verifierat i test | Föreslagen |
| 0024 | Två vägar till text: `ocr` är lågnivå med positioner, extraktionen är högnivå och enda MCP-verktyget | Föreslagen |
| 0025 | Reserverad fallback-kategori `other` i `classify` | Föreslagen |
| 0026 | Maskering av personuppgifter i text och fil | Föreslagen; ersätter 0006:s avgränsning |
| 0027 | Docling-serve som inferenscontainer bakom `ExtractEngine`; extraktionstjänsten är en tunn klient | Beslutad |
| 0028 | Egen övervakningsstack: Prometheus, Loki, Grafana och Alertmanager, konfigurerad i git | Föreslagen |
| 0029 | Handlingstyper som masterlista och grupper, `profile` tas bort | Föreslagen; ändrar 0020 |
| 0031 | KB-BERT ersätter spaCy som NER-modell i PII-motorn | Föreslagen; ändrar 0014 |
| 0033 | Prioritet i GPU-kön per förmåga, satt i LLM-proxyn | Föreslagen; utvidgar 0009 |
