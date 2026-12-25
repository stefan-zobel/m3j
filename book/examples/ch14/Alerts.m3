(* Stopping a thread with an alert. *)

MODULE Alerts EXPORTS Main;

IMPORT IO, Thread;

TYPE Ticker = Thread.Closure OBJECT OVERRIDES apply := Tick END;

PROCEDURE Tick (<*UNUSED*> self: Ticker): REFANY =
  BEGIN
    TRY
      LOOP Thread.AlertPause (0.01D0) END;
    EXCEPT
      Thread.Alerted => RETURN "the ticker was alerted";
    END;
  END Tick;

VAR ticker := Thread.Fork (NEW (Ticker));

BEGIN
  Thread.Pause (0.1D0);
  Thread.Alert (ticker);
  IO.Put (NARROW (Thread.Join (ticker), TEXT) & "\n");
END Alerts.
