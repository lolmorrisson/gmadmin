-------------------------------------------------------------------------------------------------------------
--
-- GMAdmin
-- Core/Utils.lua - Shared utility functions (extracted from GMAdmin.lua)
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

-------------------------------------------------------------------------------------------------------------
-- LogService: backing store, auto-categorisation, filtering, persistence
-------------------------------------------------------------------------------------------------------------

LogService = LogService or {}
LogService.entries = {}
LogService.filters = {}
LogService.MAX_ENTRIES = 500

LogService.categories = {
  { key = "gob",    color = "|cff33ff33", patterns = { "Object", "Waypoint", "gobject", "GOB" } },
  { key = "npc",    color = "|cff33ccff", patterns = { "NPC", "creature", "Creature" } },
  { key = "tele",   color = "|cffcc66ff", patterns = { "Teleport", "grid", "Grid", "location", "Recorded", "Custom teleport" } },
  { key = "ticket", color = "|cffffaa33", patterns = { "[Tt]icket" } },
  { key = "server", color = "|cffff4444", patterns = { "[Ss]erver", "Shut down", "shut down", "Announced", "Reload", "Smart Scripts" } },
  { key = "search", color = "|cff44ffff", patterns = { "Search", "Lookup" } },
  { key = "system", color = "|cff999999", patterns = { "ChatBridge", "handler" } },
}

function LogService:DetectCategory(msg)
  for _, cat in ipairs(self.categories) do
    for _, pat in ipairs(cat.patterns) do
      if string.find(msg, pat) then return cat.key end
    end
  end
  return "other"
end

function LogService:GetCategoryColor(key)
  for _, cat in ipairs(self.categories) do
    if cat.key == key then return cat.color end
  end
  return "|cffffff00"
end

function LogService:IsFiltered(category)
  return self.filters[category]
end

function LogService:ToggleFilter(category)
  self.filters[category] = not self.filters[category]
  self:Refresh()
end

function LogService:ShowAll()
  for k in pairs(self.filters) do self.filters[k] = nil end
  self.filters = {}
  self:Refresh()
end

function LogService:Add(msg, category)
  local entry = {
    time = date("%H:%M:%S"),
    cat = category or self:DetectCategory(msg),
    msg = msg,
  }
  table.insert(self.entries, entry)
  if #self.entries > self.MAX_ENTRIES then
    table.remove(self.entries, 1)
  end
  if not self:IsFiltered(entry.cat) and ma_logframe then
    local catColor = self:GetCategoryColor(entry.cat)
    local ts = TAConfig:GetColorCode("labeltext") .. "[" .. entry.time .. "]|r "
    ma_logframe:AddMessage(ts .. catColor .. entry.msg .. "|r", 1.0, 1.0, 1.0)
  end
  self:UpdateStatus()
end

function LogService:Refresh()
  if not ma_logframe then return end
  ma_logframe:Clear()
  for _, entry in ipairs(self.entries) do
    if not self:IsFiltered(entry.cat) then
      local catColor = self:GetCategoryColor(entry.cat)
      local ts = TAConfig:GetColorCode("labeltext") .. "[" .. entry.time .. "]|r "
      ma_logframe:AddMessage(ts .. catColor .. entry.msg .. "|r", 1.0, 1.0, 1.0)
    end
  end
  self:UpdateStatus()
end

function LogService:Clear()
  self.entries = {}
  if ma_logframe then ma_logframe:Clear() end
  self:UpdateStatus()
end

function LogService:GetVisibleCount()
  local count = 0
  for _, entry in ipairs(self.entries) do
    if not self:IsFiltered(entry.cat) then count = count + 1 end
  end
  return count
end

function LogService:UpdateStatus()
  if not ma_log_status then return end
  local vis = self:GetVisibleCount()
  local total = #self.entries
  if vis == total then
    ma_log_status:SetText("|cffaaaaaa" .. total .. " entries|r")
  else
    ma_log_status:SetText("|cffaaaaaa" .. vis .. " / " .. total .. " entries|r")
  end
end

function LogService:Save()
  if not MangAdmin or not MangAdmin.db or not MangAdmin.db.account then return end
  MangAdmin.db.account.logEntries = self.entries
end

function LogService:Restore()
  if not MangAdmin or not MangAdmin.db or not MangAdmin.db.account then return end
  local saved = MangAdmin.db.account.logEntries
  if saved and type(saved) == "table" then
    self.entries = saved
  end
  self:Refresh()
end

function MangAdmin:LogAction(msg)
  LogService:Add(msg)
end

function MangAdmin:ChatMsg(msg, msgt, recipient)
  if self.db and self.db.account and self.db.account.style and self.db.account.style.showchat then
    local prefix = "|cff00ccff[CMD]|r "
    DEFAULT_CHAT_FRAME:AddMessage(prefix .. (msg or ""), 0.6, 0.6, 0.6)
  end
  msgt = msgt or "say"
  if msgt == "addon" then
    if recipient then
      SendAddonMessage("", msg, "WHISPER", recipient)
    else
      SendAddonMessage("", msg, "GUILD")
    end
  else
    if recipient then
      SendChatMessage(msg, "WHISPER", nil, recipient)
    else
      SendChatMessage(msg, msgt, nil, nil)
    end
  end
end

function MangAdmin:Selection(selection)
  if selection == "player" then
    if UnitIsPlayer("target") then
      return true
    end
  elseif selection == "self" then
    if UnitIsUnit("target", "player") then
      return true
    end
  elseif selection == "none" then
    if not UnitName("target") then
      return true
    end
  else
    error("Argument 'selection' can be 'player','self', or 'none'!")
    return false
  end
end

function MangAdmin:AndBit(value, test)
  return mod(value, test * 2) >= test
end

function MangAdmin:SetLanguage()
  if self.db.account.language then
    Locale:SetLocale(self.db.account.language)
    if self.db.account.localesearchstring then
      Strings:SetLocale(self.db.account.language)
    else
      Strings:SetLocale("enUS")
    end
  else
    self.db.account.language = Locale:GetLocale()
  end
end

function MangAdmin:ChangeLanguage(locale)
  self.db.account.localesearchstring = ma_checklocalsearchstringsbutton:GetChecked()
  self.db.account.language = locale
  ReloadUI()
end

local function pairsByKeys(t, f)
  if t == nil then
    return function() return nil end
  end
  local a = {}
  for n in pairs(t) do table.insert(a, n) end
  table.sort(a, f)
  local i = 0
  local iter = function()
    i = i + 1
    if a[i] == nil then return nil
    else return a[i], t[a[i]]
    end
  end
  return iter
end
_G.pairsByKeys = pairsByKeys

-------------------------------------------------------------------------------------------------------------
-- NPC/Object ID state accessors (extracted from GMAdmin.lua module-level locals)
-- These were file-local in GMAdmin.lua but are accessed by multiple services.
-------------------------------------------------------------------------------------------------------------

local mang_Waypoint_start = 0
local mang_ID_start = 0
local mang_ID_guid = ""
local mang_ID_entryid = ""
local mang_OID_start = 0
local mang_OID_guid = ""
local mang_OID_entryid = ""

function MangAdmin:Way_Point_Add_Start_Write(num) mang_Waypoint_start = num end
function MangAdmin:Way_Point_Add_Start_Read() return mang_Waypoint_start end

function MangAdmin:ID_Setting_Start_Write(num) mang_ID_start = num end
function MangAdmin:ID_Setting_Start_Read() return mang_ID_start end

function MangAdmin:ID_Setting_Write(num, val)
  if num == 0 then mang_ID_guid = val
  elseif num == 1 then mang_ID_entryid = val end
end

function MangAdmin:ID_Setting_Read(num)
  if num == 0 then return mang_ID_guid
  elseif num == 1 then return mang_ID_entryid end
  return ""
end

function MangAdmin:OID_Setting_Start_Write(num) mang_OID_start = num end
function MangAdmin:OID_Setting_Start_Read() return mang_OID_start end

function MangAdmin:OID_Setting_Write(num, val)
  if num == 0 then mang_OID_guid = val
  elseif num == 1 then mang_OID_entryid = val end
end

function MangAdmin:OID_Setting_Read(num)
  if num == 0 then return mang_OID_guid
  elseif num == 1 then return mang_OID_entryid end
  return ""
end

function MangAdmin:NPCAdd_Way_o()
  local player = UnitName("target") or UnitName("player")
  local npc = ma_NPC_guidbutton:GetText()
  self:ChatMsg(".wp add "..npc)
  self:ChatMsg(".wp show on "..npc)
  self:LogAction("WayPoint Add for player "..player..".")
end

function MangAdmin:WayModify()
  local player = UnitName("target") or UnitName("player")
  self:ChatMsg(".npc info")
  self:LogAction("Got NPC info for player "..player..".")
end

function MangAdmin:NPC_GUID_Get_org()
  local str1 = self:ID_Setting_Read(0)
  ma_NPC_guidbutton:SetText(str1)
  self:LogAction("NPC_GUID_Get for val "..str1..".")

  local str2 = self:ID_Setting_Read(1)
  ma_NPC_idbutton:SetText(str2)
  self:LogAction("NPC_EntryID_Get for val "..str2..".")
end

-- User-facing version from GMAdmin.toc ## Version (re-read on full client login, not /reload).
function GetGMAdminVersionString()
  if GetNumAddOns and GetAddOnInfo and GetAddOnMetadata then
    for i = 1, GetNumAddOns() do
      local name = GetAddOnInfo(i)
      if name and string.lower(name) == "gmadmin" then
        local version = GetAddOnMetadata(i, "Version")
        if version and version ~= "" then
          return version
        end
        break
      end
    end
  end
  if MAJOR_VERSION and MINOR_VERSION then
    return MAJOR_VERSION.." v"..MINOR_VERSION
  end
  return "GMAdmin"
end
