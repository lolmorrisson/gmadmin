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

local ROW_COUNT = 12
local selectedTicketId = nil
local lastTeleportAction = nil
local lastTeleportPlayer = nil

local rereadTimer = CreateFrame("Frame")
rereadTimer:Hide()
rereadTimer.elapsed = 0
rereadTimer:SetScript("OnUpdate", function(self, dt)
  self.elapsed = self.elapsed + dt
  if self.elapsed >= 0.5 then
    self:Hide()
    local id = self.ticketId or ""
    local who = self.ticketWho or ""
    local when = self.ticketWhen or ""
    if id ~= "" then
      GMCommands.ReadTicket(id, who, when)
    end
  end
end)

local function ScheduleTicketReread()
  rereadTimer.ticketId = ma_ticketid and ma_ticketid:GetText() or ""
  rereadTimer.ticketWho = ma_ticketwho and ma_ticketwho:GetText() or ""
  rereadTimer.ticketWhen = ma_ticketwhen and ma_ticketwhen:GetText() or ""
  rereadTimer.elapsed = 0
  rereadTimer:Show()
end

StaticPopupDialogs["GMADMIN_CONFIRM_CLOSE_TICKET"] = {
  text = "This will close the ticket without notifying the player.\n\nAre you sure?",
  button1 = "Yes",
  button2 = "No",
  OnAccept = function()
    local ticketId = ma_ticketid and ma_ticketid:GetText() or ""
    if ticketId ~= "" then
      MangAdmin:ChatMsg(".ticket close " .. ticketId)
      MangAdmin:LogAction("Closed ticket #" .. ticketId)
      TicketService:ResetTicketList()
      ShowTicketTab()
    end
  end,
  timeout = 0,
  whileDead = true,
  hideOnEscape = true,
}

local function EnsureRowTextures(row)
  if not row._styled then
    local bgtex = getglobal(row:GetName() .. "_texture")
    if bgtex then
      local r, g, b = TAConfig:GetColor("buttons")
      bgtex:SetTexture(r, g, b, 0.35)
    end
    local sel = row:CreateTexture(nil, "ARTWORK")
    sel:SetAllPoints(row)
    sel:Hide()
    row._seltex = sel
    local hover = row:CreateTexture(nil, "HIGHLIGHT")
    hover:SetAllPoints(row)
    hover:SetTexture(1, 1, 1, 0.15)
    row._hovertex = hover
    row._styled = true
  end
end

local function SetRowSelected(row, selected)
  EnsureRowTextures(row)
  if selected then
    local r, g, b = TAConfig:GetColor("datarows")
    row._seltex:SetTexture(r, g, b, 0.6)
    row._seltex:Show()
  else
    row._seltex:Hide()
  end
end

local detailElements = {
  "ma_ticketidlabel", "ma_ticketid", "ma_ticketwholabel", "ma_ticketwho",
  "ma_ticketwhenlabel", "ma_ticketwhen", "ma_ticketdetail",
  "ma_goticketbutton", "ma_whisperticketbutton", "ma_getcharticketbutton",
  "ma_gocharticketbutton", "ma_recallticketbutton", "ma_respondticketbutton",
  "ma_commentticketbutton", "ma_resolveticketbutton", "ma_closeticketbutton",
}

local composeElements = {
  "ma_compose_header",
  "ma_mail_tolabel", "ma_mail_to", "ma_mail_sublabel", "ma_mail_subject",
  "ma_mail_bodybg", "ma_mail_sendbtn", "ma_mail_cancelbtn",
}

local mailOnlyElements = {
  "ma_mail_tolabel", "ma_mail_to", "ma_mail_sublabel", "ma_mail_subject",
}

local function SetElementsVisible(names, visible)
  for _, name in ipairs(names) do
    local f = getglobal(name)
    if f then
      if visible then f:Show() else f:Hide() end
    end
  end
end

function GMCommands.ShowCompose(mode)
  local ticketId = ma_ticketid:GetText() or ""
  local recipient = ma_ticketwho:GetText() or ""

  SetElementsVisible(detailElements, false)
  SetElementsVisible(composeElements, true)

  if mode == "mail" then
    ma_compose_header:Hide()
    local subject = (ticketId ~= "") and "Ticket("..ticketId..")" or ""
    ma_mail_to:SetText(recipient)
    ma_mail_subject:SetText(subject)
    ma_mail_body:SetText(ma_ticketdetail:GetText() or "")
  else
    SetElementsVisible(mailOnlyElements, false)
    ma_compose_header:Show()
    if mode == "respond" then
      ma_compose_header:SetText("Responding to Ticket #" .. ticketId)
    else
      ma_compose_header:SetText("GM Comment on Ticket #" .. ticketId)
    end
    ma_mail_body:SetText("")
  end

  ma_mail_sendbtn:SetScript("OnClick", function()
    if mode == "mail" then
      MangAdmin:SendMail(ma_mail_to:GetText(), ma_mail_subject:GetText(), ma_mail_body:GetText())
    elseif mode == "respond" then
      local body = strtrim(ma_mail_body:GetText() or "")
      if body ~= "" and ticketId ~= "" then
        local lines = {}
        for line in body:gmatch("[^\n]+") do
          local trimmed = strtrim(line)
          if trimmed ~= "" then
            table.insert(lines, trimmed)
          end
        end
        if #lines > 0 then
          TicketService.pendingResponseSuppression = (TicketService.pendingResponseSuppression or 0) + #lines
          TicketService.suppressTimestamp = GetTime()
          for _, line in ipairs(lines) do
            MangAdmin:ChatMsg(".ticket response appendln " .. ticketId .. " " .. line)
          end
          MangAdmin:LogAction("Responded to ticket #" .. ticketId .. " (" .. #lines .. " lines)")
        end
      end
    elseif mode == "comment" then
      local raw = strtrim(ma_mail_body:GetText() or "")
      local body = strtrim(string.gsub(raw, "\n", " "))
      if body ~= "" and ticketId ~= "" then
        TicketService.pendingResponseSuppression = (TicketService.pendingResponseSuppression or 0) + 1
        TicketService.suppressTimestamp = GetTime()
        MangAdmin:ChatMsg(".ticket comment " .. ticketId .. " " .. body)
        MangAdmin:LogAction("Added comment to ticket #" .. ticketId)
      end
    end
    HideCompose()
    if mode == "respond" or mode == "comment" then
      ScheduleTicketReread()
    end
  end)

  ma_mail_cancelbtn:SetScript("OnClick", function()
    HideCompose()
  end)
end

function GMCommands.HideCompose()
  SetElementsVisible(composeElements, false)
  SetElementsVisible(detailElements, true)
end

function GMCommands.ShowTicketTab()
  MangAdmin:InstantGroupToggle("ticket")
  HideCompose()
  LoadTickets()
end

function GMCommands.LoadTickets()
  HideCompose()
  TicketService.pendingResponseSuppression = 0
  TicketService.pendingTicketRead = false
  TicketService.ticketDetailContinuation = false
  TicketService.ticketDetailBuffer = ""
  if MangAdmin.db and MangAdmin.db.account and MangAdmin.db.account.buffer then
    MangAdmin.db.account.buffer.ticketread = false
  end
  selectedTicketId = nil
  ma_ticketid:SetText("")
  ma_ticketwho:SetText("")
  ma_ticketwhen:SetText("")
  ma_ticketdetail:SetText("")
  TicketService:ResetTicketList()
  TicketService:HideTicketRows()
  ma_ticketscrollframe:SetScript("OnVerticalScroll", function(self, offset)
    FauxScrollFrame_OnVerticalScroll(self, offset - 1, 16, InlineScrollUpdate)
  end)
  ma_ticketscrollframe:SetScript("OnShow", function() InlineScrollUpdate() end)
  rereadTimer:Hide()
  TicketService:SetRequestActive(true)
  local onlineOnly = ma_onlineonlycheck and ma_onlineonlycheck:GetChecked()
  local cmd = onlineOnly and ".ticket onlinelist" or ".ticket list"
  MangAdmin:LogAction("Getting tickets.")
  MangAdmin:ChatMsg(cmd)
end

function GMCommands.Ticket(value)
  if value == "close" then
    StaticPopup_Show("GMADMIN_CONFIRM_CLOSE_TICKET")
  elseif value == "resolve" then
    MangAdmin:ChatMsg(".ticket complete "..ma_ticketid:GetText())
    MangAdmin:LogAction("Resolved ticket #"..ma_ticketid:GetText())
    TicketService:ResetTicketList()
    ShowTicketTab()
  elseif value == "respond" then
    ShowCompose("respond")
  elseif value == "comment" then
    ShowCompose("comment")
  elseif value == "gochar" then
    lastTeleportAction = "self"
    lastTeleportPlayer = ma_ticketwho:GetText()
    MangAdmin:ChatMsg(".appear "..lastTeleportPlayer)
    MangAdmin:LogAction("Appeared to ticket player: "..lastTeleportPlayer)
  elseif value == "getchar" then
    lastTeleportAction = "player"
    lastTeleportPlayer = ma_ticketwho:GetText()
    MangAdmin:ChatMsg(".summon "..lastTeleportPlayer)
    MangAdmin:LogAction("Summoned ticket player: "..lastTeleportPlayer)
  elseif value == "recall" then
    if lastTeleportAction == "player" and lastTeleportPlayer and lastTeleportPlayer ~= "" then
      MangAdmin:ChatMsg(".recall "..lastTeleportPlayer)
      MangAdmin:LogAction("Recalled player "..lastTeleportPlayer)
    else
      MangAdmin:ChatMsg(".recall")
      MangAdmin:LogAction("Recalled self")
    end
    lastTeleportAction = nil
  elseif value == "whisper" then
    local editbox = ChatFrame1EditBox or ChatEdit_GetActiveWindow()
    ChatEdit_ActivateChat(editbox)
    if editbox then
      editbox:Insert("/w "..ma_ticketwho:GetText().." ")
    end
  elseif value == "goticket" then
    lastTeleportAction = "self"
    lastTeleportPlayer = ma_ticketwho:GetText()
    MangAdmin:ChatMsg(".go ticket "..ma_ticketid:GetText())
    MangAdmin:LogAction("Teleported to ticket #"..ma_ticketid:GetText())
  end
end

function GMCommands.InlineScrollUpdate()
  MangAdmin:LogAction("Showing tickets.")
  local ticketCount = #MangAdmin.db.account.buffer.tickets

  for line = 1, ROW_COUNT do
    local row = getglobal("ma_ticketscrollframe"..line)
    if not row then break end
    SetRowSelected(row, false)
    row:Hide()
  end

  if ticketCount == 0 then return end

  ma_ticketscrollframe:Show()
  FauxScrollFrame_Update(ma_ticketscrollframe, ticketCount, ROW_COUNT, 22)

  for line = 1, ROW_COUNT do
    local row = getglobal("ma_ticketscrollframe"..line)
    if not row then break end
    local lineplusoffset = line + FauxScrollFrame_GetOffset(ma_ticketscrollframe)
    if lineplusoffset <= ticketCount then
      local object = MangAdmin.db.account.buffer.tickets[lineplusoffset]
      if object then
        EnsureRowTextures(row)
        local V = (TAConfig and TAConfig.GetColorCode and TAConfig:GetColorCode("valuetext")) or "|cffffffff"
        row:SetText(
          "#"..V..object["tNumber"].."|r "..V..object["tChar"].."|r |cff888888"..object["tLCreate"].."|r"
        )
        SetRowSelected(row, selectedTicketId == object["tNumber"])
        row:SetScript("OnClick", function()
          ReadTicket(object["tNumber"], object["tChar"], object["tLCreate"])
        end)
        row:Enable()
        row:Show()
      end
    else
      SetRowSelected(row, false)
      row:Hide()
    end
  end
end

function GMCommands.ReadTicket(tNumber, tChar, tWhen)
  TicketService.pendingResponseSuppression = 0
  TicketService.pendingTicketRead = true
  TicketService.ticketDetailContinuation = false
  TicketService.ticketDetailBuffer = ""
  if MangAdmin.db and MangAdmin.db.account and MangAdmin.db.account.buffer then
    MangAdmin.db.account.buffer.ticketread = false
  end
  TicketService:SetRequestActive(false)
  TicketService:SetActionButtonsEnabled(true)
  tNumber = string.match(tNumber, "%d+")
  selectedTicketId = tNumber
  MangAdmin:ChatMsg(".ticket viewid "..tNumber)
  ma_ticketid:SetText(tNumber)
  ma_ticketwho:SetText(tChar)
  ma_ticketwhen:SetText(tWhen or "")
  MangAdmin:LogAction("Displaying ticket number "..tNumber.." from player "..tChar)
  InlineScrollUpdate()
end

-- Global aliases for backwards compatibility with FunctionInit.lua
ShowTicketTab = GMCommands.ShowTicketTab
LoadTickets = GMCommands.LoadTickets
Ticket = GMCommands.Ticket
InlineScrollUpdate = GMCommands.InlineScrollUpdate
ReadTicket = GMCommands.ReadTicket
ShowCompose = GMCommands.ShowCompose
HideCompose = GMCommands.HideCompose
