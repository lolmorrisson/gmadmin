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

local function shouldSuppress()
  if MangAdmin and MangAdmin.db and MangAdmin.db.account and MangAdmin.db.account.style then
    return not MangAdmin.db.account.style.showchat
  end
  return true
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
      return true, shouldSuppress()
    end,
    priority = 39,
  })

  ChatBridge:Register("server_revision", {
    patterns = { "TrinityCore Rev: (%d+)" },
    handler = function(text, frame, revision)
      if ma_inforevisiontext and Locale then
        ma_inforevisiontext:SetText(Locale["info_revision"]..revision)
      end
      return true, shouldSuppress()
    end,
    priority = 40,
  })

  ChatBridge:Register("server_revision_emucoach", {
    patterns = { "[Ee]mucoach rev%.?%s*(.*)" },
    handler = function(text, frame, revision)
      if ma_inforevisiontext and Locale then
        ma_inforevisiontext:SetText(Locale["info_revision"]..revision)
      end
      return true, shouldSuppress()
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
      return true, shouldSuppress()
    end,
    priority = 40,
  })

  ChatBridge:Register("server_characters_online", {
    patterns = { "[Cc]haracters [Oo]nline:?%s*(%d+)" },
    handler = function(text, frame, users)
      if ma_infoonlinetext and Locale then
        ma_infoonlinetext:SetText(Locale["info_online"]..users)
      end
      return true, shouldSuppress()
    end,
    priority = 41,
  })

  ChatBridge:Register("server_active_connections_max", {
    patterns = { "[Aa]ctive connections:%s*%d+%s*%([Mm]ax:%s*(%d+)%)" },
    handler = function(text, frame, maxusers)
      if ma_infomaxonlinetext and Locale then
        ma_infomaxonlinetext:SetText(Locale["info_maxonline"]..maxusers)
      end
      return true, shouldSuppress()
    end,
    priority = 41,
  })

  ChatBridge:Register("server_uptime", {
    patterns = { "Server uptime: (.*)" },
    handler = function(text, frame, uptime)
      if ma_infouptimetext and Locale then
        ma_infouptimetext:SetText(Locale["info_uptime"]..uptime)
      end
      return true, shouldSuppress()
    end,
    priority = 40,
  })

  ChatBridge:Register("server_update_diff", {
    patterns = { "Update time diff: (.*)" },
    handler = function(text, frame, diff)
      if ma_difftext then
        ma_difftext:SetText(diff)
      end
      return true, shouldSuppress()
    end,
    priority = 40,
  })

  ChatBridge:Register("server_active_connections", {
    patterns = { "Active connections.*" },
    handler = function(text, frame)
      return true, shouldSuppress()
    end,
    priority = 42,
  })

  ChatBridge:Register("server_dev_info", {
    patterns = { "[Dd]ev [Ii]nfo.*" },
    handler = function(text, frame)
      return true, shouldSuppress()
    end,
    priority = 42,
  })

  ChatBridge:Register("server_separator", {
    patterns = { "=====", "^%-%-=%-%-=" },
    handler = function(text, frame)
      return true, shouldSuppress()
    end,
    priority = 42,
  })

  ChatBridge:Register("server_characters_online_header", {
    patterns = { "Characters Online" },
    handler = function(text, frame)
      return true, shouldSuppress()
    end,
    priority = 42,
  })
end

ServerService:Initialize()
