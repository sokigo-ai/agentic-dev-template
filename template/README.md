# <Produktnamn>

<En mening om vad repot är.> Se `ARCHITECTURE.md` för nuläget, `docs/losningsforslag.md`
för målbilden och `docs/prd/` för respektive komponent.

## Kom igång

```bash
<kommando för att köra lokalt>
```

## Struktur

| Mapp | Innehåll |
|---|---|
| `ARCHITECTURE.md` | nuläget, repots bidrag till CRA:s tekniska dokumentation |
| `docs/` | lösningsförslag, ADR:er, PRD:er, friktionslogg, CRA-filer (`cra.md`, `sarbarhetshantering.md`, `release.md`) |
| `<komponent>/` | <vad> |
| `.github/` | CI-workflow per komponent, CRA-workflow på tagg, PR-mall |
| `.azuredevops/`, `azure-pipelines*.yml` | Samma för Azure DevOps. Ta bort den variant som inte används |

Repot utvecklas med Claude Code – se `CLAUDE.md` på rot och i varje komponent.
