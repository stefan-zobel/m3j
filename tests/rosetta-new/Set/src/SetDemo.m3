(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Set: https://rosettacode.org/wiki/Set *)

MODULE SetDemo EXPORTS Main;

IMPORT IO, Fmt, SortedTextIntTbl;

(* Modula-3 has sets of an ordinal type built in, with the operators
   + (union), * (intersection), - (difference), / (symmetric difference),
   <= and < (subset, proper subset), = and #, and IN.

   For a set of any size, of texts here, a sorted table of libm3 serves,
   with the members as its keys. *)

TYPE
  Letter = ['a' .. 'z'];
  Letters = SET OF Letter;

PROCEDURE ShowLetters (name: TEXT; s: Letters) =
  VAR first := TRUE;
  BEGIN
    IO.Put (name & " = {");
    FOR c := FIRST (Letter) TO LAST (Letter) DO
      IF c IN s THEN
        IF NOT first THEN IO.Put (", ") END;
        IO.PutChar (c);
        first := FALSE
      END
    END;
    IO.Put ("}\n")
  END ShowLetters;

PROCEDURE Builtin () =
  VAR
    a := Letters {'a', 'b', 'c', 'd', 'e'};
    b := Letters {'d' .. 'h'};
    c := Letters {'b', 'c'};
  BEGIN
    IO.Put ("Sets of letters, built in:\n");
    ShowLetters ("A", a);
    ShowLetters ("B", b);
    ShowLetters ("C", c);
    IO.Put ("'c' IN A: " & Fmt.Bool ('c' IN a) & ", 'c' IN B: "
              & Fmt.Bool ('c' IN b) & "\n");
    ShowLetters ("A + B", a + b);
    ShowLetters ("A * B", a * b);
    ShowLetters ("A - B", a - b);
    ShowLetters ("A / B", a / b);
    IO.Put ("C <= A: " & Fmt.Bool (c <= a) & ", C < A: " & Fmt.Bool (c < a)
              & ", A <= A: " & Fmt.Bool (a <= a) & ", A < A: "
              & Fmt.Bool (a < a) & ", C <= B: " & Fmt.Bool (c <= b) & "\n");
    IO.Put ("A = B: " & Fmt.Bool (a = b) & ", A * B = B * A: "
              & Fmt.Bool (a * b = b * a) & "\n");
    a := a + Letters {'z'};
    a := a - Letters {'a'};
    ShowLetters ("A with z and without a", a);
    IO.Put ("\n")
  END Builtin;

(* A set of texts. *)

TYPE
  TextSet = SortedTextIntTbl.Default;

PROCEDURE New (READONLY members: ARRAY OF TEXT): TextSet =
  VAR s := NEW (TextSet).init ();
  BEGIN
    FOR i := FIRST (members) TO LAST (members) DO Add (s, members[i]) END;
    RETURN s
  END New;

PROCEDURE Add (s: TextSet; x: TEXT) =
  BEGIN
    EVAL s.put (x, 0)
  END Add;

PROCEDURE Remove (s: TextSet; x: TEXT) =
  VAR v: INTEGER;
  BEGIN
    EVAL s.delete (x, v)
  END Remove;

PROCEDURE Contains (s: TextSet; x: TEXT): BOOLEAN =
  VAR v: INTEGER;
  BEGIN
    RETURN s.get (x, v)
  END Contains;

PROCEDURE Union (a, b: TextSet): TextSet =
  VAR r := NEW (TextSet).init (); it := a.iterate (); k: TEXT; v: INTEGER;
  BEGIN
    WHILE it.next (k, v) DO Add (r, k) END;
    it := b.iterate ();
    WHILE it.next (k, v) DO Add (r, k) END;
    RETURN r
  END Union;

(* The members of a that are (keep = TRUE) or are not in b. *)
PROCEDURE Filter (a, b: TextSet; keep: BOOLEAN): TextSet =
  VAR r := NEW (TextSet).init (); it := a.iterate (); k: TEXT; v: INTEGER;
  BEGIN
    WHILE it.next (k, v) DO
      IF Contains (b, k) = keep THEN Add (r, k) END
    END;
    RETURN r
  END Filter;

PROCEDURE Intersection (a, b: TextSet): TextSet =
  BEGIN
    RETURN Filter (a, b, TRUE)
  END Intersection;

PROCEDURE Difference (a, b: TextSet): TextSet =
  BEGIN
    RETURN Filter (a, b, FALSE)
  END Difference;

PROCEDURE Subset (a, b: TextSet): BOOLEAN =
  BEGIN
    RETURN Difference (a, b).size () = 0
  END Subset;

PROCEDURE Equal (a, b: TextSet): BOOLEAN =
  BEGIN
    RETURN Subset (a, b) AND Subset (b, a)
  END Equal;

PROCEDURE Format (s: TextSet): TEXT =
  VAR r := "{"; it := s.iterateOrdered (); k: TEXT; v: INTEGER; first := TRUE;
  BEGIN
    WHILE it.next (k, v) DO
      IF NOT first THEN r := r & ", " END;
      r := r & k;
      first := FALSE
    END;
    RETURN r & "}"
  END Format;

PROCEDURE Texts () =
  VAR
    a := New (ARRAY OF TEXT {"apple", "banana", "cherry", "date"});
    b := New (ARRAY OF TEXT {"cherry", "date", "elderberry", "fig"});
    c := New (ARRAY OF TEXT {"banana", "apple"});
    d := New (ARRAY OF TEXT {"date", "cherry", "banana", "apple", "apple"});
  BEGIN
    IO.Put ("Sets of texts, in a sorted table:\n");
    IO.Put ("A = " & Format (a) & "\n");
    IO.Put ("B = " & Format (b) & "\n");
    IO.Put ("C = " & Format (c) & "\n");
    IO.Put ("D = " & Format (d) & " (apple given twice)\n");
    IO.Put ("fig in A: " & Fmt.Bool (Contains (a, "fig")) & ", fig in B: "
              & Fmt.Bool (Contains (b, "fig")) & "\n");
    IO.Put ("A union B = " & Format (Union (a, b)) & "\n");
    IO.Put ("A intersection B = " & Format (Intersection (a, b)) & "\n");
    IO.Put ("A - B = " & Format (Difference (a, b)) & "\n");
    IO.Put ("B - A = " & Format (Difference (b, a)) & "\n");
    IO.Put ("C subset of A: " & Fmt.Bool (Subset (c, a)) & ", A subset of C: "
              & Fmt.Bool (Subset (a, c)) & "\n");
    IO.Put ("A = D: " & Fmt.Bool (Equal (a, d)) & ", A = B: "
              & Fmt.Bool (Equal (a, b)) & "\n");
    Add (a, "grape");
    Remove (a, "banana");
    Remove (a, "kiwi");
    IO.Put ("A with grape, without banana and kiwi = " & Format (a)
              & ", size " & Fmt.Int (a.size ()) & "\n")
  END Texts;

BEGIN
  Builtin ();
  Texts ()
END SetDemo.
