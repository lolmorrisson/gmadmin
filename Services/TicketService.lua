-------------------------------------------------------------------------------------------------------------
--
-- TrinityAdmin Version 3.x
-- Ticket service helpers (state/domain/presentation glue)
--
-------------------------------------------------------------------------------------------------------------

TicketService = TicketService or {}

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
  if ma_deleteticketbutton and ma_deleteticketbutton[action] then ma_deleteticketbutton[action](ma_deleteticketbutton) end
  if ma_answerticketbutton and ma_answerticketbutton[action] then ma_answerticketbutton[action](ma_answerticketbutton) end
  if ma_getcharticketbutton and ma_getcharticketbutton[action] then ma_getcharticketbutton[action](ma_getcharticketbutton) end
  if ma_gocharticketbutton and ma_gocharticketbutton[action] then ma_gocharticketbutton[action](ma_gocharticketbutton) end
  if ma_whisperticketbutton and ma_whisperticketbutton[action] then ma_whisperticketbutton[action](ma_whisperticketbutton) end
end

function TicketService:HideTicketRows()
  for i = 1, 12 do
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
    ma_ticketdetail:SetText("|cffffffff"..(msg or ""))
  end
end
