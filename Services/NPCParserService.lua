-------------------------------------------------------------------------------------------------------------
--
-- GMAdmin
-- Services/NPCParserService.lua - NPC/Object ID parsing via ChatBridge
--
-- Migrated from the legacy AddMessage parser in GMAdmin.lua.
-- Handles: NPC GUID/Entry/DisplayID and Object GUID/ID/DisplayID from .npc info output.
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

NPCParserService = NPCParserService or {}

function NPCParserService:RegisterChatBridge()
  if not ChatBridge or not ChatBridge.Register then return end

  -- NPC GUID parsing
  ChatBridge:Register("npc_guid_parse", {
    patterns = { "[Gg]uid: (%d+)" },
    precondition = function()
      return MangAdmin and MangAdmin.ID_Setting_Start_Read
        and MangAdmin:ID_Setting_Start_Read() and MangAdmin:ID_Setting_Start_Read() ~= 0
    end,
    handler = function(text, frame, guid)
      MangAdmin:ID_Setting_Write(0, guid)
      ma_NPC_guidbutton:SetText(guid)
      MangAdmin:LogAction("NPC_GUID_Get id "..guid..".")
      return true, ChatBridge.shouldSuppress()
    end,
    priority = 12,
  })

  -- NPC Entry ID parsing
  ChatBridge:Register("npc_entry_parse", {
    patterns = { "Entry: (%d+)" },
    precondition = function()
      return MangAdmin and MangAdmin.ID_Setting_Start_Read
        and MangAdmin:ID_Setting_Start_Read() and MangAdmin:ID_Setting_Start_Read() ~= 0
    end,
    handler = function(text, frame, entryId)
      MangAdmin:ID_Setting_Write(1, entryId)
      ma_NPC_idbutton:SetText(entryId)
      MangAdmin:LogAction("NPC_EntryID_Get id "..entryId..".")
      return true, ChatBridge.shouldSuppress()
    end,
    priority = 13,
  })

  -- NPC DisplayID parsing (resets the flag since it's the last piece)
  ChatBridge:Register("npc_displayid_parse", {
    patterns = { "DisplayID: (%d+)" },
    precondition = function()
      return MangAdmin and MangAdmin.ID_Setting_Start_Read
        and MangAdmin:ID_Setting_Start_Read() and MangAdmin:ID_Setting_Start_Read() ~= 0
    end,
    handler = function(text, frame, displayId)
      MangAdmin:ID_Setting_Start_Write(0)
      if ma_npcdisplayid then
        ma_npcdisplayid:SetText(displayId)
        MangAdmin:LogAction("NPC_DisplayID_Get id "..displayId..".")
      end
      return true, ChatBridge.shouldSuppress()
    end,
    priority = 14,
  })

  -- Object GUID parsing
  ChatBridge:Register("obj_guid_parse", {
    patterns = { "GUID: (%d+) " },
    precondition = function()
      return MangAdmin and MangAdmin.OID_Setting_Start_Read
        and MangAdmin:OID_Setting_Start_Read() and MangAdmin:OID_Setting_Start_Read() ~= 0
    end,
    handler = function(text, frame, guid)
      MangAdmin:OID_Setting_Start_Write(0)
      MangAdmin:OID_Setting_Write(0, guid)
      ma_Obj_guidbutton:SetText(guid)
      MangAdmin:LogAction("OBJECT_GUID_Get id "..guid..".")
      return true, ChatBridge.shouldSuppress()
    end,
    priority = 12,
  })

  -- Object Entry ID parsing
  ChatBridge:Register("obj_entry_parse", {
    patterns = { " ID: (%d+)" },
    precondition = function()
      return MangAdmin and MangAdmin.OID_Setting_Start_Read
        and MangAdmin:OID_Setting_Start_Read() and MangAdmin:OID_Setting_Start_Read() ~= 0
    end,
    handler = function(text, frame, entryId)
      ma_Obj_idbutton:SetText(entryId)
      MangAdmin:LogAction("OBJECT_EntryID_Get id "..entryId..".")
      return true, ChatBridge.shouldSuppress()
    end,
    priority = 13,
  })

  -- Object DisplayID parsing
  ChatBridge:Register("obj_displayid_parse", {
    patterns = { "DisplayID: (%d+)" },
    precondition = function()
      return MangAdmin and MangAdmin.OID_Setting_Start_Read
        and MangAdmin:OID_Setting_Start_Read() and MangAdmin:OID_Setting_Start_Read() ~= 0
    end,
    handler = function(text, frame, displayId)
      if ma_gobdisplayid then
        ma_gobdisplayid:SetText(displayId)
        MangAdmin:LogAction("OBJECT DisplayID"..displayId..".")
      end
      return true, ChatBridge.shouldSuppress()
    end,
    priority = 14,
  })
end

NPCParserService:RegisterChatBridge()
