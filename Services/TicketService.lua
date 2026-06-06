-------------------------------------------------------------------------------------------------------------
--
-- GMAdmin
-- Ticket service helpers (state/domain/presentation glue)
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

TicketService = TicketService or {}

local ROW_COUNT = 12

function TicketService:EnsureState()
  if not MangAdmin or not MangAdmin.db then return end
  if not MangAdmin.db.char then MangAdmin.db.char = {} end
  if not MangAdmin.db.char.requests then MangAdmin.db.char.requests = {} end
  if not MangAdmin.db.account then MangAdmin.db.account = {} end
  if not MangAdmin.db.account.buffer then MangAdmin.db.account.buffer = {} end
  if not MangAdmin.db.account.tickets then MangAdmin.db.account.tickets = {} end
  if not MangAdmin.db.account.buffer.tickets then MangAdmin.db.account.buffer.tickets = {} end
  if not MangAdmin.db.account.buffer.ticketsfull then MangAdmin.db.account.buffer.ticketsfull = {} end
end

function TicketService:SetRequestActive(active)
  self:EnsureState()
  MangAdmin.db.char.requests.ticket = active and true or false
end

function TicketService:CleanField(value)
  if not value then return "" end
  value = string.gsub(value, "|c%x%x%x%x%x%x%x%x", "")
  value = string.gsub(value, "|r", "")
  value = string.gsub(value, "%[", "")
  value = string.gsub(value, "%]", "")
  value = strtrim(value)
  return value
end

function TicketService:AddTicketEntry(idraw, charraw, createraw, updateraw)
  self:EnsureState()
  local tid = self:CleanField(idraw)
  local tchar = self:CleanField(charraw)
  local tcreate = self:CleanField(createraw)
  local tupdate = self:CleanField(updateraw)
  local onlyDigits = string.match(tid, "%d+")
  if onlyDigits then tid = onlyDigits end
  table.insert(MangAdmin.db.account.buffer.tickets, {
    tNumber = tid,
    tChar = tchar,
    tLCreate = tcreate,
    tLUpdate = tupdate,
    tMsg = ""
  })
  return tid
end

function TicketService:ResetTicketList()
  self:EnsureState()
  wipe(MangAdmin.db.account.buffer.tickets)
  MangAdmin.db.account.buffer.tickets = {}
end

function TicketService:SetActionButtonsEnabled(enabled)
  local action = enabled and "Enable" or "Disable"
  local buttons = {
    ma_goticketbutton, ma_whisperticketbutton, ma_getcharticketbutton,
    ma_gocharticketbutton, ma_recallticketbutton, ma_respondticketbutton,
    ma_commentticketbutton, ma_resolveticketbutton, ma_closeticketbutton,
  }
  for _, btn in ipairs(buttons) do
    if btn then btn[action](btn) end
  end
end

function TicketService:HideTicketRows()
  for i = 1, ROW_COUNT do
    local row = getglobal("ma_ticketscrollframe"..i)
    if row then row:Hide() end
  end
end

function TicketService:BeginTicketDetail(msg)
  self:EnsureState()
  MangAdmin.db.account.buffer.ticketread = true
  MangAdmin.db.account.buffer.ticketsfull = {}
  table.insert(MangAdmin.db.account.buffer.ticketsfull, {tMsg = " "})
  if ma_ticketdetail then
    msg = string.gsub(msg or "", "%[", "")
    msg = string.gsub(msg, "%]", "")
    ma_ticketdetail:SetText((TAConfig and TAConfig.GetColorCode and TAConfig:GetColorCode("valuetext") or "|cffffffff")..msg)
  end
end

-------------------------------------------------------------------------------------------------------------
-- ChatBridge registration
-------------------------------------------------------------------------------------------------------------

function TicketService:RegisterChatBridge()
  if not ChatBridge or not ChatBridge.Register then return end

  ChatBridge:Register("ticket_list_row", {
    patterns = {
      ".*[Tt]icket.-:%s*(.-)%s*[Cc]reated by.-:%s*(.-)%s*[Cc]reated.-:%s*(.-)%s*[Ll]ast change.-:%s*(.-)%s*$",
    },
    handler = function(text, frame, idraw, charraw, createraw, updateraw)
      local tid = self:AddTicketEntry(idraw, charraw, createraw, updateraw)
      MangAdmin.db.char.requests.ticketbody = tid
      MangAdmin.db.char.msgDeltaTime = time()
      InlineScrollUpdate()
      return true, true
    end,
    priority = 10,
    precondition = function()
      return MangAdmin and MangAdmin.db and MangAdmin.db.char
        and MangAdmin.db.char.requests and MangAdmin.db.char.requests.ticket
    end,
  })

  ChatBridge:Register("ticket_showing_list", {
    patterns = { "Showing list of open tickets" },
    handler = function(text, frame)
      return true, true
    end,
    priority = 10,
  })

  ChatBridge:Register("ticket_new_notification", {
    patterns = { "New ticket from(.+)" },
    handler = function(text, frame, name)
      MangAdmin:SetIcon(ROOT_PATH.."Textures\\icon2.tga")
      PlaySoundFile(ROOT_PATH.."Sound\\mail.wav")
      MangAdmin:LogAction("Got new ticket from: "..name)
      return true, false
    end,
    priority = 10,
  })

  ChatBridge:Register("ticket_cmd_suppress", {
    patterns = { ".*" },
    handler = function(text, frame)
      if self.pendingResponseSuppression and self.pendingResponseSuppression > 0 then
        local clean = string.gsub(text or "", "|c%x%x%x%x%x%x%x%x", "")
        clean = string.gsub(clean, "|r", "")
        if string.find(clean, "Ticket Message") or string.find(clean, "Created by") then
          self.pendingResponseSuppression = 0
          return false, false
        end
        local elapsed = GetTime() - (self.suppressTimestamp or 0)
        if elapsed > 3 then
          self.pendingResponseSuppression = 0
          return false, false
        end
        self.pendingResponseSuppression = self.pendingResponseSuppression - 1
        return true, true
      end
      return false, false
    end,
    priority = 2,
    precondition = function()
      return self.pendingResponseSuppression and self.pendingResponseSuppression > 0
    end,
  })
end

TicketService:RegisterChatBridge()
