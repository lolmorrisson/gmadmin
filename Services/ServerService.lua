-------------------------------------------------------------------------------------------------------------
--
-- TrinityAdmin Version 3.x
-- Services/ServerService.lua - Server info parsing via ChatBridge
--
-- Handles: revision, uptime, online player counts, update diff, active
-- connections, EmuCoach revision, dev info, and separator lines (=====).
-- These were previously inline in the monolithic AddMessage function.
--
-------------------------------------------------------------------------------------------------------------

ServerService = ServerService or {}
ServerService.events = {}
ServerService._collectingEvents = false
ServerService._evtCollectStart = 0

local EVT_ROWS = 8

function ServerService:StopCollecting()
  ServerService._collectingEvents = false
end

function ServerService:RequestEvents()
  ServerService.events = {}
  ServerService._collectingEvents = true
  ServerService._evtCollectStart = GetTime()
  MangAdmin:ChatMsg(".event activelist")
end

function ServerService.EventScrollUpdate()
  local data = ServerService.events
  local count = #data

  if count == 0 then
    if ma_eventslabel then
      ma_eventslabel:SetText("Game Events (0)")
    end
    for i = 1, EVT_ROWS do
      local row = getglobal("ma_evt_row"..i)
      if row then row:Hide() end
      local start = getglobal("ma_evt_start"..i)
      if start then start:Hide() end
      local stop = getglobal("ma_evt_stop"..i)
      if stop then stop:Hide() end
    end
    return
  end

  if ma_eventslabel then
    ma_eventslabel:SetText("Game Events ("..count..")")
  end

  FauxScrollFrame_Update(ma_evt_scrollbar, count, EVT_ROWS, 27)

  for line = 1, EVT_ROWS do
    local idx = line + FauxScrollFrame_GetOffset(ma_evt_scrollbar)
    local row = getglobal("ma_evt_row"..line)
    local startBtn = getglobal("ma_evt_start"..line)
    local stopBtn = getglobal("ma_evt_stop"..line)

    if idx <= count then
      local evt = data[idx]
      row:SetText("  "..evt.id.."  "..evt.name..(evt.active and "  "..TAConfig:GetColorCode("labeltext").."[Active]|r" or ""))
      row:Show()

      startBtn:SetScript("OnClick", function() MangAdmin:ChatMsg(".event start "..evt.id) end)
      startBtn:Show()
      stopBtn:SetScript("OnClick", function() MangAdmin:ChatMsg(".event stop "..evt.id) end)
      stopBtn:Show()
    else
      row:Hide()
      startBtn:Hide()
      stopBtn:Hide()
    end
  end
end

function ServerService:Initialize()
  if not ChatBridge or not ChatBridge.Register then return end

  ChatBridge:Register("account_level", {
    patterns = {
      "[Yy]our account.-level.-:%s*(%d+)",
      "[Ss]ecurity level.-:%s*(%d+)",
      "[Aa]ccount level.-:%s*(%d+)",
    },
    handler = function(text, frame, level)
      if ma_top2text and Locale then
        ma_top2text:SetText(Locale["realm"]..Locale["gmlevel"]..level)
      end
      return true, ChatBridge.shouldSuppress()
    end,
    priority = 39,
  })

  ChatBridge:Register("server_revision", {
    patterns = { "TrinityCore Rev: (%d+)" },
    handler = function(text, frame, revision)
      if ma_inforevisiontext and Locale then
        ma_inforevisiontext:SetText(Locale["info_revision"]..revision)
      end
      return true, ChatBridge.shouldSuppress()
    end,
    priority = 40,
  })

  ChatBridge:Register("server_revision_emucoach", {
    patterns = { "[Ee]mucoach rev%.?%s*(.*)" },
    handler = function(text, frame, revision)
      if ma_inforevisiontext and Locale then
        ma_inforevisiontext:SetText(Locale["info_revision"]..revision)
      end
      return true, ChatBridge.shouldSuppress()
    end,
    priority = 40,
  })

  ChatBridge:Register("server_online_players", {
    patterns = { "Online players: (%d+) %(max: (%d+)%)" },
    handler = function(text, frame, users, maxusers)
      if Locale then
        if ma_infoonlinetext then
          ma_infoonlinetext:SetText(Locale["info_online"]..users)
        end
        if ma_infomaxonlinetext then
          ma_infomaxonlinetext:SetText(Locale["info_maxonline"]..maxusers)
        end
      end
      return true, ChatBridge.shouldSuppress()
    end,
    priority = 40,
  })

  ChatBridge:Register("server_characters_online", {
    patterns = { "[Cc]haracters [Oo]nline:?%s*(%d+)" },
    handler = function(text, frame, users)
      if ma_infoonlinetext and Locale then
        ma_infoonlinetext:SetText(Locale["info_online"]..users)
      end
      return true, ChatBridge.shouldSuppress()
    end,
    priority = 41,
  })

  ChatBridge:Register("server_active_connections_max", {
    patterns = { "[Aa]ctive connections:%s*%d+%s*%([Mm]ax:%s*(%d+)%)" },
    handler = function(text, frame, maxusers)
      if ma_infomaxonlinetext and Locale then
        ma_infomaxonlinetext:SetText(Locale["info_maxonline"]..maxusers)
      end
      return true, ChatBridge.shouldSuppress()
    end,
    priority = 41,
  })

  ChatBridge:Register("server_uptime", {
    patterns = { "Server uptime: (.*)" },
    handler = function(text, frame, uptime)
      if ma_infouptimetext and Locale then
        ma_infouptimetext:SetText(Locale["info_uptime"]..uptime)
      end
      return true, ChatBridge.shouldSuppress()
    end,
    priority = 40,
  })

  ChatBridge:Register("server_update_diff", {
    patterns = { "Update time diff: (.*)" },
    handler = function(text, frame, diff)
      if ma_difftext then
        ma_difftext:SetText(diff)
      end
      return true, ChatBridge.shouldSuppress()
    end,
    priority = 40,
  })

  ChatBridge:Register("server_active_connections", {
    patterns = { "Active connections.*" },
    handler = function(text, frame)
      return true, ChatBridge.shouldSuppress()
    end,
    priority = 42,
  })

  ChatBridge:Register("server_dev_info", {
    patterns = { "[Dd]ev [Ii]nfo.*" },
    handler = function(text, frame)
      return true, ChatBridge.shouldSuppress()
    end,
    priority = 42,
  })

  ChatBridge:Register("server_separator", {
    patterns = { "=====", "^%-%-=%-%-=" },
    handler = function(text, frame)
      return true, ChatBridge.shouldSuppress()
    end,
    priority = 42,
  })

  ChatBridge:Register("server_characters_online_header", {
    patterns = { "Characters Online" },
    handler = function(text, frame)
      return true, ChatBridge.shouldSuppress()
    end,
    priority = 42,
  })

  -- Event list parsing: TrinityCore .event activelist
  -- Common formats:
  --   "'EventID' 'Description' State: Active"
  --   "EventID - Description [Active]"
  --   Just "ID Description" lines after a header
  local function evtPrecondition()
    if not ServerService._collectingEvents then return false end
    if GetTime() - ServerService._evtCollectStart > 3 then
      ServerService._collectingEvents = false
      return false
    end
    return true
  end

  ChatBridge:Register("event_list_entry", {
    patterns = {
      "^%s*(%d+)%s+(.-)%s+[Ss]tate:%s*([%w]+)",
      "^%s*(%d+)%s*[%-:]%s*(.-)%s+%[([%w]+)%]",
      "^%s*(%d+)%s+(.+)",
    },
    precondition = evtPrecondition,
    handler = function(text, frame, id, name, state)
      local isActive = state and (state == "Active" or state == "ACTIVE" or state == "active")
      name = name or ""
      name = string.gsub(name, "^%s+", "")
      name = string.gsub(name, "%s+$", "")
      if name == "" then name = "Event "..id end
      table.insert(ServerService.events, {
        id = id,
        name = name,
        active = isActive or false,
      })
      ServerService.EventScrollUpdate()
      return true, ChatBridge.shouldSuppress()
    end,
    priority = 24,
  })

  -- Header/footer lines from .event activelist
  ChatBridge:Register("event_list_header", {
    patterns = {
      "[Aa]ctive [Ee]vents",
      "[Ee]vent [Ll]ist",
      "^%-%-%-%-",
    },
    precondition = evtPrecondition,
    handler = function()
      return true, ChatBridge.shouldSuppress()
    end,
    priority = 23,
  })

  -- "No active events" or event count summary - stops collection
  ChatBridge:Register("event_list_end", {
    patterns = {
      "[Nn]o active events",
      "^(%d+) active events?",
      "Showing %d+",
    },
    precondition = evtPrecondition,
    handler = function()
      ServerService._collectingEvents = false
      ServerService.EventScrollUpdate()
      return true, ChatBridge.shouldSuppress()
    end,
    priority = 22,
  })
end

ServerService:Initialize()
