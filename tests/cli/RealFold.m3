(* Constant expressions of type REAL are folded in the precision of REAL:
   each operation and conversion rounds to REAL, as the same expression
   computed at run time does. Each line prints the folded value and the
   computed one; they must be the same. *)

MODULE RealFold EXPORTS Main;

IMPORT IO, Fmt;

PROCEDURE R (x: REAL): REAL = BEGIN RETURN x END R;
PROCEDURE D (x: LONGREAL): LONGREAL = BEGIN RETURN x END D;
PROCEDURE I (x: INTEGER): INTEGER = BEGIN RETURN x END I;

PROCEDURE Show (name: TEXT; folded, computed: LONGREAL) =
  VAR same := "same";
  BEGIN
    IF folded # computed THEN same := "DIFFERENT" END;
    IO.Put (name & " " & Fmt.LongReal (folded) & " " & Fmt.LongReal (computed)
              & " " & same & "\n");
  END Show;

BEGIN
  (* a LONGREAL converted to REAL, then back *)
  Show ("float-float", FLOAT (FLOAT (5503599627370496.5D0, REAL), LONGREAL),
        FLOAT (FLOAT (D (5503599627370496.5D0), REAL), LONGREAL));
  (* a sum of REALs: the inner sum is rounded to REAL first *)
  Show ("sum", FLOAT ((-859.8400268554688E0) + (9007199254740992.0E0 + 3.1415927410125732E0), LONGREAL),
        FLOAT (R (-859.8400268554688E0) + (R (9007199254740992.0E0) + R (3.1415927410125732E0)), LONGREAL));
  (* a product and a quotient of REALs *)
  Show ("product", FLOAT (1.1E0 * 1.1E0, LONGREAL), FLOAT (R (1.1E0) * R (1.1E0), LONGREAL));
  Show ("quotient", FLOAT (1.0E0 / 3.0E0, LONGREAL), FLOAT (R (1.0E0) / R (3.0E0), LONGREAL));
  (* an INTEGER converted to REAL with one rounding, not two *)
  Show ("integer", FLOAT (FLOAT (9007199791611905, REAL), LONGREAL),
        FLOAT (FLOAT (I (9007199791611905), REAL), LONGREAL));
  (* MOD of REALs: quotient, product and difference each rounded to REAL *)
  Show ("mod", FLOAT ((-731271.5E0) MOD 847.4338989257812E0, LONGREAL),
        FLOAT (R (-731271.5E0) MOD R (847.4338989257812E0), LONGREAL));
  (* MOD with a quotient beyond the range of INTEGER *)
  Show ("mod-large", FLOAT (1.0E20 MOD 3.0E0, LONGREAL), FLOAT (R (1.0E20) MOD R (3.0E0), LONGREAL));
  Show ("mod-longreal", 1.0D300 MOD 3.0D0, D (1.0D300) MOD D (3.0D0));
  (* ROUND of a folded REAL sum *)
  IO.Put ("round " & Fmt.Int (ROUND (16777216.0E0 + 1.0E0 + 1.0E0)) & " "
            & Fmt.Int (ROUND (R (16777216.0E0) + R (1.0E0) + R (1.0E0))) & "\n");
END RealFold.
