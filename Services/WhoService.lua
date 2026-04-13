-------------------------------------------------------------------------------------------------------------
--
-- TrinityAdmin Version 3.x
-- WHO service helpers (state/domain/presentation glue)
--
-------------------------------------------------------------------------------------------------------------

WhoService = WhoService or {}

function WhoService:IsBotAccount(accountName)
  local botNumber = tonumber(string.match(accountName or "", "^BOT(%d+)$"))
  return botNumber ~= nil and botNumber >= 1 and botNumber <= 50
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
  if MangAdmin and MangAdmin.db and MangAdmin.db.account and MangAdmin.db.account.buffer and MangAdmin.db.account.buffer.who then
    for _, object in ipairs(MangAdmin.db.account.buffer.who) do
      local dominated = false
      if filterBots and self:IsBotAccount(object["tAcc"]) then dominated = true end
      if showGMsOnly and tonumber(object["tGMLevel"] or "0") == 0 then dominated = true end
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

function WhoService:SetWhoHeader(tAcc, tChar, tMap, tZone)
  if ma_whoid then ma_whoid:SetText(tAcc or "") end
  if ma_who then ma_who:SetText(tChar or "") end
  if ma_whowhere and tMap and tZone then
    local mapName = ReturnMapName(tMap)
    local areaName = ReturnAreaName(tZone)
    ma_whowhere:SetText((mapName or "").."-"..(areaName or ""))
  end
end

function WhoService:ApplyAccountInfo(charname, charguid, account, accountid, email, gmlvl, lastip, lastlogin, latency)
  local labelColor = "|cffd7c8a7"
  local valueColor = "|cffffffff"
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
  local labelColor = "|cffd7c8a7"
  local valueColor = "|cffffffff"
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

function WhoService:ApplyMapAreaZonePhase(mapName, areaName, zoneName, phaseId)
  if ma_whowhere then
    ma_whowhere:SetText("Map: "..strtrim(mapName or "").."  Area: "..strtrim(areaName or "").."  Zone: "..strtrim(zoneName or ""))
  end
  if ma_whophase then
    ma_whophase:SetText("Phase: "..(phaseId or ""))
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

  ChatBridge:Register("who_map_area_zone_phase", {
    patterns = { "[Mm]ap:%s*([^,]+),%s*[Aa]rea:%s*([^,]+),%s*[Zz]one:%s*([^,]+),%s*[Pp]hase:%s*(%d+)" },
    handler = function(text, frame, mapName, areaName, zoneName, phaseId)
      self:ApplyMapAreaZonePhase(mapName, areaName, zoneName, phaseId)
      return true, ChatBridge.shouldSuppress()
    end,
    priority = 30,
  })
end

WhoService:RegisterChatBridge()
