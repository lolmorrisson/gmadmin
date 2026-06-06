-------------------------------------------------------------------------------------------------------------
--
-- GMAdmin
-- Services/GOBNearbyService.lua - Nearby object list UI methods
--
-- The GOBNearbyService table and ChatBridge handlers are created in
-- GOBParserService.lua to guarantee they load.  This file adds the UI
-- helper methods that depend on frames being available.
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

if not GOBNearbyService then GOBNearbyService = {} end

local NEARBY_ROWS = 10
local NEARBY_ROW_H = 18
local ROW_STEP = NEARBY_ROW_H + 2

function GOBNearbyService:BeginCollect()
  self.results = {}
  self._collecting = true
  self._selectedIndex = nil
  if ma_gobnearby_scroll and FauxScrollFrame_Update then
    self:RefreshList()
  end
  local status = getglobal("ma_gobnearby_status")
  if status then status:SetText("") end
end

function GOBNearbyService:EndCollect(count)
  self._collecting = false
  local status = getglobal("ma_gobnearby_status")
  if status then
    status:SetText("|cffcccccc" .. #self.results .. " object(s) found|r")
  end
  if ma_gobnearby_scroll and FauxScrollFrame_Update then
    self:RefreshList()
  end
end

function GOBNearbyService:AddResult(entry, guid, name)
  table.insert(self.results, { entry = entry, guid = guid, name = name })
end

function GOBNearbyService:SelectRow(index)
  local item = self.results[index]
  if not item then return end

  self._selectedIndex = index
  if ma_Obj_guidbutton then ma_Obj_guidbutton:SetText(item.guid) end
  if ma_Obj_idbutton then ma_Obj_idbutton:SetText(item.entry) end

  if GOBState then
    GOBState.gettingGOBinfo = 0
    GOBState.gettingGOBinfoinfo = 0
  end
  self._fetchingInfo = true
  if MangAdmin and MangAdmin.ChatMsg then
    MangAdmin:ChatMsg(".gobject info " .. item.guid)
  end

  self:RefreshList()
end

function GOBNearbyService:RefreshList()
  if not ma_gobnearby_scroll then return end
  local offset = FauxScrollFrame_GetOffset(ma_gobnearby_scroll) or 0
  local total = #self.results
  local clr = TAConfig and TAConfig.GetStyleColors and TAConfig:GetStyleColors()

  FauxScrollFrame_Update(ma_gobnearby_scroll, total, NEARBY_ROWS, ROW_STEP)

  for i = 1, NEARBY_ROWS do
    local row = getglobal("ma_gobnearby_row" .. i)
    if not row then break end

    local dataIdx = offset + i
    if dataIdx <= total then
      local item = self.results[dataIdx]
      row:SetText(item.name)
      row:Show()

      local tex = getglobal("ma_gobnearby_row" .. i .. "_texture")
      if tex and clr then
        if dataIdx == self._selectedIndex then
          tex:SetTexture(clr.btn.r, clr.btn.g, clr.btn.b, 0.6)
        else
          tex:SetTexture(clr.btn.r, clr.btn.g, clr.btn.b, 0.15)
        end
      end
    else
      row:SetText("")
      row:Hide()
    end
  end
end

function GOBNearbyService:InitScrollFrame()
  if not ma_gobnearby_scroll then return end
  ma_gobnearby_scroll:SetScript("OnVerticalScroll", function()
    FauxScrollFrame_OnVerticalScroll(ROW_STEP, function()
      GOBNearbyService:RefreshList()
    end)
  end)

  for i = 1, NEARBY_ROWS do
    local row = getglobal("ma_gobnearby_row" .. i)
    if row then
      local idx = i
      row:SetScript("OnClick", function()
        local offset = FauxScrollFrame_GetOffset(ma_gobnearby_scroll) or 0
        GOBNearbyService:SelectRow(offset + idx)
      end)
      row:SetScript("OnEnter", function()
        local offset = FauxScrollFrame_GetOffset(ma_gobnearby_scroll) or 0
        local dataIdx = offset + idx
        local item = GOBNearbyService.results[dataIdx]
        if item then
          GameTooltip:SetOwner(row, "ANCHOR_RIGHT")
          GameTooltip:AddLine(item.name, 1, 1, 1)
          GameTooltip:AddLine("Entry: " .. item.entry .. "  GUID: " .. item.guid, 0.7, 0.7, 0.7)
          GameTooltip:Show()
        end
      end)
      row:SetScript("OnLeave", function()
        GameTooltip:Hide()
      end)
    end
  end
end
