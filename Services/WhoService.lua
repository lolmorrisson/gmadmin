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
  if MangAdmin and MangAdmin.db and MangAdmin.db.account and MangAdmin.db.account.who and MangAdmin.db.account.who.filterBots ~= nil then
    filterBots = MangAdmin.db.account.who.filterBots
  end
  if MangAdmin and MangAdmin.db and MangAdmin.db.account and MangAdmin.db.account.buffer and MangAdmin.db.account.buffer.who then
    for _, object in ipairs(MangAdmin.db.account.buffer.who) do
      if (not filterBots) or (not self:IsBotAccount(object["tAcc"])) then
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
  if ma_whodetail2 then
    ma_whodetail2:SetText(
      labelColor.."Race:|r "..valueColor..(race or "").."|r  "..labelColor.."Class:|r "..valueColor..(class or "").."|r\n"..
      labelColor.."Level:|r "..valueColor..(level or "").."|r  "..labelColor.."Money:|r "..valueColor..(money or "").."|r\n"..
      labelColor.."Played:|r "..valueColor..(playedtime or "").."|r\n"
    )
  end
end

function WhoService:ApplyMapAreaZonePhase(mapName, areaName, zoneName, phaseId)
  if ma_whowhere then
    ma_whowhere:SetText("Map: "..strtrim(mapName or "").."  Area: "..strtrim(areaName or "").."  Zone: "..strtrim(zoneName or "").."  Phase: "..(phaseId or ""))
  end
end
