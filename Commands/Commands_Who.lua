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

local WHO_ROW_COUNT = 15
local WHO_ROW_HEIGHT = 16

StaticPopupDialogs["GMADMIN_CONFIRM_CHAR_DELETE"] = {
  text = "Permanently delete this character?\n\nThis cannot be undone.",
  button1 = "Delete",
  button2 = "Cancel",
  OnAccept = function()
    local name = ma_who and ma_who:GetText() or ""
    MangAdmin:ChatMsg(".character delete "..name)
    MangAdmin:LogAction("Character delete requested: "..name)
  end,
  timeout = 0,
  whileDead = true,
  hideOnEscape = true,
}

StaticPopupDialogs["GMADMIN_CONFIRM_PERM_BAN"] = {
  text = "Permanently ban this character?\n\nThis cannot be undone.",
  button1 = "Ban",
  button2 = "Cancel",
  OnAccept = function()
    local name = ma_who and ma_who:GetText() or ""
    MangAdmin:ChatMsg(".ban character "..name.." -1d Permanent ban by GM")
    MangAdmin:LogAction("Permanent ban: "..name)
  end,
  timeout = 0,
  whileDead = true,
  hideOnEscape = true,
}

function GMCommands.WhoUpdate()
    local whoTabVisible = ma_showwhobutton and ma_showwhobutton:IsVisible()
    if not whoTabVisible then
      if ma_whoscrollframe then
        ma_whoscrollframe:Hide()
      end
      for line = 1, WHO_ROW_COUNT do
        local row = getglobal("ma_whoscrollframe"..line)
        if row then
          row:Hide()
        end
      end
      return
    end
    local whoDisplayBuffer = {}
    if WhoService and WhoService.GetDisplayBuffer then
      whoDisplayBuffer = WhoService:GetDisplayBuffer()
    else
      local filterBots = true
      if MangAdmin and MangAdmin.db and MangAdmin.db.account and MangAdmin.db.account.who and MangAdmin.db.account.who.filterBots ~= nil then
        filterBots = MangAdmin.db.account.who.filterBots
      end
      if MangAdmin and MangAdmin.db and MangAdmin.db.account and MangAdmin.db.account.buffer and MangAdmin.db.account.buffer.who then
        for _, object in ipairs(MangAdmin.db.account.buffer.who) do
          local botNumber = tonumber(string.match(object["tAcc"] or "", "^BOT(%d+)$"))
          local isBot = botNumber ~= nil and botNumber >= 1 and botNumber <= 50
          if (not filterBots) or (not isBot) then
            table.insert(whoDisplayBuffer, object)
          end
        end
      end
    end
    local whoCount = #whoDisplayBuffer
    if whoCount > 0 then
      ma_whoscrollframe1:SetText("Loading")
      local lineplusoffset
      local line
      FauxScrollFrame_Update(ma_whoscrollframe, whoCount, WHO_ROW_COUNT, WHO_ROW_HEIGHT);
      for line = 1, WHO_ROW_COUNT do
        lineplusoffset = line + FauxScrollFrame_GetOffset(ma_whoscrollframe)
        if lineplusoffset <= whoCount then
          local object = whoDisplayBuffer[lineplusoffset]
          if object then
            local V = (TAConfig and TAConfig.GetColorCode and TAConfig:GetColorCode("valuetext")) or "|cffffffff"
            getglobal("ma_whoscrollframe"..line):SetText("Acct: "..V..object["tAcc"].."|r Char: "..V..object["tChar"].."|r GMLvl: "..V..object["tGMLevel"].."|r Exp: "..V..object["tExp"].."|r")
            ma_deletewhobutton:Enable()
            ma_answerwhobutton:Enable()
            ma_summonwhobutton:Enable()
            ma_gocharwhobutton:Enable()
            ma_whisperwhobutton:Enable()
            getglobal("ma_whoscrollframe"..line):SetScript("OnEnter", function() --[[Do nothing]] end)
            getglobal("ma_whoscrollframe"..line):SetScript("OnLeave", function() --[[Do nothing]] end)
            getglobal("ma_whoscrollframe"..line):SetScript("OnClick", function() WhoDetail(object["tAcc"], object["tChar"], object["tMap"], object["tZone"]) end)
            getglobal("ma_whoscrollframe"..line):Enable()
            getglobal("ma_whoscrollframe"..line):Show()
          end
        else
          getglobal("ma_whoscrollframe"..line):Hide()
        end
      end
    else
      for line = 1, WHO_ROW_COUNT do
        getglobal("ma_whoscrollframe"..line):Hide()
      end
    end
--  else
--  end
--MangAdmin.db.account.buffer.tickets = {}
--MangAdmin.db.char.requests.ticket = false
end

function GMCommands.WhoDetail(tAcc, tChar, tMap, tZone)
--     MangAdmin.db.char.requests.ticket = false
--   MangAdmin:ChatMsg(tNumber)
--     tNumber=string.gsub(tNumber, "00", "")
--   MangAdmin:ChatMsg(tNumber)
    --x = x - 1 
--    tNumber = string.match(tNumber, "%d+")
    MangAdmin:ChatMsg(".pinfo "..tChar)
    if WhoService and WhoService.SetWhoHeader then
      WhoService:SetWhoHeader(tAcc, tChar, tMap, tZone)
    else
      ma_whoid:SetText(tAcc)
      ma_who:SetText(tChar)
      local MapName=ReturnMapName(tMap)
      local AreaName=ReturnAreaName(tZone)
      ma_whowhere:SetText(MapName.."-"..AreaName)
    end
    MangAdmin:LogAction("Displaying character detail on "..tAcc..":"..tChar)
--    local ticketdetail = MangAdmin.db.account.buffer.ticketsfull
end

function GMCommands.ResetWho()
    if WhoService and WhoService.ResetBuffer then
      WhoService:ResetBuffer()
    else
      MangAdmin.db.account.buffer.who = {}
      wipe(MangAdmin.db.account.buffer.who)
      MangAdmin.db.account.buffer.who = {}
    end
    if ma_whoid then ma_whoid:SetText("") end
    if ma_who then ma_who:SetText("") end
    if ma_whowhere then ma_whowhere:SetText("") end
    if ma_whophase then ma_whophase:SetText("") end
    if ma_whodetail then ma_whodetail:SetText("") end
    if ma_whodetail2 then ma_whodetail2:SetText("") end
    if ma_whosearchbox then ma_whosearchbox:SetText("") end
    WhoUpdate()
end

function GMCommands.Who(value)
  if value == "delete" then
    MangAdmin:ChatMsg(".kick "..ma_who:GetText())
    MangAdmin:LogAction("Kicked: "..ma_who:GetText())
    ResetWho()
  elseif value == "gochar" then
    MangAdmin:ChatMsg(".appear "..ma_who:GetText())
    MangAdmin:LogAction("Appeared to player: "..ma_who:GetText())
  elseif value == "getchar" then
    MangAdmin:ChatMsg(".summon "..ma_who:GetText())
    MangAdmin:LogAction("Summoned player: "..ma_who:GetText())
  elseif value == "answer" then
    MangAdmin:TogglePopup("mail", {recipient = ma_who:GetText(), subject = ""})
  elseif value == "whisper" then
   --ChatFrame1EditBox:Show()
  -- ChatEdit_GetLastActiveWindow():Show() 
   --ChatEdit_ActivateChat(ChatEdit_GetActiveWindow());
--   ChatFrame1EditBox:Insert("/w "..ma_who:GetText().." ".. string.char(10)..string.char(13));
--   ChatEdit_FocusActiveWindow(1);
       local editbox = ChatFrame1EditBox
       if not editbox then
         -- Support for 3.3.5 and newer
         editbox = ChatEdit_GetActiveWindow()
       end 
       ChatEdit_ActivateChat(editbox);
       if editbox then
         editbox:Insert("/w "..ma_who:GetText().." ");
       end 
  elseif value == "customize" then
    MangAdmin:ChatMsg(".character customize "..ma_who:GetText())
    MangAdmin:LogAction("Forced character customize: "..ma_who:GetText())
  elseif value == "chardelete" then
    StaticPopup_Show("GMADMIN_CONFIRM_CHAR_DELETE")
  elseif value == "charrename" then
    MangAdmin:ChatMsg(".character rename "..ma_who:GetText())
    MangAdmin:LogAction("Forced character rename: "..ma_who:GetText())
  elseif value == "1dayban" then
    MangAdmin:ChatMsg(".ban character "..ma_who:GetText().." 1d 1Day ban by GM")
    MangAdmin:LogAction("1-day ban: "..ma_who:GetText())
  elseif value == "permban" then
    StaticPopup_Show("GMADMIN_CONFIRM_PERM_BAN")
  elseif value == "jaila" then
    cname=ma_who:GetText()
    MangAdmin:ChatMsg(".tele name "..cname.." ma_AllianceJail")
    MangAdmin:LogAction("Jailed player "..cname..".")
    MangAdmin:ChatMsg(".notify "..cname.." has been found guilty and jailed.")
  elseif value == "jailh" then
    cname=ma_who:GetText()
    MangAdmin:ChatMsg(".tele name "..cname.." ma_HordeJail")
    MangAdmin:LogAction("Jailed player "..cname..".")
    MangAdmin:ChatMsg(".notify "..cname.." has been found guilty and jailed.")
  elseif value == "unjail" then
    cname=ma_who:GetText()
    MangAdmin:ChatMsg(".recall "..cname)
    MangAdmin:LogAction("UnJailed player "..cname..".")
    MangAdmin:ChatMsg(".notify "..cname.." has been pardoned and released from jail.")
  
  
  end




end

-- Global aliases for backwards compatibility with FunctionInit.lua
WhoUpdate = GMCommands.WhoUpdate
WhoDetail = GMCommands.WhoDetail
ResetWho = GMCommands.ResetWho
Who = GMCommands.Who
