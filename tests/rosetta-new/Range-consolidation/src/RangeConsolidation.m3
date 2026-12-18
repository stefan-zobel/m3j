(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Range consolidation:
   https://rosettacode.org/wiki/Range_consolidation *)

MODULE RangeConsolidation EXPORTS Main;

IMPORT IO, Fmt;

(* Every range is first normalized (its lower bound first), then the ranges
   are sorted by their lower bounds; a range that begins before the end of
   the last consolidated one extends it, any other starts a new one. *)

TYPE
  Range = RECORD lo, hi: LONGREAL END;
  Ranges = REF ARRAY OF Range;

PROCEDURE Normalize (r: Range): Range =
  BEGIN
    IF r.lo > r.hi THEN RETURN Range {r.hi, r.lo} END;
    RETURN r
  END Normalize;

PROCEDURE Sort (VAR a: ARRAY OF Range) =
  VAR x: Range; j: INTEGER;
  BEGIN
    FOR i := 1 TO LAST (a) DO
      x := a[i];
      j := i;
      WHILE j > 0 AND a[j - 1].lo > x.lo DO
        a[j] := a[j - 1];
        DEC (j)
      END;
      a[j] := x
    END
  END Sort;

PROCEDURE Consolidate (READONLY input: ARRAY OF Range): Ranges =
  VAR
    a := NEW (Ranges, NUMBER (input));
    n := 0;
    result: Ranges;
  BEGIN
    FOR i := 0 TO LAST (input) DO a[i] := Normalize (input[i]) END;
    Sort (a^);
    FOR i := 0 TO LAST (a^) DO
      IF n > 0 AND a[i].lo <= a[n - 1].hi THEN
        a[n - 1].hi := MAX (a[n - 1].hi, a[i].hi)
      ELSE
        a[n] := a[i];
        INC (n)
      END
    END;
    result := NEW (Ranges, n);
    result^ := SUBARRAY (a^, 0, n);
    RETURN result
  END Consolidate;

PROCEDURE Format (READONLY a: ARRAY OF Range): TEXT =
  VAR s := "";
  BEGIN
    IF NUMBER (a) = 0 THEN RETURN "(none)" END;
    FOR i := 0 TO LAST (a) DO
      IF i > 0 THEN s := s & ", " END;
      s := s & "[" & Fmt.LongReal (a[i].lo) & ", " & Fmt.LongReal (a[i].hi) & "]"
    END;
    RETURN s
  END Format;

PROCEDURE Show (READONLY ranges: ARRAY OF Range) =
  BEGIN
    IO.Put (Fmt.Pad (Format (ranges), 44, ' ', Fmt.Align.Left) & " => "
              & Format (Consolidate (ranges)^) & "\n")
  END Show;

PROCEDURE R (lo, hi: LONGREAL): Range =
  BEGIN
    RETURN Range {lo, hi}
  END R;

BEGIN
  Show (ARRAY OF Range {R (1.1D0, 2.2D0)});
  Show (ARRAY OF Range {R (6.1D0, 7.2D0), R (7.2D0, 8.3D0)});
  Show (ARRAY OF Range {R (4.0D0, 3.0D0), R (2.0D0, 1.0D0)});
  Show (ARRAY OF Range {R (4.0D0, 3.0D0), R (2.0D0, 1.0D0), R (-1.0D0, -2.0D0),
                        R (3.9D0, 10.0D0)});
  Show (ARRAY OF Range {R (1.0D0, 3.0D0), R (-6.0D0, -1.0D0), R (-4.0D0, -5.0D0),
                        R (8.0D0, 2.0D0), R (-6.0D0, -6.0D0)});
  Show (ARRAY OF Range {});
  Show (ARRAY OF Range {R (0.5D0, 0.5D0), R (0.25D0, 0.75D0), R (1.0D0, 1.5D0)})
END RangeConsolidation.
