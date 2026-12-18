(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Parallel calculations:
   https://rosettacode.org/wiki/Parallel_calculations *)

MODULE ParallelCalculations EXPORTS Main;

IMPORT IO, Fmt, Thread;

(* Every number is factorized in a thread of its own; the result of a
   thread comes back from Thread.Join. The number with the largest least
   prime factor is reported with its factors. The results are taken in the
   order of the numbers, so the output does not depend on which thread
   finishes first. *)

TYPE
  Factors = REF RECORD n: INTEGER; f: ARRAY [0 .. 63] OF INTEGER; count := 0 END;

  Job = Thread.Closure OBJECT n: INTEGER OVERRIDES apply := Factorize END;

PROCEDURE Factorize (j: Job): REFANY =
  VAR r := NEW (Factors, n := j.n); m := j.n; d := 2;
  BEGIN
    WHILE d * d <= m DO
      WHILE m MOD d = 0 DO r.f[r.count] := d; INC (r.count); m := m DIV d END;
      INC (d)
    END;
    IF m > 1 THEN r.f[r.count] := m; INC (r.count) END;
    RETURN r
  END Factorize;

CONST
  Numbers = ARRAY OF INTEGER {12757923, 12878611, 12878893, 12757923, 15808973,
                              15780709, 197622519, 1000036000099};

VAR
  threads: ARRAY [0 .. LAST (Numbers)] OF Thread.T;
  r, best: Factors := NIL;

BEGIN
  FOR i := 0 TO LAST (Numbers) DO threads[i] := Thread.Fork (NEW (Job, n := Numbers[i])) END;
  FOR i := 0 TO LAST (Numbers) DO
    r := Thread.Join (threads[i]);
    IO.Put (Fmt.Pad (Fmt.Int (r.n), 20) & " =");
    FOR k := 0 TO r.count - 1 DO
      IF k > 0 THEN IO.Put (" *") END;
      IO.Put (" " & Fmt.Int (r.f[k]))
    END;
    IO.Put ("\n");
    IF best = NIL OR r.f[0] > best.f[0] THEN best := r END
  END;
  IO.Put ("the largest least prime factor: " & Fmt.Int (best.f[0]) & ", of "
            & Fmt.Int (best.n) & "\n")
END ParallelCalculations.
