-------------------------------------------------------------------------------------------------------------
--
-- TrinityAdmin Version 3.x
-- TrinityAdmin is a derivative of MangAdmin.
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
-- Official Forums: http://groups.google.com/group/trinityadmin
-- GoogleCode Website: http://code.google.com/p/trinityadmin/
-- Subversion Repository: http://trinityadmin.googlecode.com/svn/
-- Dev Blog: http://trinityadmin.blogspot.com/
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
ROOT_PATH     = "Interface\\AddOns\\GMAdmin\\"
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
      name = "tooltips",
      desc = "Toogle the toolbar/minimenu",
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
  MangAdmin:SetIcon(ROOT_PATH.."Textures\\icon.tga")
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
  ma_gobmovedistforwardback:SetText("1")
  ma_gobmovedistleftright:SetText("1")
  ma_gobmovedistupdown:SetText("1")
  MangAdmin.db.account.buffer.who = {}
  self.db.account.style.color.buffer = {}
  MangLinkifier_SetItemRef_Original = SetItemRef
  SetItemRef = MangLinkifier_SetItemRef
  self.db.char.msgDeltaTime = time()
  if not self.db.account.style.showminimenu then
    FrameLib:HandleGroup("minimenu", function(frame) frame:Hide() end)
  end
end

function MangAdmin:OnEnable()
  self:SetDebugging(true)
  ma_toptext:SetText(Locale["char"].." "..Locale["guid"]..tonumber(UnitGUID("player"), 16))
  ma_top2text:SetText(Locale["realm"])
  self:SearchReset()
  self:ChatMsg(".server info")
  self:ChatMsg(".account")
  self:ChatMsg(".account onlinelist")
  self:RegisterEvent("PLAYER_TARGET_CHANGED")
  self:RegisterEvent("UNIT_MODEL_CHANGED")
  self:RegisterEvent("PLAYER_DEAD")
  self:RegisterEvent("PLAYER_ALIVE")
  self:PLAYER_TARGET_CHANGED()
end

function MangAdmin:OnDisable()
  self:SearchReset()
end

-------------------------------------------------------------------------------------------------------------
-- Events
-------------------------------------------------------------------------------------------------------------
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
    MangAdmin:SetIcon(ROOT_PATH.."Textures\\icon.tga")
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
    MangAdmin:SetIcon(ROOT_PATH.."Textures\\icon2.tga")
  end
  Tablet:SetHint(Locale["ma_IconHint"])
end

-------------------------------------------------------------------------------------------------------------
-- Tab / content group navigation
-------------------------------------------------------------------------------------------------------------
function MangAdmin:ToggleTabButton(group)
  FrameLib:HandleGroup("tabbuttons",
  function(button)
    if button:GetName() == "ma_tabbutton_"..group then
      getglobal(button:GetName().."_texture"):SetGradientAlpha("vertical", 102, 102, 102, 1, 102, 102, 102, 0.7)
    else
      getglobal(button:GetName().."_texture"):SetGradientAlpha("vertical", 102, 102, 102, 0, 102, 102, 102, 0.7)
    end
  end)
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
  FrameLib:HandleGroup("bg", function(frame) frame:Show() end)
  MangAdmin:ToggleTabButton(group)
  MangAdmin:ToggleContentGroup(group)
end

function MangAdmin:HideAllGroups()
  local groups = {"main", "char", "npc", "go", "tele", "ticket", "server", "misc", "log", "who", "search", "bots"}
  for _, g in ipairs(groups) do
    FrameLib:HandleGroup(g, function(frame) frame:Hide() end)
  end
end

-------------------------------------------------------------------------------------------------------------
-- Popup toggle (search / favorites / mail)
-------------------------------------------------------------------------------------------------------------
function MangAdmin:TogglePopup(value, param)
  if value == "search" then
    FrameLib:HandleGroup("popup", function(frame) frame:Show() end)
    getglobal("ma_ptabbutton_1_texture"):SetGradientAlpha("vertical", 102, 102, 102, 1, 102, 102, 102, 0.7)
    getglobal("ma_ptabbutton_2_texture"):SetGradientAlpha("vertical", 102, 102, 102, 0, 102, 102, 102, 0.7)
    ma_mailscrollframe:Hide()
    ma_maileditbox:Hide()
    ma_var1editbox:Hide()
    ma_var2editbox:Hide()
    ma_var1text:Hide()
    ma_var2text:Hide()
    ma_searchbutton:SetScript("OnClick", function() self:SearchStart(param.type, ma_searcheditbox:GetText()) end)
    ma_searchbutton:SetText(Locale["ma_SearchButton"])
    ma_resetsearchbutton:SetScript("OnClick", function() MangAdmin:SearchReset() end)
    ma_resetsearchbutton:SetText(Locale["ma_ResetButton"])
    ma_resetsearchbutton:Enable()
    ma_ptabbutton_1:SetScript("OnClick", function() MangAdmin:TogglePopup("search", {type = param.type}) end)
    ma_ptabbutton_2:SetScript("OnClick", function() MangAdmin:TogglePopup("favorites", {type = param.type}) end)
    ma_ptabbutton_2:Show()
    ma_selectallbutton:SetScript("OnClick", function() self:Favorites("select", param.type) end)
    ma_deselectallbutton:SetScript("OnClick", function() self:Favorites("deselect", param.type) end)
    ma_modfavsbutton:SetScript("OnClick", function() self:Favorites("add", param.type) end)
    ma_modfavsbutton:SetText(Locale["ma_FavAdd"])
    ma_modfavsbutton:Enable()
    self:SearchReset()
    self.db.char.requests.toggle = true
    if param.type == "item" then
      ma_ptabbutton_1:SetText(Locale["ma_ItemButton"])
      ma_var1editbox:Show()
      ma_var1text:Show()
      ma_var1text:SetText(Locale["ma_ItemVar1Button"])
    elseif param.type == "itemset" then
      ma_ptabbutton_1:SetText(Locale["ma_ItemSetButton"])
    elseif param.type == "spell" then
      ma_ptabbutton_1:SetText(Locale["ma_SpellButton"])
    elseif param.type == "skill" then
      ma_ptabbutton_1:SetText(Locale["ma_SkillButton"])
      ma_var1editbox:Show()
      ma_var2editbox:Show()
      ma_var1text:Show()
      ma_var2text:Show()
      ma_var1text:SetText(Locale["ma_SkillVar1Button"])
      ma_var2text:SetText(Locale["ma_SkillVar2Button"])
    elseif param.type == "quest" then
      ma_ptabbutton_1:SetText(Locale["ma_QuestButton"])
    elseif param.type == "creature" then
      ma_ptabbutton_1:SetText(Locale["ma_CreatureButton"])
    elseif param.type == "object" then
      ma_ptabbutton_1:SetText(Locale["ma_ObjectButton"])
      ma_var1editbox:Show()
      ma_var2editbox:Show()
      ma_var1text:Show()
      ma_var2text:Show()
      ma_var1text:SetText(Locale["ma_ObjectVar1Button"])
      ma_var2text:SetText(Locale["ma_ObjectVar2Button"])
    elseif param.type == "tele" then
      ma_ptabbutton_1:SetText(Locale["ma_TeleSearchButton"])
    end
  elseif value == "favorites" then
    self:SearchReset()
    getglobal("ma_ptabbutton_2_texture"):SetGradientAlpha("vertical", 102, 102, 102, 1, 102, 102, 102, 0.7)
    getglobal("ma_ptabbutton_1_texture"):SetGradientAlpha("vertical", 102, 102, 102, 0, 102, 102, 102, 0.7)
    ma_modfavsbutton:SetScript("OnClick", function() self:Favorites("remove", param.type) end)
    ma_modfavsbutton:SetText(Locale["ma_FavRemove"])
    ma_modfavsbutton:Enable()
    self:Favorites("show", param.type)
  elseif value == "mail" then
    getglobal("ma_ptabbutton_1_texture"):SetGradientAlpha("vertical", 102, 102, 102, 1, 102, 102, 102, 0.7)
    getglobal("ma_ptabbutton_2_texture"):SetGradientAlpha("vertical", 102, 102, 102, 0, 102, 102, 102, 0.7)
    FrameLib:HandleGroup("popup", function(frame) frame:Show() end)
    for n = 1, 7 do
      getglobal("ma_PopupScrollBarEntry"..n):Hide()
    end
    ma_lookupresulttext:SetText(Locale["ma_MailBytesLeft"].."246")
    ma_lookupresulttext:Show()
    ma_resetsearchbutton:Hide()
    ma_PopupScrollBar:Hide()
    ma_searcheditbox:SetScript("OnTextChanged", function() MangAdmin:UpdateMailBytesLeft() end)
    ma_var1editbox:SetScript("OnTextChanged", function() MangAdmin:UpdateMailBytesLeft() end)
    ma_modfavsbutton:Hide()
    ma_selectallbutton:Hide()
    ma_deselectallbutton:Hide()
    if param.recipient then
      ma_searcheditbox:SetText(param.recipient)
    else
      ma_searcheditbox:SetText(Locale["ma_MailRecipient"])
    end
    if param.body then
      ma_maileditbox:SetText(param.body)
    else
      ma_maileditbox:SetText(Locale["ma_MailRecipient"])
    end
    ma_ptabbutton_1:SetText(Locale["ma_Mail"])
    ma_ptabbutton_2:Hide()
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
-- The ChatBridge router handles all known server message patterns via
-- registered handlers in Services/. Only ticket body continuation and
-- the final pass-through remain here.
-------------------------------------------------------------------------------------------------------------
function MangAdmin:AddMessage(frame, text, r, g, b, id)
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

  local catchedSth = false
  local output = MangAdmin.db.account.style.showchat
  local isPrimaryChatFrame = (frame == DEFAULT_CHAT_FRAME)
    or (frame and frame.GetName and frame:GetName() == "ChatFrame1")

  local parseAsServerMessage = isPrimaryChatFrame and ((id == 1) or false)
  if isPrimaryChatFrame and not parseAsServerMessage then
    if string.find(text, "[Ee]mucoach rev") or
       string.find(text, "[Aa]ctive connections:") or
       string.find(text, "[Ss]erver uptime:") or
       string.find(text, "[Uu]pdate time diff:") or
       string.find(text, "[Dd]ev [Ii]nfo") or
       string.find(text, "[Cc]haracters [Oo]nline") or
       string.find(text, "[Mm]ap:%s*.-[Aa]rea:%s*.-[Zz]one:%s*.-[Pp]hase:%s*%d+") or
       string.find(text, "=====") then
      parseAsServerMessage = true
    end
  end
  if isPrimaryChatFrame and not parseAsServerMessage then
    if self.db.char.requests.toggle then
      parseAsServerMessage = true
    end
  end
  if isPrimaryChatFrame and not parseAsServerMessage then
    for _ in string.gmatch(text, Strings["ma_GmatchWho"]) do parseAsServerMessage = true; break end
    if not parseAsServerMessage then
      for _ in string.gmatch(text, Strings["ma_GmatchAccountInfo"]) do parseAsServerMessage = true; break end
    end
    if not parseAsServerMessage then
      for _ in string.gmatch(text, Strings["ma_GmatchAccountInfo2"]) do parseAsServerMessage = true; break end
    end
    if not parseAsServerMessage then
      for _ in string.gmatch(text, Strings["ma_GmatchOnlinePlayers"]) do parseAsServerMessage = true; break end
    end
    if not parseAsServerMessage then
      for _ in string.gmatch(text, Strings["ma_GmatchRevision"]) do parseAsServerMessage = true; break end
    end
  end

  if parseAsServerMessage then
    if self.db.char.requests.toggle and not ma_popupframe:IsVisible() then
      self.db.char.requests.toggle = false
    end

    -- Ticket body continuation (multi-line stateful, not easily migrated to single-pattern ChatBridge)
    if MangAdmin.db.account.buffer.ticketread == true then
      for msg in string.gmatch(text, "(.*)]|r") do
        local object = MangAdmin.db.account.buffer.ticketsfull[1]
        local t_msg = object["tMsg"]
        t_msg = t_msg.." ".."|cffffffff"..msg
        table.remove(MangAdmin.db.account.buffer.ticketsfull, 1)
        table.insert(MangAdmin.db.account.buffer.ticketsfull, {tMsg = t_msg})
        MangAdmin.db.account.buffer.ticketread = false
        ma_ticketdetail:SetText("|cffffffff"..t_msg)
        catchedSth = true
        output = MangAdmin.db.account.style.showchat
      end
      for msg in string.gmatch(text, "(.*)") do
        local object = MangAdmin.db.account.buffer.ticketsfull[1]
        local t_msg = object["tMsg"]
        t_msg = t_msg.." ".."|cffffffff"..msg
        table.remove(MangAdmin.db.account.buffer.ticketsfull, 1)
        table.insert(MangAdmin.db.account.buffer.ticketsfull, {tMsg = t_msg})
        catchedSth = true
        output = MangAdmin.db.account.style.showchat
      end
    end

    if catchedSth then
      if output == false then
        -- suppress
      elseif output == true then
        text = MangLinkifier_Decompose(text)
        self.hooks[frame].AddMessage(frame, text, r, g, b, id)
      end
    else
      text = MangLinkifier_Decompose(text)
      self.hooks[frame].AddMessage(frame, text, r, g, b, id)
    end
  else
    text = MangLinkifier_Decompose(text)
    self.hooks[frame].AddMessage(frame, text, r, g, b, id)
  end
end

-------------------------------------------------------------------------------------------------------------
-- PrepareScript - wires button actions and tooltips
-------------------------------------------------------------------------------------------------------------
function MangAdmin:PrepareScript(object, text, script)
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
  self:PrepareScript(ma_tabbutton_misc,   Locale["tt_MiscButton"],   function() MangAdmin:InstantGroupToggle("misc") end)
  self:PrepareScript(ma_tabbutton_server, Locale["tt_ServerButton"], function() MangAdmin:InstantGroupToggle("server") end)
  self:PrepareScript(ma_tabbutton_log,    Locale["tt_LogButton"],    function() MangAdmin:InstantGroupToggle("log") end)
  self:PrepareScript(ma_tabbutton_who,    nil,                       function() MangAdmin:InstantGroupToggle("who") end)
  self:PrepareScript(ma_tabbutton_search, Locale["tt_SearchButton"], function() MangAdmin:InstantGroupToggle("search") end)
  self:PrepareScript(ma_tabbutton_bots,   Locale["tt_BotsButton"],   function() MangAdmin:InstantGroupToggle("bots") end)
  -- Mini-menu buttons
  self:PrepareScript(ma_mm_logoframe,     nil,                       function() MangAdmin:OnClick() end)
  self:PrepareScript(ma_mm_mainbutton,    Locale["tt_MainButton"],   function() MangAdmin:InstantGroupToggle("main") end)
  self:PrepareScript(ma_mm_charbutton,    Locale["tt_CharButton"],   function() MangAdmin:InstantGroupToggle("char") end)
  self:PrepareScript(ma_mm_npcbutton,     Locale["tt_NpcButton"],    function() MangAdmin:InstantGroupToggle("npc") end)
  self:PrepareScript(ma_mm_gobutton,      Locale["tt_GOButton"],     function() MangAdmin:InstantGroupToggle("go") end)
  self:PrepareScript(ma_mm_telebutton,    Locale["tt_TeleButton"],   function() MangAdmin:InstantGroupToggle("tele") end)
  self:PrepareScript(ma_mm_ticketbutton,  Locale["tt_TicketButton"], function() ShowTicketTab() end)
  self:PrepareScript(ma_mm_miscbutton,    Locale["tt_MiscButton"],   function() MangAdmin:InstantGroupToggle("misc") end)
  self:PrepareScript(ma_mm_serverbutton,  Locale["tt_ServerButton"], function() MangAdmin:InstantGroupToggle("server") end)
  self:PrepareScript(ma_mm_logbutton,     Locale["tt_LogButton"],    function() MangAdmin:InstantGroupToggle("log") end)
  self:PrepareScript(ma_mm_whobutton,     nil,                       function() MangAdmin:InstantGroupToggle("who") end)
  self:PrepareScript(ma_mm_searchbutton,  Locale["tt_SearchButton"], function() MangAdmin:InstantGroupToggle("search") end)
  self:PrepareScript(ma_mm_botsbutton,    Locale["tt_BotsButton"],   function() MangAdmin:InstantGroupToggle("bots") end)
  -- Popup / search buttons
  self:PrepareScript(ma_languagebutton,    Locale["tt_LanguageButton"], function() MangAdmin:ChangeLanguage(UIDropDownMenu_GetSelectedValue(ma_languagedropdown)) end)
  self:PrepareScript(ma_itembutton,        Locale["tt_ItemButton"],     function() MangAdmin:TogglePopup("search", {type = "item"}) end)
  self:PrepareScript(ma_itemsetbutton,     Locale["tt_ItemSetButton"],  function() MangAdmin:TogglePopup("search", {type = "itemset"}) end)
  self:PrepareScript(ma_spellbutton,       Locale["tt_SpellButton"],    function() MangAdmin:TogglePopup("search", {type = "spell"}) end)
  self:PrepareScript(ma_skillbutton,       Locale["tt_SkillButton"],    function() MangAdmin:TogglePopup("search", {type = "skill"}) end)
  self:PrepareScript(ma_questbutton,       Locale["tt_QuestButton"],    function() MangAdmin:TogglePopup("search", {type = "quest"}) end)
  self:PrepareScript(ma_creaturebutton,    Locale["tt_CreatureButton"], function() MangAdmin:TogglePopup("search", {type = "creature"}) end)
  self:PrepareScript(ma_objectbutton,      Locale["tt_ObjectButton"],   function() MangAdmin:TogglePopup("search", {type = "object"}) end)
  self:PrepareScript(ma_telesearchbutton,  Locale["ma_TeleSearchButton"], function() MangAdmin:TogglePopup("search", {type = "tele"}) end)
  self:PrepareScript(ma_sendmailbutton,    Locale["ma_Mail"],           function() MangAdmin:TogglePopup("mail", {}) end)
  self:PrepareScript(ma_searchbutton,      nil, function() MangAdmin:SearchStart("item", ma_searcheditbox:GetText()) end)
  self:PrepareScript(ma_resetsearchbutton, nil, function() MangAdmin:SearchReset() end)
  self:PrepareScript(ma_closebutton,       nil, function() MangAdmin:CloseButton("bg") end)
  self:PrepareScript(ma_popupclosebutton,  nil, function() MangAdmin:CloseButton("popup") end)
  self:PrepareScript(ma_popup2closebutton, nil, function() MangAdmin:CloseButton("popup2") end)
  self:PrepareScript(ma_inforefreshbutton, nil, function() MangAdmin:ChatMsg(".server info") end)
  self:PrepareScript(ma_frmtrslider, Locale["tt_FrmTrSlider"], {{"OnMouseUp", function() MangAdmin:ChangeTransparency("frames") end}, {"OnValueChanged", function() ma_frmtrsliderText:SetText(string.format("%.2f", ma_frmtrslider:GetValue())) end}})
  self:PrepareScript(ma_btntrslider, Locale["tt_BtnTrSlider"], {{"OnMouseUp", function() MangAdmin:ChangeTransparency("buttons") end}, {"OnValueChanged", function() ma_btntrsliderText:SetText(string.format("%.2f", ma_btntrslider:GetValue())) end}})
  self:PrepareScript(ma_mm_revivebutton, nil, function() SendChatMessage(".revive", "GUILD", nil, nil) end)
end

-------------------------------------------------------------------------------------------------------------
-- DropDown initialization
-------------------------------------------------------------------------------------------------------------
function MangAdmin:InitDropDowns()
  local function ReloadTableDropDownInitialize()
    local level = 1
    local info = UIDropDownMenu_CreateInfo()
    local buttons = {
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
    }
    for k, v in pairs(buttons) do
      info.text = v[1]; info.value = v[2]; info.checked = nil
      info.func = function(self) UIDropDownMenu_SetSelectedValue(ma_reloadtabledropdown, self.value) end
      info.icon = nil; info.keepShownOnClick = nil
      UIDropDownMenu_AddButton(info, level)
    end
    UIDropDownMenu_SetSelectedValue(ma_reloadtabledropdown, "all")
  end
  UIDropDownMenu_Initialize(ma_reloadtabledropdown, ReloadTableDropDownInitialize)
  UIDropDownMenu_SetWidth(ma_reloadtabledropdown, 100)
  UIDropDownMenu_SetButtonWidth(ma_reloadtabledropdown, 20)

  local function WeatherDropDownInitialize()
    local level = 1
    local info = UIDropDownMenu_CreateInfo()
    local buttons = {
      {Locale["ma_WeatherFine"],"0 0"}, {Locale["ma_WeatherFog"],"0 1"},
      {Locale["ma_WeatherRain"],"1 1"}, {Locale["ma_WeatherSnow"],"2 1"},
      {Locale["ma_WeatherSand"],"3 1"}
    }
    for k, v in pairs(buttons) do
      info.text = v[1]; info.value = v[2]
      info.func = function(self) UIDropDownMenu_SetSelectedValue(ma_weatherdropdown, self.value) end
      info.checked = nil; info.icon = nil; info.keepShownOnClick = nil
      UIDropDownMenu_AddButton(info, level)
    end
    UIDropDownMenu_SetSelectedValue(ma_weatherdropdown, "0 0")
  end
  UIDropDownMenu_Initialize(ma_weatherdropdown, WeatherDropDownInitialize)
  UIDropDownMenu_SetWidth(ma_weatherdropdown, 100)
  UIDropDownMenu_SetButtonWidth(ma_weatherdropdown, 20)

  local function NpcEmoteDropDownInitialize()
    local level = 1
    local info = UIDropDownMenu_CreateInfo()
    local buttons = {
      {"None","0"},{"Talk","1"},{"Bow","2"},{"Wave","3"},{"Cheer","4"},
      {"Exclamation","5"},{"Question","6"},{"Eat","7"},{"Dance","10"},{"Laugh","11"},
      {"Sleep","12"},{"Rude","14"},{"Roar","15"},{"Kneel","16"},{"Kiss","17"},
      {"Cry","18"},{"Chicken","19"},{"Beg","20"},{"Applaud","21"},{"Shout","22"},
      {"Flex","23"},{"Shy","24"},{"Point","25"},{"Stand","26"},{"ReadyUnarmed","27"},
      {"Work","28"},{"Point","29"},{"None","30"},{"Wound","33"},{"WoundCritical","34"},
      {"AttackUnarmed","35"},{"Attack1H","36"},{"Attack2H","37"},
    }
    for k, v in pairs(buttons) do
      info.text = v[1]; info.value = v[2]
      info.func = function(self) UIDropDownMenu_SetSelectedValue(ma_npcemotedropdown, self.value) end
      info.checked = nil; info.icon = nil; info.keepShownOnClick = nil
      UIDropDownMenu_AddButton(info, level)
    end
    UIDropDownMenu_SetSelectedValue(ma_npcemotedropdown, Locale:GetLocale())
  end
  UIDropDownMenu_Initialize(ma_npcemotedropdown, NpcEmoteDropDownInitialize)
  UIDropDownMenu_SetWidth(ma_npcemotedropdown, 100)
  UIDropDownMenu_SetButtonWidth(ma_npcemotedropdown, 20)

  local function NpcEmoteDropDownInitialize_A()
    local level = 1
    local info = UIDropDownMenu_CreateInfo()
    local buttons = {
      {"None","0"},{"Attack2H","38"},{"ParryUnarmed","39"},{"ParryShield","43"},
      {"ReadyUnarmed","44"},{"Ready1H","45"},{"ReadyBow","48"},{"SpellCast","51"},
      {"Battleroar","53"},{"SpecialAttack1H","54"},{"Kick","60"},{"AttackThrow","61"},
      {"Stun","64"},{"Salute","66"},{"UseStand","69"},{"CheerArmed","71"},
      {"EatArmed","92"},{"StunArmed","93"},{"Dance","94"},{"SaluteArmed","113"},
      {"UseArmed","133"},{"LaughArmed","153"},{"WorkArmed","173"},{"ReadyRifle","213"},
      {"MineArmed","233"},{"ChopArmed","234"},{"GolfClap","253"},{"Yes","273"},
      {"No","274"},{"Train","275"},{"Ready1H","333"},{"AtEase","313"},{"SpellKneel","353"}
    }
    for k, v in pairs(buttons) do
      info.text = v[1]; info.value = v[2]
      info.func = function(self) UIDropDownMenu_SetSelectedValue(ma_npcemotedropdown_a, self.value) end
      info.checked = nil; info.icon = nil; info.keepShownOnClick = nil
      UIDropDownMenu_AddButton(info, level)
    end
    UIDropDownMenu_SetSelectedValue(ma_npcemotedropdown_a, Locale:GetLocale())
  end
  UIDropDownMenu_Initialize(ma_npcemotedropdown_a, NpcEmoteDropDownInitialize_A)
  UIDropDownMenu_SetWidth(ma_npcemotedropdown_a, 100)
  UIDropDownMenu_SetButtonWidth(ma_npcemotedropdown_a, 20)

  local function LangDropDownInitialize()
    local level = 1
    local info = UIDropDownMenu_CreateInfo()
    local buttons = {{"English","enUS"}}
    for k, v in pairs(buttons) do
      info.text = v[1]; info.value = v[2]
      info.func = function(self) UIDropDownMenu_SetSelectedValue(ma_languagedropdown, self.value) end
      info.checked = nil; info.icon = nil; info.keepShownOnClick = nil
      UIDropDownMenu_AddButton(info, level)
    end
    UIDropDownMenu_SetSelectedValue(ma_languagedropdown, Locale:GetLocale())
  end
  UIDropDownMenu_Initialize(ma_languagedropdown, LangDropDownInitialize)
  UIDropDownMenu_SetWidth(ma_languagedropdown, 100)
  UIDropDownMenu_SetButtonWidth(ma_languagedropdown, 20)

  local botRoleButtons = {{"Healer","1"},{"DPS","2"},{"Tank","3"}}
  local function InitBotRoleDropDown(dropdown)
    return function()
      local level = 1
      local info = UIDropDownMenu_CreateInfo()
      for k, v in pairs(botRoleButtons) do
        info.text = v[1]; info.value = v[2]
        info.func = function(self) UIDropDownMenu_SetSelectedValue(dropdown, self.value) end
        info.checked = nil; info.icon = nil; info.keepShownOnClick = nil
        UIDropDownMenu_AddButton(info, level)
      end
      UIDropDownMenu_SetSelectedValue(dropdown, "2")
    end
  end
  UIDropDownMenu_Initialize(ma_bots_roledropdown, InitBotRoleDropDown(ma_bots_roledropdown))
  UIDropDownMenu_SetWidth(ma_bots_roledropdown, 100)
  UIDropDownMenu_SetButtonWidth(ma_bots_roledropdown, 20)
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
  ma_PopupScrollBar:SetScript("OnVerticalScroll", PopupScrollUpdate(), function(self, offset) FauxScrollFrame_OnVerticalScroll(self, offset, 30, PopupScrollUpdate()) end)
  ma_PopupScrollBar:SetScript("OnShow", function() PopupScrollUpdate() end)
  ma_ZoneScrollBar:SetScript("OnVerticalScroll", TeleScrollUpdate(), function(self, offset) FauxScrollFrame_OnVerticalScroll(self, offset, 16, TeleScrollUpdate()) end)
  ma_ZoneScrollBar:SetScript("OnShow", function() TeleScrollUpdate() end)
  ma_SubzoneScrollBar:SetScript("OnVerticalScroll", SubzoneScrollUpdate(), function(self, offset) FauxScrollFrame_OnVerticalScroll(self, offset, 16, SubzoneScrollUpdate()) end)
  ma_SubzoneScrollBar:SetScript("OnShow", function() SubzoneScrollUpdate() end)
  ma_whoscrollframe:SetScript("OnVerticalScroll", WhoUpdate(), function(self, offset) FauxScrollFrame_OnVerticalScroll(self, offset-1, 16, WhoUpdate()) end)
  ma_whoscrollframe:SetScript("OnShow", function() WhoUpdate() end)
  ma_mailscrollframe:SetScrollChild(ma_maileditbox)
  ma_maileditbox:SetScript("OnTextChanged", function() MangAdmin:UpdateMailBytesLeft() end)
  ma_maileditbox:SetScript("OnCursorChanged", function() ScrollingEdit_OnCursorChanged(self, x, y, w, h) end)
  ma_logframe:SetScript("OnUpdate", function() MangAdminLogOnUpdate(self, 0, ma_logframe) end)
end

function MangAdminLogOnUpdate(elapsedTime)
  if ma_logscrollupbutton:GetButtonState() == "PUSHED" then
    ma_logframe:ScrollUp()
  end
  if ma_logscrolldownbutton:GetButtonState() == "PUSHED" then
    ma_logframe:ScrollDown()
  end
end

function MangAdmin:InlineScrollUpdate_temp()
  ma_ticketscrollframe:Hide()
  MangAdmin:ChatMsg(".ticket list")
  local ticketCount = 0
  table.foreachi(MangAdmin.db.account.buffer.tickets, function() ticketCount = ticketCount + 1 end)
  if ticketCount > 0 then
    MangAdmin:ChatMsg("TickCount"..ticketCount)
    ma_ticketscrollframe1:SetText("Loading")
    ma_ticketscrollframe:Show()
    FauxScrollFrame_Update(ma_ticketscrollframe, ticketCount, 12, 16)
  end
end

-------------------------------------------------------------------------------------------------------------
-- Close button handler
-------------------------------------------------------------------------------------------------------------
function MangAdmin:CloseButton(name)
  if name == "bg" then
    MangAdmin:SearchReset()
    FrameLib:HandleGroup("bg", function(frame) frame:Hide() end)
  elseif name == "popup" then
    MangAdmin:SearchReset()
    FrameLib:HandleGroup("popup", function(frame) frame:Hide() end)
  elseif name == "popup2" then
    FrameLib:HandleGroup("popup2", function(frame) frame:Hide() end)
  end
end
