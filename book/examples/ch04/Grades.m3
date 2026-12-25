(* CASE with ranges and lists of labels. *)

MODULE Grades EXPORTS Main;

IMPORT IO, Fmt;

TYPE Grade = {A, B, C, D, F};

PROCEDURE GradeOf (score: [0 .. 100]): Grade =
  BEGIN
    CASE score OF
    | 90 .. 100 => RETURN Grade.A;
    | 80 .. 89 => RETURN Grade.B;
    | 70 .. 79 => RETURN Grade.C;
    | 60 .. 69 => RETURN Grade.D;
    ELSE
      RETURN Grade.F;
    END;
  END GradeOf;

PROCEDURE Comment (g: Grade): TEXT =
  BEGIN
    CASE g OF
    | Grade.A, Grade.B => RETURN "good";
    | Grade.C => RETURN "fair";
    | Grade.D, Grade.F => RETURN "poor";
    END;
  END Comment;

CONST Letters = ARRAY Grade OF CHAR {'A', 'B', 'C', 'D', 'F'};

BEGIN
  FOR score := 55 TO 100 BY 9 DO
    WITH g = GradeOf (score) DO
      IO.Put (Fmt.Int (score) & ": " & Fmt.Char (Letters[g]) & ", "
                & Comment (g) & "\n");
    END;
  END;
END Grades.
