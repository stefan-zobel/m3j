(* Two-dimensional arrays. *)

MODULE Matrices EXPORTS Main;

IMPORT IO, Fmt;

CONST N = 3;

TYPE
  Row = ARRAY [1 .. N] OF INTEGER;
  Matrix = ARRAY [1 .. N], [1 .. N] OF INTEGER;   (* = ARRAY [1 .. N] OF Row *)

PROCEDURE Product (READONLY a, b: Matrix): Matrix =
  VAR c: Matrix;
  BEGIN
    FOR i := 1 TO N DO
      FOR j := 1 TO N DO
        c[i, j] := 0;
        FOR k := 1 TO N DO c[i, j] := c[i, j] + a[i, k] * b[k, j] END;
      END;
    END;
    RETURN c;
  END Product;

PROCEDURE Put (READONLY m: ARRAY OF ARRAY OF INTEGER) =
  BEGIN
    FOR i := FIRST (m) TO LAST (m) DO
      FOR j := FIRST (m[i]) TO LAST (m[i]) DO
        IO.Put (Fmt.Pad (Fmt.Int (m[i, j]), 5));
      END;
      IO.Put ("\n");
    END;
  END Put;

CONST
  Identity = Matrix {Row {1, 0, 0}, Row {0, 1, 0}, Row {0, 0, 1}};
  M = Matrix {Row {1, 2, 3}, Row {4, 5, 6}, Row {7, 8, 9}};

BEGIN
  Put (Product (M, M));
  IO.Put (Fmt.Bool (Product (M, Identity) = M) & "\n");
END Matrices.
