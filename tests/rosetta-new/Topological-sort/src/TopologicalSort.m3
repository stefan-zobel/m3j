(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Topological sort: https://rosettacode.org/wiki/Topological_sort *)

MODULE TopologicalSort EXPORTS Main;

IMPORT IO, Fmt, Text, TextIntTbl, TextSeq;

(* Kahn's algorithm: the libraries that depend on nothing (left) are
   compiled first; compiling one may leave others with nothing left to
   wait for. Of the libraries that are ready, the least by name goes
   first, so that the order is always the same. A dependency of a library
   on itself is ignored; libraries in a cycle are reported. *)

CONST
  Data = ARRAY OF TEXT {
    "des_system_lib   std synopsys std_cell_lib des_system_lib dw02 dw01 ramlib ieee",
    "dw01             ieee dw01 dware gtech",
    "dw02             ieee dw02 dware",
    "dw03             std synopsys dware dw03 dw02 dw01 ieee gtech",
    "dw04             dw04 ieee dw01 dware gtech",
    "dw05             dw05 ieee dware",
    "dw06             dw06 ieee dware",
    "dw07             ieee dware",
    "dware            ieee dware",
    "gtech            ieee gtech",
    "ramlib           std ieee",
    "std_cell_lib     ieee std_cell_lib",
    "synopsys"};

TYPE
  Graph = RECORD
    names: TextSeq.T;               (* the libraries, by number *)
    index: TextIntTbl.T;            (* the number of a name *)
    dependents: REF ARRAY OF TextSeq.T := NIL;
    waiting: REF ARRAY OF INTEGER := NIL;  (* dependencies not yet compiled *)
  END;

PROCEDURE Number (VAR g: Graph; name: TEXT): INTEGER =
  VAR i: INTEGER;
  BEGIN
    IF NOT g.index.get (name, i) THEN
      i := g.names.size ();
      g.names.addhi (name);
      EVAL g.index.put (name, i)
    END;
    RETURN i
  END Number;

PROCEDURE Words (line: TEXT): TextSeq.T =
  VAR s := NEW (TextSeq.T).init (); i := 0; j: INTEGER; n := Text.Length (line);
  BEGIN
    WHILE i < n DO
      WHILE i < n AND Text.GetChar (line, i) = ' ' DO INC (i) END;
      j := i;
      WHILE j < n AND Text.GetChar (line, j) # ' ' DO INC (j) END;
      IF j > i THEN s.addhi (Text.Sub (line, i, j - i)) END;
      i := j
    END;
    RETURN s
  END Words;

PROCEDURE Build (READONLY data: ARRAY OF TEXT): Graph =
  VAR g: Graph; w: TextSeq.T; lib, dep: INTEGER;
      pairs := NEW (TextSeq.T).init ();
  BEGIN
    g.names := NEW (TextSeq.T).init ();
    g.index := NEW (TextIntTbl.Default).init ();
    FOR l := 0 TO LAST (data) DO
      w := Words (data[l]);
      lib := Number (g, w.get (0));
      FOR k := 1 TO w.size () - 1 DO
        dep := Number (g, w.get (k));
        IF dep # lib THEN
          pairs.addhi (w.get (k));     (* dep, then lib *)
          pairs.addhi (w.get (0))
        END
      END
    END;
    g.dependents := NEW (REF ARRAY OF TextSeq.T, g.names.size ());
    g.waiting := NEW (REF ARRAY OF INTEGER, g.names.size ());
    FOR i := 0 TO g.names.size () - 1 DO
      g.dependents[i] := NEW (TextSeq.T).init ();
      g.waiting[i] := 0
    END;
    FOR k := 0 TO pairs.size () - 1 BY 2 DO
      dep := Number (g, pairs.get (k));
      lib := Number (g, pairs.get (k + 1));
      g.dependents[dep].addhi (pairs.get (k + 1));
      INC (g.waiting[lib])
    END;
    RETURN g
  END Build;

PROCEDURE Sort (VAR g: Graph) =
  VAR
    n := g.names.size ();
    done := NEW (REF ARRAY OF BOOLEAN, n);
    count := 0;
    best: INTEGER;
    first := TRUE;
  BEGIN
    FOR i := 0 TO n - 1 DO done[i] := FALSE END;
    IO.Put ("order:");
    LOOP
      best := -1;
      FOR i := 0 TO n - 1 DO
        IF NOT done[i] AND g.waiting[i] = 0
           AND (best = -1 OR Text.Compare (g.names.get (i), g.names.get (best)) < 0) THEN
          best := i
        END
      END;
      IF best = -1 THEN EXIT END;
      done[best] := TRUE;
      INC (count);
      IO.Put (" " & g.names.get (best));
      WITH d = g.dependents[best] DO
        FOR k := 0 TO d.size () - 1 DO DEC (g.waiting[Number (g, d.get (k))]) END
      END
    END;
    IO.Put ("\n");
    IF count < n THEN
      IO.Put ("not orderable (in a cycle or behind one):");
      FOR i := 0 TO n - 1 DO
        IF NOT done[i] THEN
          IF NOT first THEN IO.Put (",") END;
          IO.Put (" " & g.names.get (i));
          first := FALSE
        END
      END;
      IO.Put ("\n")
    END;
    IO.Put (Fmt.Int (count) & " of " & Fmt.Int (n) & " libraries ordered\n")
  END Sort;

VAR
  g: Graph;
  cyclic := NEW (REF ARRAY OF TEXT, NUMBER (Data));

BEGIN
  g := Build (Data);
  Sort (g);

  IO.Put ("\nWith dw01 depending on dw04 too:\n");
  cyclic^ := Data;
  cyclic[1] := "dw01             ieee dw01 dware gtech dw04";
  g := Build (cyclic^);
  Sort (g)
END TopologicalSort.
