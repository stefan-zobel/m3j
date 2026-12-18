(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Burrows-Wheeler transform:
   https://rosettacode.org/wiki/Burrows%E2%80%93Wheeler_transform *)

MODULE BWT EXPORTS Main;

IMPORT IO, Text;

(* The text gets a start marker STX (2) and an end marker ETX (3); the
   transform is the last column of the sorted rotations. The rotations are
   not built: they are sorted as their starting places, compared in place.
   The inverse uses the last-to-first mapping: the k-th occurrence of a
   character in the last column is its k-th occurrence in the first. *)

CONST
  STX = '\002';
  ETX = '\003';

EXCEPTION Invalid;

PROCEDURE Transform (s: TEXT): TEXT RAISES {Invalid} =
  VAR
    t := Text.FromChar (STX) & s & Text.FromChar (ETX);
    n := Text.Length (t);
    chars := NEW (REF ARRAY OF CHAR, n);
    order := NEW (REF ARRAY OF INTEGER, n);
    out := NEW (REF ARRAY OF CHAR, n);
    x, j: INTEGER;

  PROCEDURE Less (a, b: INTEGER): BOOLEAN =
    BEGIN
      FOR k := 0 TO n - 1 DO
        WITH ca = chars[(a + k) MOD n], cb = chars[(b + k) MOD n] DO
          IF ca # cb THEN RETURN ca < cb END
        END
      END;
      RETURN FALSE
    END Less;

  BEGIN
    IF Text.FindChar (s, STX) >= 0 OR Text.FindChar (s, ETX) >= 0 THEN RAISE Invalid END;
    Text.SetChars (chars^, t);
    FOR i := 0 TO n - 1 DO order[i] := i END;
    FOR i := 1 TO n - 1 DO            (* insertion sort of the rotations *)
      x := order[i];
      j := i;
      WHILE j > 0 AND Less (x, order[j - 1]) DO order[j] := order[j - 1]; DEC (j) END;
      order[j] := x
    END;
    FOR i := 0 TO n - 1 DO out[i] := chars[(order[i] + n - 1) MOD n] END;
    RETURN Text.FromChars (out^)
  END Transform;

PROCEDURE Inverse (b: TEXT): TEXT =
  VAR
    n := Text.Length (b);
    last := NEW (REF ARRAY OF CHAR, n);
    count: ARRAY CHAR OF INTEGER;
    first: ARRAY CHAR OF INTEGER;      (* where a character begins in the first column *)
    rank := NEW (REF ARRAY OF INTEGER, n);
    out := NEW (REF ARRAY OF CHAR, n);
    row, sum: INTEGER;
  BEGIN
    Text.SetChars (last^, b);
    FOR c := FIRST (CHAR) TO LAST (CHAR) DO count[c] := 0 END;
    FOR i := 0 TO n - 1 DO
      rank[i] := count[last[i]];
      INC (count[last[i]])
    END;
    sum := 0;
    FOR c := FIRST (CHAR) TO LAST (CHAR) DO first[c] := sum; INC (sum, count[c]) END;
    (* the row that ends with ETX is the text itself, rotated to end there *)
    row := 0;
    WHILE last[row] # ETX DO INC (row) END;
    FOR i := n - 1 TO 0 BY -1 DO
      out[i] := last[row];
      row := first[last[row]] + rank[row]
    END;
    (* out is STX text ETX *)
    RETURN Text.FromChars (SUBARRAY (out^, 1, n - 2))
  END Inverse;

PROCEDURE Visible (t: TEXT): TEXT =
  VAR r := "";
  BEGIN
    FOR i := 0 TO Text.Length (t) - 1 DO
      CASE Text.GetChar (t, i) OF
      | STX => r := r & "^"
      | ETX => r := r & "|"
      ELSE r := r & Text.FromChar (Text.GetChar (t, i))
      END
    END;
    RETURN r
  END Visible;

PROCEDURE Show (s: TEXT) =
  VAR b: TEXT;
  BEGIN
    TRY
      b := Transform (s);
      IO.Put (s & "\n  -> " & Visible (b) & "\n  -> " & Inverse (b) & "\n")
    EXCEPT
      Invalid => IO.Put (Visible (s) & "\n  -> error: the text holds STX or ETX\n")
    END
  END Show;

BEGIN
  IO.Put ("(STX is shown as ^, ETX as |)\n");
  Show ("banana");
  Show ("appellee");
  Show ("dogwood");
  Show ("TO BE OR NOT TO BE OR WANT TO BE OR NOT?");
  Show ("SIX.MIXED.PIXIES.SIFT.SIXTY.PIXIE.DUST.BOXES");
  Show ("\002ABC\003")
END BWT.
