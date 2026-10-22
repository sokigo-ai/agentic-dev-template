# Kartläggning: filerna som styr AI-stödet i Polaris

Kartläggningen är gjord 2026-10-22 mot repot `sokigo-ai/ai-platform` (Polaris).
Den listar varje fil som påverkar hur Claude Code arbetar i repot, vad filen gör,
vem som läser den och när den ändras. Mallen i `template/` bygger på den här listan.

## Sex lager

Filerna faller i sex lager. Varje lager svarar på en egen fråga.

| Lager | Fråga | Filer i Polaris |
|---|---|---|
| 1. Regler som alltid gäller | Vad får agenten göra, och hur? | `CLAUDE.md` på rot och per komponent |
| 2. Recept vid behov | Hur gör vi en återkommande uppgift? | `.claude/skills/<namn>/SKILL.md` |
| 3. Beslut | Vad är redan avgjort? | `docs/adr/` |
| 4. Krav och helhet | Vad ska byggas, och varför? | `docs/losningsforslag.md`, `docs/prd/`, `docs/drift.md` |
| 5. Återkoppling | Vad skavde, så att lager 1 och 2 blir bättre? | `docs/friktionslogg.md`, "Uppmätt"-avsnitten i `CLAUDE.md` |
| 6. Granskning och CI | Vad måste vara sant innan kod går in i `main`? | `.github/` |

Agenten läser lager 1 varje session. Lager 2 laddas när en beskrivning matchar.
Lager 3 och 4 läses när `CLAUDE.md` eller en skill pekar dit. Lager 5 skrivs av
agenten och människan efter arbetet. Lager 6 körs av GitHub.

## Lager 1: `CLAUDE.md`

### `CLAUDE.md` på rot (92 rader)

Claude Code läser filen vid varje session i repot. Den innehåller bara det som alltid
gäller. Avsnitten i Polaris, i ordning:

| Avsnitt | Innehåll | Varför det står här |
|---|---|---|
| Inledning | Vad repot är, namnbeslut, var helhetsbilden finns, "utmana inte tagna beslut" | Agenten måste veta var den är och vad den inte får ompröva |
| Repostruktur | Mapp för mapp, en rad per mapp | Agenten hittar rätt utan att söka |
| Arkitekturregler | Sju regler, varje regel pekar på en ADR | Regler utan motivering ifrågasätts. ADR-numret är motiveringen |
| Teknikval | Språk, ramverk, verktyg | Agenten väljer inte själv |
| Konventioner | Språk i kod och docs, lint, var logiken ligger, test före kod, commit-format | Håller koden enhetlig mellan sessioner och personer |
| Arbetsflöde i git | Feature-branch, branchnamn, PR, CI, vad som aldrig committas | Agenten committar och pushar. Reglerna måste vara explicita |
| Vanliga kommandon | Kör, testa, lint, compose | Agenten kör rätt kommando första gången |
| Vad du inte ska göra utan att fråga | Fyra punkter med tröskel | Det viktigaste avsnittet. Det stoppar dyra fel innan de görs |

Regler för filen, som Polaris följer:

- Varje regel har en källa (ADR-nummer, datum eller beslut).
- Ingen regel som bara gäller en komponent. De ligger i komponentens `CLAUDE.md`.
- Inga mätvärden eller historik. De ligger i komponentens `CLAUDE.md` eller i friktionsloggen.
- Filen är kort. Den läses vid varje session och kostar kontext varje gång.

### `CLAUDE.md` per komponent (132 till 876 rader)

Varje tjänst och verktyg har en egen fil: `services/documents/`, `services/extraction/`,
`services/gateway/`, `tools/testbench/`. Claude Code läser den när agenten arbetar i
mappen. Avsnitten är lika i alla fyra:

| Avsnitt | Innehåll |
|---|---|
| Inledning | "Läs först rot-`CLAUDE.md`, PRD:n och ADR X." Pekar på kontraktet |
| Vad tjänsten gör | Tre till fem meningar |
| Struktur | Filträd med en kommentar per fil. Markerar vad som är klart och vad som är referens |
| Regler för den här tjänsten | Fetstilad regel, sedan motivering med mätvärde eller ADR |
| Arbetssätt vid ny endpoint | Pekar på skillen, listar avvikelser för just den här tjänsten |
| Kända begränsningar | Vad som är avgjort för v1 och varför |
| Kommandon | Kör, test, mätning, Docker |
| Beroenden och varför | Varje beroende med motivering |
| Uppmätt | Mätserier med datum. Dokumenttjänstens fil har 20 sådana avsnitt |

Dokumenttjänstens fil är 876 rader, för att "Uppmätt"-avsnitten växer. Det är ett
medvetet val i Polaris. Mätvärdena styr beslut om motorer och parametrar, och agenten
behöver dem för att inte föreslå något som redan mätts och förkastats. Mallen föreslår
att mätserier flyttas till en egen fil när de passerar ungefär 300 rader.

## Lager 2: `.claude/skills/`

### `.claude/skills/README.md`

Förklarar skillnaden mot `CLAUDE.md` och listar skillarna. Innehåller underhållsregeln:
**en skill får bara beskriva något som faktiskt har gjorts minst en gång.** Allt annat
står under rubriken "FYLLS I".

### `.claude/skills/<namn>/SKILL.md`

Tre skillar finns. `ny-endpoint` (235 rader) och `ny-tjanst` (279 rader) är incheckade.
`demo-live` är lokal och exkluderad via `.git/info/exclude`, för att den är tillfällig.

Frontmatter har `name` och `description`. Beskrivningen är den enda text som avgör om
skillen laddas. Polaris skriver den med de ord någon faktiskt säger när uppgiften dyker
upp ("ny endpoint", "lägg till endpoint", "implementera X i Y").

Kroppen följer samma mönster i båda skillarna:

| Avsnitt | Innehåll |
|---|---|
| Statusrad | Hur många gånger receptet körts skarpt, och när |
| Innan du börjar | Läsordning. Vad som kräver en fråga till människan |
| Steg | Numrerade. Kontrakt, test, implementation, montera, grönt, städa |
| Checklista | Kryssrutor som agenten går igenom före PR |
| Gör inte | De fel som faktiskt gjorts |
| Mönster från X | Kodexempel ur verkliga endpoints, med fallgropar |
| Lärdomar från körningarna | Per datum, hämtat ur friktionsloggen |
| Fortfarande öppet / FYLLS I | Det som inte är gjort ännu |

Skillen uppdateras efter varje skarp körning. Underlaget tas ur friktionsloggen.

## Lager 3: `docs/adr/`

### `docs/adr/README.md`

Formatregeln och ett index: nummer, titel, status. Statusfältet visar relationer
("ersatt av 0009", "utvidgar 0004"). Ett beslut ändras genom en ny ADR. Historiken
redigeras aldrig.

### `docs/adr/NNNN-<slug>.md` (31 filer)

Format: titel med nummer, statusrad med datum och relationer till andra ADR:er,
Kontext, Beslut, Alternativ som förkastades (tabell), Konsekvenser. Rot-`CLAUDE.md`
hänvisar till ADR-nummer i varje regel. Skillarna hänvisar till dem i varje steg.
Det är så beslut blir bindande för agenten utan att regeltexten växer.

Status "Föreslagen" är vanligast. En ADR skrivs i samma branch som koden den motiverar.
PR-mallen kräver det.

## Lager 4: krav och helhet

| Fil | Syfte | Läses när |
|---|---|---|
| `docs/losningsforslag.md` | Helhetsbilden: mål, principer, målarkitektur, byggordning, öppna frågor | Rot-`CLAUDE.md` pekar hit. Skillen `ny-tjanst` kräver läsning |
| `docs/prd/<komponent>.md` | Krav per komponent: syfte, anropare, omfattning, utanför omfattning, funktionella och icke-funktionella krav, leveransordning, "klart när", öppna frågor | Komponentens `CLAUDE.md` pekar hit. Skillen `ny-endpoint` kräver läsning |
| `docs/prd/bilagor/` | Planer för enskilda förmågor | Vid behov |
| `docs/drift.md` | Hur driftmiljön ser ut, deploy, rollback, kontroller | Skillen `ny-tjanst`, steg 6 |
| `docs/llm-proxy.md`, `docs/overvakning.md`, `docs/prioritering-vllm.md` | Tvärgående teman som är för stora för en ADR | ADR:n pekar hit |
| `README.md` på rot | Kom igång för människor. Pekar på `CLAUDE.md` | Människor, inte agenten |
| `<mapp>/README.md` | Per infra-mapp och verktyg: hur man använder det | När agenten arbetar i mappen |

PRD:ns avsnitt "Öppna frågor" används som logg. En besvarad fråga stryks över och får
svar med datum. Frågan tas inte bort.

## Lager 5: återkoppling

### `docs/friktionslogg.md` (870 rader)

Löpande anteckningar med datum och rubrik per arbetspass. Syftet står i filens huvud:
samla underlag till skillarna. "Vad var oklart, vad fick uppfinnas på plats, vad borde
ha varit en mall." Agenten skriver här som sista steg i varje skill. PR-mallen har en
kryssruta för det.

### "Uppmätt" i komponentens `CLAUDE.md`

Varje mätning mot korpus eller modell får ett avsnitt med datum, siffror och slutsats.
Det ersätter en separat mätrapport. PR-mallen kräver mätning när en ändring kan påverka
träffsäkerhet eller svarstid.

### `BENCHMARK-classify.md` på rot

En engångsjämförelse mot en kollegas PoC. Ligger på rot för att den jämför över repogränsen.

## Lager 6: granskning och CI

| Fil | Syfte |
|---|---|
| `.github/pull_request_template.md` | Checklista i sex block: Vad, Varför, Kontrakt och beslut, Verifiering, Dokumentation, Säkerhet. Varje kryssruta motsvarar en regel i `CLAUDE.md` eller en skill |
| `.github/CODEOWNERS` | Granskningsfilerna och `.review/` kräver en namngiven granskare |
| `.github/workflows/<komponent>.yml` | En workflow per komponent, path-filtrerad (ADR 0001). Kör samma kontroller som `CLAUDE.md` kräver före PR: lint, format, test, docker build. På `main` pushas imagen |
| `.github/workflows/code-review.yml` | AI-granskning via Sentinel. Utanför mallen enligt beslut 2026-10-22 |
| `.review/` | Sentinels konfiguration: profil, modell, budget. Utanför mallen |
| `.github/dependabot.yml` | Bumpar images och actions. Kommentaren i filen förklarar varje avgränsning |
| `.github/workflows/bump-lab.yml`, `deploy-lab.yml` | Deploy som kod (ADR 0018). Polaris-specifikt |

Kopplingen är poängen. Rot-`CLAUDE.md` säger "pytest och ruff ska vara gröna före PR".
Workflowen kör samma sak. PR-mallen frågar om det. Tre ställen, en regel.

## Repokonfiguration som hjälper agenten

| Fil | Syfte |
|---|---|
| `.editorconfig` | Radslut, teckenkodning, indrag. Agenten och människor skriver lika |
| `.gitattributes` | LF för skript som körs på Linux, även i Windows-checkout |
| `.gitignore` | `.env`, lokala register, korpus. Kommentarer förklarar varje rad |
| `.git/info/exclude` | Lokala filer som aldrig ska in: tillfälliga skillar, `TODO.md`, personliga skript |
| `pyproject.toml` på rot | Workspace-definition. Kommentaren i filen förklarar varför |
| `tests/corpus/README.md`, `tests/fixtures/README.md` | Vad som checkas in och inte, och varför. Skyddar mot personuppgifter i git |

## Utanför repot

Två lager följer inte med repot men påverkar hur agenten arbetar hos den enskilda utvecklaren:

- `~/.claude/CLAUDE.md` med personlig skrivstil och plugins. Gäller alla repon hos personen.
- Claude Codes minnesmapp per projekt. Agenten sparar beslut och återkoppling där mellan sessioner.

Mallen tar inte med dem. Det personliga lagret är personligt. Minnet byggs upp av sig självt.

## Vad som inte finns i Polaris

- Inga hooks i `.claude/settings.json`. Kontrollerna körs i CI och av agenten själv.
- Ingen `AGENTS.md`. Repot stödjer bara Claude Code (beslut 2026-10-22 för mallen).
- Inga agentdefinitioner i `.claude/agents/`.
