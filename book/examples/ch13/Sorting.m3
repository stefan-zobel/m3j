(* Sorting arrays with the generic ArraySort. *)

MODULE Sorting EXPORTS Main;

IMPORT IO, Fmt, Text, Integer, IntArraySort, TextArraySort;

PROCEDURE Descending (a, b: INTEGER): [-1 .. 1] =
  BEGIN
    RETURN -Integer.Compare (a, b);
  END Descending;

PROCEDURE ByLength (a, b: TEXT): [-1 .. 1] =
  BEGIN
    IF Text.Length (a) < Text.Length (b) THEN
      RETURN -1;
    ELSIF Text.Length (a) > Text.Length (b) THEN
      RETURN 1;
    ELSE
      RETURN Text.Compare (a, b);
    END;
  END ByLength;

VAR
  numbers := ARRAY [1 .. 8] OF INTEGER {31, 4, 15, 9, 26, 5, 35, 8};
  words := ARRAY [1 .. 5] OF TEXT {"pear", "fig", "apple", "kiwi", "plum"};

PROCEDURE PutNumbers () =
  BEGIN
    FOR i := FIRST (numbers) TO LAST (numbers) DO
      IF i > FIRST (numbers) THEN IO.Put (" ") END;
      IO.Put (Fmt.Int (numbers[i]));
    END;
    IO.Put ("\n");
  END PutNumbers;

PROCEDURE PutWords () =
  BEGIN
    FOR i := FIRST (words) TO LAST (words) DO
      IF i > FIRST (words) THEN IO.Put (" ") END;
      IO.Put (words[i]);
    END;
    IO.Put ("\n");
  END PutWords;

BEGIN
  IntArraySort.Sort (numbers);
  PutNumbers ();
  IntArraySort.Sort (numbers, Descending);
  PutNumbers ();
  TextArraySort.Sort (words);
  PutWords ();
  TextArraySort.Sort (words, cmp := ByLength);
  PutWords ();
END Sorting.
