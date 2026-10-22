# Skills

En skill är ett recept som Claude Code laddar när det behövs. Skillnaden mot
`CLAUDE.md`:

- `CLAUDE.md` = regler som alltid gäller. Läses vid varje session.
- Skill = en procedur som körs vid ett tillfälle. Laddas när beskrivningen i
  frontmatter matchar det som ska göras.

Håll `description` konkret och full av de ord någon faktiskt skriver när uppgiften
dyker upp – det är den enda texten som avgör om skillen hittas.

| Skill | Används när |
|---|---|
| `ny-endpoint` | En endpoint ska läggas till i en befintlig tjänst |
| `ny-tjanst` | En ny domän ska få en egen tjänst och container |

## Underhåll

Skillarna skrivs klart utifrån verkligt arbete, inte i förväg. `ny-tjanst` är körd
skarpt två gånger (gatewayen 2026-09-14, extraktionstjänsten 2026-09-25–26) och
uppdaterad efter båda; `ny-endpoint` skrivs klart när fler endpoints byggts med den.
Underlaget samlas löpande i `docs/friktionslogg.md`.

Regeln: en skill får bara beskriva något som faktiskt har gjorts minst en gång.
Allt annat står under rubriken FYLLS I.
