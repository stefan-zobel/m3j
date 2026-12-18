(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task K-d tree: https://rosettacode.org/wiki/K-d_tree *)

MODULE KdTree EXPORTS Main;

IMPORT IO, Fmt, Word;

CONST MaxDim = 3;

TYPE
  Point = ARRAY [0 .. MaxDim - 1] OF LONGREAL;
  Points = REF ARRAY OF Point;

  Node = REF RECORD
    p: Point;
    left, right: Node := NIL;
  END;

  Tree = RECORD
    dim: CARDINAL;
    root: Node;
  END;

  Result = RECORD
    nearest: Point;
    dist2: LONGREAL;
    visited: CARDINAL;
  END;

PROCEDURE Dist2 (READONLY a, b: Point; dim: CARDINAL): LONGREAL =
  VAR s := 0.0D0;
  BEGIN
    FOR i := 0 TO dim - 1 DO s := s + (a[i] - b[i]) * (a[i] - b[i]) END;
    RETURN s
  END Dist2;

(* Put the median of pts[lo .. hi] on axis at its place mid, the smaller
   points before it and the greater after it (quickselect). *)
PROCEDURE Select (pts: Points; lo, hi, mid: INTEGER; axis: CARDINAL) =
  VAR i, j: INTEGER; pivot: LONGREAL; t: Point;
  BEGIN
    WHILE lo < hi DO
      pivot := pts[(lo + hi) DIV 2][axis];
      i := lo;
      j := hi;
      WHILE i <= j DO
        WHILE pts[i][axis] < pivot DO INC (i) END;
        WHILE pts[j][axis] > pivot DO DEC (j) END;
        IF i <= j THEN
          t := pts[i]; pts[i] := pts[j]; pts[j] := t;
          INC (i);
          DEC (j)
        END
      END;
      IF mid <= j THEN
        hi := j
      ELSIF mid >= i THEN
        lo := i
      ELSE
        RETURN
      END
    END
  END Select;

PROCEDURE Build (pts: Points; lo, hi: INTEGER; depth, dim: CARDINAL): Node =
  VAR mid: INTEGER; n: Node;
  BEGIN
    IF lo > hi THEN RETURN NIL END;
    mid := (lo + hi) DIV 2;
    Select (pts, lo, hi, mid, depth MOD dim);
    n := NEW (Node, p := pts[mid]);
    n.left := Build (pts, lo, mid - 1, depth + 1, dim);
    n.right := Build (pts, mid + 1, hi, depth + 1, dim);
    RETURN n
  END Build;

PROCEDURE NewTree (READONLY pts: ARRAY OF Point; dim: CARDINAL): Tree =
  VAR copy := NEW (Points, NUMBER (pts));
  BEGIN
    copy^ := pts;
    RETURN Tree {dim, Build (copy, 0, LAST (pts), 0, dim)}
  END NewTree;

PROCEDURE Search (n: Node; READONLY target: Point; depth, dim: CARDINAL;
                  VAR r: Result) =
  VAR axis: CARDINAL; d, diff: LONGREAL; near, far: Node;
  BEGIN
    IF n = NIL THEN RETURN END;
    INC (r.visited);
    d := Dist2 (n.p, target, dim);
    IF d < r.dist2 THEN r.dist2 := d; r.nearest := n.p END;
    axis := depth MOD dim;
    diff := target[axis] - n.p[axis];
    IF diff <= 0.0D0 THEN near := n.left; far := n.right
    ELSE near := n.right; far := n.left
    END;
    Search (near, target, depth + 1, dim, r);
    (* the other side can only hold a nearer point if the splitting plane
       is nearer than the best so far *)
    IF diff * diff < r.dist2 THEN Search (far, target, depth + 1, dim, r) END
  END Search;

PROCEDURE Nearest (READONLY t: Tree; READONLY target: Point): Result =
  VAR r := Result {nearest := target, dist2 := LAST (LONGREAL), visited := 0};
  BEGIN
    Search (t.root, target, 0, t.dim, r);
    RETURN r
  END Nearest;

PROCEDURE FmtPoint (READONLY p: Point; dim: CARDINAL): TEXT =
  VAR s := "(";
  BEGIN
    FOR i := 0 TO dim - 1 DO
      IF i > 0 THEN s := s & ", " END;
      s := s & Fmt.LongReal (p[i], Fmt.Style.Fix, 4)
    END;
    RETURN s & ")"
  END FmtPoint;

PROCEDURE Report (title: TEXT; READONLY t: Tree; READONLY target: Point) =
  VAR r := Nearest (t, target);
  BEGIN
    IO.Put (title & "\n");
    IO.Put ("  point:            " & FmtPoint (target, t.dim) & "\n");
    IO.Put ("  nearest neighbor: " & FmtPoint (r.nearest, t.dim) & "\n");
    IO.Put ("  distance:         "
              & Fmt.LongReal (Sqrt (r.dist2), Fmt.Style.Fix, 4) & "\n");
    IO.Put ("  nodes visited:    " & Fmt.Int (r.visited) & "\n")
  END Report;

(* Newton's method, so that the result does not depend on a library. *)
PROCEDURE Sqrt (x: LONGREAL): LONGREAL =
  VAR y, z: LONGREAL;
  BEGIN
    IF x <= 0.0D0 THEN RETURN 0.0D0 END;
    y := x;
    IF y < 1.0D0 THEN y := 1.0D0 END;
    LOOP
      z := 0.5D0 * (y + x / y);
      IF z >= y THEN RETURN y END;
      y := z
    END
  END Sqrt;

VAR seed := 1;

PROCEDURE Random (): LONGREAL =
  (* a linear congruential generator, so that every run is the same *)
  BEGIN
    seed := Word.Plus (Word.Times (seed, 6364136223846793005), 1442695040888963407);
    RETURN FLOAT (Word.RightShift (seed, 33) MOD 1000000, LONGREAL) / 1000000.0D0
  END Random;

CONST
  Wiki = ARRAY OF Point {
    Point {2.0D0, 3.0D0, 0.0D0}, Point {5.0D0, 4.0D0, 0.0D0},
    Point {9.0D0, 6.0D0, 0.0D0}, Point {4.0D0, 7.0D0, 0.0D0},
    Point {8.0D0, 1.0D0, 0.0D0}, Point {7.0D0, 2.0D0, 0.0D0}};

VAR
  many: Points;
  tree: Tree;
  target: Point;
  best: LONGREAL;
  bad := 0;
  visited := 0;

BEGIN
  Report ("Wikipedia example data:", NewTree (Wiki, 2),
          Point {9.0D0, 2.0D0, 0.0D0});

  many := NEW (Points, 100000);
  FOR i := 0 TO LAST (many^) DO
    FOR k := 0 TO 2 DO many[i][k] := Random () END
  END;
  tree := NewTree (many^, 3);
  Report ("100000 random points in a unit cube:", tree,
          Point {0.5D0, 0.5D0, 0.5D0});

  (* compare 200 searches with a search of all points *)
  FOR q := 1 TO 200 DO
    FOR k := 0 TO 2 DO target[k] := Random () END;
    best := LAST (LONGREAL);
    FOR i := 0 TO LAST (many^) DO
      best := MIN (best, Dist2 (many[i], target, 3))
    END;
    WITH r = Nearest (tree, target) DO
      IF r.dist2 # best THEN INC (bad) END;
      INC (visited, r.visited)
    END
  END;
  IO.Put ("200 random searches: " & Fmt.Int (bad)
            & " differ from a linear search, "
            & Fmt.Int (visited DIV 200) & " nodes visited on average\n")
END KdTree.
