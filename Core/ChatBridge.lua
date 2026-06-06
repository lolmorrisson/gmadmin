-------------------------------------------------------------------------------------------------------------
--
-- GMAdmin
-- Core/ChatBridge.lua - Pattern-based message router for server chat parsing
--
-- Services register their own message patterns here instead of everything
-- living in one giant AddMessage function. The bridge iterates registered
-- handlers by priority; each handler returns (handled, suppress) to control
-- whether the message is consumed or passed through to the chat frame.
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

ChatBridge = ChatBridge or {}
ChatBridge.handlers = {}
ChatBridge._sorted = false

function ChatBridge.shouldSuppress()
  if MangAdmin and MangAdmin.db and MangAdmin.db.account and MangAdmin.db.account.style then
    return not MangAdmin.db.account.style.showchat
  end
  return true
end

-------------------------------------------------------------------------------------------------------------
-- Handler Registration
--
-- name        : unique string identifier for debugging
-- config keys :
--   patterns    : array of Lua string patterns to test against the message text
--   handler     : function(text, frame, ...) -> handled, suppress
--                   handled  = true means this handler claimed the message
--                   suppress = true means don't show the message in chat at all
--                 The varargs are the captures from the first matching pattern.
--   priority    : number (lower = checked first). Default 50.
--   primaryOnly : if true, only fire on the primary chat frame (ChatFrame1).
--                 Default true because most server messages only matter there.
--   precondition: optional function() -> bool. If provided and returns false,
--                 this handler is skipped entirely (useful for request-gated
--                 parsing like ticket or search flows).
-------------------------------------------------------------------------------------------------------------

function ChatBridge:Register(name, config)
  local entry = {
    name = name,
    patterns = config.patterns or {},
    handler = config.handler,
    priority = config.priority or 50,
    primaryOnly = config.primaryOnly ~= false,
    precondition = config.precondition,
    useRawText = config.useRawText or false,
  }
  table.insert(self.handlers, entry)
  self._sorted = false
end

function ChatBridge:Unregister(name)
  for i = #self.handlers, 1, -1 do
    if self.handlers[i].name == name then
      table.remove(self.handlers, i)
    end
  end
end

local function sortHandlers(a, b)
  return a.priority < b.priority
end

-------------------------------------------------------------------------------------------------------------
-- Route a message through all registered handlers.
--
-- Returns: handled (bool), suppress (bool)
--   handled  = at least one handler claimed the message
--   suppress = the handler wants the message hidden from chat entirely
--
-- If no handler matches, both are false and the caller should pass through
-- to the original AddMessage (with linkifier etc.).
-------------------------------------------------------------------------------------------------------------

function ChatBridge:Route(frame, text, r, g, b, id)
  if not self._sorted then
    table.sort(self.handlers, sortHandlers)
    self._sorted = true
  end

  local isPrimary = (frame == DEFAULT_CHAT_FRAME)
    or (frame and frame.GetName and frame:GetName() == "ChatFrame1")

  -- Strip WoW formatting so patterns match plain text
  local cleanText = text
  if cleanText then
    cleanText = string.gsub(cleanText, "|c%x%x%x%x%x%x%x%x", "")
    cleanText = string.gsub(cleanText, "|r", "")
    cleanText = string.gsub(cleanText, "|H.-|h(.-)|h", "%1")
  end

  for _, entry in ipairs(self.handlers) do
    if (not entry.primaryOnly) or isPrimary then
      local passedPrecondition = true
      if entry.precondition then
        passedPrecondition = entry.precondition()
      end

      if passedPrecondition then
        local matchText = entry.useRawText and text or cleanText
        for _, pattern in ipairs(entry.patterns) do
          local captures = { string.match(matchText, pattern) }
          if captures[1] ~= nil then
            local ok, handled, suppress = pcall(entry.handler, text, frame, unpack(captures))
            if not ok then
              if MangAdmin and MangAdmin.LogAction then
                MangAdmin:LogAction("ChatBridge error in '"..entry.name.."': "..(handled or "unknown"))
              end
            elseif handled then
              if not self.shouldSuppress() then suppress = false end
              return true, suppress or false
            end
            break
          end
        end
      end
    end
  end

  return false, false
end

-------------------------------------------------------------------------------------------------------------
-- Debugging helper: list registered handlers
-------------------------------------------------------------------------------------------------------------

function ChatBridge:DumpHandlers()
  if not MangAdmin or not MangAdmin.LogAction then return end
  MangAdmin:LogAction("ChatBridge: "..#self.handlers.." registered handlers:")
  for i, entry in ipairs(self.handlers) do
    MangAdmin:LogAction("  ["..i.."] "..entry.name.." (priority "..entry.priority..")")
  end
end
