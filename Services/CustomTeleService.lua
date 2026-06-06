-------------------------------------------------------------------------------------------------------------
--
-- GMAdmin
-- Services/CustomTeleService.lua - Save custom teleport locations via .gps
--
-- Captures .gps output (Map ID + coordinates), stores the result under
-- TeleportLocations["OT"]["Custom"] and persists via SavedVariables.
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

CustomTeleService = CustomTeleService or {}

CustomTeleService._waitingForGPS = false
CustomTeleService._pendingName   = nil
CustomTeleService._pendingMap    = nil

function CustomTeleService:SaveLocation(name)
  if not name or name == "" then
    MangAdmin:LogAction("Custom teleport: please enter a name first.")
    return
  end
  self._waitingForGPS = true
  self._pendingName   = name
  self._pendingMap    = nil
  MangAdmin:ChatMsg(".gps")
end

function CustomTeleService:LoadSavedLocations()
  if not MangAdmin or not MangAdmin.db or not MangAdmin.db.account then return end
  local saved = MangAdmin.db.account.customTeleports
  if not saved then return end

  if not TeleportLocations["OT"] then TeleportLocations["OT"] = {} end
  if not TeleportLocations["OT"]["Custom"] then TeleportLocations["OT"]["Custom"] = {} end

  for locName, cmd in pairs(saved) do
    TeleportLocations["OT"]["Custom"][locName] = cmd
  end
end

function CustomTeleService:DeleteLocation(name)
  if not name or name == "" then return end
  if TeleportLocations["OT"] and TeleportLocations["OT"]["Custom"] then
    TeleportLocations["OT"]["Custom"][name] = nil
  end
  if MangAdmin and MangAdmin.db and MangAdmin.db.account
    and MangAdmin.db.account.customTeleports then
    MangAdmin.db.account.customTeleports[name] = nil
  end
end

function CustomTeleService:FinishSave(x, y, z, mapId)
  local name = self._pendingName
  mapId = mapId or self._pendingMap or "0"
  local cmd = ".go " .. x .. " " .. y .. " " .. z .. " " .. mapId

  if not TeleportLocations["OT"] then TeleportLocations["OT"] = {} end
  if not TeleportLocations["OT"]["Custom"] then TeleportLocations["OT"]["Custom"] = {} end
  TeleportLocations["OT"]["Custom"][name] = cmd

  if MangAdmin and MangAdmin.db and MangAdmin.db.account then
    if not MangAdmin.db.account.customTeleports then
      MangAdmin.db.account.customTeleports = {}
    end
    MangAdmin.db.account.customTeleports[name] = cmd
  end

  self._waitingForGPS = false
  self._pendingName   = nil
  self._pendingMap    = nil

  if TeleService:GetSelectedCont() == "OT" then
    TeleScrollUpdate()
    if MangAdmin.db.char.selectedZone == "Custom" then
      SubzoneScrollUpdate()
    end
  end

  MangAdmin:LogAction("Custom teleport saved: " .. name .. " -> " .. cmd)
end

StaticPopupDialogs["GMADMIN_DELETE_CUSTOM_TELE"] = {
  text = "Delete custom teleport \"%s\"?",
  button1 = "Delete",
  button2 = "Cancel",
  OnAccept = function()
    local name = CustomTeleService._pendingDelete
    if name then
      CustomTeleService:DeleteLocation(name)
      CustomTeleService._pendingDelete = nil
      SubzoneScrollUpdate()
      MangAdmin:LogAction("Custom teleport deleted: " .. name)
    end
  end,
  OnCancel = function()
    CustomTeleService._pendingDelete = nil
  end,
  timeout = 0,
  whileDead = true,
  hideOnEscape = true,
}

function CustomTeleService:RegisterChatBridge()
  if not ChatBridge or not ChatBridge.Register then return end

  -- Suppress the "You are outdoors/indoors" line from .gps output
  ChatBridge:Register("custom_tele_outdoor", {
    patterns = { "You are" },
    precondition = function() return CustomTeleService._waitingForGPS end,
    handler = function()
      return true, true
    end,
    priority = 1,
  })

  -- Capture Map ID and suppress the Map/Zone line.
  -- If coordinates are also on this line, finish the save immediately.
  ChatBridge:Register("custom_tele_map", {
    patterns = { "Map:%s*(%d+)" },
    precondition = function() return CustomTeleService._waitingForGPS end,
    handler = function(text, frame, mapId)
      CustomTeleService._pendingMap = mapId
      local cleanText = string.gsub(text, "|c%x%x%x%x%x%x%x%x", "")
      cleanText = string.gsub(cleanText, "|r", "")
      local x, y, z = string.match(cleanText, "X: ([%p%d%.]+) Y: ([%p%d%.]+) Z: ([%p%d%.]+)")
      if x then
        CustomTeleService:FinishSave(x, y, z, mapId)
      end
      return true, true
    end,
    priority = 1,
  })

  -- Capture coordinates, save the location, and suppress the line
  ChatBridge:Register("custom_tele_coords", {
    patterns = {
      "X: ([%p%d%.]+) Y: ([%p%d%.]+) Z: ([%p%d%.]+)",
    },
    precondition = function() return CustomTeleService._waitingForGPS end,
    handler = function(text, frame, x, y, z)
      local cleanText = text
      if cleanText then
        cleanText = string.gsub(cleanText, "|c%x%x%x%x%x%x%x%x", "")
        cleanText = string.gsub(cleanText, "|r", "")
      end
      local inlineMap = string.match(cleanText, "Map:%s*(%d+)")
      CustomTeleService:FinishSave(x, y, z, inlineMap)
      return true, true
    end,
    priority = 2,
  })

  -- Suppress the Orientation line from .gps output
  ChatBridge:Register("custom_tele_orientation", {
    patterns = { "Orientation:" },
    precondition = function() return CustomTeleService._waitingForGPS end,
    handler = function()
      return true, true
    end,
    priority = 3,
  })
end

CustomTeleService:RegisterChatBridge()
