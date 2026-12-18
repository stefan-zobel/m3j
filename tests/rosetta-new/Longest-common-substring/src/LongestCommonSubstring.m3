(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Longest common substring:
   https://rosettacode.org/wiki/Longest_common_substring *)

MODULE LongestCommonSubstring EXPORTS Main;

IMPORT IO, Fmt, Text;

(* run[j] is the length of the longest common suffix of a[0 .. i-1] and
   b[0 .. j-1]; a row is enough when it is filled from the right. The
   first longest substring found in a is kept. *)

PROCEDURE Longest (a, b: TEXT): TEXT =
  VAR
    m := Text.Length (b);
    run := NEW (REF ARRAY OF CARDINAL, m + 1);
    best := 0;
    end := 0;
  BEGIN
    FOR j := 0 TO m DO run[j] := 0 END;
    FOR i := 1 TO Text.Length (a) DO
      FOR j := m TO 1 BY -1 DO
        IF Text.GetChar (a, i - 1) = Text.GetChar (b, j - 1) THEN
          run[j] := run[j - 1] + 1;
          IF run[j] > best THEN best := run[j]; end := i END
        ELSE
          run[j] := 0
        END
      END
    END;
    RETURN Text.Sub (a, end - best, best)
  END Longest;

PROCEDURE Show (a, b: TEXT) =
  VAR s := Longest (a, b);
  BEGIN
    IO.Put ("\"" & a & "\" and \"" & b & "\": \"" & s & "\" (" & Fmt.Int (Text.Length (s))
              & ")\n")
  END Show;

BEGIN
  Show ("thisisatest", "testing123testing");
  Show ("ABABC", "BABCA");
  Show ("Modula-3 on the JVM", "the JVM runs Modula-3");
  Show ("abc", "xyz");
  Show ("mississippi", "missouri pacific")
END LongestCommonSubstring.
