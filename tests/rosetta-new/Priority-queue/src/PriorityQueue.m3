(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Priority queue: https://rosettacode.org/wiki/Priority_queue *)

MODULE PriorityQueue EXPORTS Main;

IMPORT IO, Fmt;

(* A priority queue as a binary min-heap in an array that grows. Elements
   of the same priority come out in the order they went in: each carries
   a sequence number that breaks the tie. *)

TYPE
  Entry = RECORD
    priority: INTEGER;
    seq: INTEGER;
    task: TEXT;
  END;

  Queue = OBJECT
    heap: REF ARRAY OF Entry := NIL;
    size: CARDINAL := 0;
    next: INTEGER := 0;
  METHODS
    insert (priority: INTEGER; task: TEXT) := Insert;
    top (VAR priority: INTEGER): TEXT RAISES {Empty} := Top;
    pop (VAR priority: INTEGER): TEXT RAISES {Empty} := Pop;
    isEmpty (): BOOLEAN := IsEmpty;
    merge (other: Queue) := Merge;
  END;

EXCEPTION Empty;

PROCEDURE Before (READONLY a, b: Entry): BOOLEAN =
  BEGIN
    RETURN a.priority < b.priority
             OR a.priority = b.priority AND a.seq < b.seq
  END Before;

PROCEDURE Insert (q: Queue; priority: INTEGER; task: TEXT) =
  VAR i, parent: CARDINAL; e: Entry; bigger: REF ARRAY OF Entry;
  BEGIN
    IF q.heap = NIL THEN
      q.heap := NEW (REF ARRAY OF Entry, 4)
    ELSIF q.size = NUMBER (q.heap^) THEN
      bigger := NEW (REF ARRAY OF Entry, 2 * q.size);
      SUBARRAY (bigger^, 0, q.size) := q.heap^;
      q.heap := bigger
    END;
    e := Entry {priority, q.next, task};
    INC (q.next);
    (* sift up *)
    i := q.size;
    INC (q.size);
    WHILE i > 0 DO
      parent := (i - 1) DIV 2;
      IF NOT Before (e, q.heap[parent]) THEN EXIT END;
      q.heap[i] := q.heap[parent];
      i := parent
    END;
    q.heap[i] := e
  END Insert;

PROCEDURE Top (q: Queue; VAR priority: INTEGER): TEXT RAISES {Empty} =
  BEGIN
    IF q.size = 0 THEN RAISE Empty END;
    priority := q.heap[0].priority;
    RETURN q.heap[0].task
  END Top;

PROCEDURE Pop (q: Queue; VAR priority: INTEGER): TEXT RAISES {Empty} =
  VAR result: TEXT; e: Entry; i, child: CARDINAL;
  BEGIN
    result := Top (q, priority);
    DEC (q.size);
    e := q.heap[q.size];
    (* sift down the last element from the root *)
    i := 0;
    LOOP
      child := 2 * i + 1;
      IF child >= q.size THEN EXIT END;
      IF child + 1 < q.size AND Before (q.heap[child + 1], q.heap[child]) THEN
        INC (child)
      END;
      IF NOT Before (q.heap[child], e) THEN EXIT END;
      q.heap[i] := q.heap[child];
      i := child
    END;
    q.heap[i] := e;
    RETURN result
  END Pop;

PROCEDURE IsEmpty (q: Queue): BOOLEAN =
  BEGIN
    RETURN q.size = 0
  END IsEmpty;

PROCEDURE Merge (q, other: Queue) =
  VAR p: INTEGER; t: TEXT;
  BEGIN
    TRY
      WHILE NOT other.isEmpty () DO
        t := other.pop (p);
        q.insert (p, t)
      END
    EXCEPT
      Empty => (* not while other is not empty *)
    END
  END Merge;

PROCEDURE Drain (q: Queue) =
  VAR p: INTEGER; t: TEXT;
  BEGIN
    TRY
      WHILE NOT q.isEmpty () DO
        t := q.pop (p);
        IO.Put (Fmt.Pad (Fmt.Int (p), 4) & "  " & t & "\n")
      END
    EXCEPT
      Empty => IO.Put ("unexpected: empty\n")
    END
  END Drain;

VAR
  q := NEW (Queue);
  r := NEW (Queue);
  p: INTEGER;
  t: TEXT;
  seed := 7;
  last: INTEGER;
  ordered := TRUE;

BEGIN
  q.insert (3, "Clear drains");
  q.insert (4, "Feed cat");
  q.insert (5, "Make tea");
  q.insert (1, "Solve RC tasks");
  q.insert (2, "Tax return");
  TRY
    t := q.top (p);
    IO.Put ("top: " & Fmt.Int (p) & " " & t & "\n\n")
  EXCEPT
    Empty => IO.Put ("empty\n")
  END;
  Drain (q);

  TRY
    t := q.pop (p)
  EXCEPT
    Empty => IO.Put ("\npop on an empty queue raises Empty\n\n")
  END;

  (* the same priority keeps the order of insertion *)
  q.insert (2, "second task with priority 2");
  q.insert (1, "first task with priority 1");
  q.insert (2, "third task with priority 2");
  r.insert (2, "fourth task with priority 2 (merged)");
  r.insert (0, "task with priority 0 (merged)");
  q.merge (r);
  Drain (q);

  (* many random priorities come out sorted *)
  FOR i := 1 TO 50000 DO
    seed := (seed * 1103515245 + 12345) MOD 2147483648;
    q.insert (seed DIV 65536 MOD 1000, "")
  END;
  last := FIRST (INTEGER);
  TRY
    FOR i := 1 TO 50000 DO
      t := q.pop (p);
      IF p < last THEN ordered := FALSE END;
      last := p
    END
  EXCEPT
    Empty => ordered := FALSE
  END;
  IO.Put ("\n50000 random priorities in order: " & Fmt.Bool (ordered)
            & ", queue empty: " & Fmt.Bool (q.isEmpty ()) & "\n")
END PriorityQueue.
