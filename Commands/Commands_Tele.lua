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

local ROW_COUNT = 12
local ROW_HEIGHT = 16

function GMCommands.SelectCont(selectedCont)
  if TeleService and TeleService.SetSelectedCont then
    TeleService:SetSelectedCont(selectedCont)
  else
    MangAdmin.db.char.selectedCont = selectedCont
    MangAdmin.db.char.selectedZone = nil
    cont = selectedCont
  end
  TeleScrollUpdate()
  SubzoneScrollUpdate()
end

function GMCommands.TeleScrollUpdate()
  if not ma_ZoneScrollBar then return end

  local selectedCont = cont
  if TeleService and TeleService.GetSelectedCont then
    selectedCont = TeleService:GetSelectedCont()
  else
    local cont_temp = MangAdmin.db.char.selectedCont
    selectedCont = "EK_N"
    if cont_temp and cont_temp ~= "" then
      selectedCont = cont_temp
    end
    cont = selectedCont
  end

  local TeleTable, zoneCount
  if TeleService and TeleService.BuildZoneTable then
    TeleTable, zoneCount = TeleService:BuildZoneTable(selectedCont)
  else
    TeleTable = {}
    zoneCount = 0
    for index, value in pairsByKeys(ReturnTeleportLocations(selectedCont)) do
      zoneCount = zoneCount + 1
      table.insert(TeleTable, {name = index, subzones = value})
    end
  end

  if MangAdmin.db.char.selectedZone then
    local zoneIsValid = false
    for i, teleobj in ipairs(TeleTable) do
      if teleobj.name == MangAdmin.db.char.selectedZone then
        zoneIsValid = true
        break
      end
    end
    if not zoneIsValid then
      if TeleService and TeleService.SetSelectedZone then
        TeleService:SetSelectedZone(nil)
      else
        MangAdmin.db.char.selectedZone = nil
      end
    end
  end

  -- Always tell FauxScrollFrame there are at least ROW_COUNT+1 items
  -- so the scrollbar is always visible and row layout stays consistent.
  local fakeCount = math.max(zoneCount, ROW_COUNT + 1)
  FauxScrollFrame_Update(ma_ZoneScrollBar, fakeCount, ROW_COUNT, ROW_HEIGHT)

  for line = 1, ROW_COUNT do
    local row = getglobal("ma_ZoneScrollBarEntry"..line)
    if not row then break end
    local lineplusoffset = line + FauxScrollFrame_GetOffset(ma_ZoneScrollBar)
    if zoneCount > 0 and lineplusoffset <= zoneCount then
      local teleobj = TeleTable[lineplusoffset]
      if MangAdmin.db.char.selectedZone == teleobj.name then
        row:SetText("|cff21a4d2"..teleobj.name.."|r")
      else
        row:SetText(teleobj.name)
      end
      row:SetScript("OnClick", function()
        if TeleService and TeleService.SetSelectedZone then
          TeleService:SetSelectedZone(teleobj.name)
        else
          MangAdmin.db.char.selectedZone = teleobj.name
        end
        TeleScrollUpdate()
        SubzoneScrollUpdate()
      end)
      row:Enable()
      row:Show()
    elseif zoneCount == 0 and line == 1 then
      row:SetText(Locale["ma_NoZones"])
      row:SetScript("OnClick", nil)
      row:Disable()
      row:Show()
    else
      row:Hide()
    end
  end
end

function GMCommands.SubzoneScrollUpdate()
  if not ma_SubzoneScrollBar then return end

  local selectedCont = cont
  if TeleService and TeleService.GetSelectedCont then
    selectedCont = TeleService:GetSelectedCont()
  else
    local cont_temp = MangAdmin.db.char.selectedCont
    selectedCont = "EK_N"
    if cont_temp and cont_temp ~= "" then
      selectedCont = cont_temp
    end
    cont = selectedCont
  end

  local TeleTable = {}
  local subzoneCount = 0
  local shownZone = MangAdmin.db.char.selectedZone

  if not shownZone or shownZone == "" then
    ma_telesubzonetext:SetText(Locale["Zone"].."Select a zone")
    for line = 1, ROW_COUNT do
      local row = getglobal("ma_SubzoneScrollBarEntry"..line)
      if row then row:Hide() end
    end
    return
  end

  ma_telesubzonetext:SetText(Locale["Zone"]..shownZone)
  if TeleService and TeleService.BuildSubzoneTable then
    TeleTable, subzoneCount = TeleService:BuildSubzoneTable(selectedCont, shownZone)
  else
    for index, value in pairsByKeys(ReturnTeleportLocations(selectedCont)) do
      if index == shownZone then
        for i, v in pairsByKeys(value) do
          table.insert(TeleTable, {name = i, command = v})
          subzoneCount = subzoneCount + 1
        end
      end
    end
  end

  if subzoneCount == 0 then
    MangAdmin:NoResults("subzones")
    return
  end

  local fakeCount = math.max(subzoneCount, ROW_COUNT + 1)
  FauxScrollFrame_Update(ma_SubzoneScrollBar, fakeCount, ROW_COUNT, ROW_HEIGHT)

  for line = 1, ROW_COUNT do
    local row = getglobal("ma_SubzoneScrollBarEntry"..line)
    if not row then break end
    local lineplusoffset = line + FauxScrollFrame_GetOffset(ma_SubzoneScrollBar)
    if lineplusoffset <= subzoneCount then
      local teleobj = TeleTable[lineplusoffset]
      row:SetText(teleobj.name)
      row:SetScript("OnClick", function() MangAdmin:ChatMsg(teleobj.command) end)
      row:Enable()
      row:Show()
    else
      row:Hide()
    end
  end
end

-- Global aliases for backwards compatibility with FunctionInit.lua
SelectCont = GMCommands.SelectCont
TeleScrollUpdate = GMCommands.TeleScrollUpdate
SubzoneScrollUpdate = GMCommands.SubzoneScrollUpdate
