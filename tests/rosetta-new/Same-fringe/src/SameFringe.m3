(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Same fringe: https://rosettacode.org/wiki/Same_fringe *)

MODULE SameFringe EXPORTS Main;

IMPORT IO, Fmt, Thread;

(* Two trees have the same fringe if their leaves, read from left to right,
   are the same. Every tree is walked by a generator, a thread that hands
   its leaves over one at a time and waits until the next is wanted; the
   comparison stops at the first difference without walking the rest, and
   then stops the generators. *)

TYPE
  Tree = REF RECORD left, right: Tree := NIL; leaf: INTEGER := 0 END;

PROCEDURE L (v: INTEGER): Tree = BEGIN RETURN NEW (Tree, leaf := v) END L;
PROCEDURE N (a, b: Tree): Tree = BEGIN RETURN NEW (Tree, left := a, right := b) END N;

EXCEPTION Stopped;

TYPE
  Generator = Thread.Closure OBJECT
    tree: Tree;
    mu: MUTEX;
    changed: Thread.Condition;
    full := FALSE;           (* a leaf waits to be taken *)
    finished := FALSE;       (* no more leaves *)
    stop := FALSE;           (* the consumer wants no more *)
    value := 0;
    produced := 0;
  METHODS
    init (t: Tree): Generator := GenInit;
    next (VAR v: INTEGER): BOOLEAN := GenNext;
    cancel () := GenCancel;
  OVERRIDES
    apply := GenRun;
  END;

PROCEDURE GenInit (g: Generator; t: Tree): Generator =
  BEGIN
    g.tree := t;
    g.mu := NEW (MUTEX);
    g.changed := NEW (Thread.Condition);
    RETURN g
  END GenInit;

PROCEDURE Yield (g: Generator; v: INTEGER) RAISES {Stopped} =
  BEGIN
    LOCK g.mu DO
      WHILE g.full AND NOT g.stop DO Thread.Wait (g.mu, g.changed) END;
      IF g.stop THEN RAISE Stopped END;
      g.value := v;
      g.full := TRUE;
      INC (g.produced);
      Thread.Broadcast (g.changed)
    END
  END Yield;

PROCEDURE Walk (g: Generator; t: Tree) RAISES {Stopped} =
  BEGIN
    IF t.left = NIL AND t.right = NIL THEN
      Yield (g, t.leaf)
    ELSE
      IF t.left # NIL THEN Walk (g, t.left) END;
      IF t.right # NIL THEN Walk (g, t.right) END
    END
  END Walk;

PROCEDURE GenRun (g: Generator): REFANY =
  BEGIN
    TRY Walk (g, g.tree) EXCEPT Stopped => END;
    LOCK g.mu DO
      g.finished := TRUE;
      Thread.Broadcast (g.changed)
    END;
    RETURN NIL
  END GenRun;

PROCEDURE GenNext (g: Generator; VAR v: INTEGER): BOOLEAN =
  BEGIN
    LOCK g.mu DO
      WHILE NOT g.full AND NOT g.finished DO Thread.Wait (g.mu, g.changed) END;
      IF NOT g.full THEN RETURN FALSE END;
      v := g.value;
      g.full := FALSE;
      Thread.Broadcast (g.changed);
      RETURN TRUE
    END
  END GenNext;

PROCEDURE GenCancel (g: Generator) =
  BEGIN
    LOCK g.mu DO
      g.stop := TRUE;
      Thread.Broadcast (g.changed)
    END
  END GenCancel;

PROCEDURE Compare (title: TEXT; a, b: Tree) =
  VAR
    ga := NEW (Generator).init (a);
    gb := NEW (Generator).init (b);
    ta := Thread.Fork (ga);
    tb := Thread.Fork (gb);
    va, vb: INTEGER;
    moreA, moreB: BOOLEAN;
    compared := 0;
    same: BOOLEAN;
  BEGIN
    LOOP
      moreA := ga.next (va);
      moreB := gb.next (vb);
      IF NOT moreA OR NOT moreB THEN same := moreA = moreB; EXIT END;
      INC (compared);
      IF va # vb THEN same := FALSE; EXIT END
    END;
    ga.cancel ();
    gb.cancel ();
    EVAL Thread.Join (ta);
    EVAL Thread.Join (tb);
    IO.Put (title & ": ");
    IF same THEN IO.Put ("the same fringe") ELSE IO.Put ("different fringes") END;
    IO.Put (", " & Fmt.Int (compared) & " leaves compared\n")
  END Compare;

(* A tree of the leaves lo .. hi, of the given shape. *)
PROCEDURE Build (lo, hi: INTEGER; leftHeavy: BOOLEAN): Tree =
  VAR mid: INTEGER;
  BEGIN
    IF lo = hi THEN RETURN L (lo) END;
    IF leftHeavy THEN mid := hi - 1 ELSE mid := (lo + hi) DIV 2 END;
    RETURN N (Build (lo, mid, leftHeavy), Build (mid + 1, hi, leftHeavy))
  END Build;

VAR t1, t2, t3, t4: Tree;

BEGIN
  t1 := N (L (1), N (L (2), N (L (3), N (L (4), L (5)))));
  t2 := N (N (N (N (L (1), L (2)), L (3)), L (4)), L (5));
  t3 := N (N (L (1), L (2)), N (L (3), N (L (4), L (6))));
  t4 := N (L (1), N (L (2), L (3)));
  Compare ("a list and the same leaves to the left", t1, t2);
  Compare ("different last leaves", t1, t3);
  Compare ("a fringe that is a prefix of the other", t1, t4);
  Compare ("a balanced and a left-leaning tree of 1 to 100",
           Build (1, 100, FALSE), Build (1, 100, TRUE));
  t3 := Build (1, 100, TRUE);
  (* change one leaf near the start: the comparison stops early *)
  VAR n := t3; BEGIN
    WHILE n.left # NIL DO n := n.left END;
    n.leaf := 0
  END;
  Compare ("1 to 100 and the same with the first leaf changed",
           Build (1, 100, FALSE), t3)
END SameFringe.
