# Arkitektur: <Produktnamn>

<!--
Nuläget, inte målbilden. Målbilden står i docs/losningsforslag.md. Filen är repots
bidrag till CRA:s tekniska dokumentation (bilaga VII p. 2a) och indata till
riskbedömningen. Agenten skriver utkastet ur kod och konfiguration. En namngiven person
granskar. Uppdateras vid varje release, se docs/release.md.
Strukturen följer ISO/IEC/IEEE 42010 i förenklad form: avgränsning, komponenter,
gränssnitt, dataflöden, externa beroenden, drift, beslut.
Skriv diagram som text (Mermaid) så att ändringen syns i PR:ens diff.
-->

| Ursprung | |
|---|---|
| Genererad ur commit | `<sha>` |
| Genererad | <datum>, av <Claude Code eller namn> |
| Granskad | <datum>, av <namn> |
| Gäller release | <version> |

## 1. Syfte och avgränsning

<Vad systemet gör och för vem. Vad som ligger utanför det här repot.>

## 2. Komponenter

| Komponent | Ansvar | Teknik | Mapp |
|---|---|---|---|
| <namn> | <en mening> | <språk, ramverk> | `<mapp>/` |

## 3. Gränssnitt

<!-- Alla gränssnitt som nås utifrån. Markera nya och ändrade sedan förra releasen. -->

| Gränssnitt | Typ | Autentisering | Kontrakt | Ändrat i denna release |
|---|---|---|---|---|
| <namn> | <HTTP-API, MCP, fil, kö> | <metod> | `<sökväg till kontraktet>` | <ja/nej> |

## 4. Dataflöden och förtroendegränser

<!-- Var data kommer in, var den lämnar systemet, var den lagras. Rita gränserna. -->

```mermaid
flowchart LR
  klient -->|<autentisering>| <komponent>
  <komponent> -->|<data>| <extern tjänst>
```

<Lista över förtroendegränser och vad som kontrolleras vid varje.>

## 5. Externa tjänster och tredjepartsprodukter

<!--
Allt systemet anropar i drift: moln, kartunderlag, autentisering, modellleverantörer.
Indata till leverantörsregistret (art. 13.5). Bibliotek står i SBOM, inte här.
-->

| Tjänst | Används till | Data som skickas | Leverantör | Var den behandlas |
|---|---|---|---|---|
| <namn> | <vad> | <vilken data> | <företag> | <region> |

## 6. Drift

<Var det körs, hur det deployas, hur det övervakas.> Se `docs/drift.md` om den finns.

## 7. Beslut som format arkitekturen

- ADR 0001: <en rad>.
