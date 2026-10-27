# Release: definition of done

<!--
Gå igenom listan före varje tagg. Den kontrollerar att filerna finns och är aktuella,
inte innehållet (beslut 2026-10-26). Kopiera listan till release-ärendet eller till
PR:en som taggar.
-->

## Före taggen

- [ ] `ARCHITECTURE.md` stämmer med koden. Ursprungsblocket har granskare och datum
- [ ] Nya eller ändrade gränssnitt sedan förra releasen är markerade i `ARCHITECTURE.md`
- [ ] `docs/sarbarhetshantering.md` är aktuell
- [ ] Inga öppna sårbarhetsvarningar över tröskeln i `docs/sarbarhetshantering.md`
- [ ] Release notes har ett säkerhetsavsnitt: åtgärdade sårbarheter med CVE-nummer, eller "inga"

## Efter taggen

- [ ] CRA-pipelinen har publicerat SBOM, skanning och testrapport dit `docs/cra.md` säger
- [ ] SBOM jämförd med förra releasen. Nya beroenden är motiverade
- [ ] Produktägaren har fått länken till taggen och paketet eller releasen för produktfamiljens tekniska dokumentation
