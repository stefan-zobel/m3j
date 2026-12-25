(* ROT13: every letter is replaced by the letter 13 places after it. *)

MODULE Rot13 EXPORTS Main;

IMPORT IO, Text;

PROCEDURE Rotate (c: CHAR): CHAR =
  BEGIN
    IF 'a' <= c AND c <= 'z' THEN
      RETURN VAL ((ORD (c) - ORD ('a') + 13) MOD 26 + ORD ('a'), CHAR);
    ELSIF 'A' <= c AND c <= 'Z' THEN
      RETURN VAL ((ORD (c) - ORD ('A') + 13) MOD 26 + ORD ('A'), CHAR);
    ELSE
      RETURN c;
    END;
  END Rotate;

PROCEDURE PutRotated (t: TEXT) =
  BEGIN
    FOR i := 0 TO Text.Length (t) - 1 DO
      IO.PutChar (Rotate (Text.GetChar (t, i)));
    END;
    IO.PutChar ('\n');
  END PutRotated;

BEGIN
  PutRotated ("Hello, World!");
  PutRotated ("Uryyb, Jbeyq!");
END Rot13.
