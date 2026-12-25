(* A module that does not implement its interface correctly. *)

MODULE Mismatch;

PROCEDURE Area (width, height: CARDINAL): INTEGER =
  BEGIN
    RETURN width * height;
  END Area;

BEGIN
END Mismatch.
