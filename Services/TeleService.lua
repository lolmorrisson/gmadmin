-------------------------------------------------------------------------------------------------------------
--
-- GMAdmin
-- Teleport service helpers (state/domain glue)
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

TeleService = TeleService or {}

TeleContinents = {
  { code = "EK_N", label = "Eastern Kingdoms (N)" },
  { code = "EK_S", label = "Eastern Kingdoms (S)" },
  { code = "K",    label = "Kalimdor" },
  { code = "Ou",   label = "Outland" },
  { code = "N_A",  label = "Northrend-Alliance" },
  { code = "N_H",  label = "Northrend-Horde" },
  { code = "Cat",  label = "Cataclysm" },
  { code = "BG",   label = "Battlegrounds/Arenas" },
  { code = "I_EK", label = "Instances: Eastern" },
  { code = "I_K",  label = "Instances: Kalimdor" },
  { code = "I_O",  label = "Instances: Outland" },
  { code = "I_N",  label = "Instances: Northrend" },
  { code = "I_C",  label = "Instances: Cataclysm" },
  { code = "OT",   label = "Other" },
}

function TeleService:EnsureState()
  if not MangAdmin or not MangAdmin.db then return end
  if not MangAdmin.db.char then MangAdmin.db.char = {} end
end

function TeleService:GetSelectedCont()
  self:EnsureState()
  local selected = MangAdmin.db.char.selectedCont
  if not selected or selected == "" then
    selected = "EK_N"
    MangAdmin.db.char.selectedCont = selected
  end
  return selected
end

function TeleService:SetSelectedCont(selectedCont)
  self:EnsureState()
  MangAdmin.db.char.selectedCont = selectedCont
  MangAdmin.db.char.selectedZone = nil
end

function TeleService:GetSelectedZone(defaultZone)
  self:EnsureState()
  local selected = MangAdmin.db.char.selectedZone
  if not selected or selected == "" then
    selected = defaultZone
    MangAdmin.db.char.selectedZone = selected
  end
  return selected
end

function TeleService:SetSelectedZone(selectedZone)
  self:EnsureState()
  MangAdmin.db.char.selectedZone = selectedZone
end

function TeleService:BuildZoneTable(selectedCont)
  local teleTable = {}
  local zoneCount = 0
  for index, value in pairsByKeys(ReturnTeleportLocations(selectedCont)) do
    if not (selectedCont == "OT" and index == "Custom") then
      zoneCount = zoneCount + 1
      table.insert(teleTable, {name = index, subzones = value})
    end
  end
  return teleTable, zoneCount
end

function TeleService:BuildSubzoneTable(selectedCont, selectedZone)
  local teleTable = {}
  local subzoneCount = 0
  local contData = ReturnTeleportLocations(selectedCont)
  local zoneData = contData[selectedZone]
  if zoneData then
    for name, command in pairsByKeys(zoneData) do
      table.insert(teleTable, {name = name, command = command})
      subzoneCount = subzoneCount + 1
    end
  end
  return teleTable, subzoneCount
end
