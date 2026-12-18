(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Closest-pair problem: https://rosettacode.org/wiki/Closest-pair_problem *)

MODULE ClosestPair EXPORTS Main;

IMPORT IO, Fmt, Math, Word;

(* Divide and conquer in O(n log n): the points sorted by x are split in
   half; the closest pair is in one half, or it straddles the dividing
   line within the best distance d of the halves. The points of that strip
   are merged by y on the way back (as in merge sort), and each needs to be
   compared only with the next few in y order. The result is checked
   against the brute force O(n^2) search. *)

TYPE
  Point = RECORD x, y: LONGREAL END;
  Points = REF ARRAY OF Point;

  Result = RECORD d2: LONGREAL; a, b: Point END;

PROCEDURE Dist2 (READONLY p, q: Point): LONGREAL =
  BEGIN
    RETURN (p.x - q.x) * (p.x - q.x) + (p.y - q.y) * (p.y - q.y)
  END Dist2;

PROCEDURE Better (VAR r: Result; READONLY p, q: Point) =
  VAR d := Dist2 (p, q);
  BEGIN
    IF d < r.d2 THEN r.d2 := d; r.a := p; r.b := q END
  END Better;

PROCEDURE BruteForce (READONLY p: ARRAY OF Point): Result =
  VAR r := Result {LAST (LONGREAL), p[0], p[0]};
  BEGIN
    FOR i := 0 TO LAST (p) DO
      FOR j := i + 1 TO LAST (p) DO Better (r, p[i], p[j]) END
    END;
    RETURN r
  END BruteForce;

PROCEDURE SortByX (VAR p: ARRAY OF Point) =
  (* a heapsort, not to depend on the order of equal keys *)
  VAR t: Point;

  PROCEDURE Less (READONLY a, b: Point): BOOLEAN =
    BEGIN
      RETURN a.x < b.x OR a.x = b.x AND a.y < b.y
    END Less;

  PROCEDURE Sift (start, end: INTEGER) =
    VAR root := start; child: INTEGER;
    BEGIN
      LOOP
        child := 2 * root + 1;
        IF child > end THEN EXIT END;
        IF child + 1 <= end AND Less (p[child], p[child + 1]) THEN INC (child) END;
        IF NOT Less (p[root], p[child]) THEN EXIT END;
        t := p[root]; p[root] := p[child]; p[child] := t;
        root := child
      END
    END Sift;

  BEGIN
    FOR s := (LAST (p) - 1) DIV 2 TO 0 BY -1 DO Sift (s, LAST (p)) END;
    FOR e := LAST (p) TO 1 BY -1 DO
      t := p[0]; p[0] := p[e]; p[e] := t;
      Sift (0, e - 1)
    END
  END SortByX;

PROCEDURE Closest (pts: Points): Result =
  VAR buf := NEW (Points, NUMBER (pts^)); strip := NEW (Points, NUMBER (pts^));

  (* pts[lo .. hi-1] is sorted by x; afterwards it is sorted by y *)
  PROCEDURE Rec (lo, hi: INTEGER): Result =
    VAR mid, i, j, k, n: INTEGER; midX: LONGREAL; r, r2: Result;
    BEGIN
      IF hi - lo <= 3 THEN
        r := Result {LAST (LONGREAL), pts[lo], pts[lo]};
        FOR a := lo TO hi - 1 DO
          FOR b := a + 1 TO hi - 1 DO Better (r, pts[a], pts[b]) END
        END;
        FOR a := lo + 1 TO hi - 1 DO       (* sort the few by y *)
          VAR x := pts[a]; c := a; BEGIN
            WHILE c > lo AND pts[c - 1].y > x.y DO pts[c] := pts[c - 1]; DEC (c) END;
            pts[c] := x
          END
        END;
        RETURN r
      END;
      mid := (lo + hi) DIV 2;
      midX := pts[mid].x;
      r := Rec (lo, mid);
      r2 := Rec (mid, hi);
      IF r2.d2 < r.d2 THEN r := r2 END;
      (* merge the halves by y *)
      i := lo; j := mid; k := lo;
      WHILE i < mid OR j < hi DO
        IF j = hi OR i < mid AND pts[i].y <= pts[j].y THEN buf[k] := pts[i]; INC (i)
        ELSE buf[k] := pts[j]; INC (j)
        END;
        INC (k)
      END;
      SUBARRAY (pts^, lo, hi - lo) := SUBARRAY (buf^, lo, hi - lo);
      (* the strip around the dividing line *)
      n := 0;
      FOR a := lo TO hi - 1 DO
        IF (pts[a].x - midX) * (pts[a].x - midX) < r.d2 THEN strip[n] := pts[a]; INC (n) END
      END;
      FOR a := 0 TO n - 1 DO
        VAR b := a + 1; BEGIN
          WHILE b < n AND (strip[b].y - strip[a].y) * (strip[b].y - strip[a].y) < r.d2 DO
            Better (r, strip[a], strip[b]);
            INC (b)
          END
        END
      END;
      RETURN r
    END Rec;

  BEGIN
    SortByX (pts^);
    RETURN Rec (0, NUMBER (pts^))
  END Closest;

PROCEDURE F (x: LONGREAL): TEXT =
  BEGIN
    RETURN Fmt.LongReal (x, Fmt.Style.Fix, 6)
  END F;

PROCEDURE Show (title: TEXT; pts: Points; check: BOOLEAN) =
  VAR copy := NEW (Points, NUMBER (pts^)); r: Result; b: Result;
  BEGIN
    copy^ := pts^;
    r := Closest (copy);
    IO.Put (title & "\n  (" & F (r.a.x) & ", " & F (r.a.y) & ") and (" & F (r.b.x) & ", "
              & F (r.b.y) & "), distance " & F (Math.sqrt (r.d2)) & "\n");
    IF check THEN
      b := BruteForce (pts^);
      IO.Put ("  the same distance by brute force: " & Fmt.Bool (b.d2 = r.d2) & "\n")
    END
  END Show;

CONST
  Task = ARRAY OF Point {
    Point {0.654682D0, 0.925557D0}, Point {0.409382D0, 0.619391D0},
    Point {0.891663D0, 0.888594D0}, Point {0.716629D0, 0.996200D0},
    Point {0.477721D0, 0.946355D0}, Point {0.925092D0, 0.818220D0},
    Point {0.624291D0, 0.142924D0}, Point {0.211332D0, 0.221507D0},
    Point {0.293786D0, 0.691701D0}, Point {0.839186D0, 0.728260D0}};

VAR
  pts := NEW (Points, NUMBER (Task));
  seed: Word.T := 77;
  big: Points;

PROCEDURE Rand (): LONGREAL =
  BEGIN
    seed := Word.Plus (Word.Times (seed, 6364136223846793005), 1442695040888963407);
    RETURN FLOAT (Word.RightShift (seed, 11), LONGREAL) / 9007199254740992.0D0
  END Rand;

BEGIN
  pts^ := Task;
  Show ("The ten points of the task:", pts, TRUE);
  big := NEW (Points, 5000);
  FOR i := 0 TO LAST (big^) DO big[i] := Point {Rand () * 1000.0D0, Rand () * 1000.0D0} END;
  Show ("5000 random points in a square of 1000:", big, TRUE);
  big := NEW (Points, 200000);
  FOR i := 0 TO LAST (big^) DO big[i] := Point {Rand () * 1000.0D0, Rand () * 1000.0D0} END;
  Show ("200000 random points in a square of 1000:", big, FALSE)
END ClosestPair.
