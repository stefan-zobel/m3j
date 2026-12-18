(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Jaro-Winkler distance:
   https://rosettacode.org/wiki/Jaro-Winkler_distance *)

MODULE JaroWinkler EXPORTS Main;

IMPORT IO, Fmt, Text;

(* The Jaro similarity counts the characters of the two texts that match
   within half the longer length (less one), and the transpositions among
   them; the Winkler variant adds a bonus for a common prefix of up to four
   characters. The distance is 1 minus the similarity. The second part
   finds the nearest words of a small dictionary to some misspellings. *)

PROCEDURE Jaro (a, b: TEXT): LONGREAL =
  VAR
    la := Text.Length (a);
    lb := Text.Length (b);
    window := MAX (0, MAX (la, lb) DIV 2 - 1);
    ma := NEW (REF ARRAY OF BOOLEAN, la);
    mb := NEW (REF ARRAY OF BOOLEAN, lb);
    matches := 0;
    halfTranspositions := 0;
    k := 0;
  BEGIN
    IF la = 0 AND lb = 0 THEN RETURN 1.0D0 END;
    FOR i := 0 TO la - 1 DO ma[i] := FALSE END;
    FOR j := 0 TO lb - 1 DO mb[j] := FALSE END;
    FOR i := 0 TO la - 1 DO
      FOR j := MAX (0, i - window) TO MIN (lb - 1, i + window) DO
        IF NOT mb[j] AND Text.GetChar (a, i) = Text.GetChar (b, j) THEN
          ma[i] := TRUE;
          mb[j] := TRUE;
          INC (matches);
          EXIT
        END
      END
    END;
    IF matches = 0 THEN RETURN 0.0D0 END;
    FOR i := 0 TO la - 1 DO
      IF ma[i] THEN
        WHILE NOT mb[k] DO INC (k) END;
        IF Text.GetChar (a, i) # Text.GetChar (b, k) THEN INC (halfTranspositions) END;
        INC (k)
      END
    END;
    WITH m = FLOAT (matches, LONGREAL) DO
      RETURN (m / FLOAT (la, LONGREAL) + m / FLOAT (lb, LONGREAL)
                + (m - FLOAT (halfTranspositions DIV 2, LONGREAL)) / m) / 3.0D0
    END
  END Jaro;

PROCEDURE JaroWinkler (a, b: TEXT): LONGREAL =
  VAR j := Jaro (a, b); prefix := 0;
  BEGIN
    WHILE prefix < MIN (4, MIN (Text.Length (a), Text.Length (b)))
          AND Text.GetChar (a, prefix) = Text.GetChar (b, prefix) DO
      INC (prefix)
    END;
    RETURN j + FLOAT (prefix, LONGREAL) * 0.1D0 * (1.0D0 - j)
  END JaroWinkler;

PROCEDURE F (x: LONGREAL): TEXT =
  BEGIN
    RETURN Fmt.LongReal (x, Fmt.Style.Fix, 6)
  END F;

CONST
  Dictionary = ARRAY OF TEXT {
    "accommodate", "accommodation", "achieve", "across", "aggressive",
    "apparently", "appearance", "argument", "assassination", "basically",
    "beginning", "believe", "bizarre", "business", "calendar", "caribbean",
    "cemetery", "colleague", "coming", "committee", "completely", "conscious",
    "definitely", "dilemma", "disappear", "disappoint", "ecstasy", "embarrass",
    "environment", "existence", "familiar", "finally", "fluorescent",
    "foreign", "foreseeable", "forty", "forward", "friend", "further",
    "glamorous", "government", "grateful", "guarantee", "happened",
    "harass", "humorous", "immediately", "independent", "interrupt",
    "irresistible", "knowledge", "liaison", "lollipop", "millennium",
    "necessary", "noticeable", "occasion", "occurred", "occurrence",
    "persistent", "possession", "preferred", "propaganda", "publicly",
    "receive", "recommend", "referred", "religious", "remember",
    "resistance", "sense", "separate", "siege", "successful", "supersede",
    "surprise", "tattoo", "tendency", "therefore", "threshold", "tomorrow",
    "tongue", "truly", "unforeseen", "unfortunately", "until", "weird",
    "wherever", "which"};
  Misspelt = ARRAY OF TEXT {"accomodate", "definately", "goverment",
                            "occured", "publically", "recieve", "seperate",
                            "untill", "wich"};

VAR
  best: ARRAY [0 .. 2] OF INTEGER;
  dist: ARRAY [0 .. 2] OF LONGREAL;
  d: LONGREAL;

BEGIN
  IO.Put ("pair                     Jaro      Jaro-Winkler distance\n");
  FOR k := 0 TO 2 DO
    WITH a = ARRAY [0 .. 2] OF TEXT {"MARTHA", "DIXON", "JELLYFISH"}[k],
         b = ARRAY [0 .. 2] OF TEXT {"MARHTA", "DICKSONX", "SMELLYFISH"}[k] DO
      IO.Put (Fmt.Pad (a & " / " & b, 24, ' ', Fmt.Align.Left) & " " & F (Jaro (a, b))
                & "  " & F (1.0D0 - JaroWinkler (a, b)) & "\n")
    END
  END;

  IO.Put ("\nthe nearest words of the dictionary by Jaro-Winkler distance:\n");
  FOR m := 0 TO LAST (Misspelt) DO
    FOR k := 0 TO 2 DO best[k] := -1; dist[k] := 2.0D0 END;
    FOR w := 0 TO LAST (Dictionary) DO
      d := 1.0D0 - JaroWinkler (Misspelt[m], Dictionary[w]);
      (* keep the three nearest, in order; of equal distances the first *)
      FOR k := 0 TO 2 DO
        IF d < dist[k] THEN
          FOR j := 2 TO k + 1 BY -1 DO best[j] := best[j - 1]; dist[j] := dist[j - 1] END;
          best[k] := w;
          dist[k] := d;
          EXIT
        END
      END
    END;
    IO.Put ("  " & Fmt.Pad (Misspelt[m], 11, ' ', Fmt.Align.Left) & ":");
    FOR k := 0 TO 2 DO
      IO.Put ("  " & Dictionary[best[k]] & " " & Fmt.LongReal (dist[k], Fmt.Style.Fix, 4))
    END;
    IO.Put ("\n")
  END
END JaroWinkler.
