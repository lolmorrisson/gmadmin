-------------------------------------------------------------------------------------------------------------
--
-- GMAdmin
-- Services/GOBParserService.lua - Stateful GOB info / GPS / movement ChatBridge handlers
--
-- Migrated from the legacy AddMessage parser in GMAdmin.lua.
-- Handles: GOB target info, GOB info-info, GPS grid nav hook,
-- coordinate-based movement (cWorking), and waypoint confirmations.
--
--
-- Fork of TrinityAdmin / MangAdmin. See CREDITS.md.
--
-- Copyright (C) 2018 Free Software Foundation, Inc.
-- License GPLv3+: GNU GPL version 3 or later <http://gnu.org/licenses/gpl.html>
-- This is free software: you are free to change and redistribute it.
-- There is NO WARRANTY, to the extent permitted by law.
--
-- You should have received a copy of the GNU General Public License
-- along with this program; if not, write to the Free Software
-- Foundation, Inc., 59 Temple Place, Suite 330, Boston, MA  02111-1307  USA
-------------------------------------------------------------------------------------------------------------

GOBParserService = GOBParserService or {}

-------------------------------------------------------------------------------------------------------------
-- Nearby Objects Service (inline to guarantee load)
-------------------------------------------------------------------------------------------------------------

if not GOBNearbyService then GOBNearbyService = {} end
GOBNearbyService.results = {}
GOBNearbyService._collecting = false
GOBNearbyService._selectedIndex = nil
GOBNearbyService._fetchingInfo = false

local NB_ROWS = 10
local NB_ROW_H = 18
local NB_STEP = NB_ROW_H + 2

function GOBNearbyService:BeginCollect()
  self.results = {}
  self._collecting = true
  self._selectedIndex = nil
  if ma_gobnearby_scroll and FauxScrollFrame_Update then
    self:RefreshList()
  end
  local status = getglobal("ma_gobnearby_status")
  if status then status:SetText("") end
end

function GOBNearbyService:EndCollect(count)
  self._collecting = false
  local status = getglobal("ma_gobnearby_status")
  if status then
    status:SetText("|cffcccccc" .. #self.results .. " object(s) found|r")
  end
  if ma_gobnearby_scroll and FauxScrollFrame_Update then
    self:RefreshList()
  end
end

function GOBNearbyService:AddResult(entry, guid, name, x, y, z, mapId)
  table.insert(self.results, {
    entry = entry, guid = guid, name = name,
    x = x, y = y, z = z, mapId = mapId,
  })
end

function GOBNearbyService:SelectRow(index)
  local item = self.results[index]
  if not item then return end
  self._selectedIndex = index
  if ma_Obj_guidbutton then ma_Obj_guidbutton:SetText(item.guid) end
  if ma_Obj_idbutton then ma_Obj_idbutton:SetText(item.entry) end
  if GOBState then
    GOBState.gettingGOBinfo = 0
    GOBState.gettingGOBinfoinfo = 0
  end
  self._fetchingInfo = true
  self._infoTimeout = nil
  if MangAdmin and MangAdmin.ChatMsg then
    MangAdmin:ChatMsg(".gobject info " .. item.entry)
  end
  self:RefreshList()
end

function GOBNearbyService:GetRowColor(dataIdx)
  local clr = TAConfig and TAConfig.GetStyleColors and TAConfig:GetStyleColors()
  if not clr then return 0.3, 0.3, 0.3, 0.35 end
  if dataIdx == self._selectedIndex then
    return clr.btn.r, clr.btn.g, clr.btn.b, 0.7
  else
    return clr.drow.r, clr.drow.g, clr.drow.b, 0.35
  end
end

function GOBNearbyService:RefreshList()
  if not ma_gobnearby_scroll then return end
  local offset = FauxScrollFrame_GetOffset(ma_gobnearby_scroll) or 0
  local total = #self.results

  FauxScrollFrame_Update(ma_gobnearby_scroll, total, NB_ROWS, NB_STEP)

  local sb = getglobal("ma_gobnearby_scrollScrollBar")
  if sb then
    if total > NB_ROWS then
      sb:Show()
    else
      sb:Hide()
    end
  end

  for i = 1, NB_ROWS do
    local row = getglobal("ma_gobnearby_row" .. i)
    if not row then break end
    local dataIdx = offset + i
    if dataIdx <= total then
      local item = self.results[dataIdx]
      row:SetText(item.name)
      row:Show()
      local tex = getglobal("ma_gobnearby_row" .. i .. "_texture")
      if tex then
        tex:SetTexture(self:GetRowColor(dataIdx))
      end
    else
      row:SetText("")
      row:Hide()
      local tex = getglobal("ma_gobnearby_row" .. i .. "_texture")
      if tex then tex:SetTexture(0, 0, 0, 0) end
    end
  end
end

function GOBNearbyService:InitScrollFrame()
  if not ma_gobnearby_scroll then return end
  ma_gobnearby_scroll:SetScript("OnVerticalScroll", function(self, offset)
    FauxScrollFrame_OnVerticalScroll(self, offset, NB_STEP, function()
      GOBNearbyService:RefreshList()
    end)
  end)
  -- Hide scrollbar on initial load (no items yet)
  FauxScrollFrame_Update(ma_gobnearby_scroll, 0, NB_ROWS, NB_STEP)
  local scrollbar = getglobal("ma_gobnearby_scrollScrollBar")
  if scrollbar then scrollbar:Hide() end
  ma_gobnearby_scroll:SetScript("OnShow", function()
    GOBNearbyService:RefreshList()
  end)
  for i = 1, NB_ROWS do
    local row = getglobal("ma_gobnearby_row" .. i)
    if row then
      row:Hide()
      local idx = i
      -- Re-hide empty rows when the group visibility system shows them
      row:SetScript("OnShow", function(self)
        self:RegisterForClicks("LeftButtonDown")
        local offset = FauxScrollFrame_GetOffset(ma_gobnearby_scroll) or 0
        local dataIdx = offset + idx
        if dataIdx > #GOBNearbyService.results then
          self:Hide()
        end
      end)
      row:SetScript("OnClick", function()
        local offset = FauxScrollFrame_GetOffset(ma_gobnearby_scroll) or 0
        GOBNearbyService:SelectRow(offset + idx)
      end)
      row:SetScript("OnEnter", function()
        local offset = FauxScrollFrame_GetOffset(ma_gobnearby_scroll) or 0
        local dataIdx = offset + idx
        local item = GOBNearbyService.results[dataIdx]
        if not item then return end

        local tex = getglobal("ma_gobnearby_row" .. idx .. "_texture")
        if tex then
          tex:SetTexture(1, 1, 1, 0.15)
        end

        local L = "|cff7fccff"
        local V = (TAConfig and TAConfig.GetColorCode and TAConfig:GetColorCode("valuetext")) or "|cffffffff"
        local R = "|r"
        GameTooltip:SetOwner(row, "ANCHOR_RIGHT")
        GameTooltip:AddLine(item.name, 1, 0.82, 0)
        local line2 = L.."Entry: "..R..V..item.entry..R.."  "..L.."GUID: "..R..V..item.guid..R
        if item.mapId then
          line2 = line2.."  "..L.."Map: "..R..V..item.mapId..R
        end
        GameTooltip:AddLine(line2, 1, 1, 1)
        if item.displayId or (item.x and item.y and item.z) then
          local line3 = ""
          if item.displayId then
            line3 = L.."Display: "..R..V..item.displayId..R
          end
          if item.x and item.y and item.z then
            local cx = string.format("%.1f", tonumber(item.x) or 0)
            local cy = string.format("%.1f", tonumber(item.y) or 0)
            local cz = string.format("%.1f", tonumber(item.z) or 0)
            if line3 ~= "" then line3 = line3.."  " end
            line3 = line3..L.."Loc: "..R..V..cx..", "..cy..", "..cz..R
          end
          GameTooltip:AddLine(line3, 1, 1, 1)
        end
        GameTooltip:Show()
      end)
      row:SetScript("OnLeave", function()
        GameTooltip:Hide()
        local offset = FauxScrollFrame_GetOffset(ma_gobnearby_scroll) or 0
        local dataIdx = offset + idx
        local tex = getglobal("ma_gobnearby_row" .. idx .. "_texture")
        if tex then
          if dataIdx <= #GOBNearbyService.results then
            tex:SetTexture(GOBNearbyService:GetRowColor(dataIdx))
          else
            tex:SetTexture(0, 0, 0, 0)
          end
        end
      end)
    end
  end
end

function GOBParserService:RegisterChatBridge()
  if not ChatBridge or not ChatBridge.Register then return end

  -- GOB target: parse GUID/Entry from .gobject target response and suppress.
  -- Terminates on "Name:" (the last line of .gobject info output) or after a
  -- 3-second safety timeout.  The counter is a generous safety net only.
  ChatBridge:Register("gob_target_info", {
    patterns = { ".*" },
    precondition = function()
      if not GOBState.gettingGOBinfo or GOBState.gettingGOBinfo <= 0 then return false end
      if GOBState._targetInfoStart and (GetTime() - GOBState._targetInfoStart) > 3 then
        GOBState.gettingGOBinfo = 0
        return false
      end
      return true
    end,
    handler = function(text, frame)
      if GOBState.gettingGOBinfo == 1 then
        GOBState._targetInfoStart = GetTime()
      end

      local cl = text or ""
      cl = string.gsub(cl, "|c%x%x%x%x%x%x%x%x", "")
      cl = string.gsub(cl, "|r", "")
      cl = string.gsub(cl, "|H.-|h(.-)|h", "%1")

      local guid, entryId = string.match(cl, "GUID:%s*(%d+)%s+ID:%s*(%d+)")
      if guid then
        ma_Obj_guidbutton:SetText(guid)
        ma_Obj_idbutton:SetText(entryId)
      end

      local displayId = string.match(cl, "DisplayID:%s*(%d+)")
      if displayId then
        if ma_gobdisplayid then ma_gobdisplayid:SetText(displayId) end
        if ShowGobModel then ShowGobModel() end
      end

      GOBState.gettingGOBinfo = GOBState.gettingGOBinfo + 1

      if string.match(cl, "Name:") then
        GOBState.gettingGOBinfo = 0
      elseif GOBState.gettingGOBinfo >= 30 then
        GOBState.gettingGOBinfo = 0
      end

      return true, true
    end,
    priority = 5,
  })

  -- Unified GPS handler: the server sends the entire .gps response as a
  -- single message containing Map, X/Y/Z, and Orientation.  Parse it all
  -- in one handler so that no earlier pattern can claim the message first.
  ChatBridge:Register("gob_move_gps", {
    patterns = { "You are", "Map:" },
    precondition = function() return GOBState.cWorking and GOBState.cWorking == 1 end,
    handler = function(text, frame)
      local cl = text or ""
      cl = string.gsub(cl, "|c%x%x%x%x%x%x%x%x", "")
      cl = string.gsub(cl, "|r", "")
      cl = string.gsub(cl, "|H.-|h(.-)|h", "%1")

      local mapId = string.match(cl, "Map:%s*(%d+)")
      if mapId then
        GOBState.cMap = tonumber(mapId) or 0
      end

      local rawX = string.match(cl, "[%s,]X:%s*([%-%.%d]+)")
      local rawY = string.match(cl, "[%s,]Y:%s*([%-%.%d]+)")
      local rawZ = string.match(cl, "[%s,]Z:%s*([%-%.%d]+)")
      if not rawX or not rawY or not rawZ then return true, true end

      local cXv = tonumber(rawX)
      local cYv = tonumber(rawY)
      local cZv = tonumber(rawZ)
      if not cXv or not cYv or not cZv then
        GOBState.cWorking = 0
        return true, true
      end

      local rawO = string.match(cl, "Orientation:%s*([%-%.%d]+)")
      local cOv = rawO and tonumber(rawO) or 0

      local incX = GOBState.incX or 0
      local incY = GOBState.incY or 0
      local incZ = GOBState.incZ or 0
      local cMap = GOBState.cMap or 0

      GOBState.cWorking = 0
      GOBState._gotCoords = false
      GOBState._gotOrientation = false
      GOBState._moveTimeout = nil
      GOBState.incX = 0
      GOBState.incY = 0
      GOBState.incZ = 0

      local nXv = cXv + (math.cos(cOv) * incX)
      local nYv = cYv + (math.sin(cOv) * incX)
      local tD = math.deg(cOv) + 90
      if tD > 360 then tD = tD - 360 end
      local nO = math.rad(tD)
      nXv = nXv + (math.cos(nO) * incY)
      nYv = nYv + (math.sin(nO) * incY)
      local newZ = cZv + incZ
      local cmd = string.format(".go xyz %.4f %.4f %.4f %d", nXv, nYv, newZ, cMap)
      MangAdmin:ChatMsg(cmd)

      if ma_spawnonmovecheck and ma_spawnonmovecheck:GetChecked() == 1 then
        local ObjectN = ma_Obj_idbutton:GetText()
        MangAdmin:ChatMsg('.gobject add '..ObjectN)
      elseif ma_moveonmovecheck and ma_moveonmovecheck:GetChecked() == 1 then
        MangAdmin:ChatMsg('.gobject delete '..ma_Obj_guidbutton:GetText())
        local ObjectN = ma_Obj_idbutton:GetText()
        MangAdmin:ChatMsg('.gobject add '..ObjectN)
      end

      return true, true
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
  ---------------------------------------------------------------------------
  -- Nearby Objects: parse .gobject near output into list
  ---------------------------------------------------------------------------

  ChatBridge:Register("gob_near_row", {
    patterns = { "Entry:" },
    precondition = function() return GOBNearbyService._collecting end,
    handler = function(text, frame)
      local cl = text
      if cl then
        cl = string.gsub(cl, "|c%x%x%x%x%x%x%x%x", "")
        cl = string.gsub(cl, "|r", "")
      end
      local entry, guid = string.match(cl, "Entry:%s*(%d+)%s+guid:%s*(%d+)")
      if not entry then return true, true end
      local raw = string.match(cl, "%[(.-)%]") or "Unknown"
      local name = string.match(raw, "^(.-)%s+X:") or raw
      name = string.gsub(name, "%s+$", "")
      local x = string.match(cl, "X:([%-%.%d]+)")
      local y = string.match(cl, "Y:([%-%.%d]+)")
      local z = string.match(cl, "Z:([%-%.%d]+)")
      local mapId = string.match(cl, "MapId:(%d+)")
      GOBNearbyService:AddResult(entry, guid, name, x, y, z, mapId)
      return true, true
    end,
    priority = 3,
  })

  ChatBridge:Register("gob_near_summary", {
    patterns = { "Found near gameobjects" },
    precondition = function() return GOBNearbyService._collecting end,
    handler = function(text, frame)
      local count = string.match(text, ":%s*(%d+)%s*$") or "0"
      GOBNearbyService:EndCollect(tonumber(count) or 0)
      return true, true
    end,
    priority = 3,
  })

  ChatBridge:Register("gob_near_info_catch", {
    patterns = { ".*" },
    precondition = function()
      if GOBState and GOBState.cWorking == 1 then return false end
      return GOBNearbyService._fetchingInfo
    end,
    handler = function(text, frame)
      local cl = text
      if cl then
        cl = string.gsub(cl, "|c%x%x%x%x%x%x%x%x", "")
        cl = string.gsub(cl, "|r", "")
      end

      local displayId = string.match(cl, "DisplayID:%s*(%d+)")
      if displayId then
        if ma_gobdisplayid then ma_gobdisplayid:SetText(displayId) end
        if ShowGobModel then ShowGobModel() end
        local selIdx = GOBNearbyService._selectedIndex
        if selIdx and GOBNearbyService.results[selIdx] then
          GOBNearbyService.results[selIdx].displayId = displayId
        end
      end

      if string.match(cl, "Name:") then
        GOBNearbyService._fetchingInfo = false
      end

      if not GOBNearbyService._infoTimeout then
        GOBNearbyService._infoTimeout = GetTime()
      end
      if (GetTime() - GOBNearbyService._infoTimeout) > 3 then
        GOBNearbyService._fetchingInfo = false
        GOBNearbyService._infoTimeout = nil
      end

      return true, true
    end,
    priority = 3,
  })

end

GOBParserService:RegisterChatBridge()
