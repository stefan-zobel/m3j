MODULE IntStack;

REVEAL
  T = BRANDED REF RECORD
    elements: REF ARRAY OF INTEGER;
    size: CARDINAL := 0;
  END;

PROCEDURE New (): T =
  BEGIN
    RETURN NEW (T, elements := NEW (REF ARRAY OF INTEGER, 8));
  END New;

PROCEDURE Push (s: T; n: INTEGER) =
  BEGIN
    IF s.size = NUMBER (s.elements^) THEN
      VAR bigger := NEW (REF ARRAY OF INTEGER, 2 * s.size);
      BEGIN
        SUBARRAY (bigger^, 0, s.size) := s.elements^;
        s.elements := bigger;
      END;
    END;
    s.elements[s.size] := n;
    INC (s.size);
  END Push;

PROCEDURE Pop (s: T): INTEGER RAISES {Empty} =
  BEGIN
    IF s.size = 0 THEN RAISE Empty END;
    DEC (s.size);
    RETURN s.elements[s.size];
  END Pop;

PROCEDURE Size (s: T): CARDINAL =
  BEGIN
    RETURN s.size;
  END Size;

BEGIN
END IntStack.
