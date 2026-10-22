---
name: exempel-recept
description: <Vad receptet gör, i en mening>. Använd när <situationen>. Trigger på "<ord någon säger>", "<fler ord>", "<implementera X i Y>".
---

# <Rubrik för receptet>

> Status: skriven utifrån <uppgift>, som är gjord <N> gång(er) (<datum>). Öppna punkter
> längst ned. Underlag: `docs/friktionslogg.md`.

<!--
Se examples/polaris/.claude/skills/ny-endpoint/SKILL.md för en ifylld version.
Skriv bara steg som faktiskt har gjorts. Resten under FYLLS I.
-->

## Innan du börjar

Läs i den här ordningen:

1. `CLAUDE.md` i reporoten – reglerna. Utmana dem inte i kod.
2. `<komponent>/CLAUDE.md` – komponentens egna regler.
3. `docs/prd/<komponent>.md` – vad som ska göras och vilka gränser som gäller.
4. <Kontraktet. Vad som är kontrakt för produkttypen står i docs/anpassa-per-produkttyp.md>.

Fråga innan du fortsätter om uppgiften kräver något av det som rot-`CLAUDE.md`
listar under "Vad du inte ska göra utan att fråga".

## Steg

### 1. <Första steget, ofta kontraktet>

- <Vad>.

### 2. Test före implementation

- <Vilka tester, var de ligger, vad de minst ska täcka>.
- Kör testerna och se dem faila av rätt anledning innan du implementerar.

### 3. <Implementation>

- <Var koden ligger. Vad den får och inte får göra>.

### 4. Grönt

```bash
<testkommando>
<lintkommando>
```

### 5. Städa efter dig

- Nytt mönster infört? Uppdatera `<komponent>/CLAUDE.md`.
- Nytt tvärgående beslut? Föreslå en ADR i `docs/adr/`.
- Öppen fråga i PRD:n som blev besvarad? Uppdatera PRD:n.
- Friktion du stötte på? Skriv i `docs/friktionslogg.md`.

## Checklista

- [ ] <Kontraktet uppdaterat före koden>
- [ ] Tester skrivna före implementationen
- [ ] <Logiken på rätt plats>
- [ ] Test och lint gröna
- [ ] Komponentens `CLAUDE.md` uppdaterad vid behov

## Gör inte

<!-- De fel som faktiskt gjorts. Inte hypotetiska. -->

- <Fel som gjorts, med datum eller PR-nummer>.

## Mönster från <referensuppgift>

<!-- Kodexempel ur verklig kod, med fallgropar. -->

Referensimplementation: `<sökväg>`.

## Fortfarande öppet

- <Fråga som inte är avgjord>.

## FYLLS I när receptet körts igen

- <Vad som saknas>.
