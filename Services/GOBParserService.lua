-------------------------------------------------------------------------------------------------------------
--
-- TrinityAdmin Version 3.x
-- Services/GOBParserService.lua - Stateful GOB info / GPS / movement ChatBridge handlers
--
-- Migrated from the legacy AddMessage parser in GMAdmin.lua.
-- Handles: GOB target info, GOB info-info, GPS grid nav hook,
-- coordinate-based movement (cWorking), and waypoint confirmations.
--
-------------------------------------------------------------------------------------------------------------

GOBParserService = GOBParserService or {}

function GOBParserService:RegisterChatBridge()
  if not ChatBridge or not ChatBridge.Register then return end

  -- GOB target info (multi-line stateful accumulator, 6 lines)
  ChatBridge:Register("gob_target_info", {
    patterns = { ".*" },
    precondition = function() return GOBState.gettingGOBinfo and GOBState.gettingGOBinfo > 0 end,
    handler = function(text, frame)
      if GOBState.gettingGOBinfo == 1 then
        ma_gobtargetinfo:SetText("")
        ma_gobtargetinfo:SetText(ma_gobtargetinfo:GetText().."|cffffffff"..string.gsub(text, ']', ']\n|cffffffff'))
      else
        ma_gobtargetinfo:SetText(ma_gobtargetinfo:GetText().."\n|cffffffff"..string.gsub(text, ']', ']\n|cffffffff'))
      end
      GOBState.gettingGOBinfo = GOBState.gettingGOBinfo + 1
      if GOBState.gettingGOBinfo >= 7 then
        GOBState.gettingGOBinfo = 0
        GOBState.gettingGOBinfoinfo = 1
      end
      return true, ChatBridge.shouldSuppress()
    end,
    priority = 5,
  })

  -- GOB info-info (secondary multi-line, 4 lines after target info)
  ChatBridge:Register("gob_info_detail", {
    patterns = { ".*" },
    precondition = function() return GOBState.gettingGOBinfoinfo and GOBState.gettingGOBinfoinfo > 0 end,
    handler = function(text, frame)
      if GOBState.gettingGOBinfoinfo == 1 then
        ma_gobinfoinfo:SetText('')
        ma_gobinfoinfo:SetText(ma_gobinfoinfo:GetText()..text)
      else
        ma_gobinfoinfo:SetText(ma_gobinfoinfo:GetText().."\n"..text)
      end
      GOBState.gettingGOBinfoinfo = GOBState.gettingGOBinfoinfo + 1
      if GOBState.gettingGOBinfoinfo >= 5 then
        GOBState.gettingGOBinfoinfo = 0
      end
      return true, ChatBridge.shouldSuppress()
    end,
    priority = 4,
  })

  -- Coordinate movement system (cWorking GPS callback)
  ChatBridge:Register("gob_coordinate_move", {
    patterns = { "X: (.*) Y: (.*) Z: (.*) .*Orientation: (.*)" },
    precondition = function() return GOBState.cWorking and GOBState.cWorking == 1 end,
    handler = function(text, frame, rawX, rawY, rawZ, rawO)
      local cXv, cYv, cZv, cOv = tonumber(rawX), tonumber(rawY), tonumber(rawZ), tonumber(rawO)
      if not cXv or not cYv or not cZv or not cOv then return false end

      local nXv = cXv + (math.cos(cOv) * GOBState.incX)
      local nYv = cYv + (math.sin(cOv) * GOBState.incX)
      local tD = math.deg(cOv) + 90
      if tD > 360 then tD = tD - 360 end
      local nO = math.rad(tD)
      nXv = nXv + (math.cos(nO) * GOBState.incY)
      nYv = nYv + (math.sin(nO) * GOBState.incY)
      SendChatMessage('.go xyz '..' '..nXv..' '..nYv..' '..(cZv + GOBState.incZ))
      GOBState.incX = 0
      GOBState.incY = 0
      GOBState.incZ = 0

      local isChecked = ma_spawnonmovecheck:GetChecked()
      local isChecked2 = ma_moveonmovecheck:GetChecked()
      if isChecked == 1 then
        local ObjectN = ma_Obj_idbutton:GetText()
        SendChatMessage('.gob add '..ObjectN)
      elseif isChecked2 == 1 then
        SendChatMessage('.gob del '..ma_Obj_guidbutton:GetText())
        local ObjectN = ma_Obj_idbutton:GetText()
        SendChatMessage('.gob add '..ObjectN)
      end
      GOBState.cWorking = 0
      OBJTarget()
      return true, ChatBridge.shouldSuppress()
    end,
    priority = 6,
  })

  -- GPS hook for grid navigation
  ChatBridge:Register("gps_grid_navigate", {
    patterns = { Strings and Strings["ma_GmatchGPS"] or "X: (.-) Y: (.-) Z:" },
    handler = function(text, frame, x, y)
      if not MangAdmin or not MangAdmin.db or not MangAdmin.db.char then return false end
      local queue = MangAdmin.db.char.functionQueue
      if not queue then return false end
      for k, v in pairs(queue) do
        if v == "GridNavigate" then
          GridNavigate(string.format("%.1f", x), string.format("%.1f", y), nil)
          table.remove(queue, k)
          return true, ChatBridge.shouldSuppress()
        end
      end
      return false
    end,
    priority = 15,
  })

  -- Waypoint add confirmation
  ChatBridge:Register("waypoint_add_confirm", {
    patterns = { "Waypoint (%d+)" },
    precondition = function()
      return MangAdmin and MangAdmin.Way_Point_Add_Start_Read
        and MangAdmin:Way_Point_Add_Start_Read() and MangAdmin:Way_Point_Add_Start_Read() ~= 0
    end,
    handler = function(text, frame, wpNum)
      MangAdmin:Way_Point_Add_Start_Write(0)
      local wnpc = ma_NPC_guidbutton:GetText()
      MangAdmin:ChatMsg(".wp show on "..wnpc)
      MangAdmin:LogAction("Waypoint set OK")
      return true, ChatBridge.shouldSuppress()
    end,
    priority = 15,
  })
end

GOBParserService:RegisterChatBridge()
