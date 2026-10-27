# CRA: repots del

<!--
CRA-dokumentationen görs per produktfamilj och ägs av produktägaren. Repot levererar
bitar och pekar på resten. Den nattliga repokontrollen ser att filen finns och att
produktfamiljen är ifylld. Beslut 2026-10-26.
Fyll i tabellerna. Stryk rader som inte gäller. Lämna inga <...> kvar.
-->

| | |
|---|---|
| Produktfamilj | <namn> |
| Produktägare | <namn> |
| Kontaktpunkt för sårbarhetsrapporter | <adress>, se `docs/sarbarhetshantering.md` |
| Produktfamiljens tekniska dokumentation | <länk till Aquil-mallen för bilaga VII, eller plattformen> |

## Det repot levererar

| Del | Var | Hur |
|---|---|---|
| Systemarkitektur | `ARCHITECTURE.md` | Agenten skriver utkast, en person granskar per release |
| Sårbarhetshantering, repots del | `docs/sarbarhetshantering.md` | Teamet skriver, granskas per release |
| SBOM och beroendeskanning | <Universal Package `cra-<komponent>` i Artifacts-feedet `cra`, eller GitHub-releasen>, en version per tagg | CRA-pipelinen på tagg, CycloneDX |
| Testrapporter | Samma paket eller release | CRA-pipelinen på tagg, JUnit |
| API-beskrivning | `<sökväg till kontraktet>` | Skrivs före koden |
| Release notes med säkerhetsavsnitt | <var> | Per release, se `docs/release.md` |

## Det som ligger utanför repot

| Del | Var |
|---|---|
| Riskbedömning | <länk, Aquil-mall för produktriskbedömning> |
| Produktbeskrivning, supportperiod, standarder | <länk till produktägarens mapp> |
| Användarinformation enligt bilaga II | <länk till kunddokumentationen> |
| EU-försäkran om överensstämmelse | <länk> |
| Organisationens sårbarhetshanteringsprocess | <länk> |
| Leverantörsregister | <länk, Aquil> |
| Kravlistan | <länk, version> |
