## Vad

<!-- En eller två meningar. Vilken tjänst, vilken endpoint eller vilket dokument. -->

## Varför

<!-- Krav eller beslut som ändringen svarar på: PRD-punkt, ADR, öppen fråga i friktionsloggen. -->

## Kontrakt och beslut

- [ ] `openapi.yaml` ändrad före koden, eller inte berörd
- [ ] Nytt tvärgående beslut har fått en ADR i `docs/adr/`, eller inget sådant beslut togs
- [ ] Inget nytt tungt beroende, ingen persistens, ingen `shared/` – eller så är det överenskommet i förväg

## Verifiering

- [ ] `uv run pytest` grönt
- [ ] `uv run ruff check .` och `uv run ruff format --check .` gröna
- [ ] Mätt mot korpusen om ändringen kan påverka träffsäkerhet eller svarstid (siffror i tjänstens `CLAUDE.md`)

## Dokumentation

- [ ] Tjänstens `CLAUDE.md`, PRD eller README uppdaterad om beteendet ändrats
- [ ] Friktion antecknad i `docs/friktionslogg.md`

## Säkerhet

- [ ] Inga hemligheter, `.env` eller filer ur `tests/corpus/` i diffen
- [ ] Inget dokumentinnehåll eller extraherad text i loggar eller felmeddelanden
