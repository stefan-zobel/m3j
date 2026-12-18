(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Quine-McCluskey algorithm:
   https://rosettacode.org/wiki/Quine%E2%80%93McCluskey_algorithm *)

MODULE QuineMcCluskey EXPORTS Main;

IMPORT IO, Fmt, Text, Word;

(* An implicant is a value and a mask of the variables it does not depend
   on. Implicants that differ in one variable are combined, round after
   round, starting from the minterms and the don't-cares; those never
   combined are the prime implicants. A cover of the minterms (not of the
   don't-cares) by the fewest prime implicants, of the fewest literals if
   several, is then found by trying the sets of prime implicants in order
   of size. *)

CONST MaxImpl = 256;

TYPE
  Impl = RECORD value, mask: Word.T END;
  Impls = RECORD a: ARRAY [0 .. MaxImpl - 1] OF Impl; n := 0 END;

PROCEDURE Add (VAR s: Impls; READONLY x: Impl) =
  BEGIN
    FOR i := 0 TO s.n - 1 DO
      IF s.a[i] = x THEN RETURN END
    END;
    s.a[s.n] := x;
    INC (s.n)
  END Add;

PROCEDURE Bits (x: Word.T): CARDINAL =
  VAR c := 0;
  BEGIN
    WHILE x # 0 DO INC (c, Word.And (x, 1)); x := Word.RightShift (x, 1) END;
    RETURN c
  END Bits;

PROCEDURE Covers (READONLY p: Impl; m: Word.T): BOOLEAN =
  BEGIN
    RETURN Word.And (m, Word.Not (p.mask)) = p.value
  END Covers;

PROCEDURE Format (READONLY p: Impl; vars: CARDINAL): TEXT =
  VAR s := "";
  BEGIN
    FOR i := vars - 1 TO 0 BY -1 DO
      IF Word.Extract (p.mask, i, 1) = 1 THEN
        (* not used *)
      ELSE
        s := s & Text.FromChar (VAL (ORD ('A') + vars - 1 - i, CHAR));
        IF Word.Extract (p.value, i, 1) = 0 THEN s := s & "'" END
      END
    END;
    IF Text.Length (s) = 0 THEN s := "1" END;
    RETURN s
  END Format;

PROCEDURE Pattern (READONLY p: Impl; vars: CARDINAL): TEXT =
  VAR s := "";
  BEGIN
    FOR i := vars - 1 TO 0 BY -1 DO
      IF Word.Extract (p.mask, i, 1) = 1 THEN s := s & "-"
      ELSIF Word.Extract (p.value, i, 1) = 1 THEN s := s & "1"
      ELSE s := s & "0"
      END
    END;
    RETURN s
  END Pattern;

PROCEDURE Minimize (vars: CARDINAL; READONLY minterms, dontcares: ARRAY OF INTEGER) =
  VAR
    cur, next, primes: Impls;
    used: ARRAY [0 .. MaxImpl - 1] OF BOOLEAN;
    d: Word.T;
    best: REF ARRAY OF INTEGER := NIL;
    bestLiterals := LAST (INTEGER);
    choice: ARRAY [0 .. 15] OF INTEGER;
    found := FALSE;
    s := "";

  PROCEDURE Try (k, start, size: CARDINAL) =
    VAR ok: BOOLEAN; lits: INTEGER;
    BEGIN
      IF k = size THEN
        FOR m := 0 TO LAST (minterms) DO
          ok := FALSE;
          FOR i := 0 TO size - 1 DO
            IF Covers (primes.a[choice[i]], minterms[m]) THEN ok := TRUE END
          END;
          IF NOT ok THEN RETURN END
        END;
        lits := 0;
        FOR i := 0 TO size - 1 DO INC (lits, vars - Bits (primes.a[choice[i]].mask)) END;
        IF lits < bestLiterals THEN
          bestLiterals := lits;
          best := NEW (REF ARRAY OF INTEGER, size);
          best^ := SUBARRAY (choice, 0, size)
        END;
        found := TRUE;
        RETURN
      END;
      FOR i := start TO primes.n - 1 DO
        choice[k] := i;
        Try (k + 1, i + 1, size)
      END
    END Try;

  BEGIN
    FOR i := 0 TO LAST (minterms) DO Add (cur, Impl {minterms[i], 0}) END;
    FOR i := 0 TO LAST (dontcares) DO Add (cur, Impl {dontcares[i], 0}) END;
    WHILE cur.n > 0 DO
      next.n := 0;
      FOR i := 0 TO cur.n - 1 DO used[i] := FALSE END;
      FOR i := 0 TO cur.n - 1 DO
        FOR j := i + 1 TO cur.n - 1 DO
          IF cur.a[i].mask = cur.a[j].mask THEN
            d := Word.Xor (cur.a[i].value, cur.a[j].value);
            IF Bits (d) = 1 THEN
              Add (next, Impl {Word.And (cur.a[i].value, Word.Not (d)), Word.Or (cur.a[i].mask, d)});
              used[i] := TRUE;
              used[j] := TRUE
            END
          END
        END
      END;
      FOR i := 0 TO cur.n - 1 DO
        IF NOT used[i] THEN Add (primes, cur.a[i]) END
      END;
      cur := next
    END;

    IO.Put ("minterms:");
    FOR i := 0 TO LAST (minterms) DO IO.Put (" " & Fmt.Int (minterms[i])) END;
    IF NUMBER (dontcares) > 0 THEN
      IO.Put (", don't cares:");
      FOR i := 0 TO LAST (dontcares) DO IO.Put (" " & Fmt.Int (dontcares[i])) END
    END;
    IO.Put ("\nprime implicants:");
    FOR i := 0 TO primes.n - 1 DO
      IO.Put (" " & Pattern (primes.a[i], vars) & " (" & Format (primes.a[i], vars) & ")")
    END;
    IO.Put ("\n");
    FOR size := 1 TO primes.n DO
      IF NOT found THEN Try (0, 0, size) END
    END;
    FOR i := 0 TO LAST (best^) DO
      IF i > 0 THEN s := s & " + " END;
      s := s & Format (primes.a[best[i]], vars)
    END;
    IO.Put ("minimal: " & s & "\n\n")
  END Minimize;

BEGIN
  (* the example of Wikipedia: f(A,B,C,D) = m(4,8,10,11,12,15) + d(9,14) *)
  Minimize (4, ARRAY OF INTEGER {4, 8, 10, 11, 12, 15}, ARRAY OF INTEGER {9, 14});
  Minimize (4, ARRAY OF INTEGER {0, 1, 2, 5, 6, 7, 8, 9, 10, 14}, ARRAY OF INTEGER {});
  Minimize (3, ARRAY OF INTEGER {0, 1, 2, 3, 4, 5, 6, 7}, ARRAY OF INTEGER {});
  Minimize (3, ARRAY OF INTEGER {1, 2, 4, 7}, ARRAY OF INTEGER {});
  Minimize (5, ARRAY OF INTEGER {0, 2, 5, 7, 8, 10, 13, 15, 16, 18, 21, 23, 24, 26, 29, 31},
            ARRAY OF INTEGER {})
END QuineMcCluskey.
