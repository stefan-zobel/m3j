(* The order in which the modules of a program are initialized. *)

MODULE Startup EXPORTS Main;

IMPORT Log, Config;

BEGIN
  Log.Put ("Main starts");
  IF Config.verbose THEN Log.Put ("verbose") END;
END Startup.
