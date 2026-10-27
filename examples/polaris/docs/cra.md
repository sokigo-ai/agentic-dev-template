# CRA: repots del

<!--
Utkast skrivet 2026-10-26 för mallen. Filen finns inte i Polaris-repot ännu. Polaris
ingår inte i omgång 1 av CRA-arbetet, så produktfamilj och länkar är FYLLS I.
-->

| | |
|---|---|
| Produktfamilj | FYLLS I: beslut om Polaris är en egen produkt eller en komponent i andra |
| Produktägare | FYLLS I |
| Kontaktpunkt för sårbarhetsrapporter | FYLLS I, se `docs/sarbarhetshantering.md` |
| Produktfamiljens tekniska dokumentation | FYLLS I: Aquil-mallen för bilaga VII |

## Det repot levererar

| Del | Var | Hur |
|---|---|---|
| Systemarkitektur | `ARCHITECTURE.md` | Agenten skriver utkast, en person granskar per release |
| Sårbarhetshantering, repots del | `docs/sarbarhetshantering.md` | Teamet skriver, granskas per release |
| SBOM och beroendeskanning | GitHub-releasen per tagg, en per tjänst | CRA-pipelinen på tagg, `syft` på imagen, CycloneDX |
| Testrapporter | GitHub-releasen per tagg | CRA-pipelinen på tagg, pytest JUnit |
| API-beskrivning | `services/<tjänst>/openapi.yaml` | Skrivs före koden (rot-`CLAUDE.md`) |
| Release notes med säkerhetsavsnitt | GitHub-releasen | Per release, se `docs/release.md` |

## Det som ligger utanför repot

| Del | Var |
|---|---|
| Riskbedömning | FYLLS I: Aquil-mall för produktriskbedömning |
| Produktbeskrivning, supportperiod, standarder | FYLLS I |
| Användarinformation enligt bilaga II | FYLLS I |
| EU-försäkran om överensstämmelse | FYLLS I |
| Organisationens sårbarhetshanteringsprocess | FYLLS I |
| Leverantörsregister | FYLLS I: Aquil |
| Kravlistan | FYLLS I: v1.7 |
