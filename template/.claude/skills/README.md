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
| `exempel-recept` | Mall. Byt namn och fyll i, eller ta bort |
| `arkitektur-utkast` | `ARCHITECTURE.md` ska skrivas eller uppdateras ur koden, före en release eller för CRA |

## Underhåll

Skillarna skrivs klart utifrån verkligt arbete, inte i förväg. Underlaget samlas
löpande i `docs/friktionslogg.md`.

Regeln: en skill får bara beskriva något som faktiskt har gjorts minst en gång.
Allt annat står under rubriken FYLLS I.

En skill som är tillfällig, till exempel för en demo, läggs i `.git/info/exclude`
i stället för att committas.
