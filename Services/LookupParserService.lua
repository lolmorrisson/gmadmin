-------------------------------------------------------------------------------------------------------------
--
-- TrinityAdmin Version 3.x
-- Services/LookupParserService.lua - ChatBridge handlers for .lookup result parsing
--
-- Migrated from the legacy AddMessage search-dispatch block in GMAdmin.lua.
-- Each entity type registers its own pattern via the SearchService type registry.
--
-------------------------------------------------------------------------------------------------------------

LookupParserService = LookupParserService or {}

local function shouldSuppress()
  if MangAdmin and MangAdmin.db and MangAdmin.db.account and MangAdmin.db.account.style then
    return not MangAdmin.db.account.style.showchat
  end
  return true
end

function LookupParserService:RegisterChatBridge()
  if not ChatBridge or not ChatBridge.Register then return end
  if not Strings then return end

  local lookupTypes = {
    { requestKey = "item",     pattern = "ma_GmatchItem",       bufferKey = "items",     idField = "itId",  nameField = "itName"  },
    { requestKey = "itemset",  pattern = "ma_GmatchItemSet",    bufferKey = "itemsets",  idField = "isId",  nameField = "isName"  },
    { requestKey = "spell",    pattern = "ma_GmatchSpell",      bufferKey = "spells",    idField = "spId",  nameField = "spName"  },
    { requestKey = "skill",    pattern = "ma_GmatchSkill",      bufferKey = "skills",    idField = "skId",  nameField = "skName"  },
    { requestKey = "quest",    pattern = "ma_GmatchQuest",      bufferKey = "quests",    idField = "qsId",  nameField = "qsName"  },
    { requestKey = "creature", pattern = "ma_GmatchCreature",   bufferKey = "creatures", idField = "crId",  nameField = "crName"  },
    { requestKey = "object",   pattern = "ma_GmatchGameObject", bufferKey = "objects",   idField = "objId", nameField = "objName" },
    { requestKey = "tele",     pattern = "ma_GmatchTele",       bufferKey = "teles",     idField = nil,     nameField = "tName"   },
  }

  for _, lt in ipairs(lookupTypes) do
    local patStr = Strings[lt.pattern]
    if patStr then
      ChatBridge:Register("lookup_"..lt.requestKey, {
        patterns = { patStr },
        precondition = function()
          return MangAdmin and MangAdmin.db and MangAdmin.db.char
            and MangAdmin.db.char.requests and MangAdmin.db.char.requests.toggle
            and MangAdmin.db.char.requests[lt.requestKey]
        end,
        handler = function(text, frame, id, name)
          local entry = { checked = false }
          if lt.idField then entry[lt.idField] = id end
          entry[lt.nameField] = name or id

          table.insert(MangAdmin.db.account.buffer[lt.bufferKey], entry)

          -- Cache item info for tooltips
          if lt.requestKey == "item" and id then
            local itemName = GetItemInfo(id)
            if not itemName then
              GameTooltip:SetOwner(ma_popupframe, "ANCHOR_RIGHT")
              GameTooltip:SetHyperlink("item:"..id..":0:0:0:0:0:0:0")
              GameTooltip:Hide()
            end
          end

          PopupScrollUpdate()
          return true, shouldSuppress()
        end,
        priority = 25,
      })
    end
  end

  -- Tele "found" suppression line
  local teleFoundPat = Strings["ma_GmatchTeleFound"]
  if teleFoundPat then
    ChatBridge:Register("lookup_tele_found", {
      patterns = { teleFoundPat },
      precondition = function()
        return MangAdmin and MangAdmin.db and MangAdmin.db.char
          and MangAdmin.db.char.requests and MangAdmin.db.char.requests.toggle
          and MangAdmin.db.char.requests.tele
      end,
      handler = function()
        return true, shouldSuppress()
      end,
      priority = 25,
    })
  end
end

LookupParserService:RegisterChatBridge()
