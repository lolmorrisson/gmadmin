-------------------------------------------------------------------------------------------------------------
--
-- GMAdmin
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
--
-------------------------------------------------------------------------------------------------------------

-------------------------------------------------------------------------------------------------------------
--
-- CheatStatusService - Parses .cheat status output and highlights toggle buttons
--
-------------------------------------------------------------------------------------------------------------

CheatStatusService = CheatStatusService or {}

CheatStatusService.state = {
  god = false,
  cd = false,
  cast = false,
  power = false,
  water = false,
  taxi = false,
}

-- Maps .cheat status keys to button base names
local STATUS_TO_BUTTON = {
  god   = "ma_god",
  cd    = "ma_cooldown",
  cast  = "ma_casttime",
  power = "ma_power",
  water = "ma_waterwalk",
  taxi  = "ma_taxicheat",
}


local function getBtnColor()
  local ok, color = pcall(function() return TAConfig:GetStyleColors() end)
  if ok and color and color.btn then
    local tr = 1.0
    pcall(function() tr = TAConfig:GetTransparency("buttons") end)
    return color.btn.r, color.btn.g, color.btn.b, tr
  end
  return 0.4, 0.4, 0.4, 0.8
end

function CheatStatusService:SetWater(isOn)
  self.state.water = isOn and true or false
  if MangAdmin and MangAdmin.db and MangAdmin.db.char then
    MangAdmin.db.char.waterwalkOn = self.state.water
  end
  self:UpdateButtons()
end

function CheatStatusService:UpdateButtons()
  local dr, dg, db, da = getBtnColor()
  for key, base in pairs(STATUS_TO_BUTTON) do
    local onBtn  = getglobal(base.."onbutton_texture")
    local offBtn = getglobal(base.."offbutton_texture")
    if onBtn and offBtn then
      if self.state[key] then
        onBtn:SetTexture(0.2, 0.5, 0.2, 0.85)
        offBtn:SetTexture(dr, dg, db, da)
      else
        onBtn:SetTexture(dr, dg, db, da)
        offBtn:SetTexture(0.5, 0.2, 0.2, 0.85)
      end
    end
  end
end

CheatStatusService._autoRequest = false
CheatStatusService._pendingLines = 0

function CheatStatusService:RequestStatus()
  if MangAdmin and MangAdmin.db and MangAdmin.db.char and MangAdmin.db.char.waterwalkOn then
    self.state.water = true
    self:UpdateButtons()
  end
  if MangAdmin and MangAdmin.ChatMsg then
    self._autoRequest = true
    self._pendingLines = 7
    MangAdmin:ChatMsg(".cheat status")
  end
end

-------------------------------------------------------------------------------------------------------------
-- ChatBridge registration
-------------------------------------------------------------------------------------------------------------

local function registerHandlers()
  if not ChatBridge or not ChatBridge.Register then return end

  local cheatKeys = { "god", "cd", "cast", "power", "taxi" }
  for _, key in ipairs(cheatKeys) do
    ChatBridge:Register("cheat_status_"..key, {
      patterns = { key.."%s*:%s*(%a+)" },
      handler = function(text, frame, value)
        local isOn = (string.upper(value) == "ON")
        CheatStatusService.state[key] = isOn
        CheatStatusService:UpdateButtons()
        local suppress = CheatStatusService._autoRequest
        if suppress then
          CheatStatusService._pendingLines = CheatStatusService._pendingLines - 1
          if CheatStatusService._pendingLines <= 0 then
            CheatStatusService._autoRequest = false
          end
        end
        return true, suppress
      end,
      priority = 35,
    })
  end

  -- water: ON/OFF from .cheat status (key is "water", not "waterwalk")
  ChatBridge:Register("cheat_status_water", {
    patterns = { "[Ww]ater%s*:%s*(%a+)" },
    handler = function(text, frame, value)
      local isOn = (string.upper(value) == "ON")
      -- Legacy .waterwalk may not update the cheat flag; keep saved state if ON.
      if not isOn and MangAdmin and MangAdmin.db and MangAdmin.db.char
         and MangAdmin.db.char.waterwalkOn then
        isOn = true
      end
      CheatStatusService:SetWater(isOn)
      local suppress = CheatStatusService._autoRequest
      if suppress then
        CheatStatusService._pendingLines = CheatStatusService._pendingLines - 1
        if CheatStatusService._pendingLines <= 0 then
          CheatStatusService._autoRequest = false
        end
      end
      return true, suppress
    end,
    priority = 35,
  })

  -- Direct .waterwalk / .cheat waterwalk toggle confirmations (legacy servers
  -- may not sync the CHEAT_WATERWALK flag that .cheat status reads).
  ChatBridge:Register("waterwalk_toggle_on", {
    patterns = {
      "[Ww]aterwalk running is on",
      "[Ww]aterwalking is ON",
      "[Yy]ou can walk on water",
    },
    handler = function()
      CheatStatusService:SetWater(true)
      return true, false
    end,
    priority = 33,
  })

  ChatBridge:Register("waterwalk_toggle_off", {
    patterns = {
      "[Ww]aterwalk running is off",
      "[Ww]aterwalking is OFF",
      "can't walk on water",
    },
    handler = function()
      CheatStatusService:SetWater(false)
      return true, false
    end,
    priority = 33,
  })

  ChatBridge:Register("cheat_status_header", {
    patterns = { "cheat stat" },
    handler = function(text, frame)
      local suppress = CheatStatusService._autoRequest
      if suppress then
        CheatStatusService._pendingLines = CheatStatusService._pendingLines - 1
      end
      return true, suppress
    end,
    priority = 34,
  })
end

registerHandlers()
