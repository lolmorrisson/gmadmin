-------------------------------------------------------------------------------------------------------------
--
-- GMAdmin
-- Services/SearchService.lua - Search/Favorites popup logic (extracted from GMAdmin.lua)
--
-- Manages the popup scroll list for all entity types: items, itemsets, spells,
-- skills, quests, creatures, objects, teles.  Replaces the ~500-line
-- PopupScrollUpdate() monolith and the related Favorites / SearchStart /
-- SearchReset helpers.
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

SearchService = SearchService or {}

-- Search result rows were "|cFFFFFF00<id>|r: |cFFFFFFFF<name>|r" (yellow id, white name).
-- Both halves now follow configurable color slots so the user can retint them from Settings:
--   id   -> bodytext  (was yellow)
--   name -> valuetext (was white)
local function idColor()
  if TAConfig and TAConfig.GetColorCode then
    return TAConfig:GetColorCode("bodytext")
  end
  return "|cFFFFFF00"
end
local function valColor()
  if TAConfig and TAConfig.GetColorCode then
    return TAConfig:GetColorCode("valuetext")
  end
  return "|cFFFFFFFF"
end

local function resolveEventActive(entry)
  if ServerService and ServerService.IsEventActive then
    return ServerService:IsEventActive(entry["evId"])
  end
  return entry.isActive
end

local function formatEventRow(entry)
  local line = idColor()..entry["evId"].."|r: "..valColor()..entry["evName"].."|r"
  local active = resolveEventActive(entry)
  if active == true then
    line = line.." |cFF00FF00[A]|r"
  end
  return line
end

-------------------------------------------------------------------------------------------------------------
-- Entity type registry -- everything that varies per-type lives here.
-- Adding a new search type is now a one-table-entry change.
-------------------------------------------------------------------------------------------------------------

SearchService.types = {
  item = {
    bufferKey   = "items",
    requestKey  = "item",
    favKey      = "favitem",
    idField     = "itId",
    nameField   = "itName",
    lookupCmd   = ".lookup item ",
    hasIcon     = true,
    formatRow   = function(e) return idColor()..e["itId"].."|r: "..valColor()..e["itName"].."|r" end,
    onClick     = function(e, btn) MangAdmin:AddItem(e["itId"], btn) end,
    onEnter     = function(self, e) GameTooltip:SetOwner(self, "ANCHOR_RIGHT"); GameTooltip:SetHyperlink("item:"..e["itId"]..":0:0:0:0:0:0:0"); GameTooltip:Show() end,
    onLeave     = function(self) GameTooltip:SetOwner(self, "ANCHOR_RIGHT"); GameTooltip:Hide() end,
  },
  itemset = {
    bufferKey   = "itemsets",
    requestKey  = "itemset",
    favKey      = "favitemset",
    idField     = "isId",
    nameField   = "isName",
    lookupCmd   = ".lookup setitem ",
    formatRow   = function(e) return idColor()..e["isId"].."|r: "..valColor()..e["isName"].."|r" end,
    onClick     = function(e) MangAdmin:AddItemSet(e["isId"]) end,
  },
  spell = {
    bufferKey   = "spells",
    requestKey  = "spell",
    favKey      = "favspell",
    idField     = "spId",
    nameField   = "spName",
    lookupCmd   = ".lookup spell ",
    formatRow   = function(e) return idColor()..e["spId"].."|r: "..valColor()..e["spName"].."|r" end,
    onClick     = function(e, btn) LearnSpell(e["spId"], btn) end,
  },
  skill = {
    bufferKey   = "skills",
    requestKey  = "skill",
    favKey      = "favskill",
    idField     = "skId",
    nameField   = "skName",
    lookupCmd   = ".lookup skill ",
    formatRow   = function(e) return idColor()..e["skId"].."|r: "..valColor()..e["skName"].."|r" end,
    onClick     = function(e) MangAdmin:SetSkill(e["skId"], nil, nil) end,
  },
  quest = {
    bufferKey   = "quests",
    requestKey  = "quest",
    favKey      = "favquest",
    idField     = "qsId",
    nameField   = "qsName",
    lookupCmd   = ".lookup quest ",
    formatRow   = function(e) return idColor()..e["qsId"].."|r: "..valColor()..e["qsName"].."|r" end,
    onClick     = function(e, btn) MangAdmin:Quest(e["qsId"], btn) end,
  },
  creature = {
    bufferKey   = "creatures",
    requestKey  = "creature",
    favKey      = "favcreature",
    idField     = "crId",
    nameField   = "crName",
    lookupCmd   = ".lookup creature ",
    formatRow   = function(e) return idColor()..e["crId"].."|r: "..valColor()..e["crName"].."|r" end,
    onClick     = function(e, btn) MangAdmin:Creature(e["crId"], btn) end,
  },
  object = {
    bufferKey   = "objects",
    requestKey  = "object",
    favKey      = "favobject",
    idField     = "objId",
    nameField   = "objName",
    lookupCmd   = ".lookup object ",
    formatRow   = function(e) return idColor()..e["objId"].."|r: "..valColor()..e["objName"].."|r" end,
    onClick     = function(e, btn) MangAdmin:AddObject(e["objId"], btn) end,
  },
  tele = {
    bufferKey   = "teles",
    requestKey  = "tele",
    favKey      = "favtele",
    idField     = nil,
    nameField   = "tName",
    lookupCmd   = ".lookup tele ",
    formatRow   = function(e) return valColor()..e["tName"].."|r" end,
    onClick     = function(e) MangAdmin:ChatMsg(".tele "..e["tName"]) end,
  },
  event = {
    bufferKey   = "events",
    requestKey  = "event",
    favKey      = "favevent",
    idField     = "evId",
    nameField   = "evName",
    lookupCmd   = ".lookup event ",
    formatRow   = formatEventRow,
    onClick     = function(e, btn)
      if btn == "RightButton" then
        MangAdmin:ChatMsg(".event stop "..e["evId"])
      else
        MangAdmin:ChatMsg(".event start "..e["evId"])
      end
    end,
  },
}

-------------------------------------------------------------------------------------------------------------
-- Helpers
-------------------------------------------------------------------------------------------------------------

local function getActiveType()
  local req = MangAdmin.db.char.requests
  for typeName, cfg in pairs(SearchService.types) do
    if req[cfg.requestKey] or req[cfg.favKey] then
      local isFav = req[cfg.favKey] and true or false
      return typeName, cfg, isFav
    end
  end
  return nil, nil, false
end

local function getDataList(cfg, isFav)
  if isFav then
    return MangAdmin.db.account.favorites[cfg.bufferKey]
  else
    return MangAdmin.db.account.buffer[cfg.bufferKey]
  end
end

local function getListCount(data)
  if not data then return 0 end
  return #data
end

-- Debounced scroll refresh while .lookup lines stream in (avoids O(n^2) UI work).
SearchService._scrollUpdateFrame = nil
SearchService._lookupStreaming = false

local LOOKUP_CATCHALL_IDLE = 2.0
local LOOKUP_COLLECTION_IDLE = 15.0

function SearchService.isCollectingLookup()
  local req = MangAdmin and MangAdmin.db and MangAdmin.db.char and MangAdmin.db.char.requests
  return req and req.toggle
end

function SearchService.shouldBlockLookupChatLine(text)
  if not text or not SearchService.isCollectingLookup() then
    return false
  end
  local req = MangAdmin.db.char.requests
  if req.item and string.find(text, "|Hitem:") then return true end
  if req.itemset and string.find(text, "|Hitemset:") then return true end
  if req.spell and string.find(text, "|Hspell:") then return true end
  if req.skill and string.find(text, "|Hskill:") then return true end
  if req.quest and string.find(text, "|Hquest:") then return true end
  if req.creature and string.find(text, "|Hcreature_entry:") then return true end
  if req.object and string.find(text, "|Hgameobject_entry:") then return true end
  if req.tele and string.find(text, "|Htele:") then return true end
  if req.event and string.find(text, "|Hgameevent:") then return true end
  if SearchService._lookupStreaming then return true end
  return false
end

function SearchService.endLookupCatchall()
  SearchService._lookupStreaming = false
end

function SearchService.markLookupStreamIdle()
  SearchService.endLookupCatchall()
  SearchService.PopupScrollUpdate()
end

function SearchService.schedulePopupScrollUpdate()
  SearchService._lookupStreaming = true
  local f = SearchService._scrollUpdateFrame
  if not f then
    f = CreateFrame("Frame")
    SearchService._scrollUpdateFrame = f
    f.throttle = 0
  end
  f.catchallIdle = LOOKUP_CATCHALL_IDLE
  f.collectionIdle = LOOKUP_COLLECTION_IDLE

  local now = GetTime()
  if now - (f.lastUpdate or 0) >= 0.1 then
    f.lastUpdate = now
    SearchService.PopupScrollUpdate()
  end

  if f:GetScript("OnUpdate") then
    return
  end

  f:SetScript("OnUpdate", function(self, elapsed)
    self.throttle = self.throttle + elapsed
    if self.throttle >= 0.1 then
      self.throttle = 0
      f.lastUpdate = GetTime()
      SearchService.PopupScrollUpdate()
    end
    if SearchService._lookupStreaming then
      self.catchallIdle = self.catchallIdle - elapsed
      if self.catchallIdle <= 0 then
        SearchService.endLookupCatchall()
      end
    end
    if SearchService.isCollectingLookup() then
      self.collectionIdle = self.collectionIdle - elapsed
      if self.collectionIdle <= 0 then
        self:SetScript("OnUpdate", nil)
        SearchService.stopCollecting()
        SearchService.PopupScrollUpdate()
      end
    elseif not SearchService._lookupStreaming then
      self:SetScript("OnUpdate", nil)
    end
  end)
end

function SearchService.flushPopupScrollUpdate()
  SearchService._lookupStreaming = false
  if MangAdmin and MangAdmin.db and MangAdmin.db.char and MangAdmin.db.char.requests then
    MangAdmin.db.char.requests.toggle = false
  end
  local f = SearchService._scrollUpdateFrame
  if f then
    f:SetScript("OnUpdate", nil)
    f.throttle = 0
  end
  SearchService.PopupScrollUpdate()
end

-- Turn off the lookup-collection gate so chat echoes from the clicked action
-- (e.g. ".additem" response containing |Hitem:ID|h[Name]|h) don't append a
-- duplicate row to the current buffer. The list remains visible because
-- PopupScrollUpdate only requires requests[requestKey] to still be true.
function SearchService.stopCollecting()
  SearchService._lookupStreaming = false
  if MangAdmin and MangAdmin.db and MangAdmin.db.char and MangAdmin.db.char.requests then
    MangAdmin.db.char.requests.toggle = false
  end
  local f = SearchService._scrollUpdateFrame
  if f then
    f:SetScript("OnUpdate", nil)
  end
end

-------------------------------------------------------------------------------------------------------------
-- Inline scroll update - renders results into the search tab's embedded list
-------------------------------------------------------------------------------------------------------------

SearchService.INLINE_ROWS = 7

function SearchService.PopupScrollUpdate()
  local typeName, cfg, isFav = getActiveType()

  if not cfg then
    MangAdmin:NoResults("search")
    return
  end

  local data = getDataList(cfg, isFav)
  local count = getListCount(data)

  if count == 0 then
    if isFav then
      MangAdmin:NoResults("favorites")
    else
      MangAdmin:NoResults("search")
    end
    return
  end

  local rows = SearchService.INLINE_ROWS
  ma_srch_resulttext:SetText(Locale["searchResults"]..count)
  FauxScrollFrame_Update(ma_srch_scrollbar, count, rows, 40)

  for line = 1, rows do
    local lineplusoffset = line + FauxScrollFrame_GetOffset(ma_srch_scrollbar)

    if lineplusoffset <= count then
      local entry = data[lineplusoffset]
      local key = lineplusoffset

      if cfg.hasIcon then
        getglobal("ma_srch_icon"..line.."IconTexture"):SetTexture(GetItemIcon(entry[cfg.idField]))
        getglobal("ma_srch_icon"..line):SetScript("OnEnter", function(self) if cfg.onEnter then cfg.onEnter(self, entry) end end)
        getglobal("ma_srch_icon"..line):SetScript("OnLeave", function(self) if cfg.onLeave then cfg.onLeave(self) end end)
        getglobal("ma_srch_icon"..line):SetScript("OnClick", function() SearchService.stopCollecting(); cfg.onClick(entry, arg1) end)
        getglobal("ma_srch_icon"..line):Show()
      else
        getglobal("ma_srch_icon"..line):Hide()
      end

      local row = getglobal("ma_srch_row"..line)
      row:SetText(cfg.formatRow(entry))
      local fs = row.GetFontString and row:GetFontString()
      if fs then fs:SetJustifyH("LEFT") end
      row:SetScript("OnClick", function() SearchService.stopCollecting(); cfg.onClick(entry, arg1) end)
      if cfg.onEnter then
        row:SetScript("OnEnter", function(self) cfg.onEnter(self, entry) end)
        row:SetScript("OnLeave", function(self) cfg.onLeave(self) end)
      else
        row:SetScript("OnEnter", function() end)
        row:SetScript("OnLeave", function() end)
      end
      row:Enable()
      row:Show()

      local rowTex = getglobal("ma_srch_row"..line.."_texture")
      if rowTex then
        local dr, dg, db = TAConfig:GetColor("datarows")
        rowTex:SetDrawLayer("ARTWORK")
        rowTex:SetTexture(dr, dg, db, 0.4)
      end

      local startBtn = getglobal("ma_srch_start"..line)
      local stopBtn = getglobal("ma_srch_stop"..line)
      if typeName == "event" and cfg.idField and entry[cfg.idField] then
        local evId = entry[cfg.idField]
        startBtn:SetScript("OnClick", function() MangAdmin:ChatMsg(".event start "..evId) end)
        stopBtn:SetScript("OnClick", function() MangAdmin:ChatMsg(".event stop "..evId) end)
        startBtn:Show()
        stopBtn:Show()
      else
        if startBtn then startBtn:Hide() end
        if stopBtn then stopBtn:Hide() end
      end

      local chk = getglobal("ma_srch_row"..line.."chk")
      local dataList = data
      chk:SetScript("OnClick", function()
        dataList[key]["checked"] = not dataList[key]["checked"]
        SearchService.PopupScrollUpdate()
      end)
      chk:SetChecked(entry["checked"])
      chk:Enable()
      chk:Show()
    else
      getglobal("ma_srch_icon"..line):Hide()
      getglobal("ma_srch_row"..line.."chk"):Hide()
      local startBtn = getglobal("ma_srch_start"..line)
      local stopBtn = getglobal("ma_srch_stop"..line)
      if startBtn then startBtn:Hide() end
      if stopBtn then stopBtn:Hide() end
      getglobal("ma_srch_row"..line):Hide()
    end
  end
end

-------------------------------------------------------------------------------------------------------------
-- SearchStart / SearchReset / Favorites - data-driven replacements
-------------------------------------------------------------------------------------------------------------

function MangAdmin:SearchStart(var, value)
  local cfg = SearchService.types[var]
  if not cfg then
    return
  end

  if not value or value == "" then
    return
  end

  if ServerService then
    ServerService:StopCollecting()
  end
  if SearchService._scrollUpdateFrame then
    SearchService._scrollUpdateFrame:SetScript("OnUpdate", nil)
  end
  SearchService._lookupStreaming = true
  self.db.char.requests.toggle = true
  self.db.char.requests[cfg.requestKey] = true
  self.db.account.buffer[cfg.bufferKey] = {}
  self:ChatMsg(cfg.lookupCmd..value)
  self.db.account.buffer.counter = 0
  self:LogAction("Searching for "..var.."s with the keyword '"..value.."'.")
  self:NoResults("search", Locale["ma_SearchInProgress"])
end

function MangAdmin:SearchReset()
  ma_srch_editbox:SetText("")
  ma_srch_var1box:SetText("")
  ma_srch_var2box:SetText("")
  ma_srch_resulttext:SetText(Locale["searchResults"].."0")

  for _, cfg in pairs(SearchService.types) do
    self.db.char.requests[cfg.requestKey] = false
    self.db.char.requests[cfg.favKey] = false
    self.db.account.buffer[cfg.bufferKey] = {}
  end
  self.db.char.requests.toggle = false
  self.db.account.buffer.counter = 0
  if ma_srch_activeevtbtn then
    if SearchService._activeType == "event" then
      ma_srch_activeevtbtn:Show()
    else
      ma_srch_activeevtbtn:Hide()
    end
  end
  SearchService.PopupScrollUpdate()
end

function MangAdmin:Favorites(value, searchtype)
  local cfg = SearchService.types[searchtype]
  if not cfg then return end

  if value == "add" then
    local src = self.db.account.buffer[cfg.bufferKey]
    local dst = self.db.account.favorites[cfg.bufferKey]
    table.foreachi(src, function(k, v)
      if v["checked"] then
        local copy = {}
        for ck, cv in pairs(v) do copy[ck] = cv end
        copy["checked"] = false
        table.insert(dst, copy)
      end
    end)
    self:LogAction("Added some "..searchtype.."s to the favorites.")

  elseif value == "remove" then
    local list = self.db.account.favorites[cfg.bufferKey]
    for k = #list, 1, -1 do
      if list[k]["checked"] then
        table.remove(list, k)
      end
    end
    self:LogAction("Removed some favorited "..searchtype.."s from the list.")
    SearchService.PopupScrollUpdate()

  elseif value == "show" then
    self.db.char.requests[cfg.favKey] = true
    SearchService.PopupScrollUpdate()

  elseif value == "select" or value == "deselect" then
    local selected = (value == "select")
    local isFav = self.db.char.requests[cfg.favKey]
    local list
    if isFav then
      list = self.db.account.favorites[cfg.bufferKey]
    else
      list = self.db.account.buffer[cfg.bufferKey]
    end
    table.foreachi(list, function(k) list[k].checked = selected end)
    SearchService.PopupScrollUpdate()
  end
end

PopupScrollUpdate = SearchService.PopupScrollUpdate
