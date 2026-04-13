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

function GMCommands.OBJGo()
    if GOBNearbyService then GOBNearbyService._fetchingInfo = false end
    GOBState.gettingGOBinfo = 0
    GOBState.gettingGOBinfoinfo = 0
    local player = UnitName("target") or UnitName("player")
    local obj =	ma_Obj_guidbutton:GetText()
    MangAdmin:ChatMsg(".go object "..obj)
    MangAdmin:LogAction("Go Object for player "..player..".")
end

function GMCommands.OBJAdd()
    local player = UnitName("target") or UnitName("player")
    local obj =	ma_Obj_idbutton:GetText()
    MangAdmin:ChatMsg(".gobject add "..obj)
    MangAdmin:LogAction("Object Add for player "..player..".")
end

function GMCommands.OBJMove()
    local player = UnitName("target") or UnitName("player")
    local obj =	ma_Obj_guidbutton:GetText()
    MangAdmin:ChatMsg(".gobject move "..obj)
    MangAdmin:LogAction("Object Move for player "..player..".")
end

function GMCommands.OBJTurn()
    local player = UnitName("target") or UnitName("player")
    local obj =	ma_Obj_guidbutton:GetText()
    MangAdmin:ChatMsg(".gobject turn "..obj)
    MangAdmin:LogAction("Object Turn for player "..player..".")
end

function GMCommands.OBJDel()
    local player = UnitName("target") or UnitName("player")
    local obj =	ma_Obj_guidbutton:GetText()
    MangAdmin:ChatMsg(".gobject delete "..obj)
    MangAdmin:LogAction("Object Delete for player "..player..".")
end

function GMCommands.OBJNear()
    local player = UnitName("target") or UnitName("player")
    local dist = "25"
    if ma_gobnear_dist and ma_gobnear_dist.GetText then
      local d = strtrim(ma_gobnear_dist:GetText())
      if d ~= "" then dist = d end
    end
    if GOBNearbyService and GOBNearbyService.BeginCollect then
      GOBNearbyService:BeginCollect()
    end
    MangAdmin:ChatMsg(".gobject near " .. dist)
    MangAdmin:LogAction("Object Near (dist "..dist..") for player "..player..".")
end

function GMCommands.OBJTarget()
    if GOBNearbyService then GOBNearbyService._fetchingInfo = false end
    GOBState.gettingGOBinfo = 1
    GOBState.gettingGOBinfoinfo = 0
    GOBState._targetInfoStart = nil
    local player = UnitName("player")
    MangAdmin:ChatMsg(".gobject target")
    MangAdmin:LogAction("Object Target for player "..player..".")
    MangAdmin:ChatMsg(".gobject info")
end

function GMCommands.OBJActivate()
    local player = UnitName("target") or UnitName("player")
    MangAdmin:ChatMsg(".gobject activate "..ma_Obj_guidbutton:GetText())
    MangAdmin:LogAction("Object "..ma_Obj_guidbutton:GetText().." activated for player "..player..".")
end

function GMCommands.OBJAddTemp()
    local player = UnitName("target") or UnitName("player")
    local obj =	ma_Obj_idbutton:GetText()
    MangAdmin:ChatMsg(".gobject add temp "..obj)
    MangAdmin:LogAction("Object Add(Temp) for player "..player..".")
end

function GMCommands.OBJInfo()
    local player = UnitName("target") or UnitName("player")
    MangAdmin:ChatMsg(".gobject info")
    MangAdmin:LogAction("Object "..ma_Obj_guidbutton:GetText().." info obtained for player "..player..".")
end

function GMCommands.OBJSetPhase()
    local player = UnitName("target") or UnitName("player")
    local obj =	ma_Obj_guidbutton:GetText()
    local phase = ma_gobsetphaseinput:GetText()
    MangAdmin:ChatMsg(".gobject set phase "..obj.." "..phase)
    MangAdmin:LogAction("Object "..obj.." phase set to "..phase.." for player "..player..".")
end

function GMCommands.ShowGobModel()
    local Scale = UIParent:GetEffectiveScale();
    local Hypotenuse = ( ( GetScreenWidth() * Scale ) ^ 2 + ( GetScreenHeight() * Scale ) ^ 2 ) ^ 0.5;
    local CoordRight = ( ma_gobjectmodel:GetRight() - ma_gobjectmodel:GetLeft() ) / Hypotenuse 
    local CoordTop = ( ma_gobjectmodel:GetTop() - ma_gobjectmodel:GetBottom() ) / Hypotenuse 
    local Radian = 0.0174532925
    local gobdisplay = ma_gobdisplayid:GetText()
    local fu = tonumber(gobdisplay)
    ma_gobjectmodel:SetSequence(0)
	ma_gobjectmodel:SetCamera(2)
    ma_gobjectmodel:SetModelScale(0.5)
    ma_gobjectmodel:SetPosition((CoordRight/2),(CoordTop/2),0)
    ma_gobjectmodel:SetLight(1, 0, 0, -0.707, -0.707, 0.7, 1.0, 1.0, 1.0, 0.8, 1.0, 1.0, 0.8)
    tVar=""
    tVar = ModelA[fu]
    if not tVar then
        ma_gobinfoinfo="No data for this model"
    else 
        ma_gobjectmodel:SetModel(tVar)
    end
end

function GMCommands.GobModelRotateLeft()
  ma_gobjectmodel.rotation = ma_gobjectmodel.rotation - 0.3
  ma_gobjectmodel:SetRotation(ma_gobjectmodel.rotation)
  PlaySound("igInventoryRotateCharacter")
end

function GMCommands.GobModelRotateRight()
  ma_gobjectmodel.rotation = ma_gobjectmodel.rotation + 0.3
  ma_gobjectmodel:SetRotation(ma_gobjectmodel.rotation)
  PlaySound("igInventoryRotateCharacter")
end

function GMCommands.InitGobModelFrame()
  ma_gobjectmodel:SetScript("OnUpdate", function() MangAdminModelOnUpdate(arg1) end)
  ma_gobjectmodel.rotation = 0.61
  ma_gobjectmodel:SetRotation(0.61)
end

function GMCommands.GobModelZoomIn()
  ma_gobjectmodel:SetModelScale(ma_gobjectmodel:GetModelScale() + .1)
end

function GMCommands.GobModelZoomOut()
  ma_gobjectmodel:SetModelScale(ma_gobjectmodel:GetModelScale() - .1)
end

function GMCommands.CheckToggle(action)
    if action == "spawn" then
        ma_moveonmovecheck:SetChecked(false)
    elseif action == "move" then
        ma_spawnonmovecheck:SetChecked(false)
    else
    end

end

local function BeginDpadMove()
    GOBState.gettingGOBinfo = 0
    GOBState.gettingGOBinfoinfo = 0
    GOBState.cWorking = 1
    GOBState.incX = 0
    GOBState.incY = 0
    GOBState.incZ = 0
    GOBState.cO = 0
    GOBState._gotCoords = false
    GOBState._gotOrientation = false
    GOBState._moveTimeout = nil
    GOBState._dpadStart = GetTime()
    if GOBNearbyService then
        GOBNearbyService._fetchingInfo = false
        GOBNearbyService._collecting = false
    end
end

local function getDpadDist()
    if ma_gobmovedist then
        return tonumber(ma_gobmovedist:GetText()) or 1
    end
    return 1
end

local function checkDpadTimeout()
    if GOBState.cWorking == 1 and GOBState._dpadStart then
        if (GetTime() - GOBState._dpadStart) > 3 then
            GOBState.cWorking = 0
            GOBState._gotCoords = false
            GOBState._gotOrientation = false
            GOBState._moveTimeout = nil
            GOBState._dpadStart = nil
            return true
        end
    end
    return false
end

function GMCommands.DMUP()
    checkDpadTimeout()
    if GOBState.cWorking == 0 then
        BeginDpadMove()
        GOBState.incZ = getDpadDist()
        MangAdmin:ChatMsg(".gps")
        MangAdmin:LogAction("Object D-pad move: Up "..getDpadDist())
    end
end

function GMCommands.DMDown()
    checkDpadTimeout()
    if GOBState.cWorking == 0 then
        BeginDpadMove()
        GOBState.incZ = 0 - getDpadDist()
        MangAdmin:ChatMsg(".gps")
        MangAdmin:LogAction("Object D-pad move: Down "..getDpadDist())
    end
end

function GMCommands.DMLeft()
    checkDpadTimeout()
    if GOBState.cWorking == 0 then
        BeginDpadMove()
        GOBState.incY = getDpadDist()
        MangAdmin:ChatMsg(".gps")
        MangAdmin:LogAction("Object D-pad move: Left "..getDpadDist())
    end
end

function GMCommands.DMRight()
    checkDpadTimeout()
    if GOBState.cWorking == 0 then
        BeginDpadMove()
        GOBState.incY = 0 - getDpadDist()
        MangAdmin:ChatMsg(".gps")
        MangAdmin:LogAction("Object D-pad move: Right "..getDpadDist())
    end
end

function GMCommands.DMSS()
    checkDpadTimeout()
    if GOBState.cWorking == 0 then
        BeginDpadMove()
        MangAdmin:ChatMsg(".gps")
        MangAdmin:LogAction("Object D-pad move: Center")
    end
end

function GMCommands.DMSS2()
    local isChecked = ma_spawnonmovecheck:GetChecked()
    local isChecked2 = ma_moveonmovecheck:GetChecked()
    if isChecked == 1 then
        local ObjectN = ma_Obj_idbutton:GetText()
        MangAdmin:ChatMsg('.gobject add '..ObjectN)
        MangAdmin:LogAction("Object spawn-on-move: added "..ObjectN)
    elseif isChecked2 == 1 then
        MangAdmin:ChatMsg('.gobject delete '..ma_Obj_guidbutton:GetText())
        local ObjectN = ma_Obj_idbutton:GetText()
        MangAdmin:ChatMsg('.gobject add '..ObjectN)
        MangAdmin:LogAction("Object move-on-move: deleted and re-added "..ObjectN)
    end
    OBJTarget()
end

function GMCommands.DMFront()
    checkDpadTimeout()
    if GOBState.cWorking == 0 then
        BeginDpadMove()
        GOBState.incX = getDpadDist()
        MangAdmin:ChatMsg(".gps")
        MangAdmin:LogAction("Object D-pad move: Forward "..getDpadDist())
    end
end

function GMCommands.DMBack()
    checkDpadTimeout()
    if GOBState.cWorking == 0 then
        BeginDpadMove()
        GOBState.incX = 0 - getDpadDist()
        MangAdmin:ChatMsg(".gps")
        MangAdmin:LogAction("Object D-pad move: Back "..getDpadDist())
    end
end

-- Global aliases for backwards compatibility with FunctionInit.lua
OBJGo = GMCommands.OBJGo
OBJAdd = GMCommands.OBJAdd
OBJMove = GMCommands.OBJMove
OBJTurn = GMCommands.OBJTurn
OBJDel = GMCommands.OBJDel
OBJNear = GMCommands.OBJNear
OBJTarget = GMCommands.OBJTarget
OBJActivate = GMCommands.OBJActivate
OBJAddTemp = GMCommands.OBJAddTemp
OBJInfo = GMCommands.OBJInfo
OBJSetPhase = GMCommands.OBJSetPhase
ShowGobModel = GMCommands.ShowGobModel
GobModelRotateLeft = GMCommands.GobModelRotateLeft
GobModelRotateRight = GMCommands.GobModelRotateRight
InitGobModelFrame = GMCommands.InitGobModelFrame
GobModelZoomIn = GMCommands.GobModelZoomIn
GobModelZoomOut = GMCommands.GobModelZoomOut
CheckToggle = GMCommands.CheckToggle
DMUP = GMCommands.DMUP
DMDown = GMCommands.DMDown
DMLeft = GMCommands.DMLeft
DMRight = GMCommands.DMRight
DMSS = GMCommands.DMSS
DMSS2 = GMCommands.DMSS2
DMFront = GMCommands.DMFront
DMBack = GMCommands.DMBack
