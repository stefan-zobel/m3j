MODULE PQueue;

(* The queue is a binary heap: an array in which the entry at index i is
   not greater than the entries at the indexes 2i+1 and 2i+2.  A counter
   that grows with each insertion breaks ties between equal priorities. *)

TYPE
  Entry = RECORD
    priority: INTEGER;
    serial: CARDINAL;           (* the number of the insertion *)
    item: REFANY;
  END;

REVEAL
  T = Public BRANDED "PQueue.T" OBJECT
    heap: REF ARRAY OF Entry;
    count: CARDINAL;            (* the entries in use *)
    inserted: CARDINAL;         (* the insertions so far *)
  OVERRIDES
    init := Init;
    insert := Insert;
    deleteMin := DeleteMin;
    size := Size;
  END;

PROCEDURE Less (READONLY a, b: Entry): BOOLEAN =
  BEGIN
    RETURN a.priority < b.priority
             OR a.priority = b.priority AND a.serial < b.serial;
  END Less;

PROCEDURE Swap (VAR a, b: Entry) =
  VAR t := a;
  BEGIN
    a := b;
    b := t;
  END Swap;

PROCEDURE Init (self: T): T =
  BEGIN
    self.heap := NEW (REF ARRAY OF Entry, 16);
    self.count := 0;
    self.inserted := 0;
    RETURN self;
  END Init;

PROCEDURE Insert (self: T; priority: INTEGER; item: REFANY) =
  VAR i := self.count;
  BEGIN
    IF self.count = NUMBER (self.heap^) THEN
      VAR bigger := NEW (REF ARRAY OF Entry, 2 * self.count);
      BEGIN
        SUBARRAY (bigger^, 0, self.count) := self.heap^;
        self.heap := bigger;
      END;
    END;
    self.heap[i] := Entry {priority, self.inserted, item};
    INC (self.count);
    INC (self.inserted);
    (* Move the new entry up while it is less than its parent. *)
    WHILE i > 0 AND Less (self.heap[i], self.heap[(i - 1) DIV 2]) DO
      Swap (self.heap[i], self.heap[(i - 1) DIV 2]);
      i := (i - 1) DIV 2;
    END;
  END Insert;

PROCEDURE DeleteMin (self: T; VAR priority: INTEGER): REFANY
  RAISES {Empty} =
  VAR
    top: Entry;
    i := 0;
  BEGIN
    IF self.count = 0 THEN RAISE Empty END;
    top := self.heap[0];
    DEC (self.count);
    self.heap[0] := self.heap[self.count];
    self.heap[self.count].item := NIL;          (* for the collector *)
    (* Move the entry at the top down while a child is less than it. *)
    LOOP
      VAR smallest := i;
      BEGIN
        FOR child := 2 * i + 1 TO MIN (2 * i + 2, self.count - 1) DO
          IF Less (self.heap[child], self.heap[smallest]) THEN
            smallest := child;
          END;
        END;
        IF smallest = i THEN EXIT END;
        Swap (self.heap[i], self.heap[smallest]);
        i := smallest;
      END;
    END;
    priority := top.priority;
    RETURN top.item;
  END DeleteMin;

PROCEDURE Size (self: T): CARDINAL =
  BEGIN
    RETURN self.count;
  END Size;

BEGIN
END PQueue.
