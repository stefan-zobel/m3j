(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Last letter-first letter:
   https://rosettacode.org/wiki/Last_letter-first_letter *)

MODULE LastLetterFirstLetter EXPORTS Main;

IMPORT IO, Fmt, Text;

(* An exhaustive depth-first search from every name: the names are grouped
   by their first letter, so that the next names to try are those that
   begin with the last letter of the current one. The longest sequences
   are counted, and the first one found is shown. *)

CONST
  Names = ARRAY OF TEXT {
    "audino", "bagon", "baltoy", "banette", "bidoof", "braviary", "bronzor",
    "carracosta", "charmeleon", "cresselia", "croagunk", "darmanitan", "deino",
    "emboar", "emolga", "exeggcute", "gabite", "girafarig", "gulpin", "haxorus",
    "heatmor", "heatran", "ivysaur", "jellicent", "jumpluff", "kangaskhan",
    "kricketune", "landorus", "ledyba", "loudred", "lumineon", "lunatone",
    "machamp", "magnezone", "mamoswine", "nosepass", "petilil", "pidgeotto",
    "pikachu", "pinsir", "poliwrath", "poochyena", "porygon2", "porygonz",
    "registeel", "relicanth", "remoraid", "rufflet", "sableye", "scolipede",
    "scrafty", "seaking", "sealeo", "silcoon", "simisear", "snivy", "snorlax",
    "spoink", "starly", "tirtouga", "trapinch", "treecko", "tyrogue", "vigoroth",
    "vulpix", "wailord", "wartortle", "whismur", "wingull", "yamask"};

VAR
  byFirst: ARRAY CHAR OF ARRAY [0 .. 15] OF INTEGER;
  nFirst: ARRAY CHAR OF CARDINAL;
  used: ARRAY [0 .. LAST (Names)] OF BOOLEAN;
  path, best: ARRAY [0 .. LAST (Names)] OF INTEGER;
  bestLen := 0;
  bestCount := 0;
  nodes := 0;

PROCEDURE Last (i: INTEGER): CHAR =
  BEGIN
    RETURN Text.GetChar (Names[i], Text.Length (Names[i]) - 1)
  END Last;

PROCEDURE Extend (len: CARDINAL) =
  VAR c := Last (path[len - 1]); k: INTEGER; any := FALSE;
  BEGIN
    INC (nodes);
    FOR i := 0 TO nFirst[c] - 1 DO
      k := byFirst[c, i];
      IF NOT used[k] THEN
        any := TRUE;
        used[k] := TRUE;
        path[len] := k;
        Extend (len + 1);
        used[k] := FALSE
      END
    END;
    IF NOT any THEN
      IF len > bestLen THEN
        bestLen := len;
        bestCount := 0;
        best := path
      END;
      IF len = bestLen THEN INC (bestCount) END
    END
  END Extend;

VAR line := "";

BEGIN
  FOR c := FIRST (CHAR) TO LAST (CHAR) DO nFirst[c] := 0 END;
  FOR i := 0 TO LAST (Names) DO
    WITH c = Text.GetChar (Names[i], 0) DO
      byFirst[c, nFirst[c]] := i;
      INC (nFirst[c])
    END;
    used[i] := FALSE
  END;
  FOR i := 0 TO LAST (Names) DO
    used[i] := TRUE;
    path[0] := i;
    Extend (1);
    used[i] := FALSE
  END;
  IO.Put ("The longest sequences have " & Fmt.Int (bestLen) & " names; there are "
            & Fmt.Int (bestCount) & " of them. The first found:\n");
  FOR i := 0 TO bestLen - 1 DO
    IF Text.Length (line) + Text.Length (Names[best[i]]) > 70 THEN
      IO.Put ("  " & line & "\n");
      line := ""
    END;
    IF Text.Length (line) > 0 THEN line := line & " " END;
    line := line & Names[best[i]]
  END;
  IO.Put ("  " & line & "\n" & Fmt.Int (nodes) & " sequences extended\n")
END LastLetterFirstLetter.
