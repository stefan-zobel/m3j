(* Some years of the history of Modula-3, in Roman numerals. *)

MODULE Years EXPORTS Main;

IMPORT IO, Fmt, Roman;

CONST Years = ARRAY OF INTEGER {1986, 1988, 1989, 1991};

BEGIN
  FOR i := FIRST (Years) TO LAST (Years) DO
    IO.Put (Fmt.Int (Years[i]) & " is " & Roman.Numeral (Years[i]) & "\n");
  END;
END Years.
