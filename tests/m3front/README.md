# CM3's front end as a test program

The front end of CM3 5.12.0, compiled by m3j and run on the JVM
(`tools/m3front_test.py`): for the same units it must give the same
intermediate code (binary M3CG), byte for byte, and the same diagnostics
as m3j's front end, which is a Java port of it. Each directory is a source
package for `-pkg`, as in `tests/pkg`:

- `m3front`: the package m3front of cm3, its sources in `src` and the
  generic instances that a build of cm3 makes in `AMD64_NT`.
- `m3middle`: the units of the package m3middle that the front end uses,
  in their AMD64_NT variant (`ext64`). `TextUtils` of the package
  sysutils, which m3middle's `Target` uses, is in the library of m3j.
- `driver`: the main module, written for m3j: an environment of the front
  end (`M3Compiler.Environment`) that finds the units as m3j's driver does
  (`m3j.jvm.FrontEnv`), and a loop that compiles a list of units in one
  session.

The units keep their copyright notices (`COPYRIGHT-CMASS`,
`src/COPYRIGHT`); see also
`licenses/`.

These units are changed for m3j (each says so and why at its top):

| Unit | Change |
|---|---|
| `m3front/src/misc/Scanner.m3` | safe: the list of pragmas to ignore is a traced reference |
| `m3front/src/values/Module.m3` | the keyword `UNSAFE`, which it does not need, left out |
| `m3front/src/builtinOps/BitSize.m3` | a type of size zero is accepted, as by the front end of m3j (`EVAL BYTESIZE (R)` of an empty record stops cm3 at an assertion) |
| `m3front/src/values/Formal.m3` | `HasClosure` is TRUE for a `VAR` formal of a procedure type too, as in the front end of m3j (and of cm3 since d5.12.4): a nested procedure passed on by `VAR` is checked when it is assigned |
| `m3front/src/types/PackedType.m3` | `BITS FOR` a type that is or contains a traced reference is a static error, as in the front end of m3j (and of newer versions of cm3) |
| `m3front/src/builtinOps/Subarray.m3` | `SUBARRAY` of elements that are not whole bytes with a constant start that is not at a byte is a static error, and an anonymous constructor of open array type gets its type as target type (it needs a dope), as in the front end of m3j (and of newer versions of cm3) |
| `m3front/src/exprs/ConsExpr.m3` | an array constructor has an address (`prepLV` and `compileLV` passed on to it): `SUBARRAY` of an open array constructor, as in the front end of m3j (and of newer versions of cm3) |
| `m3front/src/exprs/ArrayExpr.m3` | `CommonEltPack` swaps the types where the open one comes in as the subtype (an open constructor of fixed arrays for a formal with more open dimensions), and a `..` fill of a fixed level whose type is an open array of open arrays scales its index, as in the front end of m3j (and of newer versions of cm3) |
| `m3front/src/exprs/ReelExpr.m3` | `Compare` gives the sign 2 if an operand is a NaN, so that `=`, `<`, `<=`, `>` and `>=` of such constants fold to FALSE and `#` to TRUE, and `Max` picks `a` only if `a > b`, as the code computes them (m3j only; cm3 master still folds these as cm3 did) |
| `m3front/src/values/Field.m3` | a field's default is part of its type again (`IsEqual` and `AddFPTag`), as in the front end of m3j (and of newer versions of cm3): record and object types that differ only in a default are different types |
| `m3front/src/misc/M3.i3`, `m3front/src/types/Type.m3` | safe: the assumptions of `Type.IsEqual` are allocated instead of being the addresses of records on the stack (`EqAssumption <: REFANY`) |
| `m3middle/src/M3FP.m3` | safe: `Combine` copies the bytes instead of taking them with a `LOOPHOLE` |
| `m3middle/src/M3ID.i3`, `m3middle/src/M3ID.m3` | safe: each id has its own array of characters; `ToStr` left out |
| `m3middle/src/TFloat.m3` | safe: the bits of `REAL` and `LONGREAL` from `M3jFloat`; a `REAL` is rounded to its own format after every operation and conversion, as in the front end of m3j (and of newer versions of cm3, which fold in the target's format); `Mod` computes a `REAL` in steps of `REAL`, as the code does, and the floor of the quotient as a float |
| `m3middle/src/M3Buf.m3` | the text made with `Text.FromChars` instead of `Text8.Create`; `PutFloat` writes every value as an EXTENDED to 13 digits, as newer versions of CM3 (the fingerprint of floating-point defaults) |
