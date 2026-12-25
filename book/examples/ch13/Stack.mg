GENERIC MODULE Stack (Elem);

REVEAL
  T = Public BRANDED OBJECT
    elements: REF ARRAY OF Elem.T;
    count: CARDINAL;
  OVERRIDES
    init := Init;
    push := Push;
    pop := Pop;
    size := Size;
  END;

PROCEDURE Init (self: T): T =
  BEGIN
    self.elements := NEW (REF ARRAY OF Elem.T, 8);
    self.count := 0;
    RETURN self;
  END Init;

PROCEDURE Push (self: T; READONLY x: Elem.T) =
  BEGIN
    IF self.count = NUMBER (self.elements^) THEN
      VAR bigger := NEW (REF ARRAY OF Elem.T, 2 * self.count);
      BEGIN
        SUBARRAY (bigger^, 0, self.count) := self.elements^;
        self.elements := bigger;
      END;
    END;
    self.elements[self.count] := x;
    INC (self.count);
  END Push;

PROCEDURE Pop (self: T): Elem.T RAISES {Empty} =
  BEGIN
    IF self.count = 0 THEN RAISE Empty END;
    DEC (self.count);
    RETURN self.elements[self.count];
  END Pop;

PROCEDURE Size (self: T): CARDINAL =
  BEGIN
    RETURN self.count;
  END Size;

BEGIN
END Stack.
