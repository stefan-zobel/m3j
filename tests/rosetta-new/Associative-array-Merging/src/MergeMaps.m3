(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Associative array/Merging:
   https://rosettacode.org/wiki/Associative_array/Merging *)

MODULE MergeMaps EXPORTS Main;

IMPORT IO, Fmt, TextRefTbl, SortedTextRefTbl;

(* The values are of different types (a text, a number), so the tables map
   texts to REFANY; TYPECASE tells them apart for printing. The merge is a
   new table: the base with the entries of the update put over it. *)

TYPE
  Table = TextRefTbl.T;
  Price = REF LONGREAL;
  Count = REF INTEGER;

PROCEDURE Format (v: REFANY): TEXT =
  BEGIN
    TYPECASE v OF
    | TEXT (t) => RETURN "\"" & t & "\""
    | Price (p) => RETURN Fmt.LongReal (p^, Fmt.Style.Fix, 2)
    | Count (n) => RETURN Fmt.Int (n^)
    ELSE RETURN "?"
    END
  END Format;

PROCEDURE Merge (base, update: Table): Table =
  VAR
    r := NEW (TextRefTbl.Default).init (base.size () + update.size ());
    it: TextRefTbl.Iterator;
    k: TEXT;
    v: REFANY;
  BEGIN
    it := base.iterate ();
    WHILE it.next (k, v) DO EVAL r.put (k, v) END;
    it := update.iterate ();
    WHILE it.next (k, v) DO EVAL r.put (k, v) END;
    RETURN r
  END Merge;

(* A hash table has no order; print the keys sorted. *)
PROCEDURE Show (name: TEXT; t: Table) =
  VAR
    sorted := NEW (SortedTextRefTbl.Default).init ();
    it := t.iterate ();
    k: TEXT;
    v: REFANY;
    first := TRUE;
  BEGIN
    WHILE it.next (k, v) DO EVAL sorted.put (k, v) END;
    IO.Put (Fmt.Pad (name, 7, ' ', Fmt.Align.Left) & "{");
    WITH si = sorted.iterateOrdered () DO
      WHILE si.next (k, v) DO
        IF NOT first THEN IO.Put (", ") END;
        IO.Put (k & ": " & Format (v));
        first := FALSE
      END
    END;
    IO.Put ("}\n")
  END Show;

PROCEDURE P (x: LONGREAL): Price =
  VAR p := NEW (Price);
  BEGIN
    p^ := x;
    RETURN p
  END P;

PROCEDURE C (x: INTEGER): Count =
  VAR c := NEW (Count);
  BEGIN
    c^ := x;
    RETURN c
  END C;

VAR
  base := NEW (TextRefTbl.Default).init ();
  update := NEW (TextRefTbl.Default).init ();
  merged: Table;
  v: REFANY;

BEGIN
  EVAL base.put ("name", "Rocket Skates");
  EVAL base.put ("price", P (12.75D0));
  EVAL base.put ("color", "yellow");

  EVAL update.put ("price", P (15.25D0));
  EVAL update.put ("color", "red");
  EVAL update.put ("year", C (1974));

  merged := Merge (base, update);
  Show ("base", base);
  Show ("update", update);
  Show ("merged", merged);

  (* the merge is a new table: base and update are as they were *)
  IF base.get ("price", v) THEN
    IO.Put ("the price in base is still " & Format (v) & "\n")
  END;
  IO.Put ("sizes: base " & Fmt.Int (base.size ()) & ", update "
            & Fmt.Int (update.size ()) & ", merged "
            & Fmt.Int (merged.size ()) & "\n")
END MergeMaps.
