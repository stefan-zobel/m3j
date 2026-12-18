(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Deepcopy: https://rosettacode.org/wiki/Deepcopy *)

MODULE Deepcopy EXPORTS Main;

IMPORT IO, Fmt, Pickle, TextWr, TextRd, Wr, Rd, Thread, IntRefTbl;

(* Two ways to copy a structure deeply, with shared parts and cycles kept
   as they are: a pickle, written to a text and read back, which works for
   any traced data; and a copy by hand, which maps every node already
   copied (by a number of its own, since a reference has no hash) to its
   copy. *)

<*FATAL Pickle.Error, Wr.Failure, Rd.Failure, Rd.EndOfFile, Thread.Alerted*>

TYPE
  Kind = {Plain, Special};

  Node = REF RECORD
    id: INTEGER;
    name: TEXT;
    kind: Kind;
    weights: ARRAY [0 .. 2] OF LONGREAL;
    tags: REF ARRAY OF TEXT;
    next: Node;          (* the nodes form a ring *)
    partner: Node;       (* another node, may be shared *)
  END;

PROCEDURE PickleCopy (r: REFANY): REFANY =
  VAR wr := TextWr.New ();
  BEGIN
    Pickle.Write (wr, r);
    RETURN Pickle.Read (TextRd.New (TextWr.ToText (wr)))
  END PickleCopy;

PROCEDURE HandCopy (n: Node): Node =
  VAR copies := NEW (IntRefTbl.Default).init ();

  PROCEDURE Copy (n: Node): Node =
    VAR r: REFANY; c: Node;
    BEGIN
      IF n = NIL THEN RETURN NIL END;
      IF copies.get (n.id, r) THEN RETURN r END;
      c := NEW (Node);
      EVAL copies.put (n.id, c);    (* before the parts, for the cycles *)
      c.id := n.id;
      c.name := n.name;             (* a TEXT is immutable: no copy needed *)
      c.kind := n.kind;
      c.weights := n.weights;
      IF n.tags # NIL THEN
        c.tags := NEW (REF ARRAY OF TEXT, NUMBER (n.tags^));
        c.tags^ := n.tags^
      END;
      c.next := Copy (n.next);
      c.partner := Copy (n.partner);
      RETURN c
    END Copy;

  BEGIN
    RETURN Copy (n)
  END HandCopy;

PROCEDURE Describe (title: TEXT; first: Node) =
  VAR n := first;
  BEGIN
    IO.Put (title & "\n");
    REPEAT
      IO.Put ("  " & Fmt.Int (n.id) & " " & n.name);
      IF n.kind = Kind.Special THEN IO.Put (" (special)") END;
      IO.Put (", weights " & Fmt.LongReal (n.weights[0]) & " "
                & Fmt.LongReal (n.weights[1]) & " "
                & Fmt.LongReal (n.weights[2]));
      IF n.tags # NIL THEN
        IO.Put (", tags");
        FOR i := 0 TO LAST (n.tags^) DO IO.Put (" " & n.tags[i]) END
      END;
      IF n.partner # NIL THEN IO.Put (", partner " & n.partner.name) END;
      IO.Put ("\n");
      n := n.next
    UNTIL n = first
  END Describe;

(* Whether the copy has the shape of the original: the same ring, the same
   sharing of partners, and no node in common with it. *)
PROCEDURE SameShape (a, b: Node): BOOLEAN =
  VAR x := a; y := b;
  BEGIN
    REPEAT
      IF x = y THEN RETURN FALSE END;
      IF x.tags # NIL AND x.tags = y.tags THEN RETURN FALSE END;
      IF (x.partner = NIL) # (y.partner = NIL) THEN RETURN FALSE END;
      IF x.partner # NIL AND x.partner.id # y.partner.id THEN RETURN FALSE END;
      x := x.next;
      y := y.next;
      IF (x = a) # (y = b) THEN RETURN FALSE END
    UNTIL x = a;
    RETURN TRUE
  END SameShape;

PROCEDURE Build (): Node =
  VAR a, b, c: Node;
  BEGIN
    (* the weights are assigned apart: cm3 refuses an array constructor
       bound in NEW after another field *)
    a := NEW (Node, id := 1, name := "alpha", kind := Kind.Plain);
    a.weights := ARRAY [0 .. 2] OF LONGREAL {1.5D0, 2.5D0, 3.5D0};
    b := NEW (Node, id := 2, name := "beta", kind := Kind.Special);
    b.weights := ARRAY [0 .. 2] OF LONGREAL {0.25D0, 0.0D0, -1.0D0};
    c := NEW (Node, id := 3, name := "gamma", kind := Kind.Plain);
    c.weights := ARRAY [0 .. 2] OF LONGREAL {1.0D10, 1.0D-10, 0.0D0};
    a.tags := NEW (REF ARRAY OF TEXT, 2);
    a.tags[0] := "first";
    a.tags[1] := "red";
    c.tags := NEW (REF ARRAY OF TEXT, 1);
    c.tags[0] := "blue";
    a.next := b; b.next := c; c.next := a;
    a.partner := c; b.partner := c; c.partner := c;
    RETURN a
  END Build;

PROCEDURE Change (n: Node) =
  BEGIN
    n.name := "ALPHA";
    n.weights[0] := 99.0D0;
    n.tags[1] := "green";
    n.next.kind := Kind.Plain;
    n.next.partner := n
  END Change;

VAR
  original := Build ();
  byPickle: Node := PickleCopy (original);
  byHand := HandCopy (original);

BEGIN
  IO.Put ("copy by pickle has the shape of the original: "
            & Fmt.Bool (SameShape (original, byPickle)) & "\n");
  IO.Put ("copy by hand has the shape of the original: "
            & Fmt.Bool (SameShape (original, byHand)) & "\n");
  IO.Put ("partners shared in the pickle copy: "
            & Fmt.Bool (byPickle.partner = byPickle.next.partner
                          AND byPickle.partner = byPickle.partner.partner)
            & "\n\n");
  Change (original);
  Describe ("The original, changed:", original);
  Describe ("The copy by pickle:", byPickle);
  Describe ("The copy by hand:", byHand)
END Deepcopy.
