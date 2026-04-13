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

GMCommands = GMCommands or {}

local ROW_COUNT = 14
local ROW_HEIGHT = 16

local function SetRowSelected(row, selected)
  if not row._seltex then
    local t = row:CreateTexture(nil, "ARTWORK")
    t:SetAllPoints(row)
    row._seltex = t
  end
  if selected then
    local r, g, b = TAConfig:GetColor("datarows")
    row._seltex:SetTexture(r, g, b, 0.6)
    row._seltex:Show()
  else
    row._seltex:Hide()
  end
end

function GMCommands.SelectCont(selectedCont)
  TeleService:SetSelectedCont(selectedCont)

  for i, cont in ipairs(TeleContinents) do
    local row = getglobal("ma_ContScrollBarEntry"..i)
    if row then
      row:SetText(cont.label)
      SetRowSelected(row, cont.code == selectedCont)
    end
  end

  TeleScrollUpdate()
  SubzoneScrollUpdate()
end

function GMCommands.TeleScrollUpdate()
  if not ma_ZoneScrollBar then return end

  local selectedCont = TeleService:GetSelectedCont()
  local isCustomMode = (selectedCont == "OT" and MangAdmin.db.char.selectedZone == "Custom")

  for i, cont in ipairs(TeleContinents) do
    local row = getglobal("ma_ContScrollBarEntry"..i)
    if row then
      SetRowSelected(row, not isCustomMode and cont.code == selectedCont)
    end
  end

  local TeleTable, zoneCount = TeleService:BuildZoneTable(selectedCont)

  if MangAdmin.db.char.selectedZone then
    local zoneIsValid = false
    if selectedCont == "OT" and MangAdmin.db.char.selectedZone == "Custom" then
      zoneIsValid = true
    else
      for _, teleobj in ipairs(TeleTable) do
        if teleobj.name == MangAdmin.db.char.selectedZone then
          zoneIsValid = true
          break
        end
      end
    end
    if not zoneIsValid then
      TeleService:SetSelectedZone(nil)
    end
  end

  FauxScrollFrame_Update(ma_ZoneScrollBar, math.max(zoneCount, ROW_COUNT + 1), ROW_COUNT, ROW_HEIGHT)
  local maxOffset = math.max(zoneCount - ROW_COUNT, 0)
  local offset = math.min(FauxScrollFrame_GetOffset(ma_ZoneScrollBar), maxOffset)

  for line = 1, ROW_COUNT do
    local row = getglobal("ma_ZoneScrollBarEntry"..line)
    if not row then break end
    local lineplusoffset = line + offset
    if zoneCount > 0 and lineplusoffset <= zoneCount then
      local teleobj = TeleTable[lineplusoffset]
      local isSelected = MangAdmin.db.char.selectedZone == teleobj.name
      row:SetText(teleobj.name)
      SetRowSelected(row, isSelected)
      row:SetScript("OnClick", function()
        TeleService:SetSelectedZone(teleobj.name)
        TeleScrollUpdate()
        SubzoneScrollUpdate()
      end)
      row:Enable()
      row:Show()
    elseif zoneCount == 0 and line == 1 then
      row:SetText(Locale["ma_NoZones"])
      row:SetScript("OnClick", nil)
      SetRowSelected(row, false)
      row:Disable()
      row:Show()
    else
      SetRowSelected(row, false)
      row:Hide()
    end
  end
end

function GMCommands.SubzoneScrollUpdate()
  if not ma_SubzoneScrollBar then return end

  for line = 1, ROW_COUNT do
    local row = getglobal("ma_SubzoneScrollBarEntry"..line)
    if row then row:Hide() end
  end

  local selectedCont = TeleService:GetSelectedCont()
  local shownZone = MangAdmin.db.char.selectedZone

  if not shownZone or shownZone == "" then
    local lbl = TAConfig:GetColorCode("labeltext")
    ma_telesubzonetext:SetText(lbl.."Area|r")
    return
  end

  local lbl2 = TAConfig:GetColorCode("labeltext")
  ma_telesubzonetext:SetText(lbl2.."Area|r")
  local TeleTable, subzoneCount = TeleService:BuildSubzoneTable(selectedCont, shownZone)

  if subzoneCount == 0 then
    MangAdmin:NoResults("subzones")
    return
  end

  FauxScrollFrame_Update(ma_SubzoneScrollBar, math.max(subzoneCount, ROW_COUNT + 1), ROW_COUNT, ROW_HEIGHT)
  local subMaxOffset = math.max(subzoneCount - ROW_COUNT, 0)
  local subOffset = math.min(FauxScrollFrame_GetOffset(ma_SubzoneScrollBar), subMaxOffset)

  for line = 1, ROW_COUNT do
    local row = getglobal("ma_SubzoneScrollBarEntry"..line)
    if not row then break end
    local lineplusoffset = line + subOffset
    if lineplusoffset <= subzoneCount then
      local teleobj = TeleTable[lineplusoffset]
      row:SetText(teleobj.name)
      local isCustom = selectedCont == "OT" and shownZone == "Custom"
      row:SetScript("OnClick", function(self, button)
        if button == "RightButton" and isCustom and CustomTeleService then
          CustomTeleService._pendingDelete = teleobj.name
          StaticPopup_Show("GMADMIN_DELETE_CUSTOM_TELE", teleobj.name)
        else
          MangAdmin:ChatMsg(teleobj.command)
          MangAdmin:LogAction("Teleported to " .. teleobj.name .. ".")
        end
      end)
      row:Enable()
      row:Show()
    else
      row:Hide()
    end
  end
end

SelectCont = GMCommands.SelectCont
TeleScrollUpdate = GMCommands.TeleScrollUpdate
SubzoneScrollUpdate = GMCommands.SubzoneScrollUpdate
