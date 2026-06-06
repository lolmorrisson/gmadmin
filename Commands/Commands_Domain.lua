-------------------------------------------------------------------------------------------------------------
--
-- GMAdmin
-- Commands/Commands_Domain.lua - Domain-level command helpers (extracted from GMAdmin.lua)
--
-- These are the "glue" functions that translate UI actions into server commands.
-- Moved here so GMAdmin.lua only contains lifecycle/orchestration logic.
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

function MangAdmin:SetSkill(value, skill, maxskill)
  if self:Selection("player") or self:Selection("self") or self:Selection("none") then
    local player = UnitName("target") or UnitName("player")
    if not skill then
      skill = ma_srch_var1box:GetText()
      if skill == "" then skill = 375 end
    end
    if not maxskill then
      maxskill = ma_srch_var2box:GetText()
      if maxskill == "" then maxskill = 375 end
    end
    if type(value) == "string" then
      self:ChatMsg(".setskill "..value.." "..skill.." "..maxskill)
      self:LogAction("Set skill "..value.." of "..player.." to "..skill.." with a maximum of "..maxskill..".")
    elseif type(value) == "table" then
      for k, v in pairs(value) do
        self:ChatMsg(".setskill "..v.." "..skill.." "..maxskill)
        self:LogAction("Set skill "..v.." of "..player.." to "..skill.." with a maximum of "..maxskill..".")
      end
    end
  else
    self:Print(Locale["selectionerror1"])
  end
end

function MangAdmin:Quest(value, state)
  if self:Selection("player") or self:Selection("self") or self:Selection("none") then
    local player = UnitName("target") or UnitName("player")
    local command = ".quest add"
    local logcmd = "Added"
    local logcmd2 = "to"
    if state == "RightButton" then
      command = ".quest remove"
      logcmd = "Removed"
      logcmd2 = "from"
    end
    if type(value) == "string" then
      self:ChatMsg(command.." "..value)
      self:LogAction(logcmd.." quest with id "..value.." "..logcmd2.." "..player..".")
    elseif type(value) == "table" then
      for k, v in pairs(value) do
        self:ChatMsg(command.." "..v)
        self:LogAction(logcmd.." quest with id "..v.." "..logcmd2.." "..player..".")
      end
    elseif type(value) == "number" then
      self:ChatMsg(command.." "..value)
      self:LogAction(logcmd.." quest with id "..value.." "..logcmd2.." "..player..".")
    end
  else
    self:Print(Locale["selectionerror1"])
  end
end

function MangAdmin:Creature(value, state)
  local command = ".npc add"
  local logcmd = "Spawned"
  if state == "RightButton" then
    command = ".list creature"
    logcmd = "Listed"
  end
  if type(value) == "string" then
    self:ChatMsg(command.." "..value)
    self:LogAction(logcmd.." creature with id "..value..".")
  elseif type(value) == "table" then
    for k, v in pairs(value) do
      self:ChatMsg(command.." "..v)
      self:LogAction(logcmd.." creature with id "..v..".")
    end
  elseif type(value) == "number" then
    self:ChatMsg(command.." "..value)
    self:LogAction(logcmd.." creature with id "..value..".")
  end
end

function MangAdmin:AddItem(value, state)
  if self:Selection("player") or self:Selection("self") or self:Selection("none") then
    local player = UnitName("target") or UnitName("player")
    local amount = ma_srch_var1box:GetText()
    if state == "RightButton" then
      if amount == "" then
        self:ChatMsg(".additem "..value.." -1")
        self:LogAction("Removed item with id "..value.." from "..player..".")
      else
        local amt = tonumber(amount)
        if amt and amt > 0 then
          amt = amt * -1
          amount = tostring(amt)
        end
        self:ChatMsg(".additem "..value.." "..amount)
        self:LogAction("Removed "..amount.." items with id "..value.." to "..player..".")
      end
    else
      if amount == "" then
        self:ChatMsg(".additem "..value)
        self:LogAction("Added item with id "..value.." to "..player..".")
      else
        self:ChatMsg(".additem "..value.." "..amount)
        self:LogAction("Added "..amount.." items with id "..value.." to "..player..".")
      end
    end
  else
    self:Print(Locale["selectionerror1"])
  end
end

function MangAdmin:AddItemSet(value)
  if self:Selection("player") or self:Selection("self") or self:Selection("none") then
    local player = UnitName("target") or UnitName("player")
    self:ChatMsg(".itemset "..value)
    self:LogAction("Added itemset with id "..value.." to "..player..".")
  else
    self:Print(Locale["selectionerror1"])
  end
end

function MangAdmin:AddObject(value, state)
  local loot = ma_srch_var1box:GetText()
  local _time = ma_srch_var2box:GetText()
  if state == "RightButton" then
    self:ChatMsg(".gobject add "..value.." "..value)
    self:LogAction("Added object id "..value.." with loot template.")
  else
    if loot ~= "" and _time == "" then
      self:ChatMsg(".gobject add "..value.. " "..loot)
      self:LogAction("Added object id "..value.." with loot "..loot..".")
    elseif loot ~= "" and _time ~= "" then
      self:ChatMsg(".gobject add "..value.. " "..loot.." ".._time)
      self:LogAction("Added object id "..value.." with loot "..loot.." and spawntime ".._time..".")
    else
      self:ChatMsg(".gobject add "..value)
      self:LogAction("Added object id "..value..".")
    end
  end
end

function MangAdmin:TelePlayer(value, player)
  if value == "gochar" then
    self:ChatMsg(".appear "..player)
    self:LogAction("Teleported to player "..player..".")
  elseif value == "getchar" then
    self:ChatMsg(".summon "..player)
    self:LogAction("Summoned player "..player..".")
  end
end

function MangAdmin:CreateGuild(leader, name)
  self:ChatMsg(".guild create "..leader.." "..name)
  self:LogAction("Created guild '"..name.."' with leader "..leader..".")
end

function MangAdmin:SendMail(recipient, subject, body)
  local function sanitizeMailText(value)
    value = tostring(value or "")
    value = string.gsub(value, "|H[^|]*|h([^|]*)|h", "%1")
    value = string.gsub(value, "|c%x%x%x%x%x%x%x%x", "")
    value = string.gsub(value, "|r", "")
    value = string.gsub(value, "|[^|]*", "")
    value = string.gsub(value, "[\r\n]+", " ")
    value = string.gsub(value, "\"", "'")
    value = strtrim(value)
    return value
  end

  recipient = sanitizeMailText(recipient)
  recipient = string.gsub(recipient, " ", "")
  subject = sanitizeMailText(subject)
  body = sanitizeMailText(body)

  if recipient == "" then
    self:LogAction("Mail not sent: recipient is empty.")
    return false
  end

  local basePrefix = '.send mail '..recipient..' "'..subject..'" "'
  local baseSuffix = '"'
  local payload = basePrefix..body..baseSuffix

  if strlen(payload) > 255 then
    local maxBodyLen = 255 - strlen(basePrefix) - strlen(baseSuffix)
    if maxBodyLen < 1 then
      self:LogAction("Mail not sent: subject or recipient is too long.")
      return false
    end
    body = string.sub(body, 1, maxBodyLen)
    payload = basePrefix..body..baseSuffix
  end

  self:LogAction("Mail command: "..payload)
  self:ChatMsg(payload)
  self:LogAction("Sent a mail to "..recipient..". Subject was: "..subject)
  return true
end

function MangAdmin:UpdateMailBytesLeft()
  local bleft = 246 - strlen(ma_searcheditbox:GetText()) - strlen(ma_var1editbox:GetText()) - strlen(ma_maileditbox:GetText())
  if bleft >= 0 then
    ma_lookupresulttext:SetText(Locale["ma_MailBytesLeft"]..TAConfig:GetColorCode("labeltext")..bleft.."|r")
  else
    ma_lookupresulttext:SetText(Locale["ma_MailBytesLeft"].."|cffff0000"..bleft.."|r")
  end
end
