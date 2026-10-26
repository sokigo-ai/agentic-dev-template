## Vad

<!-- En eller två meningar. Vilken komponent, vilken funktion eller vilket dokument. -->

## Varför

<!-- Krav eller beslut som ändringen svarar på: PRD-punkt, ADR, öppen fråga i friktionsloggen. -->

## Kontrakt och beslut

- [ ] <Kontraktet, se docs/anpassa-per-produkttyp.md> ändrat före koden, eller inte berört
- [ ] Nytt tvärgående beslut har fått en ADR i `docs/adr/`, eller inget sådant beslut togs
- [ ] Inget av det som rot-`CLAUDE.md` listar under "fråga innan" – eller så är det överenskommet i förväg

## Verifiering

- [ ] `<testkommando>` grönt
- [ ] `<lintkommando>` och `<formatkommando>` gröna
<!-- Behåll raden nedan bara om komponenten har ett mätbart kvalitetsmått. -->
- [ ] Mätt om ändringen kan påverka <måttet> (siffror i komponentens `CLAUDE.md`)

## Dokumentation

- [ ] Komponentens `CLAUDE.md`, PRD eller README uppdaterad om beteendet ändrats
- [ ] Friktion antecknad i `docs/friktionslogg.md`

## Säkerhet

- [ ] Inga hemligheter, `.env` eller <lokal testdata> i diffen
- [ ] <Inget känsligt innehåll i loggar eller felmeddelanden>
- [ ] Nytt beroende är motiverat i PR:en och utan känd sårbarhet (`docs/sarbarhetshantering.md`), eller inget nytt beroende
