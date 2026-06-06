-------------------------------------------------------------------------------------------------------------
--
-- TrinityAdmin Version 3.x
-- TrinityAdmin is a derivative of MangAdmin.
--
-- Copyright (C) 2018 Free Software Foundation, Inc.
-- License GPLv3+: GNU GPL version 3 or later <http://gnu.org/licenses/gpl.html>
-- This is free software: you are free to change and redistribute it.
-- There is NO WARRANTY, to the extent permitted by law.
--
-- You should have received a copy of the GNU General Public License
-- along with this program; if not, write to the Free Software
-- Foundation, Inc., 59 Temple Place, Suite 330, Boston, MA  02111-1307  USA
--
-- Official Forums: http://groups.google.com/group/trinityadmin
-- GoogleCode Website: http://code.google.com/p/trinityadmin/
-- Subversion Repository: http://trinityadmin.googlecode.com/svn/
-- Dev Blog: http://trinityadmin.blogspot.com/
-------------------------------------------------------------------------------------------------------------
GMCommands = GMCommands or {}

function GMCommands.Announce(value)
  MangAdmin:ChatMsg(".announce "..value)
  MangAdmin:LogAction("Announced message: "..value)
end

function GMCommands.Shutdown(value)
  if value == "" then
    MangAdmin:ChatMsg(".server shutdown 0")
    MangAdmin:LogAction("Shut down server instantly.")
  else
    MangAdmin:ChatMsg(".server shutdown "..value)
    MangAdmin:LogAction("Shut down server in "..value.." seconds.")
  end
end

function GMCommands.ShutdownCancel()
  MangAdmin:ChatMsg(".server shutdown cancel")
  MangAdmin:LogAction("Cancelled server shutdown.")
end

function GMCommands.ServerRestart(value)
  if value == "" then
    MangAdmin:ChatMsg(".server restart 0")
    MangAdmin:LogAction("Restarted server instantly.")
  else
    MangAdmin:ChatMsg(".server restart "..value)
    MangAdmin:LogAction("Restart server in "..value.." seconds.")
  end
end

function GMCommands.ServerRestartCancel()
  MangAdmin:ChatMsg(".server restart cancel")
  MangAdmin:LogAction("Cancelled server restart.")
end

function GMCommands.IdleRestart(value)
  if value == "" then
    MangAdmin:ChatMsg(".server idlerestart 0")
    MangAdmin:LogAction("Idle restart server instantly.")
  else
    MangAdmin:ChatMsg(".server idlerestart "..value)
    MangAdmin:LogAction("Idle restart server in "..value.." seconds.")
  end
end

function GMCommands.IdleRestartCancel()
  MangAdmin:ChatMsg(".server idlerestart cancel")
  MangAdmin:LogAction("Cancelled idle restart.")
end

function GMCommands.IdleShutdown(value)
  if value == "" then
    MangAdmin:ChatMsg(".server idleshutdown 0")
    MangAdmin:LogAction("Idle shutdown server instantly.")
  else
    MangAdmin:ChatMsg(".server idleshutdown "..value)
    MangAdmin:LogAction("Idle shutdown server in "..value.." seconds.")
  end
end

function GMCommands.IdleShutdownCancel()
  MangAdmin:ChatMsg(".server idleshutdown cancel")
  MangAdmin:LogAction("Cancelled idle shutdown.")
end

function GMCommands.SetClosed(on)
  if on then
    MangAdmin:ChatMsg(".server set closed on")
    MangAdmin:LogAction("Server closed to new connections.")
  else
    MangAdmin:ChatMsg(".server set closed off")
    MangAdmin:LogAction("Server opened to new connections.")
  end
end

function GMCommands.CleanCorpses()
  MangAdmin:ChatMsg(".server corpses")
  MangAdmin:LogAction("Forced corpse cleanup.")
end

function GMCommands.ShowMotd()
  MangAdmin:ChatMsg(".server motd")
  MangAdmin:LogAction("Requested current MOTD.")
end

function GMCommands.SetMotd(value)
  if value and value ~= "" then
    MangAdmin:ChatMsg(".server set motd "..value)
    MangAdmin:LogAction("Set MOTD: "..value)
  end
end

function GMCommands.SetPlayerLimit(value)
  if value and value ~= "" then
    MangAdmin:ChatMsg(".server plimit "..value)
    MangAdmin:LogAction("Set player limit to "..value..".")
  end
end

function GMCommands.CancelAll()
  MangAdmin:ChatMsg(".server shutdown cancel")
  MangAdmin:ChatMsg(".server restart cancel")
  MangAdmin:ChatMsg(".server idleshutdown cancel")
  MangAdmin:ChatMsg(".server idlerestart cancel")
  MangAdmin:LogAction("Cancelled all pending server timers.")
end

function GMCommands.ReloadTable(tablename)
  if not (tablename == "") then
    MangAdmin:ChatMsg(".reload "..tablename)
    if tablename == "all" then
      MangAdmin:LogAction("Reloaded all reloadable TrinityCore database tables.")
    else
      MangAdmin:LogAction("Reloaded the table "..tablename..".")
    end
  end
end

function GMCommands.ReloadScripts()
  MangAdmin:ChatMsg(".reload smart_scripts")
  MangAdmin:LogAction("Reload Smart Scripts.")
end

StaticPopupDialogs["GMADMIN_CONFIRM_SHUTDOWN"] = {
  text = "Shut down the server?\n\nAll connected players will be disconnected.",
  button1 = "Shutdown",
  button2 = "Cancel",
  timeout = 0,
  whileDead = true,
  hideOnEscape = true,
}

StaticPopupDialogs["GMADMIN_CONFIRM_RESTART"] = {
  text = "Restart the server?\n\nAll connected players will be disconnected.",
  button1 = "Restart",
  button2 = "Cancel",
  timeout = 0,
  whileDead = true,
  hideOnEscape = true,
}

StaticPopupDialogs["GMADMIN_CONFIRM_IDLE_RESTART"] = {
  text = "Schedule an idle restart?\n\nThe server will restart when no players are connected.",
  button1 = "Confirm",
  button2 = "Cancel",
  timeout = 0,
  whileDead = true,
  hideOnEscape = true,
}

StaticPopupDialogs["GMADMIN_CONFIRM_IDLE_SHUTDOWN"] = {
  text = "Schedule an idle shutdown?\n\nThe server will shut down when no players are connected.",
  button1 = "Confirm",
  button2 = "Cancel",
  timeout = 0,
  whileDead = true,
  hideOnEscape = true,
}

StaticPopupDialogs["GMADMIN_CONFIRM_SERVER_CLOSED"] = {
  text = "Close the server to new connections?\n\nNo new players will be able to log in.",
  button1 = "Close",
  button2 = "Cancel",
  OnAccept = function()
    GMCommands.SetClosed(true)
  end,
  timeout = 0,
  whileDead = true,
  hideOnEscape = true,
}

-- Global aliases for backwards compatibility with FunctionInit.lua
Announce = GMCommands.Announce
Shutdown = GMCommands.Shutdown
ShutdownCancel = GMCommands.ShutdownCancel
ServerRestart = GMCommands.ServerRestart
ServerRestartCancel = GMCommands.ServerRestartCancel
IdleRestart = GMCommands.IdleRestart
IdleRestartCancel = GMCommands.IdleRestartCancel
IdleShutdown = GMCommands.IdleShutdown
IdleShutdownCancel = GMCommands.IdleShutdownCancel
SetClosed = GMCommands.SetClosed
CleanCorpses = GMCommands.CleanCorpses
ShowMotd = GMCommands.ShowMotd
SetMotd = GMCommands.SetMotd
SetPlayerLimit = GMCommands.SetPlayerLimit
CancelAll = GMCommands.CancelAll
ReloadTable = GMCommands.ReloadTable
ReloadScripts = GMCommands.ReloadScripts
