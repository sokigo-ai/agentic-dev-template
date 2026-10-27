# CRA-stöd i mallen, lägesnotering 2026-10-27

Uppdraget från mötet 2026-10-26: mallen ska ge varje repo ett sätt att leverera sin del
av CRA-dokumentationen. Repot levererar det repot vet. Resten ligger hos produktägaren.

## Vad ett repo får

| Del | Fil | Vem |
|---|---|---|
| Systemarkitektur, nuläge | `ARCHITECTURE.md` | Agenten skriver utkast ur koden, en person granskar per release |
| Pekare till produktfamiljens dokumentation | `docs/cra.md` | Människan, en gång |
| Sårbarhetshantering, repots del | `docs/sarbarhetshantering.md` | Teamet |
| Checklista för release | `docs/release.md` | Människan, per release |
| SBOM, beroendeskanning, testrapport | CRA-pipeline vid tagg | CI |

Riskbedömning, supportperiod, standarder, användarinformation och EU-försäkran ligger
utanför repot. `docs/cra.md` pekar dit, till Aquil eller produktägarens mapp.

## Hur det fungerar

1. Teamet går igenom `docs/release.md` och taggar releasen, till exempel `v1.2.0`.
2. Taggen startar CRA-pipelinen. Den bygger, tar fram SBOM i CycloneDX, skannar
   beroendena och kör testerna med rapport.
3. Azure DevOps sparar de tre filerna som ett paket i ett Artifacts-feed. Feedet gallras
   inte, så paketet finns kvar i tio år enligt artikel 13.13. GitHub lägger filerna på
   releasen.
4. Produktägaren får länken till taggen och paketet.

CI på pull request och main är opåverkad. CRA-pipelinen körs bara vid release.

## Vad som är AI och vad som är vanlig CI/CD

AI gör en sak: agenten skriver arkitekturutkastet ur koden, med receptet
`arkitektur-utkast`. Agenten följer också regler om beroenden och sårbarheter i
`CLAUDE.md`. Allt annat är vanliga skript och mallfiler.

## Testat

Hela flödet är kört på en kopia av Polaris i Azure DevOps 2026-10-27. Taggen
`documents-v0.0.5-test` gav paketet `cra-documents` i feedet `cra`. Skanningen hittade
27 höga och kritiska sårbarheter i Pillow, som nu uppgraderas i Polaris.

Fällorna från testet står i `docs/anpassa-per-produkttyp.md`. GitHub-varianten är
skriven men inte körd.

## Tre verktyg för sårbarheter

| Verktyg | Gör | Körs |
|---|---|---|
| Grype i CRA-pipelinen | Skannar det som levereras, en gång per release. Resultatet arkiveras | Vid tagg |
| Aikido | Skannar repot löpande och rapporterar. Sokigos standard | Hela tiden |
| Dependabot | Öppnar PR:er med uppgraderingar. Valfritt | Varje vecka |

Grype hittar, Aikido bevakar, Dependabot fixar. Pillow-fyndet kom från grype.

## Öppet

- Polaris är inte kopplat till Aikido.
- Nästa test bör göras på ett Nova-repo i .NET som redan är kopplat till Aikido.
- Riskbedömningens metod och den nattliga repokontrollen ligger utanför mallen.
