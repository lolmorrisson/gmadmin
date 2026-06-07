-------------------------------------------------------------------------------------------------------------
--
-- GMAdmin
-- Services/ServerService.lua - Server info parsing via ChatBridge
--
-- Handles: revision, uptime, online player counts, update diff, active
-- connections, EmuCoach revision, dev info, and separator lines (=====).
-- These were previously inline in the monolithic AddMessage function.
--
--
-- Fork of TrinityAdmin / MangAdmin. See CREDITS.md.
--
-- Copyright (C) 2018-2026 GMAdmin contributors
-- License GPLv3+: GNU GPL version 3 or later <http://gnu.org/licenses/gpl.html>
-- This is free software: you are free to change and redistribute it.
-- There is NO WARRANTY, to the extent permitted by law.
--
-- You should have received a copy of the GNU General Public License
-- along with this program; if not, write to the Free Software
-- Foundation, Inc., 59 Temple Place, Suite 330, Boston, MA  02111-1307  USA
-------------------------------------------------------------------------------------------------------------

ServerService = ServerService or {}
ServerService._collectingEvents = false
ServerService._evtCollectStart = 0
ServerService._eventCacheOnly = false
ServerService.activeEventIds = {}
ServerService.activeEventCacheReady = false
ServerService.lastUpdateDiff = nil
ServerService.lastAverageDiff = nil

function ServerService:IsEventActive(eventId)
  if eventId == nil then
    return nil
  end
  if self.activeEventIds[tostring(eventId)] then
    return true
  end
  if self.activeEventCacheReady then
    return false
  end
  return nil
end

function ServerService:RefreshActiveEventCache()
  if not MangAdmin or not MangAdmin.db then return end
  self._collectingEvents = true
  self._evtCollectStart = GetTime()
  self._eventCacheOnly = true
  self.activeEventIds = {}
  self.activeEventCacheReady = false
  MangAdmin:ChatMsg(".event activelist")
end

local function syncEventBufferActiveFlags()
  if not MangAdmin or not MangAdmin.db or not MangAdmin.db.account or not MangAdmin.db.account.buffer then
    return
  end
  local events = MangAdmin.db.account.buffer.events
  if not events then return end
  for _, entry in ipairs(events) do
    if entry.evId then
      entry.isActive = ServerService:IsEventActive(entry.evId)
    end
  end
end

local function parseDiffNumber(raw)
  if raw == nil then return nil end
  local s = strtrim(tostring(raw))
  s = string.gsub(s, "%.$", "")
  return tonumber(s)
end

local function stripChatFormatting(text)
  local clean = text or ""
  clean = string.gsub(clean, "|c%x%x%x%x%x%x%x%x", "")
  clean = string.gsub(clean, "|r", "")
  clean = string.gsub(clean, "|H.-|h(.-)|h", "%1")
  return clean
end

-- Extract both metrics from the same chat line (EmuCoach / some cores combine them).
local function parseDiffMetrics(text)
  local clean = stripChatFormatting(text)
  local averageRaw = string.match(clean, "[Aa]verage update time diff:%s*([%d%.]+)")
    or string.match(clean, "[Aa]verage [Tt]ime [Dd]iff:%s*([%d%.]+)")
    or string.match(clean, "[Aa]verage time diff:%s*([%d%.]+)")
  local updateRaw = string.match(clean, "[Uu]pdate [Tt]ime [Dd]iff:%s*([%d%.]+)")
    or string.match(clean, "[Uu]pdate time diff:%s*([%d%.]+)")
    or string.match(clean, "[Uu]pdate diff:%s*([%d%.]+)")
    or string.match(clean, "[Cc]urrent update time diff:%s*([%d%.]+)")
  if not updateRaw and Strings and Strings["ma_GmatchUpdateDiff"] then
    for raw in string.gmatch(clean, Strings["ma_GmatchUpdateDiff"]) do
      updateRaw = string.match(raw, "^([%d%.]+)")
      if updateRaw then break end
    end
  end
  return parseDiffNumber(updateRaw), parseDiffNumber(averageRaw)
end

local function applyDiffMetrics(text)
  local updateN, averageN = parseDiffMetrics(text)
  local changed = false
  if updateN ~= nil then
    ServerService.lastUpdateDiff = updateN
    changed = true
  end
  if averageN ~= nil then
    ServerService.lastAverageDiff = averageN
    changed = true
  end
  if changed then
    ServerService:RefreshDiffLabels()
  end
  return changed
end

function ServerService:RefreshDiffLabels()
  if ma_lagmetertext2 then
    if self.lastUpdateDiff ~= nil then
      ma_lagmetertext2:SetText("Update Diff: "..self.lastUpdateDiff)
    else
      ma_lagmetertext2:SetText("Update Diff: ...")
    end
  end
  if ma_difftext then
    if self.lastAverageDiff ~= nil then
      ma_difftext:SetText("Average Diff: "..self.lastAverageDiff)
    else
      ma_difftext:SetText("Average Diff: ...")
    end
  end
end

function ServerService:GetUpdateDiffForGraph()
  if self.lastUpdateDiff ~= nil then return self.lastUpdateDiff end
  return 0
end

function ServerService:FinishEventCollection()
  self._collectingEvents = false
  self.activeEventCacheReady = true
  local cacheOnly = self._eventCacheOnly
  self._eventCacheOnly = false
  if cacheOnly then
    syncEventBufferActiveFlags()
  end
  if PopupScrollUpdate then
    PopupScrollUpdate()
  end
end

function ServerService:StopCollecting()
  if ServerService._collectingEvents then
    -- RequestActiveEvents (.event activelist) may never send a footer line EmuCoach
    -- recognizes; treat a stopped full list load as cache-ready for [Inactive] tags.
    if not ServerService._eventCacheOnly then
      ServerService.activeEventCacheReady = true
    end
    ServerService._collectingEvents = false
  end
end

local function addActiveEventToCache(id, name)
  local idStr = tostring(id)
  name = name or ""
  name = string.gsub(name, "^%s+", "")
  name = string.gsub(name, "%s+$", "")
  if name == "" then name = "Event "..idStr end

  ServerService.activeEventIds[idStr] = true

  if not ServerService._eventCacheOnly and MangAdmin and MangAdmin.db and MangAdmin.db.account and MangAdmin.db.account.buffer then
    table.insert(MangAdmin.db.account.buffer.events, {
      evId = id,
      evName = name,
      checked = false,
      isActive = true,
    })
    if PopupScrollUpdate then PopupScrollUpdate() end
  end
end

function ServerService:RequestActiveEvents()
  if not MangAdmin or not MangAdmin.db then return end
  ServerService._collectingEvents = true
  ServerService._evtCollectStart = GetTime()
  ServerService._eventCacheOnly = false
  ServerService.activeEventIds = {}
  ServerService.activeEventCacheReady = false
  MangAdmin.db.char.requests.toggle = true
  MangAdmin.db.char.requests.event = true
  MangAdmin.db.account.buffer.events = {}
  MangAdmin:ChatMsg(".event activelist")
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
      if ma_inforevisionvalue then
        ma_inforevisionvalue:SetText(revision)
      end
      return true, ChatBridge.shouldSuppress()
    end,
    priority = 40,
  })

  ChatBridge:Register("server_revision_emucoach", {
    patterns = { "[Ee]mucoach rev%.?%s*(.*)" },
    handler = function(text, frame, revision)
      if ma_inforevisionvalue then
        ma_inforevisionvalue:SetText(revision)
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

  -- One handler for both diff fields: ChatBridge only runs a single handler per
  -- message, so separate handlers caused combined lines to fill average only.
  ChatBridge:Register("server_diff_metrics", {
    patterns = {
      "[Uu]pdate time diff",
      "[Uu]pdate diff:",
      "[Aa]verage time diff",
      "[Aa]verage update time diff",
    },
    handler = function(text, frame)
      applyDiffMetrics(text)
      return true, ChatBridge.shouldSuppress()
    end,
    priority = 39,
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
    if GetTime() - ServerService._evtCollectStart > 10 then
      ServerService:FinishEventCollection()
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
      addActiveEventToCache(id, name)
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
      ServerService:FinishEventCollection()
      return true, ChatBridge.shouldSuppress()
    end,
    priority = 22,
  })
end

ServerService:Initialize()
