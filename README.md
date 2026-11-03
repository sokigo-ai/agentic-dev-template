# Mall för agentisk utveckling med Claude Code

Mallen samlar de filer som gör att Claude Code arbetar förutsägbart i ett repo:
regler, recept, beslut, krav, återkoppling och granskning. Strukturen är hämtad från
Polaris, Sokigos AI-plattform, där den har använts dagligen sedan september 2026.

## Innehåll

| Mapp | Vad |
|---|---|
| `template/` | Det du kopierar till ett nytt repo. Platshållare i `<...>`. Stackneutralt |
| `examples/polaris/` | Ifyllda filer från Polaris, oförändrade. Visar hur en färdig fil ser ut |
| `docs/kartlaggning-polaris.md` | Varje fil i Polaris som styr AI-stödet: syfte, läsare, när den ändras |
| `docs/arbetssatt.md` | Hur filerna hänger ihop och hur en uppgift flyter genom dem |
| `docs/anpassa-per-produkttyp.md` | Kontrakt och "fråga innan" per produkttyp, legacy-repon, Azure DevOps |
| `docs/kartlaggning-gaida.md` | Hur DSR arbetar i Gaida Belysning, och vad av det mallen tar med |
| `docs/kom-igang-utvecklare.md` | Prompten en utvecklare klistrar in för att låta agenten införa mallen |

## Tre nivåer

Börja med nivå 1. Gå vidare när nivån används varje vecka.

| Nivå | Filer | Ger |
|---|---|---|
| 1 | `CLAUDE.md` på rot, `docs/friktionslogg.md`, PR-mall, `docs/cra.md`, `docs/sarbarhetshantering.md`, `ARCHITECTURE.md` | Agenten vet reglerna. Teamet ser vad som skaver. Repot säger vilken produktfamilj det tillhör |
| 2 | `docs/adr/`, komponent-`CLAUDE.md`, `docs/release.md`, CRA-pipeline med SBOM och testrapport vid tagg. Valfritt: `.claude/hooks/` | Beslut blir bindande. Samma kontroll i regel, PR och CI. CRA-underlaget kommer ur bygget |
| 3 | `.claude/skills/`, `docs/prd/`, `docs/losningsforslag.md` | Återkommande uppgifter får recept. Krav läses före bygge |

Ett befintligt repo med legacy stannar på nivå 1 första månaden.

## Kom igång

```bash
cp -r template/. <ditt-repo>/
```

Eller klistra in prompten i `docs/kom-igang-utvecklare.md` i Claude Code i ditt repo.

1. Ta bort den granskningsvariant som inte används: `.github/` för GitHub, eller
   `.azuredevops/` och `azure-pipelines*.yml` för Azure DevOps.
2. Läs `docs/anpassa-per-produkttyp.md` och välj produkttyp.
3. Fyll i `CLAUDE.md` på rot. Stryk det som inte gäller. Skriv inga regler du inte kan motivera.
4. Skriv första raden i `docs/friktionslogg.md` efter första arbetspasset med agenten.
5. Fortsätt med nivå 2 och 3 i den takt teamet använder dem.

Skriv första skillen i `.claude/skills/` när samma uppgift har gjorts en gång. Inte före.

## Fyra regler som bär arbetssättet

- **Regler i `CLAUDE.md`, motiveringar i ADR:er.** Varje regel pekar på ett nummer.
- **Skillar skrivs efter arbetet.** Det som inte gjorts står under "FYLLS I".
- **Friktion loggas med datum.** Loggen är råvaran till nästa version av regler och recept.
- **Samma kontroll på tre ställen.** `CLAUDE.md` säger det, PR-mallen frågar om det, CI kör det.

## CRA

CRA-dokumentationen görs per produktfamilj och ägs av produktägaren. Repot levererar
det repot vet och pekar på resten (beslut 2026-10-26).

| Fil | Vad | Vem |
|---|---|---|
| `docs/cra.md` | Produktfamilj, kontaktpunkt, länkar till det som ligger utanför repot | Människan, en gång |
| `ARCHITECTURE.md` | Nuläget: komponenter, gränssnitt, dataflöden, externa tjänster | Agenten skriver utkast, en person granskar per release |
| `docs/sarbarhetshantering.md` | Hur sårbarheter hanteras i det här repot | Teamet |
| `docs/release.md` | Definition of done för en release. Kontrollerar att filerna är aktuella | Människan, per release |
| `azure-pipelines-cra.yml` eller `.github/workflows/cra.yml` | SBOM, beroendeskanning och testrapport. Egen pipeline, körs bara på tagg | CI |
| `dependabot.yml` med Azure-varianten | Valfritt. Aikido är standard, se `docs/anpassa-per-produkttyp.md` | Teamet |

Riskbedömning, supportperiod, standarder, användarinformation och EU-försäkran ligger
utanför repot. `docs/cra.md` pekar dit. Den nattliga repokontrollen ser att filerna finns,
inte vad de innehåller.

## Underhåll

Mallen kräver ingen central roll. Varje team avgör själv vem som läser friktionsloggen
och uppdaterar `CLAUDE.md` och skillarna. Utan att någon gör det blir friktionsloggen
oläst inom en månad, och då ger nivå 2 och 3 inget. Skriv in vem och hur ofta i
rot-`CLAUDE.md` eller i teamets arbetsbeskrivning.

## Vad som är valfritt

Inget av det här krävs för nivå 1. Ta bort mappen eller filen om den inte används.

- `.claude/hooks/` med `settings.json`. Stoppar verktygsanrop innan de körs, till
  exempel sökningar över hela disken. PowerShell, fungerar bara på Windows.
- Agentfiler i `.claude/agents/`, MCP-servrar i `.mcp.json` och en marketplace med
  plugins per roll. DSR arbetar så, se `docs/kartlaggning-gaida.md`. Mallen har inga
  sådana filer ännu, för att ingen kört dem utanför DSR.
- Dependabot. Aikido är standard.

## Vad som inte ingår

- AI-granskning i CI (Sentinel). Polaris kör det, mallen tar inte med det (beslut 2026-10-22).
- Stöd för andra verktyg än Claude Code. Ingen `AGENTS.md`.
- Det personliga lagret i `~/.claude/`. Det följer personen, inte repot.
