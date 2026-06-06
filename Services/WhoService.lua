-------------------------------------------------------------------------------------------------------------
--
-- GMAdmin
-- WHO service helpers (state/domain/presentation glue)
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

WhoService = WhoService or {}

function WhoService:IsBotAccount(accountName)
  local botNumber = tonumber(string.match(accountName or "", "^BOT(%d+)$"))
  return botNumber ~= nil and botNumber >= 1 and botNumber <= 50
end

function WhoService:GetSearchFilter()
  if ma_whosearchbox then
    return string.lower(strtrim(ma_whosearchbox:GetText() or ""))
  end
  return ""
end

function WhoService:MatchesSearch(object, filter)
  if filter == "" then return true end
  local fields = {
    object["tAcc"], object["tChar"], object["tIP"],
    object["tMap"], object["tZone"], object["tExp"], object["tGMLevel"],
  }
  for _, value in ipairs(fields) do
    if value and string.find(string.lower(tostring(value)), filter, 1, true) then
      return true
    end
  end
  return false
end

function WhoService:GetDisplayBuffer()
  local whoDisplayBuffer = {}
  local filterBots = true
  local showGMsOnly = false
  if MangAdmin and MangAdmin.db and MangAdmin.db.account and MangAdmin.db.account.who then
    if MangAdmin.db.account.who.filterBots ~= nil then
      filterBots = MangAdmin.db.account.who.filterBots
    end
    if MangAdmin.db.account.who.showGMsOnly then
      showGMsOnly = true
    end
  end
  local searchFilter = self:GetSearchFilter()
  if MangAdmin and MangAdmin.db and MangAdmin.db.account and MangAdmin.db.account.buffer and MangAdmin.db.account.buffer.who then
    for _, object in ipairs(MangAdmin.db.account.buffer.who) do
      local dominated = false
      if filterBots and self:IsBotAccount(object["tAcc"]) then dominated = true end
      if showGMsOnly and tonumber(object["tGMLevel"] or "0") == 0 then dominated = true end
      if not dominated and not self:MatchesSearch(object, searchFilter) then dominated = true end
      if not dominated then
        table.insert(whoDisplayBuffer, object)
      end
    end
  end
  return whoDisplayBuffer
end

function WhoService:ResetBuffer()
  if MangAdmin and MangAdmin.db and MangAdmin.db.account and MangAdmin.db.account.buffer then
    MangAdmin.db.account.buffer.who = {}
    wipe(MangAdmin.db.account.buffer.who)
    MangAdmin.db.account.buffer.who = {}
  end
end

-- Paint any of the plain-text FontStrings on the Who detail header with the
-- current valuetext slot. These are value-fields ("LOL2", "Cheese", "Map: E…"),
-- so they follow the same color as the ticket detail body, list rows, etc.
local function tintWhoHeaderText(fs)
  if not fs or not TAConfig or not TAConfig.GetColor then return end
  local r, g, b = TAConfig:GetColor("valuetext")
  fs:SetTextColor(r, g, b)
end

function WhoService:SetWhoHeader(tAcc, tChar, tMap, tZone)
  if ma_whoid then ma_whoid:SetText(tAcc or ""); tintWhoHeaderText(ma_whoid) end
  if ma_who then ma_who:SetText(tChar or ""); tintWhoHeaderText(ma_who) end
  -- Drop any buffered Map/Area/Zone partials from the previous selection so
  -- fallback per-line handlers don't blend old fields with new ones, and open
  -- the "accept per-line location lines" window for a few seconds while the
  -- server streams back its .pinfo response.
  self._loc = nil
  if GetTime then self._lookupUntil = GetTime() + 8 end
  if ma_whowhere and tMap and tZone then
    local mapName = ReturnMapName(tMap)
    local areaName = ReturnAreaName(tZone)
    ma_whowhere:SetText((mapName or "").."-"..(areaName or ""))
    tintWhoHeaderText(ma_whowhere)
  end
end

function WhoService:ApplyAccountInfo(charname, charguid, account, accountid, email, gmlvl, lastip, lastlogin, latency)
  local labelColor = (TAConfig and TAConfig.GetColorCode and TAConfig:GetColorCode("labeltext")) or "|cffd7c8a7"
  local valueColor = (TAConfig and TAConfig.GetColorCode and TAConfig:GetColorCode("valuetext")) or "|cffffffff"
  if ma_whodetail then
    ma_whodetail:SetText(
      labelColor.."GUID:|r "..valueColor..(charguid or "").."|r  "..labelColor.."AccID:|r "..valueColor..(accountid or "").."|r\n"..
      labelColor.."GM Level:|r "..valueColor..(gmlvl or "").."|r  "..labelColor.."IP:|r "..valueColor..(lastip or "").."|r\n"..
      labelColor.."Login:|r "..valueColor..(lastlogin or "").."|r\n"..
      labelColor.."Latency:|r "..valueColor..(latency or "").."ms|r\n"
    )
  end
end

function WhoService:ApplyAccountSecondaryInfo(race, class, playedtime, level, money)
  local labelColor = (TAConfig and TAConfig.GetColorCode and TAConfig:GetColorCode("labeltext")) or "|cffd7c8a7"
  local valueColor = (TAConfig and TAConfig.GetColorCode and TAConfig:GetColorCode("valuetext")) or "|cffffffff"
  local m = money or ""
  m = string.gsub(m, "g", "g ")
  m = string.gsub(m, "s", "s ")
  if ma_whodetail2 then
    ma_whodetail2:SetText(
      labelColor.."Race:|r "..valueColor..(race or "").."|r  "..labelColor.."Class:|r "..valueColor..(class or "").."|r\n"..
      labelColor.."Level:|r "..valueColor..(level or "").."|r  "..labelColor.."Money:|r "..valueColor..m.."|r\n"..
      labelColor.."Played:|r "..valueColor..(playedtime or "").."|r\n"
    )
  end
end

-- TrinityCore 4.3.4 sends pinfo map info as:
--   "Map: <name> (id: <n>), Area: <name> (id: <n>), Zone: <name> (id: <n>), Phase: <n>"
-- Some forks strip the "(id: N)" tails or split across multiple chat lines.
-- This helper normalizes a captured field so display stays readable regardless:
--   - strips a trailing " (id: <digits>)" suffix if present
--   - strips WoW color codes that may have survived upstream cleanup
--   - if only a numeric id arrived (no name), looks the name up via dbc tables
local function cleanLocationField(raw, lookupFn)
  if raw == nil then return "" end
  local s = raw
  s = string.gsub(s, "|c%x%x%x%x%x%x%x%x", "")
  s = string.gsub(s, "|r", "")
  s = strtrim(s or "")
  -- Pull out a trailing "(id: N)" if the server included one.
  local idStr = string.match(s, "%(id:%s*(%d+)%)%s*$")
  s = string.gsub(s, "%s*%(id:%s*%d+%)%s*$", "")
  s = strtrim(s)
  -- If we ended up with nothing but the id is known, fall back to the dbc name.
  if (s == "" or s == "-" or tonumber(s) ~= nil) and lookupFn and idStr then
    local looked = lookupFn(idStr)
    if looked and looked ~= "BUG" and looked ~= "ZoneBUG" then
      s = looked
    end
  end
  return s
end

function WhoService:ApplyMapAreaZonePhase(mapName, areaName, zoneName, phaseId)
  local L = (TAConfig and TAConfig.GetColorCode and TAConfig:GetColorCode("labeltext")) or "|cffd7c8a7"
  local V = (TAConfig and TAConfig.GetColorCode and TAConfig:GetColorCode("valuetext")) or "|cffffffff"
  local m = cleanLocationField(mapName,  ReturnMapName)
  local a = cleanLocationField(areaName, ReturnAreaName)
  local z = cleanLocationField(zoneName, ReturnAreaName)
  if ma_whowhere then
    ma_whowhere:SetText(
      L.."Map:|r "..V..m.."|r  "..
      L.."Area:|r "..V..a.."|r  "..
      L.."Zone:|r "..V..z.."|r"
    )
  end
  if ma_whophase then
    ma_whophase:SetText(L.."Phase:|r "..V..(phaseId or "").."|r")
  end
end

-------------------------------------------------------------------------------------------------------------
-- ChatBridge registration
-------------------------------------------------------------------------------------------------------------

function WhoService:RegisterChatBridge()
  if not ChatBridge or not ChatBridge.Register then return end

  ChatBridge:Register("who_list_row", {
    patterns = { "%-%[(.*)%]%[(.*)%]%[(.*)%]%[(.*)%]%[(.*)%]%[(.*)%]%[(.*)%]-" },
    handler = function(text, frame, acc, char, ip, map, zone, exp, gmlevel)
      acc = string.gsub(acc, " ", "")
      char = string.gsub(char, " ", "")
      ip = string.gsub(ip, " ", "")
      map = string.gsub(map, " ", "")
      zone = string.gsub(zone, " ", "")
      exp = string.gsub(exp, " ", "")
      gmlevel = string.gsub(gmlevel, " ", "")
      gmlevel = strtrim(gmlevel, "]-")
      if acc ~= "Account" then
        table.insert(MangAdmin.db.account.buffer.who, {
          tAcc = acc, tChar = char, tIP = ip,
          tMap = map, tZone = zone, tExp = exp, tGMLevel = gmlevel
        })
        WhoUpdate()
      end
      return true, ChatBridge.shouldSuppress()
    end,
    priority = 30,
  })

  ChatBridge:Register("who_account_info", {
    patterns = { "Player(.*) %(guid: (%d+)%) Account: (.*) %(id: (%d+)%) Email: (.*) GMLevel: (%d+) Last IP: (.*) Last login: (.*) Latency: (%d+)ms" },
    handler = function(text, frame, charname, charguid, account, accountid, email, gmlvl, lastip, lastlogin, latency)
      if Locale and MangAdmin and MangAdmin.db and MangAdmin.db.char and MangAdmin.db.char.requests.tpinfo then
        local status = ""
        if charname and string.match(charname, "^%s*$") then
          status = Locale["ma_Offline"]
        else
          status = Locale["ma_Online"]
        end
        if ma_tpinfo_text then
          ma_tpinfo_text:SetText(ma_tpinfo_text:GetText()
            ..Locale["ma_TicketsInfoPlayer"]..charname.." ("..charguid..")\n"
            ..Locale["ma_TicketsInfoStatus"]..status.."\n"
            ..Locale["ma_TicketsInfoAccount"]..account.." ("..accountid..")\n"
            ..Locale["ma_TicketsInfoAccLevel"]..gmlvl.."\n"
            ..Locale["ma_TicketsInfoLastIP"]..lastip.."\n"
            ..Locale["ma_TicketsInfoLatency"]..latency)
        end
      end
      self:ApplyAccountInfo(charname, charguid, account, accountid, email, gmlvl, lastip, lastlogin, latency)
      return true, ChatBridge.shouldSuppress()
    end,
    priority = 30,
  })

  ChatBridge:Register("who_account_info2", {
    patterns = { "Race: (.*) Class: (.*) Played time: (.*) Level: (%d+) Money: (.*)" },
    handler = function(text, frame, race, class, playedtime, level, money)
      if Locale and MangAdmin and MangAdmin.db and MangAdmin.db.char and MangAdmin.db.char.requests.tpinfo then
        if ma_tpinfo_text then
          ma_tpinfo_text:SetText(ma_tpinfo_text:GetText().."\n"
            ..Locale["ma_TicketsInfoPlayedTime"]..playedtime.."\n"
            ..Locale["ma_TicketsInfoLevel"]..level.."\n"
            ..Locale["ma_TicketsInfoMoney"]..money)
        end
        MangAdmin.db.char.requests.tpinfo = false
      end
      self:ApplyAccountSecondaryInfo(race, class, playedtime, level, money)
      return true, ChatBridge.shouldSuppress()
    end,
    priority = 30,
  })

  -- Preferred combined form: TC emits all four on one line, comma-separated.
  --   "Map: Eastern Kingdoms (id: 0), Area: Westfall (id: 40), Zone: Sentinel Hill (id: 42), Phase: 1"
  ChatBridge:Register("who_map_area_zone_phase", {
    patterns = { "[Mm]ap:%s*([^,]+),%s*[Aa]rea:%s*([^,]+),%s*[Zz]one:%s*([^,]+),%s*[Pp]hase:%s*(%d+)" },
    handler = function(text, frame, mapName, areaName, zoneName, phaseId)
      -- Reset buffered partials — we just got the authoritative combined line.
      self._loc = { m = mapName, a = areaName, z = zoneName, p = phaseId }
      self:ApplyMapAreaZonePhase(mapName, areaName, zoneName, phaseId)
      return true, ChatBridge.shouldSuppress()
    end,
    priority = 30,
  })

  -- Fallback per-line forms: some server builds split pinfo map details across
  -- four separate chat lines, e.g.
  --   "Map: Eastern Kingdoms (id: 0)"
  --   "Area: Westfall (id: 40)"
  --   "Zone: Sentinel Hill"
  --   "Phase: 1"
  -- Each handler stores its captured field into a shared buffer and re-renders
  -- the detail header, so partial results don't end up showing stale text.
  --
  -- The precondition below scopes these to a short window right after a who
  -- row click (set by SetWhoHeader), so we don't hijack random chat lines that
  -- happen to start with "Map:".
  local function renderFromBuffer(svc)
    local b = svc._loc or {}
    svc:ApplyMapAreaZonePhase(b.m, b.a, b.z, b.p)
  end

  local function withinLookupWindow()
    return WhoService._lookupUntil ~= nil
      and GetTime and (GetTime() <= WhoService._lookupUntil)
  end

  ChatBridge:Register("who_map_line", {
    patterns = { "^[Mm]ap:%s*(.-)%s*$" },
    handler = function(text, frame, mapValue)
      -- Skip combined-form lines (they carry commas); the higher-priority
      -- combined handler already consumed them.
      if mapValue == nil or mapValue == "" then return false end
      if string.find(mapValue, ",") then return false end
      self._loc = self._loc or {}
      self._loc.m = mapValue
      renderFromBuffer(self)
      return true, ChatBridge.shouldSuppress()
    end,
    precondition = withinLookupWindow,
    priority = 32,
  })
  ChatBridge:Register("who_area_line", {
    patterns = { "^[Aa]rea:%s*(.-)%s*$" },
    handler = function(text, frame, areaValue)
      if areaValue == nil or areaValue == "" then return false end
      if string.find(areaValue, ",") then return false end
      self._loc = self._loc or {}
      self._loc.a = areaValue
      renderFromBuffer(self)
      return true, ChatBridge.shouldSuppress()
    end,
    precondition = withinLookupWindow,
    priority = 32,
  })
  ChatBridge:Register("who_zone_line", {
    patterns = { "^[Zz]one:%s*(.-)%s*$" },
    handler = function(text, frame, zoneValue)
      if zoneValue == nil or zoneValue == "" then return false end
      if string.find(zoneValue, ",") then return false end
      self._loc = self._loc or {}
      self._loc.z = zoneValue
      renderFromBuffer(self)
      return true, ChatBridge.shouldSuppress()
    end,
    precondition = withinLookupWindow,
    priority = 32,
  })
  ChatBridge:Register("who_phase_line", {
    patterns = { "^[Pp]hase:%s*(%d+)%s*$" },
    handler = function(text, frame, phaseValue)
      self._loc = self._loc or {}
      self._loc.p = phaseValue
      renderFromBuffer(self)
      return true, ChatBridge.shouldSuppress()
    end,
    precondition = withinLookupWindow,
    priority = 32,
  })
end

WhoService:RegisterChatBridge()
