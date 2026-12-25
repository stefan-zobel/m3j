(* The Mandelbrot set in characters, computed by a pool of threads. *)

MODULE Mandelbrot EXPORTS Main;

IMPORT IO, Fmt, Text, Thread;

CONST
  Width = 64;
  Height = 25;
  MaxIterations = 500;
  Workers = 4;
  Shades = ".,:;=+*#%";         (* for 1, 2, 3, ... iterations *)

TYPE Worker = Thread.Closure OBJECT OVERRIDES apply := Work END;

VAR
  rows: ARRAY [0 .. Height - 1] OF TEXT;
  mutex := NEW (MUTEX);
  nextRow := 0;                 (* the next row to compute; protected by
                                   mutex *)

(* Iterations returns how many steps of z := z*z + c it takes until |z|
   exceeds 2, at most MaxIterations. *)
PROCEDURE Iterations (cr, ci: LONGREAL): CARDINAL =
  VAR
    zr, zi := 0.0D0;
    n := 0;
  BEGIN
    WHILE n < MaxIterations AND zr * zr + zi * zi <= 4.0D0 DO
      WITH t = zr * zr - zi * zi + cr DO
        zi := 2.0D0 * zr * zi + ci;
        zr := t;
      END;
      INC (n);
    END;
    RETURN n;
  END Iterations;

PROCEDURE Row (y: CARDINAL): TEXT =
  VAR chars: ARRAY [0 .. Width - 1] OF CHAR;
  BEGIN
    WITH ci = 1.2D0 - 2.4D0 * FLOAT (y, LONGREAL)
                        / FLOAT (Height - 1, LONGREAL) DO
      FOR x := 0 TO Width - 1 DO
        WITH cr = -2.1D0 + 2.8D0 * FLOAT (x, LONGREAL)
                             / FLOAT (Width - 1, LONGREAL),
             n = Iterations (cr, ci) DO
          IF n = MaxIterations THEN
            chars[x] := '@';
          ELSE
            chars[x] := Text.GetChar (Shades,
                                      MIN (n, Text.Length (Shades)) - 1);
          END;
        END;
      END;
    END;
    RETURN Text.FromChars (chars);
  END Row;

PROCEDURE Work (<*UNUSED*> self: Worker): REFANY =
  VAR y: INTEGER;
  BEGIN
    LOOP
      LOCK mutex DO
        y := nextRow;
        INC (nextRow);
      END;
      IF y >= Height THEN EXIT END;
      rows[y] := Row (y);
    END;
    RETURN NIL;
  END Work;

VAR threads: ARRAY [1 .. Workers] OF Thread.T;

BEGIN
  FOR i := 1 TO Workers DO threads[i] := Thread.Fork (NEW (Worker)) END;
  FOR i := 1 TO Workers DO EVAL Thread.Join (threads[i]) END;
  FOR y := 0 TO Height - 1 DO IO.Put (rows[y] & "\n") END;
  IO.Put (Fmt.Int (Height) & " rows, computed by " & Fmt.Int (Workers)
            & " threads\n");
END Mandelbrot.
