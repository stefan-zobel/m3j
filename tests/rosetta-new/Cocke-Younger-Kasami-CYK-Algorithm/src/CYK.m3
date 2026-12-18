(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Cocke-Younger-Kasami (CYK) Algorithm:
   https://rosettacode.org/wiki/Cocke%E2%80%93Younger%E2%80%93Kasami_(CYK)_Algorithm *)

MODULE CYK EXPORTS Main;

IMPORT IO, Text;

(* A grammar in Chomsky normal form: every rule is A -> B C or A -> word.
   P[len, start] is the set of nonterminals that derive the words
   start .. start + len - 1; a sentence is in the language when S is in
   the set of the whole sentence. A derivation is read back from the
   table as a bracketed tree. *)

TYPE
  NT = {S, NP, VP, PP, V, P, N, Det};
  NTs = SET OF NT;
  Binary = RECORD a, b, c: NT END;            (* a -> b c *)
  Lexical = RECORD a: NT; word: TEXT END;     (* a -> word *)

CONST
  Names = ARRAY NT OF TEXT {"S", "NP", "VP", "PP", "V", "P", "N", "Det"};
  Rules = ARRAY OF Binary {
    Binary {NT.S, NT.NP, NT.VP},
    Binary {NT.VP, NT.VP, NT.PP},
    Binary {NT.VP, NT.V, NT.NP},
    Binary {NT.PP, NT.P, NT.NP},
    Binary {NT.NP, NT.Det, NT.N}};
  Words = ARRAY OF Lexical {
    Lexical {NT.VP, "eats"}, Lexical {NT.NP, "she"}, Lexical {NT.V, "eats"},
    Lexical {NT.P, "with"}, Lexical {NT.P, "in"}, Lexical {NT.N, "fish"},
    Lexical {NT.N, "fork"}, Lexical {NT.N, "spoon"}, Lexical {NT.Det, "a"},
    Lexical {NT.Det, "the"}};

TYPE Table = REF ARRAY OF ARRAY OF NTs;    (* [len, start] *)

PROCEDURE Split (sentence: TEXT): REF ARRAY OF TEXT =
  VAR words := NEW (REF ARRAY OF TEXT, Text.Length (sentence) + 1); n := 0; i := 0; j: INTEGER;
      r: REF ARRAY OF TEXT;
  BEGIN
    WHILE i < Text.Length (sentence) DO
      j := i;
      WHILE j < Text.Length (sentence) AND Text.GetChar (sentence, j) # ' ' DO INC (j) END;
      IF j > i THEN words[n] := Text.Sub (sentence, i, j - i); INC (n) END;
      i := j + 1
    END;
    r := NEW (REF ARRAY OF TEXT, n);
    r^ := SUBARRAY (words^, 0, n);
    RETURN r
  END Split;

PROCEDURE Parse (READONLY w: ARRAY OF TEXT): Table =
  VAR n := NUMBER (w); p := NEW (Table, n + 1, n);
  BEGIN
    FOR len := 0 TO n DO
      FOR s := 0 TO n - 1 DO p[len, s] := NTs {} END
    END;
    FOR s := 0 TO n - 1 DO
      FOR r := 0 TO LAST (Words) DO
        IF Text.Equal (Words[r].word, w[s]) THEN
          p[1, s] := p[1, s] + NTs {Words[r].a}
        END
      END
    END;
    FOR len := 2 TO n DO
      FOR s := 0 TO n - len DO
        FOR left := 1 TO len - 1 DO
          FOR r := 0 TO LAST (Rules) DO
            IF Rules[r].b IN p[left, s] AND Rules[r].c IN p[len - left, s + left] THEN
              p[len, s] := p[len, s] + NTs {Rules[r].a}
            END
          END
        END
      END
    END;
    RETURN p
  END Parse;

PROCEDURE Tree (p: Table; READONLY w: ARRAY OF TEXT; a: NT; len, s: INTEGER): TEXT =
  BEGIN
    IF len = 1 THEN RETURN "(" & Names[a] & " " & w[s] & ")" END;
    FOR left := 1 TO len - 1 DO
      FOR r := 0 TO LAST (Rules) DO
        IF Rules[r].a = a AND Rules[r].b IN p[left, s]
           AND Rules[r].c IN p[len - left, s + left] THEN
          RETURN "(" & Names[a] & " " & Tree (p, w, Rules[r].b, left, s) & " "
                   & Tree (p, w, Rules[r].c, len - left, s + left) & ")"
        END
      END
    END;
    RETURN "?"
  END Tree;

PROCEDURE FormatSet (s: NTs): TEXT =
  VAR r := "";
  BEGIN
    FOR a := FIRST (NT) TO LAST (NT) DO
      IF a IN s THEN
        IF Text.Length (r) > 0 THEN r := r & "," END;
        r := r & Names[a]
      END
    END;
    IF Text.Length (r) = 0 THEN r := "-" END;
    RETURN r
  END FormatSet;

PROCEDURE Trim (t: TEXT): TEXT =
  VAR n := Text.Length (t);
  BEGIN
    WHILE n > 0 AND Text.GetChar (t, n - 1) = ' ' DO DEC (n) END;
    RETURN Text.Sub (t, 0, n)
  END Trim;

PROCEDURE Show (sentence: TEXT; table: BOOLEAN) =
  VAR w := Split (sentence); n := NUMBER (w^); p := Parse (w^); line: TEXT;
  BEGIN
    IO.Put ("\"" & sentence & "\": ");
    IF NT.S IN p[n, 0] THEN
      IO.Put ("in the language\n  " & Tree (p, w^, NT.S, n, 0) & "\n")
    ELSE
      IO.Put ("not in the language\n")
    END;
    IF table THEN
      FOR len := n TO 1 BY -1 DO
        line := "";
        FOR s := 0 TO n - len DO line := line & Text.Sub (FormatSet (p[len, s]) & "         ", 0, 9) END;
        IO.Put ("  " & Trim (line) & "\n")
      END;
      line := "";
      FOR s := 0 TO n - 1 DO line := line & Text.Sub (w[s] & "         ", 0, 9) END;
      IO.Put ("  " & Trim (line) & "\n")
    END
  END Show;

BEGIN
  Show ("she eats a fish with a fork", TRUE);
  Show ("she eats", FALSE);
  Show ("she eats the fish in a fork with a spoon", FALSE);
  Show ("the fork eats she", FALSE);
  Show ("she a fish eats", FALSE);
  Show ("with a fork she eats", FALSE)
END CYK.
