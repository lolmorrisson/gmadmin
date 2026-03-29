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

  local cheatKeys = { "god", "cd", "cast", "power", "water", "taxi" }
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
