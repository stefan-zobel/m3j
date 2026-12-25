(* Messages with a time stamp counted from the start of the program. *)

INTERFACE Log;

PROCEDURE Put (message: TEXT);
(* Write "message" with the number of the message in front of it. *)

END Log.
