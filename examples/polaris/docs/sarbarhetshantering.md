# Sårbarhetshantering: repots del

<!--
Utkast skrivet 2026-10-26 för mallen, ur examples/polaris/.github/dependabot.yml och
rot-CLAUDE.md. Filen finns inte i Polaris-repot ännu. Roller och tider är FYLLS I.
-->

## Hur sårbarheter kommer in

- Dependabot öppnar PR:er varje måndag för images, compose och actions
  (`.github/dependabot.yml`). Varje PR bygger imagen i CI.
- Beroendeskanning i CI på varje PR: FYLLS I, `grype` på den byggda imagen föreslås.
- Rapporter utifrån kommer till FYLLS I. FYLLS I läser dem varje arbetsdag.
- FYLLS I bevakar säkerhetsmeddelanden från LiteLLM och modellleverantörerna
  (`ARCHITECTURE.md` avsnitt 5).

## Vad som händer med en träff

| Allvarlighetsgrad | Åtgärd inom | Beslutar |
|---|---|---|
| Kritisk, eller aktivt utnyttjad | FYLLS I. Aktivt utnyttjad sårbarhet rapporteras enligt art. 14 via FYLLS I, tidig varning inom 24 timmar från kännedom | FYLLS I |
| Hög | FYLLS I | FYLLS I |
| Medel och låg | Nästa planerade release | Teamet |

## Kvittens av "påverkar inte oss"

FYLLS I avgör att en flaggad sårbarhet inte är exploaterbar i produkten. Beslutet skrivs i
PR:en som stänger varningen, med motivering och datum. Agenten kvitterar aldrig själv.

## Regler för agenten

- En öppen varning med allvarlighetsgrad hög eller kritisk i tjänsten hanteras före annat
  arbete, eller lyfts till FYLLS I med en rad i `docs/friktionslogg.md`.
- Python, Postgres och LiteLLM bumpas inte över major eller minor utan att fråga.
  Avgränsningarna står i `.github/dependabot.yml` med motivering (ADR 0009).
- En säkerhetsfix får en `fix/`-branch och nämns i release notes med CVE-nummer.
