-------------------------------------------------------------------------------------------------------------
--
-- GMAdmin
-- Services/LocationRecorderService.lua - Record game locations for export to TeleportTable.lua
--
-- Captures .gps output, stores entries in SavedVariables organized by continent/zone/name,
-- and generates formatted Lua code for easy copy-paste into TeleportTable.lua.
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

LocationRecorderService = LocationRecorderService or {}

LocationRecorderService._waitingForGPS = false
LocationRecorderService._pendingContinent = nil
LocationRecorderService._pendingZone = nil
LocationRecorderService._pendingName = nil
LocationRecorderService._pendingMap = nil

function LocationRecorderService:EnsureStorage()
  if not MangAdmin or not MangAdmin.db or not MangAdmin.db.account then return end
  if not MangAdmin.db.account.recordedLocations then
    MangAdmin.db.account.recordedLocations = {}
  end
end

function LocationRecorderService:RecordLocation(continent, zone, name)
  if not continent or continent == "" then
    MangAdmin:LogAction("Recorder: please enter a continent code.")
    return
  end
  if not zone or zone == "" then
    MangAdmin:LogAction("Recorder: please enter a zone name.")
    return
  end
  if not name or name == "" then
    MangAdmin:LogAction("Recorder: please enter a location name.")
    return
  end

  self._waitingForGPS = true
  self._pendingContinent = continent
  self._pendingZone = zone
  self._pendingName = name
  self._pendingMap = nil
  MangAdmin:ChatMsg(".gps")
end

function LocationRecorderService:FinishSave(x, y, z, mapId)
  local continent = self._pendingContinent
  local zone = self._pendingZone
  local name = self._pendingName
  mapId = mapId or self._pendingMap or "0"
  local cmd = ".go " .. x .. " " .. y .. " " .. z .. " " .. mapId

  self:EnsureStorage()
  local store = MangAdmin.db.account.recordedLocations
  if not store[continent] then store[continent] = {} end
  if not store[continent][zone] then store[continent][zone] = {} end
  store[continent][zone][name] = cmd

  self._waitingForGPS = false
  self._pendingContinent = nil
  self._pendingZone = nil
  self._pendingName = nil
  self._pendingMap = nil

  MangAdmin:LogAction("Recorded: [" .. continent .. "] " .. zone .. " > " .. name .. " -> " .. cmd)

  if LocationRecorderService.RefreshList then
    LocationRecorderService:RefreshList()
  end
end

function LocationRecorderService:DeleteLocation(continent, zone, name)
  self:EnsureStorage()
  local store = MangAdmin.db.account.recordedLocations
  if store[continent] and store[continent][zone] then
    store[continent][zone][name] = nil
    local empty = true
    for _ in pairs(store[continent][zone]) do empty = false; break end
    if empty then
      store[continent][zone] = nil
      local contEmpty = true
      for _ in pairs(store[continent]) do contEmpty = false; break end
      if contEmpty then store[continent] = nil end
    end
  end
  MangAdmin:LogAction("Recorder deleted: [" .. continent .. "] " .. zone .. " > " .. name)
end

function LocationRecorderService:DeleteAll()
  self:EnsureStorage()
  MangAdmin.db.account.recordedLocations = {}
  self._selectedIndex = nil
  MangAdmin:LogAction("Recorder: all recorded locations deleted.")
end

StaticPopupDialogs["GMADMIN_RECORDER_DELETE_ALL"] = {
  text = "Delete ALL recorded locations? This cannot be undone.",
  button1 = "Delete All",
  button2 = "Cancel",
  OnAccept = function()
    LocationRecorderService:DeleteAll()
    if LocationRecorderService.RefreshList then
      LocationRecorderService:RefreshList()
    end
  end,
  timeout = 0,
  whileDead = true,
  hideOnEscape = true,
}

function LocationRecorderService:GetFlatList()
  self:EnsureStorage()
  local list = {}
  local store = MangAdmin.db.account.recordedLocations
  if not store then return list end

  local continents = {}
  for cont in pairs(store) do table.insert(continents, cont) end
  table.sort(continents)

  for _, cont in ipairs(continents) do
    local zones = {}
    for z in pairs(store[cont]) do table.insert(zones, z) end
    table.sort(zones)
    for _, z in ipairs(zones) do
      local names = {}
      for n in pairs(store[cont][z]) do table.insert(names, n) end
      table.sort(names)
      for _, n in ipairs(names) do
        table.insert(list, {
          continent = cont,
          zone = z,
          name = n,
          cmd = store[cont][z][n],
        })
      end
    end
  end
  return list
end

local function LabelForContinent(code)
  for _, entry in ipairs(TeleContinents) do
    if entry.code == code then return entry.label end
  end
  return code
end

function LocationRecorderService:ExportAsLua()
  self:EnsureStorage()
  local store = MangAdmin.db.account.recordedLocations
  if not store then return "-- No recorded locations." end

  local lines = {}
  table.insert(lines, "-- Recorded Locations (paste into TeleportTable.lua)")
  table.insert(lines, "")

  local continents = {}
  for cont in pairs(store) do table.insert(continents, cont) end
  table.sort(continents)

  for _, cont in ipairs(continents) do
    table.insert(lines, "-- " .. cont .. " (" .. LabelForContinent(cont) .. ")")

    local zones = {}
    for z in pairs(store[cont]) do table.insert(zones, z) end
    table.sort(zones)

    for _, z in ipairs(zones) do
      table.insert(lines, "[\"" .. z .. "\"] = {")

      local names = {}
      for n in pairs(store[cont][z]) do table.insert(names, n) end
      table.sort(names)

      for _, n in ipairs(names) do
        table.insert(lines, "  [\"" .. n .. "\"] = \"" .. store[cont][z][n] .. "\",")
      end
      table.insert(lines, "},")
    end
    table.insert(lines, "")
  end

  return table.concat(lines, "\n")
end

-------------------------------------------------------------------------------------------------------------
-- UI list management
-------------------------------------------------------------------------------------------------------------

local LIST_ROWS = 10
local ROW_HEIGHT = 18

LocationRecorderService._selectedIndex = nil

function LocationRecorderService:RefreshList()
  local list = self:GetFlatList()
  local totalItems = #list
  local color = TAConfig:GetStyleColors()
  local drow = color.drow

  FauxScrollFrame_Update(ma_recorder_scrollframe, totalItems, LIST_ROWS, ROW_HEIGHT + 2)
  local offset = FauxScrollFrame_GetOffset(ma_recorder_scrollframe)

  for i = 1, LIST_ROWS do
    local row = getglobal("ma_recorder_row" .. i)
    local idx = offset + i
    if idx <= totalItems then
      local entry = list[idx]
      local label = entry.continent .. " > " .. entry.zone .. " > " .. entry.name
      row:SetText(((TAConfig and TAConfig.GetColorCode and TAConfig:GetColorCode("valuetext")) or "|cffffffff") .. label)
      row:Show()

      local tex = getglobal("ma_recorder_row" .. i .. "_texture")
      if self._selectedIndex == idx then
        tex:SetTexture(drow.r, drow.g, drow.b, 0.6)
      else
        tex:SetTexture(color.btn.r, color.btn.g, color.btn.b, 0.35)
      end

      row:SetScript("OnClick", function()
        LocationRecorderService._selectedIndex = idx
        LocationRecorderService:RefreshList()
      end)
      row:SetScript("OnEnter", function(self)
        local t = getglobal(self:GetName() .. "_texture")
        if LocationRecorderService._selectedIndex ~= idx then
          t:SetTexture(1, 1, 1, 0.15)
        end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(entry.cmd, 1, 1, 1, 1, true)
        GameTooltip:Show()
      end)
      row:SetScript("OnLeave", function(self)
        local t = getglobal(self:GetName() .. "_texture")
        if LocationRecorderService._selectedIndex ~= idx then
          t:SetTexture(color.btn.r, color.btn.g, color.btn.b, 0.35)
        else
          t:SetTexture(drow.r, drow.g, drow.b, 0.6)
        end
        GameTooltip:Hide()
      end)
    else
      row:Hide()
    end
  end
end

function LocationRecorderService:InitScrollFrame()
  if not ma_recorder_scrollframe then return end
  ma_recorder_scrollframe:SetScript("OnVerticalScroll", function(self, offset)
    FauxScrollFrame_OnVerticalScroll(self, offset, ROW_HEIGHT + 2, function()
      LocationRecorderService:RefreshList()
    end)
  end)
  ma_recorder_scrollframe:SetScript("OnShow", function()
    LocationRecorderService:RefreshList()
  end)
end

-------------------------------------------------------------------------------------------------------------
-- ChatBridge registration (GPS capture for recorder)
-------------------------------------------------------------------------------------------------------------

function LocationRecorderService:RegisterChatBridge()
  if not ChatBridge or not ChatBridge.Register then return end

  ChatBridge:Register("recorder_gps_outdoor", {
    patterns = { "You are" },
    precondition = function() return LocationRecorderService._waitingForGPS end,
    handler = function()
      return true, true
    end,
    priority = 1,
  })

  ChatBridge:Register("recorder_gps_map", {
    patterns = { "Map:%s*(%d+)" },
    precondition = function() return LocationRecorderService._waitingForGPS end,
    handler = function(text, frame, mapId)
      LocationRecorderService._pendingMap = mapId
      local clean = string.gsub(text, "|c%x%x%x%x%x%x%x%x", "")
      clean = string.gsub(clean, "|r", "")
      local x, y, z = string.match(clean, "X: ([%p%d%.]+) Y: ([%p%d%.]+) Z: ([%p%d%.]+)")
      if x then
        LocationRecorderService:FinishSave(x, y, z, mapId)
      end
      return true, true
    end,
    priority = 1,
  })

  ChatBridge:Register("recorder_gps_coords", {
    patterns = { "X: ([%p%d%.]+) Y: ([%p%d%.]+) Z: ([%p%d%.]+)" },
    precondition = function() return LocationRecorderService._waitingForGPS end,
    handler = function(text, frame, x, y, z)
      local clean = string.gsub(text or "", "|c%x%x%x%x%x%x%x%x", "")
      clean = string.gsub(clean, "|r", "")
      local inlineMap = string.match(clean, "Map:%s*(%d+)")
      LocationRecorderService:FinishSave(x, y, z, inlineMap)
      return true, true
    end,
    priority = 2,
  })

  ChatBridge:Register("recorder_gps_orientation", {
    patterns = { "Orientation:" },
    precondition = function() return LocationRecorderService._waitingForGPS end,
    handler = function()
      return true, true
    end,
    priority = 3,
  })
end

LocationRecorderService:RegisterChatBridge()
