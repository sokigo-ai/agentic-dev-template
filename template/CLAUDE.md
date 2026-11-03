# <Produktnamn> – instruktioner för Claude Code

<!--
Filen läses vid varje session. Skriv bara det som alltid gäller. Varje regel ska peka
på en ADR, ett datum eller ett beslut. Stryk avsnitt som inte gäller. Håll filen under
100 rader. Se examples/polaris/CLAUDE.md för en ifylld version.
-->

Detta är repot för **<Produktnamn>**, <en mening om vad det är>.

Läs `docs/losningsforslag.md` för helhetsbilden och `docs/adr/` för beslut som redan är tagna.
`ARCHITECTURE.md` beskriver nuläget och uppdateras per release.
Utmana inte tagna beslut i kod – föreslå en ny ADR om något behöver ändras.

## Repostruktur

<!-- Ett repo med en app: slå ihop komponent/CLAUDE.md med den här filen. -->

```
docs/              lösningsförslag, ADR:er, PRD:er, friktionslogg, CRA-filer
<komponent>/       <vad som ligger här>, egen CLAUDE.md
<komponent>/       <vad som ligger här>
infra/             <lokal körning, deploy>
```

## Arkitekturregler

<!-- En regel per rad. Varje regel med ADR-nummer. -->

- <Regel> (ADR 0001).
- <Regel> (ADR 0002).

## Teknikval

<!-- Språk, ramverk, pakethanterare, testramverk, lint. Agenten väljer inte själv. -->

- <Språk och version>
- <Ramverk>
- <Pakethanterare>
- <Testramverk>. <Lint och format>
- Konfiguration via miljövariabler

## Konventioner

- <Språk i dokumentation och kommentarer>. Engelska i kod, identifierare och felkoder.
- Typannoteringar överallt. <Lintverktyg> för lint och format.
- <Var logiken ligger och var den inte ligger>.
- Skriv testet före implementationen när en ny <enhet> läggs till.
- Commits på engelska, imperativ form: `Add rotate endpoint`.
- En känd sårbarhet i ett beroende hanteras enligt `docs/sarbarhetshantering.md` före
  annat arbete i komponenten.

## Arbetsflöde i git

<!--
Avsnittet är en policy, inte en del av mekanismen. Byt ut mot teamets eget flöde.
Det som måste stå kvar: var agenten får committa, vad som aldrig committas, vad som
ska vara grönt före merge.
-->

Vi är flera som arbetar i repot. `main` ska alltid gå att bygga och deploya.

- **Arbeta alltid i en feature-branch.** Committa aldrig direkt på `main`.
  `git checkout main && git pull && git checkout -b feature/<namn>`.
- Branchnamn: `feature/<kort-namn>`, `fix/<kort-namn>`, `docs/<kort-namn>`.
  Gemener, bindestreck, engelska.
- En branch per uppgift.
- In i `main` via pull request. `<testkommando>` och `<lintkommando>` ska vara gröna
  innan PR:en öppnas. Ingen egen merge utan granskning.
- CI kör samma kontroller på varje PR. Röd CI = inte redo för granskning.
- Pusha branchen tidigt och ofta.
- Granska en PR i en ny session med ren kontext, aldrig i sessionen som skrev koden.
  Rösta aldrig i en PR. Posta trådsvar bara efter att en person godkänt utkastet.
- Committa aldrig `.env`, nycklar eller <lokal testdata>.
- Uppstår ett tvärgående beslut under arbetet: föreslå en ADR i samma branch.

## Vanliga kommandon

```bash
# kör lokalt
<kommando>

# testa
<kommando>

# lint och format
<kommando>
```

## Vad du inte ska göra utan att fråga

<!--
Det viktigaste avsnittet. Ledfrågan: vad är dyrt att ångra i just detta repo?
Tre till fem punkter. Ge varje punkt en tröskel så att agenten kan avgöra själv när
den ska fråga. Exempel per produkttyp står i docs/anpassa-per-produkttyp.md.
I ett befintligt repo med legacy är listan viktigare än allt annat i filen.
-->

- <Det som är dyrt att ångra> – <varför, och tröskeln>.
- <Punkt två>.
- <Punkt tre>.
