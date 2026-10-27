# Anpassa mallen per produkttyp

Mallen är hämtad från ett API-monorepo med mätbar kvalitet. Två saker i den är därför
formade efter den produkten och måste bytas ut per produkttyp: **kontraktet** (det som
skrivs före koden) och **"fråga innan"-listan** (det som är dyrt att ångra). Sidan ger
motsvarigheten för varje typ. Övriga filer är lika för alla.

## Först: nytt repo eller befintligt

**Nytt repo.** Följ "Kom igång" i `README.md`. Skriv ADR 0001 för repostrukturen.

**Befintligt repo med legacy.** Börja med två filer: rot-`CLAUDE.md` och
`docs/friktionslogg.md`. Inget annat första månaden.

- Rot-`CLAUDE.md` beskriver hur det *är*, inte hur det borde vara. Struktur, kommandon,
  var logiken ligger, vad som är skört. "Fråga innan"-listan är viktigare här än i ett
  nytt repo, för att agenten inte känner till de hundra beslut ingen minns.
- ADR 0001 heter "Så här är repot, och vad vi inte ändrar". Den listar de beslut som
  gäller utan att motivera dem i efterhand. Nya beslut får nya ADR:er från 0002.
- Skriv inga skillar förrän samma uppgift gjorts en gång *med agenten* i det här repot.
- Komponent-`CLAUDE.md` läggs bara i de mappar där arbetet faktiskt sker.
- PRD skrivs för det nya som byggs, inte för det som finns.

## API och backend

Närmast Polaris. Mallen fungerar som den är.

| Del | Motsvarighet |
|---|---|
| Kontrakt | `openapi.yaml`, GraphQL-schema, gRPC-proto eller publika DTO:er. Ändras före koden |
| Fråga innan | Nytt tungt beroende, ny databas eller tabell, ändring i publikt API, delad kod mellan tjänster |
| Uppmätt | Svarstid och genomströmning om det finns krav. Annars stryk avsnittet |

## Frontend och webbapp

| Del | Motsvarighet |
|---|---|
| Kontrakt | Komponentens props och events, eller Storybook-story, skrivet före komponenten. För sidor: API-anropen som sidan gör, listade före koden |
| Fråga innan | Nytt UI-bibliotek eller designsystem, global state, ändring i delade designtokens, ny byggkedja, borttagning av stöd för en webbläsare |
| Uppmätt | Bundle-storlek och Lighthouse om det finns krav. Annars stryk |
| Test före kod | Komponenttest eller e2e-test. Mallens "se testet faila av rätt anledning" gäller |

## Bibliotek och paket

| Del | Motsvarighet |
|---|---|
| Kontrakt | Den publika ytan: exporterade typer och funktioner, plus `CHANGELOG.md`. Ändras före koden. Brytande ändring kräver major och ADR |
| Fråga innan | Ny publik funktion, borttagning eller omdöpning av publik funktion, nytt körtidsberoende, ändrad minsta språkversion |
| Uppmätt | Stryk, om inte prestanda är produkten |
| PRD | Kort. Ofta räcker "Syfte", "Omfattning", "Utanför omfattning" och "Klart när" |

## Desktop, mobil och CLI

| Del | Motsvarighet |
|---|---|
| Kontrakt | CLI: `--help`-texten och exit-koderna. Desktop och mobil: skärmflödet eller en skiss, plus lagringsformatet om appen sparar filer |
| Fråga innan | Ändring i sparat filformat eller databas-schema (migrering), ny behörighet, nytt beroende som ändrar installationsstorlek, ändring i startsekvensen |
| Uppmätt | Starttid och minne om det finns krav. Annars stryk |

## Data och pipelines

| Del | Motsvarighet |
|---|---|
| Kontrakt | Schemat in och ut, skrivet före transformationen |
| Fråga innan | Ändring i ett schema som andra läser, ny datakälla, körning mot produktionsdata, ändring i schemaläggning |
| Uppmätt | Körtid och datavolym. Behåll avsnittet, det är ofta hela poängen |
| Test före kod | Test mot ett litet syntetiskt dataset. Riktig data checkas aldrig in, som Polaris korpus |

## SBOM och skanning per stack

CRA-pipelinen (`azure-pipelines-cra.yml` eller `.github/workflows/cra.yml`) är en egen
pipeline som bara körs på tagg. CI på PR och main är orörd. Stegen har platshållare.
Byt mot stackens verktyg. Alla skriver CycloneDX.

| Stack | SBOM | Skanning |
|---|---|---|
| Python | `cyclonedx-py environment` eller `cyclonedx-py requirements` | `osv-scanner` eller `grype` på SBOM-filen |
| .NET | `dotnet CycloneDX <sln>` | `dotnet list package --vulnerable` eller `grype` |
| Node | `cyclonedx-npm` | `npm audit` eller `osv-scanner` |
| Containerimage | `syft <image> -o cyclonedx-json` | `grype <image>` eller `trivy image` |

Ett repo som bygger en image: ta imagen, inte källkoden. Det är den som levereras.
Testrapporten är pipelinens eget testresultat i JUnit-format.

Aikido är standard för sårbarhetsskanning hos Sokigo. Är repot kopplat dit, stryk
skanningssteget i CRA-pipelinen. Dependabot är valfritt och öppnar PR:er med bumpen. Den
passar repon utanför Aikido, eller repon där rapporterna inte leder till bumpar.

Lärdomar från testet på Polaris i Azure DevOps 2026-10-27:

- Ett monorepo bygger imagen från rot: `docker build -f <komponent>/Dockerfile .`,
  inte från komponentens mapp. Dockerfilen kopierar med sökvägar från rot.
- Installationsskripten för syft och grype behöver `sudo` på de hostade agenterna.
- Syft lade 3290 filposter bredvid 187 bibliotek i SBOM:en. Det är brus för CRA-syftet.
  Inställningen för att utelämna dem är inte testad.
- Projektets retention gallrade taggbygget efter tre körningar. "Retain" per körning är
  manuellt. Därför publiceras filerna som Universal Package till ett Artifacts-feed i
  stället för som pipeline-artefakt. Feeds gallras inte. Feedet skapas en gång per
  projekt, och Build Service måste läggas till som Contributor på feedet. Det sker inte
  per automatik när feedet skapas via API, testat 2026-10-27. Felet lyder "lacks
  permission to complete this action. You need to have 'Reader'".
- Paketversionen måste vara semver. Taggen `documents-v0.0.3-test` klipps till
  `0.0.3-test` i ett steg före publiceringen. Prefixet är komponentens namn plus `-v`.
- CRA-stegen låg först som en stage i CI-pipelinen. De flyttades 2026-10-27 till en
  egen pipeline som bara körs på tagg, för att CRA-underlaget bara är intressant vid
  release. Den registreras en gång per repo under Pipelines, New pipeline, Existing
  Azure Pipelines YAML file, med `azure-pipelines-cra.yml` som sökväg. Verifierat
  2026-10-27 med taggen `documents-v0.0.5-test`. CI-pipelinen körde inte på taggen.
- Triggern i CRA-pipelinen ska bara ha `tags`. Med `branches: exclude: ["*"]` bredvid
  startade ingen körning på taggen `documents-v0.0.4-test`, utan felmeddelande.
- En manuell Run på en branch i CRA-pipelinen faller på publiceringen, för branchnamnet
  är ingen semver-version. Det är väntat. Kör den bara via tagg.
- Samma version kan inte publiceras två gånger. En omkörning av taggkörningen faller på
  publiceringen. Tagga om med ny version i stället.

## Azure DevOps i stället för GitHub

Majoriteten av Sokigos produkter ligger i Azure DevOps. Mallen har båda varianterna.
Ta bort den som inte används.

| GitHub | Azure DevOps | Skillnad |
|---|---|---|
| `.github/pull_request_template.md` | `.azuredevops/pull_request_template.md` | Samma innehåll. Azure Repos läser filen automatiskt som standardmall |
| `.github/CODEOWNERS` | Ingen fil | Azure Repos har inget CODEOWNERS. Sätt en branch policy på `main` med "Automatically include reviewers" och sökvägsfilter för `CLAUDE.md`, `.claude/`, `docs/adr/` |
| `.github/workflows/komponent.yml` | `azure-pipelines.yml` | Samma steg. Path-filter på `trigger` och `pr`. En pipeline per komponent i ett monorepo, eller en pipeline med stages |
| `.github/dependabot.yml` | `.azuredevops/dependabot.yml` och `azure-pipelines-dependabot.yml` | Valfritt, Aikido är standard. Samma filformat. GitHub kör Dependabot själv. Azure DevOps kör den som schemalagd pipeline med Dependabot-tillägget från marknadsplatsen. Azure-varianten är inte testad |
| `.github/workflows/cra.yml`, GitHub-release vid tagg | `azure-pipelines-cra.yml`, Universal Package till Artifacts-feed vid tagg | Egen pipeline, körs bara på tagg. SBOM och testrapport. Båda överlever körningen. Feedet skapas en gång per projekt. Azure: registrera pipelinen en gång med filen som sökväg. GitHub-varianten är inte testad |
| "In i `main` via pull request" | Samma | Branch policy på `main` som kräver PR, godkännande och grön pipeline. Det ersätter CODEOWNERS och "ingen egen merge" |

## Ett repo med en app

Mallen antar flera komponenter med var sin `CLAUDE.md`. Ett repo med en app slår ihop
`template/komponent/CLAUDE.md` med rot-`CLAUDE.md`. Avsnitten "Struktur", "Regler",
"Kända begränsningar" och "Beroenden och varför" flyttar in i rotfilen. Path-filter i
pipelinen tas bort.

## Git-flödet

Avsnittet "Arbetsflöde i git" i rot-`CLAUDE.md` beskriver feature-branch med obligatorisk
granskning. Det är en policy, inte en del av mekanismen. Ett team med trunk-based
utveckling byter ut avsnittet mot sitt eget. Det som måste stå kvar är var agenten får
committa, vad som aldrig committas och vad som ska vara grönt före merge.
