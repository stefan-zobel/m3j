(* Floating-point numbers and their formatting. *)

MODULE Reals EXPORTS Main;

IMPORT IO, Fmt;

VAR
  third := 1.0 / 3.0;
  longThird := 1.0D0 / 3.0D0;
  sum := 0.1D0 + 0.2D0;

BEGIN
  IO.Put (Fmt.Real (third) & "  " & Fmt.LongReal (longThird) & "\n");
  IO.Put (Fmt.LongReal (sum) & "  " & Fmt.Bool (sum = 0.3D0) & "\n");
  IO.Put (Fmt.LongReal (longThird, Fmt.Style.Fix, 3) & "  "
            & Fmt.LongReal (longThird, Fmt.Style.Sci, 3) & "\n");
  IO.Put (Fmt.LongReal (1234.5678D0, Fmt.Style.Fix, 2) & "  "
            & Fmt.LongReal (1.0D10) & "  " & Fmt.LongReal (1.0D-10) & "\n");
  IO.Put (Fmt.LongReal (12.0D0 MOD 5.0D0) & "  "
            & Fmt.LongReal (ABS (-2.5D0)) & "  "
            & Fmt.LongReal (MAX (1.5D0, 2.5D0)) & "\n");
END Reals.
