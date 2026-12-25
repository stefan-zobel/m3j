# Notes: differences found while writing the book

Differences between m3j, CM3 and the Report that turned up while the
examples were checked. The first table lists those that remain; the second
those that have been corrected since. The book mentions a difference only
where it matters to the reader.

| Found in | Program | m3j | CM3 | Report |
|---|---|---|---|---|
| ch. 2 | (text of the implementation note on `ROUND`) | `ROUND` breaks ties away from zero | the same in the reference CM3; newer CM3 versions round ties to even | ties are broken by `FloatMode.RoundDefault`, which is `NearestElseEven` in both: `ROUND (2.5)` = 2 (whether m3j follows is still open) |

## Corrected

| Found in | Program | Was | Corrected in |
|---|---|---|---|
| ch. 5 | `ch05/Escape.m3` | returning a nested procedure (or raising it as the argument of an exception) was not checked at run time | the back end of m3j: `RETURN` and `RAISE` assign as `:=` does; `WITH` binds without a check, as CM3 |
| ch. 10 | (probe) an interface procedure that no module implements | m3j built the program, and the call stopped it with a Java `LinkageError` | the linker of m3j: "I.P: is exported, but not implemented", as CM3; a module that m3j skips (UNSAFE) makes the call a checked runtime error |
| ch. 16 | `ch16/Contacts.m3` | the warning about RT0 for every program with `Pickle` | the linker of m3j warns about an interface without a module only if the program uses its procedures |
