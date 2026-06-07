-------------------------------------------------------------------------------------------------------------
--
-- GMAdmin
-- Services/LookupParserService.lua - ChatBridge handlers for .lookup result parsing
--
-- Migrated from the legacy AddMessage search-dispatch block in GMAdmin.lua.
-- Each entity type registers its own pattern via the SearchService type registry.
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

LookupParserService = LookupParserService or {}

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
    { requestKey = "event",    pattern = "ma_GmatchEvent",      bufferKey = "events",    idField = "evId",  nameField = "evName"  },
  }

  local function lookupCollectingActive()
    local req = MangAdmin and MangAdmin.db and MangAdmin.db.char and MangAdmin.db.char.requests
    if not req or not req.toggle then return false end
    for _, lt in ipairs(lookupTypes) do
      if req[lt.requestKey] then return true end
    end
    return false
  end

  local function lookupStreamingActive()
    return SearchService and SearchService._lookupStreaming and lookupCollectingActive()
  end

  local function insertLookupEntry(lt, id, name)
    local entry = { checked = false }
    if lt.idField then entry[lt.idField] = id end
    entry[lt.nameField] = name or id
    if lt.requestKey == "event" and ServerService and ServerService.IsEventActive then
      entry.isActive = ServerService:IsEventActive(id)
    end
    table.insert(MangAdmin.db.account.buffer[lt.bufferKey], entry)
  end

  for _, lt in ipairs(lookupTypes) do
    local patStr = Strings[lt.pattern]
    if patStr then
      ChatBridge:Register("lookup_"..lt.requestKey, {
        patterns = { patStr },
        useRawText = true,
        precondition = function()
          return MangAdmin and MangAdmin.db and MangAdmin.db.char
            and MangAdmin.db.char.requests and MangAdmin.db.char.requests.toggle
            and MangAdmin.db.char.requests[lt.requestKey]
        end,
        handler = function(text, frame)
          local inserted = false
          for id, name in string.gmatch(text, patStr) do
            insertLookupEntry(lt, id, name)
            inserted = true
          end
          if inserted then
            SearchService.schedulePopupScrollUpdate()
            return true, true
          end
          return false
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
        return true, true
      end,
      priority = 25,
    })
  end

  ChatBridge:Register("lookup_suppress_misc", {
    patterns = { "(.-)" },
    precondition = lookupStreamingActive,
    handler = function()
      return true, true
    end,
    priority = 26,
  })

  ChatBridge:Register("lookup_none", {
    patterns = {
      "No .- found",
      "Couldn't find any .-",
    },
    precondition = lookupCollectingActive,
    handler = function(text)
      local cleanText = text or ""
      cleanText = string.gsub(cleanText, "|c%x%x%x%x%x%x%x%x", "")
      cleanText = string.gsub(cleanText, "|r", "")
      cleanText = string.gsub(cleanText, "|H.-|h(.-)|h", "%1")
      cleanText = string.gsub(cleanText, "^%s+", "")
      cleanText = string.gsub(cleanText, "%s+$", "")
      MangAdmin:NoResults("search", cleanText)
      if SearchService and SearchService.flushPopupScrollUpdate then
        SearchService.flushPopupScrollUpdate()
      end
      return true, true
    end,
    priority = 24,
  })
end

LookupParserService:RegisterChatBridge()
