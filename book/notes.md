# Notes: differences found while writing the book

Differences between m3j, CM3 and the Report that turned up while the
examples were checked. The first table lists those that remain; the second
those that have been corrected since. The book mentions a difference only
where it matters to the reader.

| Found in | Program | m3j | CM3 | Report |
|---|---|---|---|---|
| ch. 5 | `ch05/Escape.m3` | returning a nested procedure from its parent (or assigning it) only warns at compile time; the call through it afterwards works | warns; checked runtime error at the `RETURN` (message: NARROW failed) | assigning a local procedure is a checked runtime error (2.3.1); `RETURN` assigns |
| ch. 10 | (probe, not in the book) an interface procedure that no module implements | builds the program; the call stops it with a Java `LinkageError` and a stack trace | refuses to link: "is exported, but not implemented" | calling an undefined procedure is a checked runtime error (2.3.2) |
| ch. 16 | `ch16/Contacts.m3` | compiling a program that uses `Pickle` prints "m3j: warning: no module of interface RT0 is compiled ...", although the program works; the example sets `expect: warnings` and `shown: program` | no warning | - |
| ch. 2 | (text of the implementation note on `ROUND`) | `ROUND` breaks ties away from zero | the same in the reference CM3; newer CM3 versions round ties to even | ties are broken by `FloatMode.RoundDefault`, which is `NearestElseEven` in both: `ROUND (2.5)` = 2 (whether m3j follows is still open) |

## Corrected

| Found in | Program | Was | Corrected in |
|---|---|---|---|
