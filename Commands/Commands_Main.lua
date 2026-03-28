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
end

function GMCommands.ToggleFlyMode(value)
  --if self:Selection("player") or self:Selection("self") or self:Selection("none") then
    local player = UnitName("target") or UnitName("player")
    MangAdmin:ChatMsg(".gm fly "..value)
    MangAdmin:LogAction("Turned Fly-mode "..value.." for "..player..".")
  --[[else
    self:Print(Locale["selectionerror1"])
  end]]
end

function GMCommands.ToggleHoverMode(value)
  MangAdmin:ChatMsg(".hover "..value)
  local status
  if value == 1 then
    status = "on"
  else
    status = "off"
  end
  MangAdmin:LogAction("Turned Hover-mode "..status..".")
end

function GMCommands.ToggleWhisper(value)
  MangAdmin:ChatMsg(".whispers "..value)
  MangAdmin:LogAction("Turned accepting whispers to "..value..".")
end

function GMCommands.ToggleVisible(value)
  MangAdmin:ChatMsg(".gm visible "..value)
  if value == "on" then
    MangAdmin:LogAction("Turned you visible.")
  else
    MangAdmin:LogAction("Turned you invisible.")
  end  
end

function GMCommands.ToggleTaxicheat(value)
  if MangAdmin:Selection("player") or MangAdmin:Selection("self") or MangAdmin:Selection("none") then
    local player = UnitName("target") or UnitName("player")
    MangAdmin:ChatMsg(".taxicheat "..value)
    if value == 1 then
      MangAdmin:LogAction("Activated taxicheat to "..player..".")
    else
      MangAdmin:LogAction("Disabled taxicheat to "..player..".")
    end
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
    --self:ChatMsg(".modify speed "..value)
    --self:ChatMsg(".modify fly "..value)
    --self:ChatMsg(".modify swim "..value)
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

function GMCommands.SetJail_A()
    MangAdmin:ChatMsg(".tele del ma_AllianceJail")
    local i = 1
    while i<100 do
        i=i+1
        MangAdmin:ChatMsg(".")
    end
    MangAdmin:ChatMsg(".tele add ma_AllianceJail")
    MangAdmin:LogAction("Set location of Alliance Jail")
end

function GMCommands.SetJail_H()
    MangAdmin:ChatMsg(".tele del ma_HordeJail")
    local i = 1
    while i<100 do
        i=i+1
        MangAdmin:ChatMsg(".")
    end
    MangAdmin:ChatMsg(".tele add ma_HordeJail")
    MangAdmin:LogAction("Set location of Horde Jail")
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

function GMCommands.PetLearn()
  local param = ma_parameter:GetText()
  MangAdmin:ChatMsg(".pet learn "..param)
  MangAdmin:LogAction("Taught pet spell "..param)
end

function GMCommands.PetUnLearn()
  local param = ma_parameter:GetText()
  MangAdmin:ChatMsg(".pet unlearn "..param)
  MangAdmin:LogAction("Un-taught pet spell "..param)
end

function GMCommands.PetTP()
  local param = ma_parameter:GetText()
  MangAdmin:ChatMsg(".pet tp "..param)
  MangAdmin:LogAction("Modified pet training points by "..param)
end

function GMCommands.LookupTaxi()
  local param = ma_parameter:GetText()
  MangAdmin:ChatMsg(".lookup taxi  "..param)
  MangAdmin:LogAction("Looked up Taxinode "..param)
end

function GMCommands.GoTaxiNode()
  local param = ma_parameter:GetText()
  MangAdmin:ChatMsg(".go taxinode "..param)
  MangAdmin:LogAction("Teleported to TaxiNode "..param)
end

function GMCommands.GoTrigger()
  local param = ma_parameter:GetText()
  MangAdmin:ChatMsg(".go trigger "..param)
  MangAdmin:LogAction("Teleported to Trigger "..param)
end

function GMCommands.GoXY()
  local param = ma_parameter:GetText()
  MangAdmin:ChatMsg(".go xy "..param)
  MangAdmin:LogAction("Teleported to XY "..param)
end

function GMCommands.GoXYZ()
  local param = ma_parameter:GetText()
  MangAdmin:ChatMsg(".go xyz "..param)
  MangAdmin:LogAction("Teleported to XYZ "..param)
end

function GMCommands.GoZoneXY()
  local param = ma_parameter:GetText()
  MangAdmin:ChatMsg(".go zonexy "..param)
  MangAdmin:LogAction("Teleported to ZoneXY "..param)
end

function GMCommands.LookupZone()
  local param = ma_parameter:GetText()
  MangAdmin:ChatMsg(".lookup area "..param)
  MangAdmin:LogAction("Looked up Zone "..param)
end

function GMCommands.Cast()
  local param = ma_parameter:GetText()
  MangAdmin:ChatMsg(".cast "..param)
  MangAdmin:LogAction("Cast spell "..param)
end

function GMCommands.CastBack()
  local param = ma_parameter:GetText()
  MangAdmin:ChatMsg(".cast back "..param)
  MangAdmin:LogAction("Cast Back spell "..param)
end

function GMCommands.CastDist()
  local param = ma_parameter:GetText()
  MangAdmin:ChatMsg(".cast dist "..param)
  MangAdmin:LogAction("Cast Dist spell "..param)
end

function GMCommands.CastSelf()
  local param = ma_parameter:GetText()
  MangAdmin:ChatMsg(".cast self "..param)
  MangAdmin:LogAction("Cast Self spell "..param)
end

function GMCommands.CastTarget()
  local param = ma_parameter:GetText()
  MangAdmin:ChatMsg(".cast target "..param)
  MangAdmin:LogAction("Cast Target spell "..param)
end

function GMCommands.ListItem()
  local param = ma_parameter:GetText()
  MangAdmin:ChatMsg(".list item "..param)
  MangAdmin:LogAction("Listed Item "..param)
end

function GMCommands.GmClear()
  ma_parameter:SetText("")
end

function GMCommands.AcctCreate()
  local param = ma_parameter:GetText()
  MangAdmin:ChatMsg(".account create "..param)
  MangAdmin:LogAction("Created account: "..param)
end

function GMCommands.AcctDelete()
  local param = ma_parameter:GetText()
  MangAdmin:ChatMsg(".account delete "..param)
  MangAdmin:LogAction("Deleted account: "..param)
end

function GMCommands.AcctAddon()
  local param = ma_parameter:GetText()
  MangAdmin:ChatMsg(".account set addon "..param)
  MangAdmin:LogAction("Set account addon: "..param)
end

function GMCommands.AcctGMLvl()
  local param = ma_parameter:GetText()
  MangAdmin:ChatMsg(".account set gmlevel "..param)
  MangAdmin:LogAction("Set account gmlevel: "..param)
end

function GMCommands.AcctPasswd()
  local param = ma_parameter:GetText()
  MangAdmin:ChatMsg(".account set password "..param)
  MangAdmin:LogAction("Set account password: "..param)
end

function GMCommands.GMNotify()
  local param = ma_parameter:GetText()
  MangAdmin:ChatMsg(".gmnotify "..param)
  MangAdmin:LogAction("GM Notify: "..param)
end

function GMCommands.TeleAddButton()
  local cname = ma_parameter:GetText()
  MangAdmin:ChatMsg(".tele add "..cname)
  MangAdmin:LogAction("Added .tele location: "..cname..".")

end

function GMCommands.TeleDelButton()
  local cname = ma_parameter:GetText()
  MangAdmin:ChatMsg(".tele del "..cname)
  MangAdmin:LogAction("Deleted .tele location: "..cname..".")

end

function GMCommands.ResetSpeed()
    ma_speedslider:SetValue(1)
    ma_speedsliderText:SetText("Speed: 1.0")
    MangAdmin:ChatMsg(".mod speed 1")
    
end

function GMCommands.ResetScale()
  ma_scaleslider:SetValue(1)
  ma_scalesliderText:SetText("Scale: 1.0")
  MangAdmin:ChatMsg(".mod scale 1")
end

-- Global aliases for backwards compatibility with FunctionInit.lua
ToggleGMMode = GMCommands.ToggleGMMode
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
