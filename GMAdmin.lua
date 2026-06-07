-------------------------------------------------------------------------------------------------------------
--
-- GMAdmin Version 1.0.0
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
--
-------------------------------------------------------------------------------------------------------------


-------------------------------------------------------------------------------------------------------------
-- Globals used by GOB movement system & parser services
-------------------------------------------------------------------------------------------------------------
local genv = getfenv(0)
local Mang = genv.Mang
GPS = '.gps'
GOBState = GOBState or {}
GOBState.cWorking = 0
GOBState.cMap = 0
GOBState.cX = 0
GOBState.cY = 0
GOBState.cZ = 0
GOBState.incX = 0
GOBState.incY = 0
GOBState.incZ = 0
GOBState.fID = 0
GOBState.gettingGOBinfo = 0
GOBState.gettingGOBinfoinfo = 0

-------------------------------------------------------------------------------------------------------------
-- Ace2 bootstrap
-------------------------------------------------------------------------------------------------------------
MAJOR_VERSION = "GMAdmin-1.0"
MINOR_VERSION = 1
ROOT_PATH          = "Interface\\AddOns\\GMAdmin\\"
GMAdmin_ICON       = "Interface\\Icons\\INV_Misc_Book_09"
GMAdmin_ICON_ALERT = "Interface\\Icons\\Mail_GMIcon"
if not AceLibrary then error(MAJOR_VERSION .. " requires AceLibrary") end
if not AceLibrary:IsNewVersion(MAJOR_VERSION, MINOR_VERSION) then return end

MangAdmin    = AceLibrary("AceAddon-2.0"):new("AceConsole-2.0", "AceDB-2.0", "AceHook-2.1", "FuBarPlugin-2.0", "AceDebug-2.0", "AceEvent-2.0")
Locale       = AceLibrary("AceLocale-2.2"):new("MangAdmin")
Strings      = AceLibrary("AceLocale-2.2"):new("TEST")
FrameLib     = AceLibrary("FrameLib-1.0")
Graph        = AceLibrary("Graph-1.0")
local Tablet = AceLibrary("Tablet-2.0")

MangAdmin:RegisterDB("MangAdminDb", "MangAdminDbPerChar")
MangAdmin:RegisterDefaults("char", TAConfig.charDefaults)
MangAdmin:RegisterDefaults("account", TAConfig.accountDefaults)

-------------------------------------------------------------------------------------------------------------
-- Locale registration
-------------------------------------------------------------------------------------------------------------
Locale:EnableDynamicLocales(true)
Locale:RegisterTranslations("enUS", function() return Return_enUS() end)

Strings:EnableDynamicLocales(true)
Strings:RegisterTranslations("enUS", function() return ReturnStrings_enUS() end)

-------------------------------------------------------------------------------------------------------------
-- Console commands
-------------------------------------------------------------------------------------------------------------
MangAdmin.consoleOpts = {
  type = 'group',
  args = {
    toggle = {
      name = "toggle",
      desc = Locale["cmd_toggle"],
      type = 'execute',
      func = function() MangAdmin:OnClick() end
    },
    transparency = {
      name = "transparency",
      desc = Locale["cmd_transparency"],
      type = 'execute',
      func = function() MangAdmin:ToggleTransparency() end
    },
    tooltips = {
      name = "tooltips",
      desc = Locale["cmd_tooltip"],
      type = 'execute',
      func = function() MangAdmin:ToggleTooltips() end
    },
    minimenu = {
      name = "minimenu",
      desc = "Toggle the toolbar/minimenu",
      type = 'execute',
      func = function() MangAdmin:ToggleMinimenu() end
    }
  }
}

-------------------------------------------------------------------------------------------------------------
-- Lifecycle
-------------------------------------------------------------------------------------------------------------
function MangAdmin:OnInitialize()
  self:SetLanguage()
  TAConfig:InitThemedFonts()
  self:CreateFrames()
  self:RegisterChatCommand(Locale["slashcmds"], self.consoleOpts)
  self:InitButtons()
  InitControls()
  self:SearchReset()
  if not self.db.account.who then
    self.db.account.who = {filterBots = true}
  elseif self.db.account.who.filterBots == nil then
    self.db.account.who.filterBots = true
  end
  MangAdmin.db.account.buffer.who = {}
  -- FuBar plugin config
  MangAdmin.hasNoColor = true
  MangAdmin.hasNoText = false
  MangAdmin.clickableTooltip = true
  MangAdmin.hasIcon = true
  MangAdmin.hideWithoutStandby = true
  MangAdmin:SetIcon(GMAdmin_ICON)
  tinsert(UISpecialFrames, "ma_bgframe")
  tinsert(UISpecialFrames, "ma_popupframe")
  for i = 1, NUM_CHAT_WINDOWS do
    local cf = getglobal("ChatFrame"..i)
    self:Hook(cf, "AddMessage", true)
  end
  if ChatBridge then
    self:LogAction("ChatBridge: "..#ChatBridge.handlers.." handlers registered")
  else
    self:LogAction("ChatBridge: NOT LOADED")
  end
  self:InitDropDowns()
  self:InitSliders()
  self:InitScrollFrames()
  self:InitCheckButtons()
  ma_gobmovedist:SetText("1")
  ma_gobnear_dist:SetText("25")
  self.db.account.style.color.buffer = {}
  MangLinkifier_SetItemRef_Original = SetItemRef
  SetItemRef = MangLinkifier_SetItemRef
  self.db.char.msgDeltaTime = time()
  if not self.db.account.style.showminimenu then
    FrameLib:HandleGroup("minimenu", function(frame) frame:Hide() end)
  end
end

function MangAdmin:RefreshLabelColors()
  local defaultCode = "|cFF00FF00"
  local newCode = TAConfig:GetColorCode("labeltext")
  if defaultCode == newCode then return end
  local AceLocaleLib = AceLibrary("AceLocale-2.2")
  local translations = rawget(Locale, AceLocaleLib.TRANSLATIONS)
  if not translations then return end
  local keys = {
    "info_revision", "info_platform", "info_online", "info_maxonline", "info_uptime",
    "realm", "char", "guid", "gmlevel", "tickets", "searchResults", "Zone",
    "ma_TicketCount", "ma_TicketsInfoPlayer", "ma_TicketsInfoStatus",
    "ma_TicketsInfoAccount", "ma_TicketsInfoAccLevel", "ma_TicketsInfoLastIP",
    "ma_TicketsInfoPlayedTime", "ma_TicketsInfoLevel", "ma_TicketsInfoMoney",
    "ma_TicketsInfoLatency", "ma_TicketTicketLoaded", "favoriteResults",
  }
  for _, key in ipairs(keys) do
    local val = rawget(translations, key)
    if type(val) == "string" and val:find(defaultCode, 1, true) then
      rawset(translations, key, (val:gsub(defaultCode, newCode, 1)))
    end
  end
  -- Keep in sync with MangFrames_SectionServer.lua revision block (revColW / revLabelGap).
  if ma_inforevisionlabel then
    ma_inforevisionlabel:SetText(TAConfig:ApplyCurrentLabelColor(Locale["info_revision"]))
  end
end

function MangAdmin:OnEnable()
  self:SetDebugging(true)
  self:RefreshLabelColors()
  self:ApplyHeaderTitleStyle()
  if ma_toptext then
    ma_toptext:SetText(Locale["char"].." "..Locale["guid"]..tonumber(UnitGUID("player"), 16))
  end
  if ma_top2text then
    ma_top2text:SetText(Locale["realm"])
  end
  self:SearchReset()
  self:ChatMsg(".server info")
  self:ChatMsg(".account")
  self:ChatMsg(".account onlinelist")
  if CheatStatusService then CheatStatusService:RequestStatus() end
  if GMSettingsStatusService then
    local delayFrame = CreateFrame("Frame")
    delayFrame.elapsed = 0
    delayFrame:SetScript("OnUpdate", function(self, dt)
      self.elapsed = self.elapsed + dt
      if self.elapsed >= 1 then
        self:SetScript("OnUpdate", nil)
        GMSettingsStatusService:RequestStatus()
      end
    end)
  end
  if CustomTeleService then CustomTeleService:LoadSavedLocations() end
  if LocationRecorderService then LocationRecorderService:InitScrollFrame() end
  if GOBNearbyService then GOBNearbyService:InitScrollFrame() end
  if LogService then LogService:Restore() end
  self:RegisterEvent("PLAYER_TARGET_CHANGED")
  self:RegisterEvent("UNIT_MODEL_CHANGED")
  self:RegisterEvent("PLAYER_DEAD")
  self:RegisterEvent("PLAYER_ALIVE")
  self:RegisterEvent("PLAYER_LOGOUT")
  self:PLAYER_TARGET_CHANGED()
end

function MangAdmin:OnDisable()
  if LogService then LogService:Save() end
  self:SearchReset()
end

-------------------------------------------------------------------------------------------------------------
-- Events
-------------------------------------------------------------------------------------------------------------
function MangAdmin:PLAYER_LOGOUT()
  if LogService then LogService:Save() end
end

function MangAdmin:PLAYER_DEAD()
  ma_mm_revivebutton:Show()
end

function MangAdmin:PLAYER_ALIVE()
  ma_mm_revivebutton:Hide()
end

function MangAdmin:ZONE_CHANGED()
end

function MangAdmin:UNIT_MODEL_CHANGED()
  ModelChanged()
end

function MangAdmin:PLAYER_TARGET_CHANGED()
  ModelChanged()
  NpcModelChanged()
  if UnitIsPlayer("target") then
    ma_savebutton:Enable()
    if UnitIsDead("target") then
      ma_revivebutton:Enable()
      ma_killbutton:Disable()
    else
      ma_killbutton:Enable()
    end
    if not UnitIsUnit("target", "player") then
      ma_kickbutton:Enable()
    else
      ma_kickbutton:Disable()
    end
  elseif not UnitName("target") then
    ma_savebutton:Enable()
    ma_killbutton:Disable()
    ma_kickbutton:Disable()
  else
    ma_savebutton:Disable()
    ma_kickbutton:Disable()
    if UnitIsDead("target") then
      ma_killbutton:Disable()
    else
      if self.db.char.instantKillMode then
        if not UnitIsFriend("player", "target") then
          KillSomething()
        end
      end
      ma_killbutton:Enable()
    end
  end
end

-------------------------------------------------------------------------------------------------------------
-- FuBar / UI toggle
-------------------------------------------------------------------------------------------------------------
function MangAdmin:OnClick()
  if IsShiftKeyDown() then
    ReloadUI()
  elseif IsAltKeyDown() then
    self.db.char.newTicketQueue = 0
    MangAdmin:UpdateTooltip()
  elseif ma_bgframe:IsVisible() and not ma_popupframe:IsVisible() then
    FrameLib:HandleGroup("bg", function(frame) frame:Hide() end)
  elseif ma_bgframe:IsVisible() and ma_popupframe:IsVisible() then
    FrameLib:HandleGroup("bg", function(frame) frame:Hide() end)
    FrameLib:HandleGroup("popup", function(frame) frame:Hide() end)
  else
    FrameLib:HandleGroup("bg", function(frame) frame:Show() end)
    MangAdmin:ToggleTabButton("main")
    MangAdmin:ToggleContentGroup("main")
  end
end

function MangAdmin:OnTooltipUpdate()
  local tickets = self.db.char.newTicketQueue
  local ticketCount = 0
  table.foreachi(tickets, function() ticketCount = ticketCount + 1 end)
  if ticketCount == 0 then
    local cat = Tablet:AddCategory("columns", 1)
    cat:AddLine("text", Locale["ma_TicketsNoNew"])
    MangAdmin:SetIcon(GMAdmin_ICON)
  else
    local cat = Tablet:AddCategory(
      "columns", 1,
      "justify", "LEFT",
      "hideBlankLine", true,
      "showWithoutChildren", false,
      "child_textR", 1,
      "child_textG", 1,
      "child_textB", 1
    )
    cat:AddLine(
      "text", string.format(Locale["ma_TicketsNewNumber"], ticketCount),
      "func", function() MangAdmin:ShowTicketTab() end)
    local counter = 0
    for i, name in pairs(tickets) do
      counter = counter + 1
      if counter == ticketCount then
        cat:AddLine(
          "text", string.format(Locale["ma_TicketsGoLast"], name),
          "func", function(name) MangAdmin:TelePlayer("gochar", name) end,
          "arg1", name
        )
        cat:AddLine(
          "text", string.format(Locale["ma_TicketsGetLast"], name),
          "func", function(name) MangAdmin:TelePlayer("getchar", name) end,
          "arg1", name
        )
      end
    end
    MangAdmin:SetIcon(GMAdmin_ICON_ALERT)
  end
  Tablet:SetHint(Locale["ma_IconHint"])
end

-------------------------------------------------------------------------------------------------------------
-- Tab / content group navigation
-------------------------------------------------------------------------------------------------------------
local searchTypeButtons = {
  item     = "ma_itembutton",
  itemset  = "ma_itemsetbutton",
  spell    = "ma_spellbutton",
  skill    = "ma_skillbutton",
  quest    = "ma_questbutton",
  creature = "ma_creaturebutton",
  object   = "ma_objectbutton",
  tele     = "ma_telesearchbutton",
  event    = "ma_eventbutton",
}

local function brightenColor(r, g, b, boost)
  boost = boost or 0.35
  return math.min(r + boost, 1), math.min(g + boost, 1), math.min(b + boost, 1)
end

function MangAdmin:ToggleTabButton(group)
  -- Selected tab: full-opacity "lit" gradient from the Settings background color.
  -- Inactive tabs are deliberately recessed (low alpha) so the active tab reads clearly.
  -- Tab chrome ignores background transparency — that setting is for panel fills, not tabs.
  local bgR, bgG, bgB = TAConfig:GetColor("backgrounds")
  local hiR, hiG, hiB = brightenColor(bgR, bgG, bgB, 0.62)
  local midR, midG, midB = brightenColor(bgR, bgG, bgB, 0.28)
  local topR = math.floor(hiR * 255 + 0.5)
  local topG = math.floor(hiG * 255 + 0.5)
  local topB = math.floor(hiB * 255 + 0.5)
  local baseR = math.floor(midR * 255 + 0.5)
  local baseG = math.floor(midG * 255 + 0.5)
  local baseB = math.floor(midB * 255 + 0.5)
  local valR, valG, valB = TAConfig:GetColor("valuetext")
  local bodyR, bodyG, bodyB = TAConfig:GetColor("bodytext")

  FrameLib:HandleGroup("tabbuttons",
  function(button)
    local tex = getglobal(button:GetName().."_texture")
    local isSelected = button:GetName() == "ma_tabbutton_"..group
    if tex then
      if isSelected then
        tex:SetGradientAlpha("vertical", topR, topG, topB, 1, baseR, baseG, baseB, 1)
      else
        tex:SetGradientAlpha("vertical", 48, 48, 48, 0.12, 32, 32, 32, 0.28)
      end
    end
    local label = button.GetFontString and button:GetFontString()
    if label then
      if isSelected then
        label:SetTextColor(valR, valG, valB, 1)
      else
        label:SetTextColor(bodyR, bodyG, bodyB, 0.5)
      end
    end
  end)
  self._activeTabGroup = group
end

function MangAdmin:ToggleContentGroup(group)
  self:HideAllGroups()
  FrameLib:HandleGroup(group, function(frame) frame:Show() end)
end

function MangAdmin:InstantGroupToggle(group)
  if group == "ticket" then
    self.db.char.requests.ticket = false
  end
  if group == "who" then
    MangAdmin:ChatMsg(".account onlinelist")
    ResetWho()
  end
  if group == "main" and CheatStatusService then
    CheatStatusService:RequestStatus()
  end
  if group == "server" then
    self:ChatMsg(".server info")
  end
  FrameLib:HandleGroup("bg", function(frame) frame:Show() end)
  MangAdmin:ToggleTabButton(group)
  MangAdmin:ToggleContentGroup(group)
  if group == "tele" then
    TeleScrollUpdate()
    SubzoneScrollUpdate()
  end
  if group == "search" then
    -- Default the search type to "item" if the user hasn't picked one yet;
    -- SetSearchType handles highlighting, var-box visibility, and scroll refresh.
    MangAdmin:SetSearchType(SearchService._activeType or "item")
  end
end

function MangAdmin:HideAllGroups()
  local groups = {"main", "char", "npc", "go", "tele", "ticket", "server", "log", "who", "search", "bots", "settings"}
  for _, g in ipairs(groups) do
    FrameLib:HandleGroup(g, function(frame) frame:Hide() end)
  end
end

-------------------------------------------------------------------------------------------------------------
-- Inline search type activation (replaces popup for search/favorites)
-------------------------------------------------------------------------------------------------------------
function MangAdmin:SetSearchType(searchType)
  self:SearchReset()
  self.db.char.requests.toggle = true

  SearchService._activeType = searchType

  local color = TAConfig:GetStyleColors()
  local btnTr = TAConfig:GetTransparency("buttons")
  local selR, selG, selB = TAConfig:GetColor("selectedbutton")
  for sType, btnName in pairs(searchTypeButtons) do
    local tex = getglobal(btnName.."_texture")
    if tex then
      if sType == searchType then
        tex:SetTexture(selR, selG, selB, 0.6)
      else
        tex:SetTexture(color.btn.r, color.btn.g, color.btn.b, btnTr)
      end
    end
  end

  ma_srch_var1text:Hide()
  ma_srch_var1box:Hide()
  ma_srch_var2text:Hide()
  ma_srch_var2box:Hide()

  if searchType == "event" and ma_srch_activeevtbtn then
    ma_srch_activeevtbtn:Show()
  elseif ma_srch_activeevtbtn then
    ma_srch_activeevtbtn:Hide()
  end

  local function doSearch()
    local query = ma_srch_editbox:GetText()
    MangAdmin:SearchStart(searchType, query)
  end

  ma_srch_searchbtn:SetScript("OnClick", doSearch)
  ma_srch_editbox:SetScript("OnEnterPressed", function(self)
    self:ClearFocus()
    doSearch()
  end)
  ma_srch_resetbtn:SetScript("OnClick", function() MangAdmin:SearchReset() end)
  ma_srch_favbtn:SetScript("OnClick", function() MangAdmin:SetSearchFavorites(searchType) end)
  ma_srch_addfavbtn:SetScript("OnClick", function() MangAdmin:Favorites("add", searchType) end)
  ma_srch_addfavbtn:SetText(Locale["ma_FavAdd"])
  ma_srch_selectallbtn:SetScript("OnClick", function() MangAdmin:Favorites("select", searchType) end)
  ma_srch_deselectbtn:SetScript("OnClick", function() MangAdmin:Favorites("deselect", searchType) end)

  if searchType == "item" then
    ma_srch_var1box:Show()
    ma_srch_var1text:Show()
    ma_srch_var1text:SetText(Locale["ma_ItemVar1Button"])
  elseif searchType == "skill" then
    ma_srch_var1box:Show()
    ma_srch_var2box:Show()
    ma_srch_var1text:Show()
    ma_srch_var2text:Show()
    ma_srch_var1text:SetText(Locale["ma_SkillVar1Button"])
    ma_srch_var2text:SetText(Locale["ma_SkillVar2Button"])
  elseif searchType == "object" then
    ma_srch_var1box:Show()
    ma_srch_var2box:Show()
    ma_srch_var1text:Show()
    ma_srch_var2text:Show()
    ma_srch_var1text:SetText(Locale["ma_ObjectVar1Button"])
    ma_srch_var2text:SetText(Locale["ma_ObjectVar2Button"])
  end

  if searchType == "event" and ServerService then
    ServerService:RefreshActiveEventCache()
  end
end

function MangAdmin:SetSearchFavorites(searchType)
  self:SearchReset()
  ma_srch_addfavbtn:SetScript("OnClick", function() MangAdmin:Favorites("remove", searchType) end)
  ma_srch_addfavbtn:SetText(Locale["ma_FavRemove"])
  self:Favorites("show", searchType)
end

-------------------------------------------------------------------------------------------------------------
-- Popup toggle (mail only - search is now inline on the Search tab)
-------------------------------------------------------------------------------------------------------------
function MangAdmin:TogglePopup(value, param)
  if value == "mail" then
    FrameLib:HandleGroup("popup", function(frame) frame:Show() end)
    ma_mailscrollframe:Show()
    ma_maileditbox:Show()
    ma_lookupresulttext:SetText(Locale["ma_MailBytesLeft"].."246")
    ma_lookupresulttext:Show()
    ma_searcheditbox:SetScript("OnTextChanged", function() MangAdmin:UpdateMailBytesLeft() end)
    ma_var1editbox:SetScript("OnTextChanged", function() MangAdmin:UpdateMailBytesLeft() end)
    ma_resetsearchbutton:Hide()
    ma_PopupScrollBar:Hide()
    ma_modfavsbutton:Hide()
    ma_selectallbutton:Hide()
    ma_deselectallbutton:Hide()
    ma_ptabbutton_2:Hide()
    if param.recipient then
      ma_searcheditbox:SetText(param.recipient)
    else
      ma_searcheditbox:SetText(Locale["ma_MailRecipient"])
    end
    ma_ptabbutton_1:SetText(Locale["ma_Mail"])
    ma_searchbutton:SetText(Locale["ma_Send"])
    ma_searchbutton:SetScript("OnClick", function()
      self:SendMail(ma_searcheditbox:GetText(), ma_var1editbox:GetText(), ma_maileditbox:GetText())
    end)
    ma_var2editbox:Hide()
    ma_var2text:Hide()
    if param.subject then
      ma_var1editbox:SetText(param.subject)
    else
      ma_var1editbox:SetText(Locale["ma_MailSubject"])
    end
    ma_var1editbox:Show()
    ma_var1text:SetText(Locale["ma_MailSubject"])
    ma_var1text:Show()
    ma_maileditbox:SetText(Locale["ma_MailYourMsg"])
  end
end

-------------------------------------------------------------------------------------------------------------
-- Chat message hook (AddMessage)
--
-- ChatBridge handles all server message patterns via Services/.
-- Only ticket body continuation (multi-line stateful) remains here.
-------------------------------------------------------------------------------------------------------------
function MangAdmin:AddMessage(frame, text, r, g, b, id)
  local isPrimaryFrame = (frame == DEFAULT_CHAT_FRAME)
    or (frame and frame.GetName and frame:GetName() == "ChatFrame1")

  if isPrimaryFrame and TicketService and TicketService.pendingTicketRead then
    local clean = text or ""
    clean = string.gsub(clean, "|c%x%x%x%x%x%x%x%x", "")
    clean = string.gsub(clean, "|r", "")
    clean = string.gsub(clean, "|H[^|]*|h", "")
    clean = string.gsub(clean, "|h", "")
    clean = string.gsub(clean, "\n", " ")
    local msg = string.match(clean, "Ticket Message%s*:(.*)")
    if msg then
      TicketService.pendingTicketRead = false
      msg = string.gsub(msg, "%[", "")
      msg = string.gsub(msg, "%]", "")
      msg = strtrim(msg)

      local rawStripped = string.gsub(text or "", "|c%x%x%x%x%x%x%x%x", "")
      rawStripped = string.gsub(rawStripped, "|r", "")
      local isComplete = string.match(rawStripped, "%]%s*$")

      TicketService.ticketDetailBuffer = msg
      TicketService.ticketDetailContinuation = not isComplete

      if ma_ticketdetail then
        ma_ticketdetail:SetText((TAConfig and TAConfig.GetColorCode and TAConfig:GetColorCode("valuetext") or "|cffffffff") .. msg)
      end
      return
    end
  end

  if isPrimaryFrame and TicketService and TicketService.ticketDetailContinuation then
    local clean = text or ""
    clean = string.gsub(clean, "|c%x%x%x%x%x%x%x%x", "")
    clean = string.gsub(clean, "|r", "")
    clean = string.gsub(clean, "|H[^|]*|h", "")
    clean = string.gsub(clean, "|h", "")
    clean = string.gsub(clean, "\n", " ")
    clean = string.gsub(clean, "%[", "")
    clean = string.gsub(clean, "%]", "")
    clean = strtrim(clean)

    if clean ~= "" then
      TicketService.ticketDetailBuffer = (TicketService.ticketDetailBuffer or "") .. " " .. clean
      if ma_ticketdetail then
        ma_ticketdetail:SetText((TAConfig and TAConfig.GetColorCode and TAConfig:GetColorCode("valuetext") or "|cffffffff") .. TicketService.ticketDetailBuffer)
      end
    end

    local rawStripped = string.gsub(text or "", "|c%x%x%x%x%x%x%x%x", "")
    rawStripped = string.gsub(rawStripped, "|r", "")
    if string.match(rawStripped, "%]%s*$") then
      TicketService.ticketDetailContinuation = false
    end

    return
  end

  if ChatBridge and ChatBridge.Route then
    local handled, suppress = ChatBridge:Route(frame, text, r, g, b, id)
    if handled then
      if not suppress then
        text = MangLinkifier_Decompose(text)
        self.hooks[frame].AddMessage(frame, text, r, g, b, id)
      end
      return
    end
  end

  if SearchService and SearchService.shouldBlockLookupChatLine and SearchService.shouldBlockLookupChatLine(text) then
    return
  end

  text = MangLinkifier_Decompose(text)
  self.hooks[frame].AddMessage(frame, text, r, g, b, id)
end

-------------------------------------------------------------------------------------------------------------
-- PrepareScript - wires button actions and tooltips
-------------------------------------------------------------------------------------------------------------
function MangAdmin:PrepareScript(object, text, script)
  if not object then return end
  local function WrapLegacyScript(handler)
    if type(handler) ~= "function" then return handler end
    return function(self, ...)
      local oldThis = _G.this
      _G.this = self
      local ok, a, b, c, d, e, f, g, h, i = pcall(handler, self, ...)
      _G.this = oldThis
      if not ok then error(a) end
      return a, b, c, d, e, f, g, h, i
    end
  end

  if text then
    if self.db.account.style.showtooltips then
      object:SetScript("OnEnter", function(self) GameTooltip:SetOwner(self, "ANCHOR_RIGHT"); GameTooltip:SetText(text); GameTooltip:Show() end)
      object:SetScript("OnLeave", function(self) GameTooltip:SetOwner(self, "ANCHOR_RIGHT"); GameTooltip:Hide() end)
    end
  end
  if type(script) == "function" then
    object:SetScript("OnClick", WrapLegacyScript(script))
  elseif type(script) == "table" then
    for k, v in pairs(script) do
      object:SetScript(v[1], WrapLegacyScript(v[2]))
    end
  end
end

-------------------------------------------------------------------------------------------------------------
-- InitButtons - tab, mini-menu, search, and popup button wiring
-------------------------------------------------------------------------------------------------------------
function MangAdmin:InitButtons()
  -- Tab buttons
  self:PrepareScript(ma_tabbutton_main,   Locale["tt_MainButton"],   function() MangAdmin:InstantGroupToggle("main") end)
  self:PrepareScript(ma_tabbutton_char,   Locale["tt_CharButton"],   function() MangAdmin:InstantGroupToggle("char") end)
  self:PrepareScript(ma_tabbutton_npc,    Locale["tt_NpcButton"],    function() MangAdmin:InstantGroupToggle("npc") end)
  self:PrepareScript(ma_tabbutton_go,     Locale["tt_GOButton"],     function() MangAdmin:InstantGroupToggle("go") end)
  self:PrepareScript(ma_tabbutton_tele,   Locale["tt_TeleButton"],   function() MangAdmin:InstantGroupToggle("tele") end)
  self:PrepareScript(ma_tabbutton_server, Locale["tt_ServerButton"], function() MangAdmin:InstantGroupToggle("server") end)
  self:PrepareScript(ma_tabbutton_log,    Locale["tt_LogButton"],    function() MangAdmin:InstantGroupToggle("log") end)
  self:PrepareScript(ma_tabbutton_who,    nil,                       function() MangAdmin:InstantGroupToggle("who") end)
  self:PrepareScript(ma_tabbutton_search, Locale["tt_SearchButton"], function() MangAdmin:InstantGroupToggle("search") end)
  self:PrepareScript(ma_tabbutton_bots,     Locale["tt_BotsButton"],     function() MangAdmin:InstantGroupToggle("bots") end)
  self:PrepareScript(ma_tabbutton_settings, Locale["tt_SettingsButton"], function() MangAdmin:InstantGroupToggle("settings") end)
  -- Mini-menu buttons
  self:PrepareScript(ma_mm_logoframe,     nil,                       function() MangAdmin:OnClick() end)
  self:PrepareScript(ma_mm_mainbutton,    Locale["tt_MainButton"],   function() MangAdmin:InstantGroupToggle("main") end)
  self:PrepareScript(ma_mm_charbutton,    Locale["tt_CharButton"],   function() MangAdmin:InstantGroupToggle("char") end)
  self:PrepareScript(ma_mm_npcbutton,     Locale["tt_NpcButton"],    function() MangAdmin:InstantGroupToggle("npc") end)
  self:PrepareScript(ma_mm_gobutton,      Locale["tt_GOButton"],     function() MangAdmin:InstantGroupToggle("go") end)
  self:PrepareScript(ma_mm_telebutton,    Locale["tt_TeleButton"],   function() MangAdmin:InstantGroupToggle("tele") end)
  self:PrepareScript(ma_mm_ticketbutton,  Locale["tt_TicketButton"], function() ShowTicketTab() end)
  self:PrepareScript(ma_mm_serverbutton,  Locale["tt_ServerButton"], function() MangAdmin:InstantGroupToggle("server") end)
  self:PrepareScript(ma_mm_logbutton,     Locale["tt_LogButton"],    function() MangAdmin:InstantGroupToggle("log") end)
  self:PrepareScript(ma_mm_whobutton,     nil,                       function() MangAdmin:InstantGroupToggle("who") end)
  self:PrepareScript(ma_mm_searchbutton,  Locale["tt_SearchButton"], function() MangAdmin:InstantGroupToggle("search") end)
  self:PrepareScript(ma_mm_botsbutton,      Locale["tt_BotsButton"],     function() MangAdmin:InstantGroupToggle("bots") end)
  self:PrepareScript(ma_mm_settingsbutton,  Locale["tt_SettingsButton"], function() MangAdmin:InstantGroupToggle("settings") end)
  self:PrepareScript(ma_mm_recorderbutton, "Toggle the Location Recorder popup", function()
    if ma_recorderframe then
      if ma_recorderframe:IsVisible() then
        FrameLib:HandleGroup("recorder", function(frame) frame:Hide() end)
      else
        FrameLib:HandleGroup("recorder", function(frame) frame:Show() end)
        ma_recorder_closeexportbtn:Hide()
        ma_recorder_exportbg:Hide()
        ma_recorder_exportscroll:Hide()
        if LocationRecorderService and LocationRecorderService.RefreshList then
          LocationRecorderService:RefreshList()
        end
      end
    end
  end)
  -- Popup / search buttons
  self:PrepareScript(ma_languagebutton,    Locale["tt_LanguageButton"], function() MangAdmin:ChangeLanguage(UIDropDownMenu_GetSelectedValue(ma_languagedropdown)) end)
  self:PrepareScript(ma_itembutton,        Locale["tt_ItemButton"],       function() MangAdmin:SetSearchType("item") end)
  self:PrepareScript(ma_itemsetbutton,     Locale["tt_ItemSetButton"],    function() MangAdmin:SetSearchType("itemset") end)
  self:PrepareScript(ma_spellbutton,       Locale["tt_SpellButton"],      function() MangAdmin:SetSearchType("spell") end)
  self:PrepareScript(ma_skillbutton,       Locale["tt_SkillButton"],      function() MangAdmin:SetSearchType("skill") end)
  self:PrepareScript(ma_questbutton,       Locale["tt_QuestButton"],      function() MangAdmin:SetSearchType("quest") end)
  self:PrepareScript(ma_creaturebutton,    Locale["tt_CreatureButton"],   function() MangAdmin:SetSearchType("creature") end)
  self:PrepareScript(ma_objectbutton,      Locale["tt_ObjectButton"],     function() MangAdmin:SetSearchType("object") end)
  self:PrepareScript(ma_telesearchbutton,  Locale["ma_TeleSearchButton"], function() MangAdmin:SetSearchType("tele") end)
  self:PrepareScript(ma_eventbutton,       Locale["tt_EventButton"],      function() MangAdmin:SetSearchType("event") end)
  self:PrepareScript(ma_srch_activeevtbtn, Locale["tt_ActiveEventsButton"], function()
    if SearchService._activeType ~= "event" then
      MangAdmin:SetSearchType("event")
    end
    if ServerService then ServerService:RequestActiveEvents() end
  end)
  self:PrepareScript(ma_srch_searchbtn,    nil, function() MangAdmin:SearchStart("item", ma_srch_editbox:GetText()) end)
  self:PrepareScript(ma_srch_resetbtn,     nil, function() MangAdmin:SearchReset() end)
  self:PrepareScript(ma_closebutton,       nil, function() MangAdmin:CloseButton("bg") end)
  self:PrepareScript(ma_popupclosebutton,  nil, function() MangAdmin:CloseButton("popup") end)
  self:PrepareScript(ma_popup2closebutton, nil, function() MangAdmin:CloseButton("popup2") end)
  self:PrepareScript(ma_inforefreshbutton, nil, function() MangAdmin:ChatMsg(".server info") end)
  
  self:PrepareScript(ma_frmtrslider, Locale["tt_FrmTrSlider"], {{"OnMouseUp", function() MangAdmin:ChangeTransparency("frames") end}, {"OnValueChanged", function() ma_frmtrsliderText:SetText(string.format("%.2f", ma_frmtrslider:GetValue())) end}})
  self:PrepareScript(ma_btntrslider, Locale["tt_BtnTrSlider"], {{"OnMouseUp", function() MangAdmin:ChangeTransparency("buttons") end}, {"OnValueChanged", function() ma_btntrsliderText:SetText(string.format("%.2f", ma_btntrslider:GetValue())) end}})
  self:PrepareScript(ma_mm_revivebutton, nil, function() SendChatMessage(".revive", "GUILD", nil, nil) end)

  -- Log filter buttons
  local logFilterKeys = { "gob", "npc", "tele", "ticket", "server", "search", "system", "other" }
  for _, key in ipairs(logFilterKeys) do
    local btn = getglobal("ma_log_filter_" .. key .. "_btn")
    if btn then
      btn:SetScript("OnClick", function()
        LogService:ToggleFilter(key)
        local tex = getglobal("ma_log_filter_" .. key .. "_btn_texture")
        if tex then
          if LogService:IsFiltered(key) then
            tex:SetTexture(0.15, 0.15, 0.15, 0.4)
          else
            local c = TAConfig:GetStyleColors()
            local t = TAConfig:GetTransparency("buttons")
            tex:SetTexture(c.btn.r, c.btn.g, c.btn.b, t)
          end
        end
      end)
    end
  end
  if ma_log_show_all_btn then
    ma_log_show_all_btn:SetScript("OnClick", function()
      LogService:ShowAll()
      local c = TAConfig:GetStyleColors()
      local t = TAConfig:GetTransparency("buttons")
      for _, k in ipairs(logFilterKeys) do
        local tex = getglobal("ma_log_filter_" .. k .. "_btn_texture")
        if tex then tex:SetTexture(c.btn.r, c.btn.g, c.btn.b, t) end
      end
    end)
  end
  if ma_log_clear_btn then
    ma_log_clear_btn:SetScript("OnClick", function() LogService:Clear() end)
  end
end

-------------------------------------------------------------------------------------------------------------
-- DropDown initialization
-------------------------------------------------------------------------------------------------------------
local function BuildDropDown(dropdown, buttons, defaultValue, width)
  local function initializer()
    local info = UIDropDownMenu_CreateInfo()
    for _, v in ipairs(buttons) do
      info.text = v[1]; info.value = v[2]; info.checked = nil
      info.func = function(self) UIDropDownMenu_SetSelectedValue(dropdown, self.value) end
      info.icon = nil; info.keepShownOnClick = nil
      UIDropDownMenu_AddButton(info, 1)
    end
    UIDropDownMenu_SetSelectedValue(dropdown, defaultValue)
  end
  UIDropDownMenu_Initialize(dropdown, initializer)
  UIDropDownMenu_SetWidth(dropdown, width or 100)
  UIDropDownMenu_SetButtonWidth(dropdown, 20)
end

function MangAdmin:InitDropDowns()
  BuildDropDown(ma_reloadtabledropdown, {
    {"All","all"}, {"All gossips","all gossips"}, {"All item","all item"},
    {"All locales","all locales"}, {"All loot","all loot"}, {"All_npc","all npc"},
    {"All_quest","all quest"}, {"All scripts","all scripts"}, {"All spell","all spell"},
    {"areatrigger_tavern","areatrigger_tavern"}, {"areatrigger_teleport","areatrigger_teleport"},
    {"autobroadcast","autobroadcast"}, {"command","command"}, {"conditions","conditions"},
    {"config","config"}, {"creature_linked_respawn","creature_linked_respawn"},
    {"creature_onkill_reputation","creature_onkill_reputation"}, {"creature_template","creature_template"},
    {"creature_text","creature_text"}, {"disables","disables"},
    {"game_graveyard_zone","game_graveyard_zone"}, {"game_tele","game_tele"},
    {"gm_tickets","gm_tickets"}, {"item_set_names","item_set_names"},
    {"lfg_dungeon_encounters","lfg_dungeon_encounters"}, {"lfg_dungeon_rewards","lfg_dungeon_rewards"},
    {"reserved_name","reserved_name"}, {"skill_discovery_template","skill_discovery_template"},
    {"skill_extra_item_template","skill_extra_item_template"},
    {"skill_fishing_base_level","skill_fishing_base_level"}, {"trinity_string","trinity_string"},
  }, "all")

  BuildDropDown(ma_weatherdropdown, {
    {Locale["ma_WeatherFine"],"0 0"}, {Locale["ma_WeatherFog"],"0 1"},
    {Locale["ma_WeatherRain"],"1 1"}, {Locale["ma_WeatherSnow"],"2 1"},
    {Locale["ma_WeatherSand"],"3 1"},
  }, "0 0")

  BuildDropDown(ma_npcemotedropdown, {
    {"None","0"},
    {"Applaud","21"},{"At Ease","313"},{"Beg","20"},{"Bow","2"},
    {"Cheer","4"},{"Chicken","19"},{"Cry","18"},
    {"Dance","10"},{"Eat","7"},{"Exclamation","5"},
    {"Flex","23"},{"Golf Clap","253"},
    {"Kiss","17"},{"Kneel","16"},{"Laugh","11"},
    {"No","274"},{"Point","25"},{"Question","6"},
    {"Roar","15"},{"Rude","14"},{"Salute","66"},
    {"Shout","22"},{"Shy","24"},{"Sleep","12"},
    {"Stand","26"},{"Talk","1"},{"Train","275"},
    {"Use Stand","69"},{"Wave","3"},{"Work","28"},{"Yes","273"},
  }, "0")

  BuildDropDown(ma_npcemotedropdown_a, {
    {"None","0"},
    {"Attack 1H","36"},{"Attack 2H","37"},{"Attack 2H (Alt)","38"},
    {"Attack Throw","61"},{"Attack Unarmed","35"},{"Battleroar","53"},
    {"Cheer Armed","71"},{"Chop Armed","234"},
    {"Dance Armed","94"},{"Eat Armed","92"},
    {"Kick","60"},{"Laugh Armed","153"},{"Mine Armed","233"},
    {"Parry Shield","43"},{"Parry Unarmed","39"},
    {"Ready 1H","45"},{"Ready 1H (Alt)","333"},{"Ready Bow","48"},
    {"Ready Rifle","213"},{"Ready Unarmed","27"},{"Ready Unarmed (Alt)","44"},
    {"Salute Armed","113"},{"Special Attack 1H","54"},
    {"Spell Cast","51"},{"Spell Kneel","353"},
    {"Stun","64"},{"Stun Armed","93"},
    {"Use Armed","133"},{"Work Armed","173"},
    {"Wound","33"},{"Wound Critical","34"},
  }, "0")

  BuildDropDown(ma_languagedropdown, {
    {"English","enUS"},
  }, Locale:GetLocale())

  BuildDropDown(ma_bots_roledropdown, {
    {"Healer","1"},{"DPS","2"},{"Tank","3"},
  }, "2")
end

-------------------------------------------------------------------------------------------------------------
-- Slider / ScrollFrame / Log initialization
-------------------------------------------------------------------------------------------------------------
function MangAdmin:InitSliders()
  ma_frmtrslider:SetOrientation("HORIZONTAL")
  ma_frmtrslider:SetMinMaxValues(0.1, 1.0)
  ma_frmtrslider:SetValueStep(0.05)
  ma_frmtrslider:SetValue(MangAdmin.db.account.style.transparency.frames)
  ma_frmtrsliderText:SetText(string.format("%.2f", MangAdmin.db.account.style.transparency.frames))
  ma_btntrslider:SetOrientation("HORIZONTAL")
  ma_btntrslider:SetMinMaxValues(0.1, 1.0)
  ma_btntrslider:SetValueStep(0.05)
  ma_btntrslider:SetValue(MangAdmin.db.account.style.transparency.buttons)
  ma_btntrsliderText:SetText(string.format("%.2f", MangAdmin.db.account.style.transparency.buttons))
end

function MangAdmin:InitScrollFrames()
  ma_srch_scrollbar:SetScript("OnVerticalScroll", function(self, offset) FauxScrollFrame_OnVerticalScroll(self, offset, 40, SearchService.PopupScrollUpdate) end)
  ma_srch_scrollbar:SetScript("OnShow", function() SearchService.PopupScrollUpdate() end)
  
  ma_ZoneScrollBar:SetScript("OnVerticalScroll", function(self, offset) FauxScrollFrame_OnVerticalScroll(self, offset, 16, TeleScrollUpdate) end)
  ma_ZoneScrollBar:SetScript("OnShow", function() TeleScrollUpdate() end)
  ma_SubzoneScrollBar:SetScript("OnVerticalScroll", function(self, offset) FauxScrollFrame_OnVerticalScroll(self, offset, 16, SubzoneScrollUpdate) end)
  ma_SubzoneScrollBar:SetScript("OnShow", function() SubzoneScrollUpdate() end)
  ma_whoscrollframe:SetScript("OnVerticalScroll", function(self, offset) FauxScrollFrame_OnVerticalScroll(self, offset - 1, 16, WhoUpdate) end)
  ma_whoscrollframe:SetScript("OnShow", function() WhoUpdate() end)
  if ma_whosearchbox then
    ma_whosearchbox:SetScript("OnTextChanged", function()
      if ma_whoscrollframe then
        FauxScrollFrame_SetOffset(ma_whoscrollframe, 0)
      end
      WhoUpdate()
    end)
    ma_whosearchbox:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    ma_whosearchbox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
  end
  ma_mailscrollframe:SetScrollChild(ma_maileditbox)
  ma_maileditbox:SetScript("OnTextChanged", function() MangAdmin:UpdateMailBytesLeft() end)
  ma_maileditbox:SetScript("OnCursorChanged", function() ScrollingEdit_OnCursorChanged(self, x, y, w, h) end)
  ma_logframe:SetMaxLines(500)
  ma_logframe:SetScript("OnMouseWheel", function(self, delta)
    if delta > 0 then
      self:ScrollUp()
      self:ScrollUp()
      self:ScrollUp()
    else
      self:ScrollDown()
      self:ScrollDown()
      self:ScrollDown()
    end
  end)
end

-------------------------------------------------------------------------------------------------------------
-- Close button handler
-------------------------------------------------------------------------------------------------------------
function MangAdmin:CloseButton(name)
  if name == "bg" then
    MangAdmin:SearchReset()
    FrameLib:HandleGroup("bg", function(frame) frame:Hide() end)
  elseif name == "popup" then
    FrameLib:HandleGroup("popup", function(frame) frame:Hide() end)
  elseif name == "popup2" then
    FrameLib:HandleGroup("popup2", function(frame) frame:Hide() end)
  end
end
