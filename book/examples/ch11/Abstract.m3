(* Calling a method that has no procedure. *)

MODULE Abstract EXPORTS Main;

IMPORT IO;

TYPE
  Animal = OBJECT METHODS sound (): TEXT END;
  Dog = Animal OBJECT OVERRIDES sound := Bark END;

PROCEDURE Bark (<*UNUSED*> self: Dog): TEXT =
  BEGIN
    RETURN "Woof";
  END Bark;

VAR
  dog: Animal := NEW (Dog);
  animal := NEW (Animal);

BEGIN
  IO.Put (dog.sound () & "\n");
  IO.Put (animal.sound () & "\n");
END Abstract.
