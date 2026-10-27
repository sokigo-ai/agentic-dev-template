# Sårbarhetshantering: repots del

<!--
Organisationens process står på <länk>. Den här filen säger hur processen tillämpas i
det här repot, så att agenten och teamet arbetar efter den (CRA bilaga I del II).
Uppdateras när processen eller verktygen ändras. Granskas per release.
-->

## Hur sårbarheter kommer in

- Aikido skannar repot och rapporterar sårbarheter i beroenden. <Roll> läser rapporten
  <hur ofta> och bumpar. <!-- Standard hos Sokigo. Kontrollera att repot är kopplat. -->
- Beroendeskanning i CRA-pipelinen på tagg: `<skanningskommando>`. <!-- Stryk om Aikido täcker repot. -->
- <!-- Valfritt, för repon utanför Aikido eller när ingen bumpar: --> Dependabot öppnar
  PR:er varje vecka, se `.github/dependabot.yml` eller `.azuredevops/dependabot.yml`.
- Rapporter utifrån kommer till <adress>. <Roll> läser dem <hur ofta>.
- <Roll> bevakar säkerhetsmeddelanden från tjänsterna i `ARCHITECTURE.md` avsnitt 5.

## Vad som händer med en träff

| Allvarlighetsgrad | Åtgärd inom | Beslutar |
|---|---|---|
| Kritisk, eller aktivt utnyttjad | <tid>. Aktivt utnyttjad sårbarhet rapporteras enligt art. 14 via <roll>, tidig varning inom 24 timmar från kännedom | <roll> |
| Hög | <tid> | <roll> |
| Medel och låg | Nästa planerade release | <roll> |

## Kvittens av "påverkar inte oss"

<Roll> avgör att en flaggad sårbarhet inte är exploaterbar i produkten. Beslutet skrivs i
<PR:en eller ärendet> med motivering och datum. Agenten kvitterar aldrig själv.

## Regler för agenten

- En öppen varning över <tröskel> i komponenten hanteras före annat arbete, eller lyfts
  till <roll> med en rad i `docs/friktionslogg.md`.
- Ett beroende byts inte över major utan att fråga.
- En säkerhetsfix får en `fix/`-branch och nämns i release notes med CVE-nummer.
