-------------------------------------------------------------------------------------------------------------
--
-- TrinityAdmin Version 3.x
-- Core/Utils.lua - Shared utility functions (extracted from GMAdmin.lua)
--
-------------------------------------------------------------------------------------------------------------

function MangAdmin:LogAction(msg)
  ma_logframe:AddMessage(TAConfig:GetColorCode("labeltext").."["..date("%H:%M:%S").."]|r "..msg, 1.0, 1.0, 0.0)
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
