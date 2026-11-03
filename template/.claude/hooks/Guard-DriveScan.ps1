# Stoppar sökningar över en hel disk. Agenter söker gärna från C:\ när de inte hittar
# något. Det tar minuter och hittar fel saker. Valfri. Ta bort mappen och
# .claude/settings.json om hooken inte används. Mönster från DSR, se
# docs/kartlaggning-gaida.md.
$in = [Console]::In.ReadToEnd() | ConvertFrom-Json
$i = $in.tool_input
$text = @($i.command, $i.path, $i.pattern) -join ' '
# shortcut: fångar bara enhetsrot och Unix-rot som sökväg, inte UNC-sökvägar. Utöka när ett fall loggats i friktionsloggen.
if ($text -match '(^|[\s"''=])([A-Za-z]:\\?|/)(\s|$|"|'')' -or $text -match 'Get-ChildItem\s+[A-Za-z]:\\?\s+-Recurse' -or $text -match 'dir\s+/s\s+[A-Za-z]:\\') {
    [Console]::Error.WriteLine("Guard-DriveScan: sök inom repot, inte från diskroten. Saknas något: rapportera det i stället för att söka vidare.")
    exit 2
}
exit 0
