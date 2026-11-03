# Så fungerar arbetssättet

Dokumentet beskriver hur filerna i mallen hänger ihop och hur en uppgift flyter genom dem.
Läs `kartlaggning-polaris.md` för varje fil i detalj.

## Grundidén

Agenten är en ny kollega varje session. Den minns inget från förra gången. Allt den
behöver veta måste stå i repot, på rätt plats, i rätt mängd. Arbetssättet bygger på tre
regler:

1. **Regler står i `CLAUDE.md`. Motiveringar står i ADR:er.** En regel utan motivering
   ifrågasätts av agenten och av människor. En regel med ADR-nummer följs.
2. **Recept skrivs efter arbetet, inte före.** En skill får bara beskriva något som gjorts
   minst en gång. Det som inte är gjort står under "FYLLS I".
3. **Friktion loggas direkt.** Allt som var oklart skrivs ned med datum. Loggen är råvaran
   till nästa version av regler och recept.

## Flödet för en uppgift

```
människan beskriver uppgiften
        │
        ▼
CLAUDE.md på rot            laddas alltid: regler, struktur, "fråga innan"
        │
        ▼
.claude/skills/<recept>     laddas om beskrivningen matchar uppgiften
        │
        ├── läsordning: komponentens CLAUDE.md → PRD → ADR → kontrakt
        │
        ▼
arbetet                     kontrakt först, test sedan, kod sist
        │
        ├── nytt tvärgående beslut?  → ny ADR i samma branch
        ├── nytt mönster?            → komponentens CLAUDE.md
        ├── besvarad öppen fråga?    → stryk över i PRD:n, skriv svar och datum
        ├── något skavde?            → docs/friktionslogg.md
        └── tredje gången samma sak? → en regel i CLAUDE.md eller en hook, inte en ny post
        │
        ▼
PR med mall                 kryssrutorna speglar reglerna ovan
        │
        ▼
granskning                  i en ny session med ren kontext. Agenten röstar aldrig,
                            trådsvar postas bara efter godkännande
        │
        ▼
CI                          kör samma kontroller som CLAUDE.md kräver
        │
        ▼
efter merge                 uppdatera skillen om receptet kördes skarpt
```

## Vem skriver vad

| Fil | Skrivs av | När |
|---|---|---|
| Rot-`CLAUDE.md` | Människan | När en regel ska gälla alla. Sällan |
| Komponentens `CLAUDE.md` | Agenten och människan | Nytt mönster, ny mätning, ny begränsning |
| `SKILL.md` | Människan, med underlag från agenten | Efter varje skarp körning |
| ADR | Agenten föreslår, människan beslutar | När ett tvärgående beslut dyker upp |
| PRD | Människan | Före en ny komponent. Öppna frågor uppdateras löpande |
| Friktionslogg | Agenten och människan | Direkt när något skaver |
| PR-mall | Människan | När en regel i `CLAUDE.md` ändras |
| `ARCHITECTURE.md` | Agenten skriver utkast, människan granskar | Per release |
| `docs/cra.md` | Människan | En gång, och när produktfamilj eller länkar ändras |
| `docs/sarbarhetshantering.md` | Människan | När processen eller verktygen ändras |
| `docs/release.md` | Människan | Per release, som checklista |

## Flödet för en release

CRA-filerna följer releasen, inte PR:en.

```
docs/release.md             checklistan före taggen: arkitektur, sårbarhetsfil, release notes
        │
        ▼
tagg                        CRA-pipelinen, egen och bara på tagg: SBOM, skanning, testrapport
        │                   publiceras som paket i Artifacts-feedet eller på GitHub-releasen.
        │                   Repot är inte arkivet
        ▼
produktägaren               får länken till taggen och paketet eller releasen, samlar produktfamiljens dokumentation
        │
        ▼
nattlig repokontroll        ser att docs/cra.md och ARCHITECTURE.md finns och är ifyllda
```

Agenten skriver utkastet till `ARCHITECTURE.md` ur kod och konfiguration. En namngiven
person granskar och skriver sitt namn i ursprungsblocket. Utan granskning är filen ett
utkast, och det ska synas.

## Hur ett repo kommer igång

Stegen gäller ett nytt repo. Ett befintligt repo med legacy börjar med två filer, se
`anpassa-per-produkttyp.md`. Nivåerna i `README.md` säger vad som kan vänta.

1. Kopiera innehållet i `template/` till repots rot.
2. Fyll i rot-`CLAUDE.md`. Ersätt varje `<...>`. Stryk avsnitt som inte gäller.
   Skriv inte regler som du inte kan motivera. Skriv ADR 0001 för repostrukturen.
3. Skriv `docs/losningsforslag.md` eller peka på det dokument som redan finns.
4. Skriv en PRD för första komponenten.
5. Kopiera `template/komponent/CLAUDE.md` till komponentens mapp och fyll i.
6. Lägg första friktionsanteckningen efter första arbetspasset.
7. Skriv första skillen när samma uppgift gjorts en gång. Inte före.

## Vad som avgör om det fungerar

Polaris visar tre saker som gjorde skillnad.

**Avsnittet "Vad du inte ska göra utan att fråga".** Fyra punkter med en tydlig tröskel
stoppar de dyra felen: tunga beroenden, persistens, delad kod, ny orkestrator. Det är
det avsnitt som sparar mest tid per rad.

**Mätvärden i `CLAUDE.md`.** Agenten föreslår inte en motor som redan mätts och
förkastats, för att siffrorna står där. Utan siffrorna föreslår den samma sak igen.

**Kopplingen mellan regel, PR-mall och CI.** Samma kontroll på tre ställen. Agenten vet
vad som krävs, PR:en frågar om det, CI verifierar det.

## Vad som kostar

- Rot-`CLAUDE.md` läses varje session. Varje rad kostar kontext varje gång. Håll den kort.
- Komponentens `CLAUDE.md` växer med mätserier. Flytta dem till en egen fil vid behov.
- En skill som beskriver något som inte gjorts leder agenten fel. Därför regeln om "minst en gång".
- Friktionsloggen är värdelös om den inte läses. Bestäm vem som läser den och när.
- En worklog eller friktionslogg är inte regler. Agenten läser den som historik. Det som
  ska gälla flyttas till `CLAUDE.md` med motivering. DSR fick problem av motsatsen,
  se `kartlaggning-gaida.md`.
