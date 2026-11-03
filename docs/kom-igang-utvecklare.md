# Kom igång som utvecklare

Alternativ till `cp -r template/.`. Öppna Claude Code i ditt repo och klistra in
prompten. Agenten kopierar mallen, fyller i det den kan läsa ur koden och frågar om
resten. Lärdom från DSR: en ny utvecklare fick inget att fungera förrän någon gav en
färdig prompt, se `kartlaggning-gaida.md`.

Byt ut `<sökväg till mallen>` och `<produkttyp>` före inklistring. Produkttyperna står i
`anpassa-per-produkttyp.md`.

```text
Inför mallen från <sökväg till mallen>/template i det här repot. Produkttypen är
<produkttyp>. Gör så här:

1. Kopiera innehållet i template/ till repots rot. Skriv inte över filer som redan
   finns. Lista dem i stället och fråga mig per fil.
2. Ta bort den granskningsvariant som inte används: .github/ för GitHub, eller
   .azuredevops/ och azure-pipelines*.yml för Azure DevOps. Läs av git remote.
3. Fyll i CLAUDE.md på rot ur det som finns i repot: repostruktur, teknikval,
   kommandon för kör, test och lint. Skriv inga arkitekturregler du inte kan peka på
   en ADR eller ett beslut för. Lämna dem som platshållare.
4. Skriv "Vad du inte ska göra utan att fråga" med exemplen för produkttypen i
   docs/anpassa-per-produkttyp.md som utgångspunkt. Fråga mig vad som är dyrt att ångra
   i just det här repot innan du skriver.
5. Är repot befintligt med legacy: stanna där. Ta bort .claude/skills/, docs/prd/ och
   docs/losningsforslag.md. Skriv ADR 0001 "Så här är repot, och vad vi inte ändrar".
6. Är repot nytt: skriv ADR 0001 för repostrukturen.
7. Ta bort .claude/hooks/ och .claude/settings.json om vi inte kör på Windows, eller
   om jag säger att vi inte vill ha hooks.
8. Visa mig diffen innan du committar något.
```

Efter första arbetspasset med agenten: skriv första raden i `docs/friktionslogg.md`.
