# <Komponentnamn> – instruktioner för Claude Code

<!--
Flytta filen till komponentens mapp. Claude Code läser den när agenten arbetar där.
Se examples/polaris/services/extraction/CLAUDE.md för en ifylld version på 132 rader.
-->

Läs först `../CLAUDE.md` (repots regler) och `../docs/prd/<komponent>.md` (krav).
<Kontraktet är `<fil>` i denna mapp – ändra det före koden. Vad som är kontrakt för
den här produkttypen står i docs/anpassa-per-produkttyp.md.>

## Vad komponenten gör

<Tre till fem meningar. Vad den tar in, vad den ger ut, vad den inte gör.>

## Struktur

<!-- Ett filträd med en kommentar per fil. Markera vad som är klart och vad som är referens. -->

```
<källmapp>/
  <startfil>     <vad>
  <konfig>       <vad>
  <lager>/       <vad> – <fil> är klar och referens för <mönster>
  <lager>/       <vad>
<testmapp>/
  <testfil>      <vad>
```

## Regler för den här komponenten

<!-- Fetstilad regel, sedan motivering med mätvärde, datum eller ADR. -->

- **<Regel>.** <Varför. Mätvärde eller ADR.>
- **<Regel>.** <Varför.>

## Arbetssätt vid <återkommande uppgift>

Följ skillen `.claude/skills/<namn>`. Avvikelser för just den här komponenten:

- <Avvikelse, eller stryk avsnittet>.

## Kända begränsningar

- <Vad som är avgjort för v1 och varför. Datum.>

## Kommandon

```bash
# kör
<kommando>
# testa
<kommando>
# <mätning, om komponenten mäts mot något>
<kommando>
```

## Beroenden och varför

| Beroende | Varför |
|---|---|
| <paket> | <motivering> |

## Uppmätt

<!--
Valfritt. Behåll bara om komponenten har ett mätbart kvalitetsmått (träffsäkerhet,
svarstid, körtid, bundle-storlek). Annars stryk avsnittet och motsvarande rad i PR-mallen.
Ett avsnitt per mätning: datum, vad som mättes, siffror, slutsats. Märk varje siffra
som uppmätt eller uppskattad. En uppskattning utan märkning läses som ett mätvärde.
Flytta till en egen fil när avsnitten passerar ungefär 300 rader.
-->

### <Vad> (<ÅÅÅÅ-MM-DD>)

<Siffror i en tabell. En mening om slutsatsen.>
