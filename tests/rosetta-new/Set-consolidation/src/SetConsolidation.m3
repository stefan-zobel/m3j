(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Set consolidation:
   https://rosettacode.org/wiki/Set_consolidation *)

MODULE SetConsolidation EXPORTS Main;

IMPORT IO, Text;

(* The sets are sets of letters, built into the language. Every set is
   merged into the first one before it that it shares an element with, and
   that is repeated until no two sets intersect. A second way, by union-find
   on the letters, must give the same sets. *)

TYPE
  Letter = ['A' .. 'Z'];
  Letters = SET OF Letter;
  Sets = REF ARRAY OF Letters;

PROCEDURE FromText (t: TEXT): Letters =
  VAR s := Letters {};
  BEGIN
    FOR i := 0 TO Text.Length (t) - 1 DO
      s := s + Letters {Text.GetChar (t, i)}
    END;
    RETURN s
  END FromText;

PROCEDURE Format (s: Letters): TEXT =
  VAR r := "{"; first := TRUE;
  BEGIN
    FOR c := FIRST (Letter) TO LAST (Letter) DO
      IF c IN s THEN
        IF NOT first THEN r := r & "," END;
        r := r & Text.FromChar (c);
        first := FALSE
      END
    END;
    RETURN r & "}"
  END Format;

PROCEDURE FormatAll (READONLY s: ARRAY OF Letters): TEXT =
  VAR r := "";
  BEGIN
    FOR i := 0 TO LAST (s) DO
      IF i > 0 THEN r := r & " " END;
      r := r & Format (s[i])
    END;
    RETURN r
  END FormatAll;

PROCEDURE Consolidate (READONLY input: ARRAY OF Letters): Sets =
  VAR s := NEW (Sets, NUMBER (input)); n := NUMBER (input); merged: BOOLEAN;
      result: Sets;
  BEGIN
    s^ := input;
    REPEAT
      merged := FALSE;
      FOR i := 0 TO n - 1 DO
        FOR j := i + 1 TO n - 1 DO
          IF j < n AND s[i] * s[j] # Letters {} THEN
            s[i] := s[i] + s[j];
            s[j] := s[n - 1];
            DEC (n);
            merged := TRUE
          END
        END
      END
    UNTIL NOT merged;
    result := NEW (Sets, n);
    result^ := SUBARRAY (s^, 0, n);
    Sort (result^);
    RETURN result
  END Consolidate;

(* Union-find on the letters: every letter of a set is joined with the
   first letter of the set. *)
PROCEDURE UnionFind (READONLY input: ARRAY OF Letters): Sets =
  VAR
    parent: ARRAY Letter OF Letter;
    used := Letters {};
    groups: ARRAY Letter OF Letters;
    n := 0;
    result: Sets;
    first: Letter;

  PROCEDURE Find (c: Letter): Letter =
    BEGIN
      WHILE parent[c] # c DO
        parent[c] := parent[parent[c]];
        c := parent[c]
      END;
      RETURN c
    END Find;

  BEGIN
    FOR c := FIRST (Letter) TO LAST (Letter) DO
      parent[c] := c;
      groups[c] := Letters {}
    END;
    FOR i := 0 TO LAST (input) DO
      first := FIRST (Letter);
      WHILE NOT first IN input[i] DO INC (first) END;
      FOR c := FIRST (Letter) TO LAST (Letter) DO
        IF c IN input[i] THEN parent[Find (c)] := Find (first) END
      END;
      used := used + input[i]
    END;
    FOR c := FIRST (Letter) TO LAST (Letter) DO
      IF c IN used THEN
        WITH root = Find (c) DO groups[root] := groups[root] + Letters {c} END
      END
    END;
    FOR c := FIRST (Letter) TO LAST (Letter) DO
      IF groups[c] # Letters {} THEN INC (n) END
    END;
    result := NEW (Sets, n);
    n := 0;
    FOR c := FIRST (Letter) TO LAST (Letter) DO
      IF groups[c] # Letters {} THEN result[n] := groups[c]; INC (n) END
    END;
    Sort (result^);
    RETURN result
  END UnionFind;

(* Sort the sets by their least letter. *)
PROCEDURE Sort (VAR s: ARRAY OF Letters) =
  VAR x: Letters; j: INTEGER;
  BEGIN
    FOR i := 1 TO LAST (s) DO
      x := s[i];
      j := i;
      WHILE j > 0 AND Least (s[j - 1]) > Least (x) DO
        s[j] := s[j - 1];
        DEC (j)
      END;
      s[j] := x
    END
  END Sort;

PROCEDURE Least (s: Letters): Letter =
  BEGIN
    FOR c := FIRST (Letter) TO LAST (Letter) DO
      IF c IN s THEN RETURN c END
    END;
    RETURN LAST (Letter)
  END Least;

PROCEDURE Same (READONLY a, b: ARRAY OF Letters): BOOLEAN =
  BEGIN
    IF NUMBER (a) # NUMBER (b) THEN RETURN FALSE END;
    FOR i := 0 TO LAST (a) DO
      IF a[i] # b[i] THEN RETURN FALSE END
    END;
    RETURN TRUE
  END Same;

PROCEDURE Show (READONLY texts: ARRAY OF TEXT) =
  VAR input := NEW (Sets, NUMBER (texts)); a, b: Sets;
  BEGIN
    FOR i := 0 TO LAST (texts) DO input[i] := FromText (texts[i]) END;
    a := Consolidate (input^);
    b := UnionFind (input^);
    IO.Put (FormatAll (input^) & "\n  -> " & FormatAll (a^));
    IF NOT Same (a^, b^) THEN
      IO.Put ("  (union-find: " & FormatAll (b^) & ")")
    END;
    IO.Put ("\n")
  END Show;

BEGIN
  Show (ARRAY OF TEXT {"AB", "CD"});
  Show (ARRAY OF TEXT {"AB", "BD"});
  Show (ARRAY OF TEXT {"AB", "CD", "DB"});
  Show (ARRAY OF TEXT {"HIK", "AB", "CD", "DB", "FGH"});
  Show (ARRAY OF TEXT {"AB", "CD", "EF", "GH", "HA", "FC", "XY", "ZY", "DG"})
END SetConsolidation.
