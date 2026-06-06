-------------------------------------------------------------------------------------------------------------
--
-- MangAdmin Version 1.0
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
-- Official Forums: http://www.manground.org/forum/
-- GoogleCode Website: http://code.google.com/p/mangadmin/
-- Subversion Repository: http://mangadmin.googlecode.com/svn/
--
-------------------------------------------------------------------------------------------------------------

GMCommands = GMCommands or {}

function GMCommands.ToggleGMMode(value)
  MangAdmin:ChatMsg(".gm "..value)
  MangAdmin:LogAction("Turned GM-mode to "..value..".")
  MangAdmin:ChatMsg(".gm chat "..value)
  MangAdmin:LogAction("Turned Gm-Chat to "..value..".")
  if GMSettingsStatusService then
    GMSettingsStatusService.state.gm = (value == "on")
    GMSettingsStatusService:UpdateButtons()
  end
end

function GMCommands.ToggleGodMode(value)
  MangAdmin:ChatMsg(".cheat god "..value)
  MangAdmin:LogAction("Turned God-mode to "..value..".")
  if CheatStatusService then CheatStatusService:RequestStatus() end
end

function GMCommands.ToggleCooldownCheat(value)
  MangAdmin:ChatMsg(".cheat cooldown "..value)
  MangAdmin:LogAction("Turned Cooldown-cheat to "..value..".")
  if CheatStatusService then CheatStatusService:RequestStatus() end
end

function GMCommands.ToggleCastTimeCheat(value)
  MangAdmin:ChatMsg(".cheat casttime "..value)
  MangAdmin:LogAction("Turned CastTime-cheat to "..value..".")
  if CheatStatusService then CheatStatusService:RequestStatus() end
end

function GMCommands.TogglePowerCheat(value)
  MangAdmin:ChatMsg(".cheat power "..value)
  MangAdmin:LogAction("Turned Power-cheat to "..value..".")
  if CheatStatusService then CheatStatusService:RequestStatus() end
end

function GMCommands.ToggleFlyMode(value)
  local player = UnitName("target") or UnitName("player")
  MangAdmin:ChatMsg(".gm fly "..value)
  MangAdmin:LogAction("Turned Fly-mode "..value.." for "..player..".")
  if GMSettingsStatusService then
    GMSettingsStatusService.state.fly = (value == "on")
    GMSettingsStatusService:UpdateButtons()
  end
end

function GMCommands.ToggleHoverMode(value)
  local turningOn = (value == 1 or value == "on")
  if turningOn then
    MangAdmin:ChatMsg(".hover 1")
  else
    -- .hover 0 can reply "Hover disabled" without actually clearing hover on some cores
    MangAdmin:ChatMsg(".hover off")
  end
  MangAdmin:LogAction("Turned Hover-mode "..(turningOn and "on" or "off")..".")
  -- UI state is driven only by server "Hover enabled/disabled" replies.
end

function GMCommands.ToggleWhisper(value)
  MangAdmin:ChatMsg(".whispers "..value)
  MangAdmin:LogAction("Turned accepting whispers to "..value..".")
  if GMSettingsStatusService then
    GMSettingsStatusService.state.whisper = (value == "on")
    GMSettingsStatusService:UpdateButtons()
  end
end

function GMCommands.ToggleVisible(value)
  MangAdmin:ChatMsg(".gm visible "..value)
  if value == "on" then
    MangAdmin:LogAction("Turned you visible.")
    -- Server-side quirk: on this emulator `.gm visible on` does not fully
    -- clear the immunity flags set by `.gm visible off`, so mobs keep
    -- treating us as non-hostile (yellow). Sending `.gm off` here scrubs
    -- those flags. We only do it when GM mode is *already* off, otherwise
    -- we'd silently toggle GM mode off behind the user's back.
    if GMSettingsStatusService and GMSettingsStatusService.state
       and GMSettingsStatusService.state.gm == false then
      MangAdmin:ChatMsg(".gm off")
    end
  else
    MangAdmin:LogAction("Turned you invisible.")
  end
  if GMSettingsStatusService then
    GMSettingsStatusService.state.invisible = (value == "off")
    GMSettingsStatusService:UpdateButtons()
  end
end

function GMCommands.ToggleTaxicheat(value)
  if MangAdmin:Selection("player") or MangAdmin:Selection("self") or MangAdmin:Selection("none") then
    local player = UnitName("target") or UnitName("player")
    MangAdmin:ChatMsg(".cheat taxi "..value)
    if value == 1 then
      MangAdmin:LogAction("Activated taxicheat to "..player..".")
    else
      MangAdmin:LogAction("Disabled taxicheat to "..player..".")
    end
    if CheatStatusService then CheatStatusService:RequestStatus() end
  else
    MangAdmin:Print(Locale["selectionerror1"])
  end
end

function GMCommands.ToggleMaps(value)
  MangAdmin:ChatMsg(".explorecheat "..value)
  if value == 1 then
    MangAdmin:LogAction("Revealed all maps for selected player.")
  else
    MangAdmin:LogAction("Hide all unexplored maps for selected player.")
  end
end

function GMCommands.KillSomething()
  local target = UnitName("target") or UnitName("player")
  MangAdmin:ChatMsg(".die")
  MangAdmin:LogAction("Killed "..target..".")
end

function GMCommands.InstantKill()
  MangAdmin.db.char.instantKillMode = ma_instantkillbutton:GetChecked()
end

function GMCommands.SetSpeed()
  local value = string.format("%.1f", ma_speedslider:GetValue())
  if MangAdmin:Selection("player") or MangAdmin:Selection("self") or MangAdmin:Selection("none") then
    local player = UnitName("target") or UnitName("player")
    MangAdmin:ChatMsg(".modify speed "..value)
    MangAdmin:LogAction("Set speed of "..player.." to "..value..".")
  else
    MangAdmin:Print(Locale["selectionerror1"])
    ma_speedslider:SetValue(1)
  end
end

function GMCommands.SetScale()
  local value = string.format("%.1f", ma_scaleslider:GetValue())
  if MangAdmin:Selection("player") or MangAdmin:Selection("self") or MangAdmin:Selection("none") then
    local player = UnitName("target") or UnitName("player")
    MangAdmin:ChatMsg(".modify scale "..value)
    MangAdmin:LogAction("Set scale of "..player.." to "..value..".")
  else
    MangAdmin:Print(Locale["selectionerror1"])
    ma_scaleslider:SetValue(1)
  end
end

function GMCommands.Screenie()
  UIParent:Hide()
  Screenshot()
  UIParent:Show()
end

function GMCommands.ShowBank()
  MangAdmin:ChatMsg(".bank")
  MangAdmin:LogAction("Opened bank.")
end

function GMCommands.DismountPlayer()
  if MangAdmin:Selection("player") or MangAdmin:Selection("self") or MangAdmin:Selection("none") then
    local player = UnitName("target") or UnitName("player")
    MangAdmin:ChatMsg(".dismount")
    MangAdmin:LogAction("Dismounted player "..player..".")
  else
    MangAdmin:Print(Locale["selectionerror1"])
  end
end

local function SetJailLocation(teleName, logName)
  MangAdmin:ChatMsg(".tele del "..teleName)
  for i = 1, 99 do
    MangAdmin:ChatMsg(".")
  end
  MangAdmin:ChatMsg(".tele add "..teleName)
  MangAdmin:LogAction("Set location of "..logName)
end

function GMCommands.SetJail_A()
  SetJailLocation("ma_AllianceJail", "Alliance Jail")
end

function GMCommands.SetJail_H()
  SetJailLocation("ma_HordeJail", "Horde Jail")
end

function GMCommands.GridNavigate(x, y)
  local way = MangAdmin.db.char.nextGridWay
  if not x and not y then
    table.insert(MangAdmin.db.char.functionQueue, "GridNavigate")
    MangAdmin:ChatMsg(".gps")
  else
    if pcall(function() return ma_gridnavieditbox:GetText() + 10 end) then
      local step = ma_gridnavieditbox:GetText()
      local newy
      local newx
      if way == "east" then  --East
        newy = y - step
        newx = x
      elseif way == "north" then --North
        newy = y
        newx = x + step
      elseif way == "south" then  --South
        newy = y
        newx = x - step
      else  --Wast
        newy = y + step
        newx = x
      end
      MangAdmin:ChatMsg(".go xy "..newx.." "..newy)
      MangAdmin:LogAction("Teleported to grid position: X: "..newx.." Y: "..newy)
    else
      MangAdmin:Print("Value must be a number!")
    end
  end
end

function GMCommands.ToggleChat(value)
  MangAdmin:ChatMsg(".gm chat "..value)
  MangAdmin:LogAction("Turned GM-Chat to "..value..".")
end

function GMCommands.ToggleWaterwalk(value)
  MangAdmin:ChatMsg(".waterwalk "..value)
  MangAdmin:LogAction("Turned Waterwalk to "..value..".")
  -- Optimistic UI update; do not call RequestStatus here because legacy
  -- .waterwalk may not update the cheat flag that .cheat status reports.
  if CheatStatusService then
    CheatStatusService:SetWater(value == "on")
  end
end

function GMCommands.ToggleAccountlock(value)
  MangAdmin:ChatMsg(".account lock "..value)
  MangAdmin:LogAction("Turned GM account lock to "..value..".")
end

function GMCommands.GMInGame()
  MangAdmin:ChatMsg(".gm ingame")
  MangAdmin:LogAction("Listed GMs in-game.")
end

function GMCommands.GMList()
  MangAdmin:ChatMsg(".gm list")
  MangAdmin:LogAction("Listed GM accounts.")
end

function GMCommands.PetCreate()
  MangAdmin:ChatMsg(".pet create")
  MangAdmin:LogAction("Created a pet.")
end

local paramCommands = {
  { "PetLearn",     ".pet learn ",           "Taught pet spell " },
  { "PetUnLearn",   ".pet unlearn ",         "Un-taught pet spell " },
  { "PetTP",        ".pet tp ",              "Modified pet training points by " },
  { "LookupTaxi",   ".lookup taxi ",         "Looked up Taxinode " },
  { "GoTaxiNode",   ".go taxinode ",         "Teleported to TaxiNode " },
  { "GoTrigger",    ".go trigger ",          "Teleported to Trigger " },
  { "GoXY",         ".go xy ",              "Teleported to XY " },
  { "GoXYZ",        ".go xyz ",             "Teleported to XYZ " },
  { "GoZoneXY",     ".go zonexy ",          "Teleported to ZoneXY " },
  { "LookupZone",   ".lookup area ",        "Looked up Zone " },
  { "Cast",         ".cast ",               "Cast spell " },
  { "CastBack",     ".cast back ",          "Cast Back spell " },
  { "CastDist",     ".cast dist ",          "Cast Dist spell " },
  { "CastSelf",     ".cast self ",          "Cast Self spell " },
  { "CastTarget",   ".cast target ",        "Cast Target spell " },
  { "ListItem",     ".list item ",          "Listed Item " },
  { "AcctCreate",   ".account create ",     "Created account: " },
  { "AcctDelete",   ".account delete ",     "Deleted account: " },
  { "AcctAddon",    ".account set addon ",  "Set account addon: " },
  { "AcctGMLvl",    ".account set gmlevel ","Set account gmlevel: " },
  { "AcctPasswd",   ".account set password ","Set account password: " },
  { "GMNotify",     ".gmnotify ",           "GM Notify: " },
  { "TeleAddButton",".tele add ",           "Added .tele location: " },
  { "TeleDelButton",".tele del ",           "Deleted .tele location: " },
}

for _, def in ipairs(paramCommands) do
  local name, cmd, logPrefix = def[1], def[2], def[3]
  GMCommands[name] = function()
    local param = ma_parameter:GetText()
    MangAdmin:ChatMsg(cmd..param)
    MangAdmin:LogAction(logPrefix..param)
  end
end

function GMCommands.GmClear()
  ma_parameter:SetText("")
end

function GMCommands.ResetSpeed()
  local lbl = TAConfig:GetColorCode("labeltext")
  ma_speedslider:SetValue(1)
  ma_speedsliderText:SetText(lbl.."Speed:|r |cFFFFFF001.0|r")
  MangAdmin:ChatMsg(".mod speed 1")
  MangAdmin:LogAction("Reset speed to 1.")
end

function GMCommands.ResetScale()
  local lbl = TAConfig:GetColorCode("labeltext")
  ma_scaleslider:SetValue(1)
  ma_scalesliderText:SetText(lbl.."Scale:|r |cFFFFFF001.0|r")
  MangAdmin:ChatMsg(".mod scale 1")
  MangAdmin:LogAction("Reset scale to 1.")
end

-- Global aliases for backwards compatibility with FunctionInit.lua
ToggleGMMode = GMCommands.ToggleGMMode
ToggleGodMode = GMCommands.ToggleGodMode
ToggleCooldownCheat = GMCommands.ToggleCooldownCheat
ToggleCastTimeCheat = GMCommands.ToggleCastTimeCheat
TogglePowerCheat = GMCommands.TogglePowerCheat
ToggleFlyMode = GMCommands.ToggleFlyMode
ToggleHoverMode = GMCommands.ToggleHoverMode
ToggleWhisper = GMCommands.ToggleWhisper
ToggleVisible = GMCommands.ToggleVisible
ToggleTaxicheat = GMCommands.ToggleTaxicheat
ToggleMaps = GMCommands.ToggleMaps
KillSomething = GMCommands.KillSomething
InstantKill = GMCommands.InstantKill
SetSpeed = GMCommands.SetSpeed
SetScale = GMCommands.SetScale
Screenie = GMCommands.Screenie
ShowBank = GMCommands.ShowBank
DismountPlayer = GMCommands.DismountPlayer
SetJail_A = GMCommands.SetJail_A
SetJail_H = GMCommands.SetJail_H
GridNavigate = GMCommands.GridNavigate
ToggleChat = GMCommands.ToggleChat
ToggleWaterwalk = GMCommands.ToggleWaterwalk
ToggleAccountlock = GMCommands.ToggleAccountlock
GMInGame = GMCommands.GMInGame
GMList = GMCommands.GMList
PetCreate = GMCommands.PetCreate
PetLearn = GMCommands.PetLearn
PetUnLearn = GMCommands.PetUnLearn
PetTP = GMCommands.PetTP
LookupTaxi = GMCommands.LookupTaxi
GoTaxiNode = GMCommands.GoTaxiNode
GoTrigger = GMCommands.GoTrigger
GoXY = GMCommands.GoXY
GoXYZ = GMCommands.GoXYZ
GoZoneXY = GMCommands.GoZoneXY
LookupZone = GMCommands.LookupZone
Cast = GMCommands.Cast
CastBack = GMCommands.CastBack
CastDist = GMCommands.CastDist
CastSelf = GMCommands.CastSelf
CastTarget = GMCommands.CastTarget
ListItem = GMCommands.ListItem
GmClear = GMCommands.GmClear
AcctCreate = GMCommands.AcctCreate
AcctDelete = GMCommands.AcctDelete
AcctAddon = GMCommands.AcctAddon
AcctGMLvl = GMCommands.AcctGMLvl
AcctPasswd = GMCommands.AcctPasswd
GMNotify = GMCommands.GMNotify
TeleAddButton = GMCommands.TeleAddButton
TeleDelButton = GMCommands.TeleDelButton
ResetSpeed = GMCommands.ResetSpeed
ResetScale = GMCommands.ResetScale
