# Kartläggning: hur DSR arbetar med Claude Code i Gaida Belysning

Underlag: möte med Marco Muuri 2026-10-29. Anteckningar och skärmdumpar från Olov,
renskrivna här. Repon som visades: `DSR_AI_SkillsRules` (marketplace med plugins) och
`DSR_Lighting_WebApp2` (produktrepot). Mallen bygger på Polaris, se
`kartlaggning-polaris.md`. Den här sidan säger vad DSR gör annorlunda och vad av det
som hör hemma i mallen.

## Den stora skillnaden mot Polaris

Polaris lägger allt i produktrepot. DSR har två lager:

| Lager | Var | Innehåll | Följer |
|---|---|---|---|
| Marketplace | `DSR_AI_SkillsRules`, ett eget repo | Plugins per roll och produktkategori: skills, agenter, MCP-servrar, hooks | Personen och teamet. Installeras en gång per utvecklare |
| Produktrepo | `DSR_Lighting_WebApp2` | `CLAUDE.md`, `.claude/agents/`, `.claude/hooks/`, `.claude/skills/`, kunskapsbas i `misc/docs/` | Repot |

Mallen täcker bara det andra lagret. README säger att det personliga lagret i
`~/.claude/` inte ingår. Marketplacen ligger mellan dessa två. Den är det som gör att
en ny utvecklare kommer igång med en enda prompt.

## Renskrivna anteckningar

### 1. Distribution: marketplace och setup

- Plugins är indelade per roll och produktkategori. I marketplacen finns
  `dsr-team-rules`, `dsr-dev-workflows`, `dsr-qa-workflows`, `dsr-gaida-rules`,
  `dsr-legacy-products`, `dsr-frontend-mcp`, `dsr-browser-mcp`, `dsr-mcp-developers`
  och `dsr-sokigo-packages`, plus `tools/usage-report`.
- Installationen är rollbaserad. Claude frågar vilken roll utvecklaren har, installerar
  plugins och MCP-servrar och uppdaterar agentfilerna. Samma skript bootstrappar ett nytt
  projekt från start.
- Adoption: en ny utvecklare fick allt att gå sönder tills Marco gav en prompt som lät
  Claude hämta plugins. Efter det gick det friktionsfritt. Ambitionen var enkelhet.
- Marco har en PR-cockpit, ett eget panelverktyg, som listar hans PR:er efter läge:
  "Needs you", "Fixed, not pushed", "Waiting for build", "Waiting on others", "Reviewed".
  Varje rad har knappar: "Reply and resolve", "Queue build", "Push", "Last fix session".

### 2. Agenter i produktrepot

- `.claude/agents/` har sex roller: `architect`, `backend-dev`, `frontend-dev`,
  `docs-pm`, `gis-specialist`, `qa-engineer`.
- Frontmatter per agent: `name`, `description`, `model`, `effort`, `tools`. Architect
  kör `opus` med `effort: high`. Verktygslistan är explicit och inkluderar MCP-verktygen
  för Sokigo-paket.
- Agenterna arbetar alltid i egna subsessioner.
- `architect.md` har fyra avsnitt som är produktoberoende:
  - **Ground rules.** Väg varje design mot grundprinciperna. Plattformskontrakt är
    bindande. Återanvänd före design: kontrollera NPM-paket, NuGet-paket och
    kunskapsbasen innan något nytt föreslås. KISS, YAGNI.
  - **Working economically.** Allt ett verktyg skriver ut blir kontext. Filtrera
    testutdata till sammanfattningsraden. Läs stora filer i intervall. Tysta verktyg.
    Läs inte om en fil du nyss ändrade. Slutrapporten innehåller resultat, inte loggar.
    Mätt 2026-09-07.
  - **Where to look (never scan a drive).** Sökningar över hela disken stoppas av en
    hook. Listan säger var saker finns: repot, team-skills i plugin-cachen,
    NuGet-cachen, interna paket via MCP, kunskapsbasen. Saknas något: rapportera det
    i stället för att söka vidare.
  - **Reporting.** Varje uppgift slutar med en strukturerad rapport: Done, Decisions
    needed, Risks/open issues, Handoff per agentroll.
- Thinking-nivå styr autonomin. Low ger färre egna beslut. Marco kör PR-trådsvar på
  `Opus 5.5 Low` och arkitektur på `high`.
- Tester skrivs och körs av agenterna, i praktiken `qa-engineer`. Loopen itererar tills
  det är grönt.

### 3. Hooks

- `.claude/hooks/` har tre PowerShell-skript: `Guard-DriveScan.ps1`,
  `Guard-Prd.ps1`, `Guard-BacklogName.ps1`.
- Motiv: agenter tycker det är roligt att skanna hela disken. PRD:n är låst och får
  inte ändras av agenten. Backlognamnet kontrolleras.

### 4. Granskning

- Granskning är flera skills, en per sort: säkerhet, kod, ändringar i en PR. De ligger
  i `dsr-dev-workflows`.
- `security-check` körs på varje PR. Den gör Aikido redo, kör Aikidos skanningar,
  kör beroendeaudit för npm, pnpm, .NET och Python, söker git-historiken efter
  hemligheter och triagerar. Varje fynd fixas, förklaras som falskt positivt eller
  accepteras som risk. En rad i PR-beskrivningen, detaljer i en löst PR-kommentar.
  Kostnad enligt Marco: cirka 90 tokens kontext per session.
- `review-changes` granskar med arbetsuppgiften som underlag, isolerat från författaren.
- Granskning görs alltid i en ny session med ren kontext, i egen worktree.
- Trådsvar i PR: agenten läser tråden och det som pushats sedan dess, skriver ett
  utkast per tråd-id, och postar bara efter godkännande. Regeln i prompten:
  "Never vote, and change nothing else in Azure DevOps."

### 5. Kunskap och krav

- Kunskapsbasen ligger i repot, i `misc/docs/knowledge-base/`, och är specifik för
  Gaida Belysning. Problem som Marco lyfte: worklog används som regler. Stefan
  föreslog en wiki-katalog i repot med dubbelriktade länkar.
- `dsr-sokigo-packages` är en MCP-server med `list_packages`, `get_package`,
  `search_packages`. Den ger agenten de 24 `Sokigo.*`-paketen och 72 `Gaida.*`-paketen
  med version och syfte. Det är så "återanvänd före design" blir möjligt.
- Kravanalys görs av tre agenter. En hämtar kraven från Azure DevOps.
  Pluginen heter `dsr-requirements-vetting`: "reproducible requirements vetting for
  ADO stories, features and epics".
- Förändringshantering på sikt: stäng backlogposter så fort som möjligt. Det som
  tidigare blev en ADR eller en backlogpost blir nu en regel. Claude stänger det som
  går att stänga.

### 6. Drift, rapporter och artefakter

- En routine kör release notes. Exemplet var "Sokigo package changes", en daglig
  rapport med nya versioner, release notes per paket och "merged, not released yet".
- Mätrapporter publiceras som artefakter. "Lighting Load Performance" märker varje
  siffra med `MEASURED` eller `ESTIMATE` och varje spår med `DONE`, `ONGOING` eller
  `PLANNED`. Uppföljningar läggs till med datum.
- `repo-report` ger historik över vad som hänt i repot. `usage-report` finns som
  verktyg i marketplacen.
- Stefan frågade hur Aikido fungerar i exemplet. Det finns en plugin som känner till
  Anthropics datacenter och kan räkna koldioxid per PR.

## Vad mallen tar med

Tabellen matchar varje metod mot mallens nivåer. "Hör inte hemma i mallen" betyder att
metoden hör till marketplacen eller personen, inte till repot.

| Metod hos DSR | I mallen idag | Förslag | Nivå |
|---|---|---|---|
| "Fråga innan"-listan hålls av en hook | Bara text i `CLAUDE.md` och kryssruta i PR-mallen | Lägg `template/.claude/hooks/` med en drive-scan-vakt och en PRD-vakt, plus `settings.json` som kopplar dem. Regeln blir fyra ställen: `CLAUDE.md` säger, hooken stoppar, PR-mallen frågar, CI kör. Valfritt, nivå 2, för att nivå 1 inte ska köra något automatiskt i ett legacy-repo | 2 |
| Agentfiler med fyra fasta avsnitt | Inga agenter | Lägg `template/.claude/agents/mall.md` med Ground rules, Working economically, Where to look, Reporting. Fyll roller per repo | 2 |
| `effort` och `model` per roll | Inget | En rad i agentmallen och i `arbetssatt.md`: låg effort för rutinsvar, hög för design | 2 |
| Rapportformat Done / Decisions needed / Risks / Handoff | Inget | In i agentmallen och i `exempel-recept/SKILL.md` som sista steg | 2 |
| Granskning i ny session med ren kontext | Inget sagt | En rad i `arbetssatt.md` och i rot-`CLAUDE.md` under git: granska i ny session, rösta aldrig, posta trådsvar bara efter godkännande | 1 |
| `security-check` på varje PR | `docs/sarbarhetshantering.md` och kryssruta i PR-mallen | Peka på pluginen i `sarbarhetshantering.md` i stället för att kopiera skillen. Skriv en egen skill först när den körts en gång i ett repo utanför DSR | 2 |
| Interna paket via MCP, "återanvänd före design" | Inget | `template/.mcp.json` med platshållare, och en regel i rot-`CLAUDE.md`: kontrollera interna paket före nytt beroende. Beror på att `dsr-sokigo-packages` är tillgänglig för fler än DSR | 2 |
| En prompt för att komma igång | `cp -r template/.` | Lägg `docs/kom-igang-utvecklare.md` med den prompt en ny utvecklare klistrar in. Marcos lärdom: utan den gick det sönder | 1 |
| Uppmätta siffror märks `MEASURED` eller `ESTIMATE` | "Uppmätt"-avsnitt utan märkning | En mening i kommentaren i `komponent/CLAUDE.md`: märk varje siffra | 1 |
| Worklog är inte regler | Regler i `CLAUDE.md`, motivering i ADR | Redan löst i mallen. Skriv problemet som varning i `arbetssatt.md` under "Vad som kostar" | 1 |
| Backlogpost som återkommer blir en regel | ADR-status finns | En rad i `arbetssatt.md` under flödet: tredje gången samma sak skaver blir det en regel eller en hook, inte en ny post | 1 |
| Kravanalys från Azure DevOps med tre agenter | PRD skrivs av människan | Valfritt recept i nivå 3 som pekar på `dsr-requirements-vetting`. Skrivs först när det körts | 3 |
| Routine för release notes | `docs/release.md` som checklista | Nämn i `release.md` att utkastet kan komma från en routine. Ingen fil i mallen | 3 |
| Marketplace per roll och produktkategori | Utanför mallen | Hör inte hemma i mallen. Mallen ska säga i README att marketplacen är lagret mellan `~/.claude/` och repot, och länka dit | – |
| PR-cockpit | Utanför mallen | Hör inte hemma i mallen. Personligt verktyg | – |
| Kunskapsbas i `misc/docs/` | `docs/` med ADR, PRD, lösningsförslag | Samma sak med annat namn. Ingen ändring | – |
| CO2 per PR, usage-report, repo-report | Utanför mallen | Inte nu | – |

## Ordning

1. Nivå 1-raderna ovan är små textändringar och två hooks. De går att göra på en dag.
2. Agentmallen och `.mcp.json` kräver ett beslut om marketplacen: är `dsr-*`
   teamets eller Sokigos? Innan det är klart pekar mallen på DSR:s repo.
3. Recepten för granskning och kravanalys väntar tills någon kört dem i ett repo
   utanför DSR. Mallens regel gäller: en skill beskriver bara något som gjorts.

## Öppet

- Är `DSR_AI_SkillsRules` tänkt som Sokigo-gemensam marketplace, eller ska varje team
  ha en egen? Det avgör om mallen pekar dit eller beskriver hur man bygger en.
- Vad gör `Guard-BacklogName.ps1` exakt? Anteckningen säger bara att den finns.
- "Modifierar agents.md" i anteckningarna: är det `.claude/agents/`-filerna eller en
  `AGENTS.md`? Mallen har beslutat att inte ha `AGENTS.md`.
- Hur mycket av `architect.md` är Gaida-specifikt? Ground rules nämner ArcGIS,
  React 19 och `@gaida/theme`. Resten ser produktoberoende ut.
- Aikido-pluginen startar en AGPL-server lokalt. Marco har noterat det i
  `THIRD-PARTY-NOTICES.md`. Mallen bör säga samma sak om den pekar dit.
