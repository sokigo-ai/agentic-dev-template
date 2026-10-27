---
name: arkitektur-utkast
description: Skriv eller uppdatera ARCHITECTURE.md ur kod och konfiguration, som utkast för mänsklig granskning. Använd när en release förbereds, när docs/release.md kräver aktuell arkitekturfil, eller när CRA-dokumentationen behöver en systemarkitektur. Trigger på "arkitekturfil", "uppdatera ARCHITECTURE.md", "arkitekturutkast", "systemarkitektur för CRA", "nuläge".
---

# Arkitekturutkast ur koden

> Status: skriven utifrån utkastet för Polaris, som är gjort 1 gång (2026-10-27).
> Granskningen av det utkastet är inte gjord. Öppna punkter längst ned.

## Innan du börjar

Läs i den här ordningen:

1. `CLAUDE.md` i reporoten. Repostruktur och arkitekturregler ger komponentlistan.
2. `ARCHITECTURE.md` om den finns. Du uppdaterar, du skriver inte om.
3. `docs/adr/` filnamnen. Rubrikerna räcker för avsnitt 7.
4. `docs/cra.md` för vad filen ska användas till.

Skriv aldrig något du inte sett i kod eller konfiguration. Det du inte hittar skriver du
som "Att bekräfta" i tabellen. En gissning som ser ut som fakta är det farligaste felet
i en fil som lämnas till en myndighet.

## Steg

### 1. Komponenter ur det som körs

- Läs compose-filen, Kubernetes-manifesten eller motsvarande. Varje tjänst med image
  eller build är en komponent. Notera profiler, de skiljer leverans från verktyg.
- Lista mapparna under `services/`, `shared/`, `infra/`, `tools/`. Jämför med rot-`CLAUDE.md`.
- Images som inte byggs i repot är tredjepartsprodukter. De går i avsnitt 2 och 5.

### 2. Gränssnitt ur routers och auth

- Lista routerfilerna under `api/` per tjänst. Filnamnen ger funktionerna.
- Sök efter `Authorization`, `Bearer`, `api_key`, `HTTPBearer` för att se hur varje
  gränssnitt autentiseras.
- Sök efter `ports:` och publicerade portar för att skilja publika från interna gränssnitt.

### 3. Dataflöden ur engines och klienter

- Läs `engines/` eller motsvarande. Varje klient mot en annan tjänst är en pil i diagrammet.
- Sök efter `api_base`, `_URL`, `http://`, `https://` i konfiguration. Det ger vart data
  skickas. Skilj interna värdnamn från externa domäner.
- Sök efter volymer, databaser och `DATABASE_URL` för att hitta all lagring.
- Sök efter loggregler, till exempel "aldrig logga" eller en ADR om loggning.

### 4. Externa tjänster ur konfigurationen

- Proxy- och modellkonfiguration ger leverantörerna. Läs kommentarerna, de säger ofta
  vad som är smoke-test och vad som är drift.
- Fyll kolumnen "Var den behandlas" bara om det står någonstans. Annars "Att bekräfta".

### 5. Drift ur driftdokumentet

- Läs `docs/drift.md` eller motsvarande runbook. Ta nuläget, inte planen.

### 6. Ursprungsblocket

- Commit: `git rev-parse --short HEAD`. Datum. "Claude Code" som generator.
- Granskad: "nej". Det ändrar granskaren, inte du.

### 7. Städa efter dig

- Motsägelse mellan `CLAUDE.md` och koden? Skriv i `docs/friktionslogg.md`.
- Friktion du stötte på? Skriv i `docs/friktionslogg.md`.

## Checklista

- [ ] Varje komponent i avsnitt 2 finns i compose-filen eller en mapp
- [ ] Varje extern tjänst i avsnitt 5 finns i en konfigurationsfil
- [ ] Varje pil i diagrammet motsvarar en klient i koden
- [ ] Inget påstående utan källa. Osäkert står som "Att bekräfta"
- [ ] Ursprungsblocket har commit, datum och "Granskad: nej"

## Gör inte

- Skriv inte filen ur `CLAUDE.md` ensam. Första utkastet för Polaris 2026-10-26 gjordes
  så och fick fem FYLLS I och ett fel: presidio stod utan roll fast README förklarar den.
- Lista inte bibliotek i avsnitt 5. De står i SBOM:en.
- Blanda inte in målbilden. Den står i `docs/losningsforslag.md`.

## Mönster från Polaris

Referensutkast: `examples/polaris/ARCHITECTURE.md` i mallrepot.

Sökningarna som gav mest per minut:

```bash
grep -n "^  [a-z].*:$\|image:\|ports:\|profiles:" infra/compose/docker-compose.yml
grep -n "model_name\|api_base\|api_key" infra/litellm/config.yaml
ls services/*/src/*/api services/*/src/*/engines
grep -rn "HTTPBearer\|Authorization" services/*/src --include=*.py
grep -rhoE "https?://[a-zA-Z0-9.-]+\.[a-z]{2,}" services shared infra | sort | uniq -c
ls docs/adr
```

Fallgrop: kommentarerna i konfigurationen bar mer information än koden. Groq var markerad
som smoke-test med budgettak bara i en kommentar. Läs kommentarerna.

## Fortfarande öppet

- Hur mycket granskaren ändrade i Polaris-utkastet. Det avgör om metoden håller.
- Om avsnitt 5 ska ha en kolumn för leverantörsregistrets post-ID i Aquil.

## FYLLS I när receptet körts igen

- Granskningssteget: vad granskaren tittar på och hur lång tid det tar.
- Uppdatering av en befintlig fil mellan två releaser, inte bara första utkastet.
- En .NET-stack. Sökningarna ovan är skrivna för Python och compose.
