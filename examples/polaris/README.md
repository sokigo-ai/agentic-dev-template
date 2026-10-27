# Exempel från Polaris

Filerna här är kopierade oförändrade från `sokigo-ai/ai-platform` 2026-10-22. De visar
hur en ifylld version av varje mallfil ser ut efter en månads daglig användning.
Sökvägarna speglar Polaris-repot.

| Fil här | Motsvarar i mallen | Kommentar |
|---|---|---|
| `CLAUDE.md` | `template/CLAUDE.md` | Rotregler, 92 rader, varje regel med ADR-nummer |
| `services/extraction/CLAUDE.md` | `template/komponent/CLAUDE.md` | Komponentregler, 132 rader. Dokumenttjänstens är 876 rader på grund av mätserier |
| `.claude/skills/README.md` | `template/.claude/skills/README.md` | Underhållsregeln "minst en gång" |
| `.claude/skills/ny-endpoint/SKILL.md` | `template/.claude/skills/exempel-recept/SKILL.md` | Skill efter en skarp körning, med mönster och fallgropar |
| `docs/adr/README.md`, `docs/adr/0022-*.md` | `template/docs/adr/` | Index med relationer, och en ADR med förkastade alternativ |
| `docs/prd/gateway.md` | `template/docs/prd/mall.md` | PRD med "klart när" och öppna frågor som logg |
| `docs/friktionslogg-utdrag.md` | `template/docs/friktionslogg.md` | De första 100 raderna av 870 |
| `.github/pull_request_template.md` | `template/.github/pull_request_template.md` | Sex block, varje kryssruta speglar en regel |
| `.github/workflows/documents.yml` | `template/.github/workflows/komponent.yml` | uv, ruff, pytest, kontraktsdiff, docker build och push |
| `.github/CODEOWNERS` | `template/.github/CODEOWNERS` | Polaris skyddar bara granskningsfilerna |
| `.github/dependabot.yml` | `template/.github/dependabot.yml` | Kommentaren i filen visar hur avgränsningar motiveras |
| `root-README.md` | `template/README.md` | Polaris rot-README. Kom igång för människor |

Fyra filer är undantag från "kopierade oförändrade". De skrevs 2026-10-26 och 2026-10-27 för mallen,
ur `CLAUDE.md` och `dependabot.yml` ovan, och finns inte i Polaris-repot ännu. Rader
med FYLLS I kräver läsning av Polaris-koden eller ett beslut.

| Fil här | Motsvarar i mallen | Kommentar |
|---|---|---|
| `ARCHITECTURE.md` | `template/ARCHITECTURE.md` | Utkast skrivet ur koden 2026-10-27 med skillen `arkitektur-utkast`. Ursprungsblocket säger "Granskad: nej" |
| `docs/cra.md` | `template/docs/cra.md` | Polaris ingår inte i omgång 1 av CRA, så produktfamiljen är öppen |
| `docs/sarbarhetshantering.md` | `template/docs/sarbarhetshantering.md` | Avgränsningarna från `dependabot.yml` som regler för agenten |
| `azure-pipelines-cra.yml` | `template/azure-pipelines-cra.yml` | Ifylld och körd på Polaris-kopian i Azure DevOps 2026-10-27, taggen `documents-v0.0.5-test`. Kopian är raderad |

Filerna innehåller interna namn på servrar, kunder och ärenden. De är exempel, inte
dokumentation av Polaris. Sanningen finns i Polaris-repot.
