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
-- GMSettingsStatusService - Queries GM setting states on login/reload and highlights toggle buttons
--
-- Detects: GM Mode (.pin), Visibility (.gm visible), Whispers (.whispers), Fly Mode, Hover Mode
-- Uses the same green/red button treatment as CheatStatusService.
--
-------------------------------------------------------------------------------------------------------------

GMSettingsStatusService = GMSettingsStatusService or {}

GMSettingsStatusService.state = {
  gm = false,
  invisible = false,
  whisper = false,
  fly = false,
  hover = false,
}

local STATUS_TO_BUTTON = {
  gm        = "ma_gm",
  invisible = "ma_invisible",
  whisper   = "ma_whisper",
  fly       = "ma_fly",
  hover     = "ma_hover",
}

-------------------------------------------------------------------------------------------------------------
-- Button color helpers (identical to CheatStatusService)
-------------------------------------------------------------------------------------------------------------

local function getBtnColor()
  local ok, color = pcall(function() return TAConfig:GetStyleColors() end)
  if ok and color and color.btn then
    local tr = 1.0
    pcall(function() tr = TAConfig:GetTransparency("buttons") end)
    return color.btn.r, color.btn.g, color.btn.b, tr
  end
  return 0.4, 0.4, 0.4, 0.8
end

function GMSettingsStatusService:SetHover(isOn)
  self.state.hover = isOn and true or false
  self:UpdateButtons()
end

function GMSettingsStatusService:UpdateButtons()
  local dr, dg, db, da = getBtnColor()
  for key, base in pairs(STATUS_TO_BUTTON) do
    local onBtn  = getglobal(base .. "onbutton_texture")
    local offBtn = getglobal(base .. "offbutton_texture")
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

-------------------------------------------------------------------------------------------------------------
-- Status query
-------------------------------------------------------------------------------------------------------------

GMSettingsStatusService._autoRequest = false
GMSettingsStatusService._waitingForPin = false
GMSettingsStatusService._pendingPinLines = 0

function GMSettingsStatusService:RequestStatus()
  if not (MangAdmin and MangAdmin.ChatMsg) then return end

  self._autoRequest = true
  self._waitingForPin = true
  self._pendingPinLines = 0

  MangAdmin:ChatMsg(".gm visible")
  MangAdmin:ChatMsg(".whispers")
  MangAdmin:ChatMsg(".pin " .. UnitName("player"))

  -- Fallback: if .pin never reports "GM Mode active" within 1.5s, assume GM off
  local fallbackFrame = CreateFrame("Frame")
  fallbackFrame.elapsed = 0
  fallbackFrame:SetScript("OnUpdate", function(self, dt)
    self.elapsed = self.elapsed + dt
    if self.elapsed >= 1.5 then
      self:SetScript("OnUpdate", nil)
      if GMSettingsStatusService._waitingForPin then
        GMSettingsStatusService._waitingForPin = false
        GMSettingsStatusService._autoRequest = false
        GMSettingsStatusService:UpdateButtons()
      end
    end
  end)
end

-------------------------------------------------------------------------------------------------------------
-- ChatBridge registration (CHAT_MSG_SYSTEM responses)
-------------------------------------------------------------------------------------------------------------

local function registerChatBridgeHandlers()
  if not ChatBridge or not ChatBridge.Register then return end

  -- Visibility query: "You are: visible" / "You are: invisible"
  ChatBridge:Register("gm_status_visible", {
    patterns = { "You are: (%a+)" },
    handler = function(text, frame, value)
      GMSettingsStatusService.state.invisible = (string.lower(value) == "invisible")
      GMSettingsStatusService:UpdateButtons()
      local suppress = GMSettingsStatusService._autoRequest
      return true, suppress
    end,
    priority = 36,
  })

  -- Whisper query: "Accepting Whisper: ON" / "Accepting Whisper: OFF"
  ChatBridge:Register("gm_status_whisper", {
    patterns = { "Accepting Whisper: (%a+)" },
    handler = function(text, frame, value)
      GMSettingsStatusService.state.whisper = (string.upper(value) == "ON")
      GMSettingsStatusService:UpdateButtons()
      local suppress = GMSettingsStatusService._autoRequest
      return true, suppress
    end,
    priority = 36,
  })

  -- .pin output: look for "GM Mode active" to confirm GM is on
  ChatBridge:Register("gm_status_pin_gm", {
    patterns = { "GM Mode active" },
    handler = function(text, frame)
      GMSettingsStatusService.state.gm = true
      GMSettingsStatusService:UpdateButtons()
      local suppress = GMSettingsStatusService._autoRequest
      return true, suppress
    end,
    precondition = function()
      return GMSettingsStatusService._waitingForPin
    end,
    priority = 36,
  })

  -- .pin output terminator: "Played time" is the last line
  ChatBridge:Register("gm_status_pin_end", {
    patterns = { "Played time" },
    handler = function(text, frame)
      GMSettingsStatusService._waitingForPin = false
      local suppress = GMSettingsStatusService._autoRequest
      GMSettingsStatusService._autoRequest = false
      GMSettingsStatusService:UpdateButtons()
      return true, suppress
    end,
    precondition = function()
      return GMSettingsStatusService._waitingForPin
    end,
    priority = 36,
  })

  -- Suppress intermediate .pin output lines during auto-request
  ChatBridge:Register("gm_status_pin_suppress", {
    patterns = { "Player%s", "Race:", "Class:", "Level:", "Health:", "Alive:", "Phase:", "Map:", "Area:", "Zone:", "In flight" },
    handler = function(text, frame)
      return true, true
    end,
    precondition = function()
      return GMSettingsStatusService._waitingForPin and GMSettingsStatusService._autoRequest
    end,
    priority = 37,
  })

  -- Fly mode toggle: "<playerlink>'s Fly Mode on/off"
  -- Always active (no precondition) since there is no query for fly mode
  ChatBridge:Register("gm_status_fly", {
    patterns = { "Fly Mode (%a+)" },
    handler = function(text, frame, value)
      GMSettingsStatusService.state.fly = (string.lower(value) == "on")
      GMSettingsStatusService:UpdateButtons()
      return true, false
    end,
    priority = 36,
  })

  ChatBridge:Register("gm_status_hover_on", {
    patterns = { "^Hover enabled" },
    handler = function()
      GMSettingsStatusService:SetHover(true)
      return true, false
    end,
    priority = 36,
  })

  ChatBridge:Register("gm_status_hover_off", {
    patterns = { "^Hover disabled" },
    handler = function()
      GMSettingsStatusService:SetHover(false)
      return true, false
    end,
    priority = 36,
  })
end

-------------------------------------------------------------------------------------------------------------
-- UI_ERROR_MESSAGE handler (toggle confirmations that bypass CHAT_MSG_SYSTEM)
-------------------------------------------------------------------------------------------------------------

local function registerErrorMessageHandler()
  local frame = CreateFrame("Frame", "GMSettingsErrorFrame")
  frame:RegisterEvent("UI_ERROR_MESSAGE")
  frame:SetScript("OnEvent", function(self, event, msg)
    if event ~= "UI_ERROR_MESSAGE" then return end
    if not msg then return end

    if msg == "GM mode is ON" then
      GMSettingsStatusService.state.gm = true
      GMSettingsStatusService:UpdateButtons()
    elseif msg == "GM mode is OFF" then
      GMSettingsStatusService.state.gm = false
      GMSettingsStatusService:UpdateButtons()
    elseif msg == "You are now invisible." then
      GMSettingsStatusService.state.invisible = true
      GMSettingsStatusService:UpdateButtons()
    elseif msg == "You are now visible." then
      GMSettingsStatusService.state.invisible = false
      GMSettingsStatusService:UpdateButtons()
    elseif msg == "GM Chat Badge is ON" or msg == "GM Chat Badge is OFF" then
      -- Chat Badge is tied to GM toggle; no separate UI row
    end
  end)
end

-------------------------------------------------------------------------------------------------------------
-- Init
-------------------------------------------------------------------------------------------------------------

registerChatBridgeHandlers()
registerErrorMessageHandler()
