-------------------------------------------------------------------------------------------------------------
--
-- TrinityAdmin Version 3.x
-- Teleport service helpers (state/domain glue)
--
-------------------------------------------------------------------------------------------------------------

TeleService = TeleService or {}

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
  cont = selected
  return selected
end

function TeleService:SetSelectedCont(selectedCont)
  self:EnsureState()
  MangAdmin.db.char.selectedCont = selectedCont
  -- Force explicit zone choice for the selected continent.
  MangAdmin.db.char.selectedZone = nil
  cont = selectedCont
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
  local firstZone
  for index, value in pairsByKeys(ReturnTeleportLocations(selectedCont)) do
    zoneCount = zoneCount + 1
    if not firstZone then firstZone = index end
    table.insert(teleTable, {name = index, subzones = value})
  end
  return teleTable, zoneCount, firstZone
end

function TeleService:BuildSubzoneTable(selectedCont, selectedZone)
  local teleTable = {}
  local subzoneCount = 0
  for index, value in pairsByKeys(ReturnTeleportLocations(selectedCont)) do
    if index == selectedZone then
      for i, v in pairsByKeys(value) do
        table.insert(teleTable, {name = i, command = v})
        subzoneCount = subzoneCount + 1
      end
      break
    end
  end
  return teleTable, subzoneCount
end
