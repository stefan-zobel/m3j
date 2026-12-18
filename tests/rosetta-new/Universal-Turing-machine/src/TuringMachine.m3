(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Universal Turing machine:
   https://rosettacode.org/wiki/Universal_Turing_machine *)

MODULE TuringMachine EXPORTS Main;

IMPORT IO, Fmt, Text;

(* A machine is given as text, a rule per line:
     state symbol write move next
   with the move L, R or N (stay). The states and symbols are names; the
   first rule's state is the initial one, the state "halt" stops. The rules
   are compiled into a table indexed by state and symbol. The tape grows
   to both sides as needed; it is shown around the head while the machine
   runs if it runs only a few steps. *)

CONST MaxNames = 32;

TYPE
  Rule = RECORD defined := FALSE; write, next: INTEGER; move: [-1 .. 1] END;

  Machine = REF RECORD
    states, symbols: ARRAY [0 .. MaxNames - 1] OF TEXT;
    nStates, nSymbols := 0;
    rules: ARRAY [0 .. MaxNames - 1], [0 .. MaxNames - 1] OF Rule;
    blank, halt: INTEGER;
  END;

PROCEDURE Lookup (VAR names: ARRAY OF TEXT; VAR n: INTEGER; name: TEXT): INTEGER =
  BEGIN
    FOR i := 0 TO n - 1 DO
      IF Text.Equal (names[i], name) THEN RETURN i END
    END;
    names[n] := name;
    INC (n);
    RETURN n - 1
  END Lookup;

PROCEDURE Words (line: TEXT; VAR w: ARRAY OF TEXT): CARDINAL =
  VAR i := 0; j: INTEGER; n := 0;
  BEGIN
    WHILE i < Text.Length (line) DO
      WHILE i < Text.Length (line) AND Text.GetChar (line, i) = ' ' DO INC (i) END;
      j := i;
      WHILE j < Text.Length (line) AND Text.GetChar (line, j) # ' ' DO INC (j) END;
      IF j > i THEN w[n] := Text.Sub (line, i, j - i); INC (n) END;
      i := j
    END;
    RETURN n
  END Words;

PROCEDURE Compile (blank: TEXT; READONLY rules: ARRAY OF TEXT): Machine =
  VAR m := NEW (Machine); w: ARRAY [0 .. 4] OF TEXT; s, c: INTEGER;
  BEGIN
    m.blank := Lookup (m.symbols, m.nSymbols, blank);
    FOR i := 0 TO LAST (rules) DO
      EVAL Words (rules[i], w);
      s := Lookup (m.states, m.nStates, w[0]);
      c := Lookup (m.symbols, m.nSymbols, w[1]);
      WITH r = m.rules[s, c] DO
        r.defined := TRUE;
        r.write := Lookup (m.symbols, m.nSymbols, w[2]);
        CASE Text.GetChar (w[3], 0) OF
        | 'L' => r.move := -1
        | 'R' => r.move := 1
        ELSE r.move := 0
        END;
        r.next := Lookup (m.states, m.nStates, w[4])
      END
    END;
    m.halt := Lookup (m.states, m.nStates, "halt");
    RETURN m
  END Compile;

PROCEDURE Run (title, blank: TEXT; READONLY rules: ARRAY OF TEXT; input: TEXT;
               trace: BOOLEAN) =
  VAR
    m := Compile (blank, rules);
    tape := NEW (REF ARRAY OF INTEGER, 64);
    lo, hi: INTEGER;               (* the part of the tape used *)
    origin := 32;                  (* the place of tape position 0 *)
    head := 0;
    state := 0;
    steps := 0;
    count := 0;
    w: ARRAY [0 .. 0] OF TEXT;
    bigger: REF ARRAY OF INTEGER;

  PROCEDURE Show () =
    VAR s := Fmt.Pad (m.states[state], 6, ' ', Fmt.Align.Left) & " "; n: INTEGER;
    BEGIN
      FOR p := lo TO hi DO
        IF p = head THEN s := s & "[" & m.symbols[tape[p + origin]] & "]"
        ELSE s := s & " " & m.symbols[tape[p + origin]] & " "
        END
      END;
      n := Text.Length (s);
      WHILE Text.GetChar (s, n - 1) = ' ' DO DEC (n) END;
      IO.Put ("  " & Text.Sub (s, 0, n) & "\n")
    END Show;

  BEGIN
    FOR i := 0 TO LAST (tape^) DO tape[i] := m.blank END;
    lo := 0;
    hi := Text.Length (input) - 1;
    FOR i := 0 TO Text.Length (input) - 1 DO
      EVAL Words (Text.Sub (input, i, 1), w);
      tape[i + origin] := Lookup (m.symbols, m.nSymbols, w[0])
    END;
    IF hi < 0 THEN hi := 0 END;
    IO.Put (title & "\n");
    WHILE state # m.halt DO
      IF trace THEN Show () END;
      WITH r = m.rules[state, tape[head + origin]] DO
        IF NOT r.defined THEN IO.Put ("  no rule: stuck\n"); EXIT END;
        tape[head + origin] := r.write;
        INC (head, r.move);
        state := r.next
      END;
      INC (steps);
      IF head + origin < 0 OR head + origin > LAST (tape^) THEN
        (* the tape grows on both sides *)
        bigger := NEW (REF ARRAY OF INTEGER, 2 * NUMBER (tape^));
        FOR i := 0 TO LAST (bigger^) DO bigger[i] := m.blank END;
        SUBARRAY (bigger^, NUMBER (tape^) DIV 2, NUMBER (tape^)) := tape^;
        INC (origin, NUMBER (tape^) DIV 2);
        tape := bigger
      END;
      lo := MIN (lo, head);
      hi := MAX (hi, head)
    END;
    IF trace THEN Show () END;
    FOR p := lo TO hi DO
      IF tape[p + origin] # m.blank THEN INC (count) END
    END;
    IO.Put ("  halted after " & Fmt.Int (steps) & " steps, " & Fmt.Int (count)
              & " non-blank symbols on a tape of " & Fmt.Int (hi - lo + 1) & " cells\n\n")
  END Run;

BEGIN
  Run ("Simple incrementer", "B",
       ARRAY OF TEXT {"q0 1 1 R q0", "q0 B 1 N halt"}, "111", TRUE);
  Run ("Three-state busy beaver", "0",
       ARRAY OF TEXT {"a 0 1 R b", "a 1 1 L c", "b 0 1 L a", "b 1 1 R b",
                      "c 0 1 L b", "c 1 1 N halt"}, "", TRUE);
  Run ("Sorting machine (a's before b's)", "0",
       ARRAY OF TEXT {"A 1 1 R A", "A 2 3 R B", "A 0 0 L E", "B 1 1 R B", "B 2 2 R B",
                      "B 0 0 L C", "C 1 2 L D", "C 2 2 L C", "C 3 2 L E", "D 1 1 L D",
                      "D 2 2 L D", "D 3 1 R A", "E 1 1 L E", "E 0 0 R halt"},
       "2212112122", TRUE);
  Run ("Five-state probable busy beaver", "0",
       ARRAY OF TEXT {"A 0 1 R B", "A 1 1 L C", "B 0 1 R C", "B 1 1 R B",
                      "C 0 1 R D", "C 1 0 L E", "D 0 1 L A", "D 1 1 L D",
                      "E 0 1 N halt", "E 1 0 L A"}, "", FALSE)
END TuringMachine.
