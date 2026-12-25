(* A scanner that splits a line of Modula-3 into its tokens. *)

MODULE Tokens EXPORTS Main;

IMPORT IO, Text;

TYPE Kind = {Identifier, Number, Text, Operator, Comment, Error};

CONST KindNames = ARRAY Kind OF TEXT {
  "identifier", "number", "text", "operator", "comment", "error"};

VAR
  line: TEXT;                   (* the line to scan *)
  pos: CARDINAL;                (* the position of the next character *)

(* Peek returns the character at pos + ahead, or '\000' past the end. *)
PROCEDURE Peek (ahead: CARDINAL := 0): CHAR =
  BEGIN
    IF pos + ahead < Text.Length (line) THEN
      RETURN Text.GetChar (line, pos + ahead);
    ELSE
      RETURN '\000';
    END;
  END Peek;

(* Next scans the token at pos, which is not a blank, and advances pos
   past it. *)
PROCEDURE Next (): Kind =
  VAR kind: Kind;
  BEGIN
    CASE Peek () OF
    | 'a' .. 'z', 'A' .. 'Z' =>
        kind := Kind.Identifier;
        REPEAT INC (pos) UNTIL NOT IsAlphanumeric (Peek ());
    | '0' .. '9' =>
        kind := Kind.Number;
        WHILE '0' <= Peek () AND Peek () <= '9' DO INC (pos) END;
    | '"' =>
        kind := Kind.Text;
        INC (pos);
        WHILE Peek () # '"' AND Peek () # '\000' DO INC (pos) END;
        IF Peek () = '"' THEN INC (pos) ELSE kind := Kind.Error END;
    | '(' =>
        IF Peek (1) = '*' THEN
          kind := Kind.Comment;
          INC (pos, 2);
          LOOP
            IF Peek () = '\000' THEN kind := Kind.Error; EXIT END;
            IF Peek () = '*' AND Peek (1) = ')' THEN INC (pos, 2); EXIT END;
            INC (pos);
          END;
        ELSE
          kind := Kind.Operator;
          INC (pos);
        END;
    | ':', '<', '>' =>
        kind := Kind.Operator;
        IF Peek (1) = '=' THEN INC (pos, 2) ELSE INC (pos) END;
    | '+', '-', '*', '/', '=', '#', '&', ')', '[', ']', ';', ',', '.' =>
        kind := Kind.Operator;
        INC (pos);
    ELSE
      kind := Kind.Error;
      INC (pos);
    END;
    RETURN kind;
  END Next;

PROCEDURE IsAlphanumeric (c: CHAR): BOOLEAN =
  BEGIN
    CASE c OF
    | 'a' .. 'z', 'A' .. 'Z', '0' .. '9', '_' => RETURN TRUE;
    ELSE RETURN FALSE;
    END;
  END IsAlphanumeric;

PROCEDURE Scan (t: TEXT) =
  BEGIN
    line := t;
    pos := 0;
    LOOP
      WHILE Peek () = ' ' DO INC (pos) END;
      IF pos >= Text.Length (line) THEN EXIT END;
      VAR
        start := pos;
        kind := Next ();
      BEGIN
        IO.Put (KindNames[kind] & ": " & Text.Sub (line, start, pos - start)
                  & "\n");
      END;
    END;
  END Scan;

BEGIN
  Scan ("x1 := (alpha + 42) * 7; (* done *)");
  Scan ("IF n # 0 THEN s := \"ok\" ? END");
END Tokens.
