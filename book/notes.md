# Notes: differences found while writing the book

Differences between m3j, CM3 and the Report that turned up while the
examples were checked. The first part lists those that remain; the table
under "Corrected" those that have been corrected since. The book mentions a difference only
where it matters to the reader.

None remain at present.

## Corrected

| Found in | Program | Was | Corrected in |
|---|---|---|---|
| ch. 2 | (text of the implementation note on `ROUND`) | `ROUND` broke ties away from zero, as the reference CM3 does; the Report lets `FloatMode.RoundDefault` (`NearestElseEven`) decide | m3j at run time and in the folding of constants: `ROUND (2.5)` = 2, as in newer versions of CM3 |
| ch. 3 | (probe, upstream CM3 #1508) two record types that differ only in a default value | m3j took them as the same type, as the reference CM3 does; by the Report (2.2, 2.2.4) the defaults are part of the type | the front end of m3j: the default is compared and is part of the fingerprint, as in newer versions of CM3 |
| ch. 5 | `ch05/Escape.m3` | returning a nested procedure (or raising it as the argument of an exception) was not checked at run time | the back end of m3j: `RETURN` and `RAISE` assign as `:=` does; `WITH` binds without a check, as CM3 |
| ch. 10 | (probe) an interface procedure that no module implements | m3j built the program, and the call stopped it with a Java `LinkageError` | the linker of m3j: "I.P: is exported, but not implemented", as CM3; a module that m3j skips (UNSAFE) makes the call a checked runtime error |
| ch. 16 | `ch16/Contacts.m3` | the warning about RT0 for every program with `Pickle` | the linker of m3j warns about an interface without a module only if the program uses its procedures |
