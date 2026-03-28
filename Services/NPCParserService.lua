-------------------------------------------------------------------------------------------------------------
--
-- TrinityAdmin Version 3.x
-- Services/NPCParserService.lua - NPC/Object ID parsing via ChatBridge
--
-- Migrated from the legacy AddMessage parser in GMAdmin.lua.
-- Handles: NPC GUID/Entry/DisplayID and Object GUID/ID/DisplayID from .npc info output.
--
-------------------------------------------------------------------------------------------------------------

NPCParserService = NPCParserService or {}

local function shouldSuppress()
  if MangAdmin and MangAdmin.db and MangAdmin.db.account and MangAdmin.db.account.style then
    return not MangAdmin.db.account.style.showchat
  end
  return true
end

function NPCParserService:RegisterChatBridge()
  if not ChatBridge or not ChatBridge.Register then return end

  -- NPC GUID parsing
  ChatBridge:Register("npc_guid_parse", {
    patterns = { "GUID: (%d+)%." },
    precondition = function()
      return MangAdmin and MangAdmin.ID_Setting_Start_Read
        and MangAdmin:ID_Setting_Start_Read() and MangAdmin:ID_Setting_Start_Read() ~= 0
    end,
    handler = function(text, frame, guid)
      MangAdmin:ID_Setting_Start_Write(0)
      MangAdmin:ID_Setting_Write(0, guid)
      ma_NPC_guidbutton:SetText(guid)
      MangAdmin:LogAction("NPC_GUID_Get id "..guid..".")
      return true, shouldSuppress()
    end,
    priority = 12,
  })

  -- NPC Entry ID parsing
  ChatBridge:Register("npc_entry_parse", {
    patterns = { "Entry: (%d+)%." },
    precondition = function()
      return MangAdmin and MangAdmin.ID_Setting_Start_Read
        and MangAdmin:ID_Setting_Start_Read() and MangAdmin:ID_Setting_Start_Read() ~= 0
    end,
    handler = function(text, frame, entryId)
      MangAdmin:ID_Setting_Write(1, entryId)
      ma_NPC_idbutton:SetText(entryId)
      MangAdmin:LogAction("NPC_EntryID_Get id "..entryId..".")
      return true, shouldSuppress()
    end,
    priority = 13,
  })

  -- NPC DisplayID parsing
  ChatBridge:Register("npc_displayid_parse", {
    patterns = { "DisplayID: (%d+)" },
    precondition = function()
      return MangAdmin and MangAdmin.ID_Setting_Start_Read
        and MangAdmin:ID_Setting_Start_Read() and MangAdmin:ID_Setting_Start_Read() ~= 0
    end,
    handler = function(text, frame, displayId)
      if ma_npcdisplayid then
        ma_npcdisplayid:SetText(displayId)
        MangAdmin:LogAction("NPC_DisplayID_Get id "..displayId..".")
      end
      return true, shouldSuppress()
    end,
    priority = 13,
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
      return true, shouldSuppress()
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
      return true, shouldSuppress()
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
      return true, shouldSuppress()
    end,
    priority = 14,
  })
end

NPCParserService:RegisterChatBridge()
