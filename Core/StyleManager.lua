-------------------------------------------------------------------------------------------------------------
--
-- GMAdmin
-- Core/StyleManager.lua - Style toggle functions (extracted from GMAdmin.lua)
--
-- Manages transparency, tooltip, and minimenu visibility toggles.
-- Also includes CheckButton initialization and NoResults display helpers.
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

function MangAdmin:ToggleTransparency()
  if self.db.account.style.transparency.backgrounds < 1.0 then
    self.db.account.style.transparency.backgrounds = 1.0
  else
    self.db.account.style.transparency.backgrounds = 0.5
  end
  ReloadUI()
end

function MangAdmin:ChangeTransparency(element)
  if element == "frames" then
    MangAdmin.db.account.style.transparency.frames = string.format("%.2f", ma_frmtrslider:GetValue())
  elseif element == "buttons" then
    MangAdmin.db.account.style.transparency.buttons = string.format("%.2f", ma_btntrslider:GetValue())
  end
end

function MangAdmin:ToggleTooltips()
  if self.db.account.style.showtooltips then
    self.db.account.style.showtooltips = false
  else
    self.db.account.style.showtooltips = true
  end
  ReloadUI()
end

function MangAdmin:ToggleMinimenu()
  if self.db.account.style.showminimenu then
    self.db.account.style.showminimenu = false
  else
    self.db.account.style.showminimenu = true
  end
  ReloadUI()
end

function MangAdmin:InitCheckButtons()
  if self.db.account.style.transparency.backgrounds < 1.0 then
    ma_checktransparencybutton:SetChecked(true)
  else
    ma_checktransparencybutton:SetChecked(false)
  end
  ma_instantkillbutton:SetChecked(self.db.char.instantKillMode)
  ma_checklocalsearchstringsbutton:SetChecked(self.db.account.localesearchstring)
  ma_showminimenubutton:SetChecked(self.db.account.style.showminimenu)
  ma_showtooltipsbutton:SetChecked(self.db.account.style.showtooltips)
  ma_showchatoutputbutton:SetChecked(self.db.account.style.showchat)
  if ma_whofilterbotsbutton then
    ma_whofilterbotsbutton:SetChecked(self.db.account.who and self.db.account.who.filterBots)
  end
  if ma_whoshowgmsbutton then
    ma_whoshowgmsbutton:SetChecked(self.db.account.who and self.db.account.who.showGMsOnly)
  end
  local dp = MangAdmin.db.account.style.delayparam
  if dp == nil or dp == "" then dp = "4000" end
  ma_delayparam:SetText(dp)
end

function MangAdmin:NoResults(var, customText)
  if var == "ticket" then
    self:LogAction(Locale["ma_TicketsNoTickets"])
    FauxScrollFrame_Update(ma_ZoneScrollBar, 12, 12, 30)
    for line = 1, 12 do
      getglobal("ma_ZoneScrollBarEntry"..line):Disable()
      if line == 1 then
        getglobal("ma_ZoneScrollBarEntry"..line):SetText(Locale["ma_TicketsNoTickets"])
        getglobal("ma_ZoneScrollBarEntry"..line):Show()
      else
        getglobal("ma_ZoneScrollBarEntry"..line):Hide()
      end
    end
  elseif var == "search" or var == "favorites" then
    if var == "search" then
      ma_srch_resulttext:SetText(Locale["searchResults"].."0")
    else
      ma_srch_resulttext:SetText(Locale["favoriteResults"].."0")
    end
    local rows = SearchService and SearchService.INLINE_ROWS or 8
    FauxScrollFrame_Update(ma_srch_scrollbar, 0, rows, 40)
    local hintText = customText
    if not hintText or hintText == "" then
      hintText = (var == "search") and Locale["tt_SearchDefault"] or Locale["ma_NoFavorites"]
    end
    local displayRow = 1
    local centerMessage = (customText and customText ~= "")
    if centerMessage then
      displayRow = math.ceil(rows / 2)
    end
    for line = 1, rows do
      getglobal("ma_srch_icon"..line):Hide()
      getglobal("ma_srch_row"..line.."chk"):Disable()
      getglobal("ma_srch_row"..line.."chk"):Hide()
      local startBtn = getglobal("ma_srch_start"..line)
      local stopBtn = getglobal("ma_srch_stop"..line)
      if startBtn then startBtn:Hide() end
      if stopBtn then stopBtn:Hide() end
      local row = getglobal("ma_srch_row"..line)
      row:Disable()
      if line == displayRow then
        row:SetText(hintText)
        local fs = row.GetFontString and row:GetFontString()
        if fs then
          fs:SetJustifyH(centerMessage and "CENTER" or "LEFT")
        end
        local rowTex = getglobal("ma_srch_row"..line.."_texture")
        if rowTex then
          local dr, dg, db = TAConfig:GetColor("datarows")
          rowTex:SetDrawLayer("ARTWORK")
          rowTex:SetTexture(dr, dg, db, centerMessage and 0 or 0.4)
        end
        row:Show()
      else
        row:SetText("")
        row:Hide()
      end
    end
  elseif var == "zones" then
    FauxScrollFrame_Update(ma_ZoneScrollBar, 12, 12, 16)
    for line = 1, 12 do
      getglobal("ma_ZoneScrollBarEntry"..line):Disable()
      if line == 1 then
        getglobal("ma_ZoneScrollBarEntry"..line):SetText(Locale["ma_NoZones"])
        getglobal("ma_ZoneScrollBarEntry"..line):Show()
      else
        getglobal("ma_ZoneScrollBarEntry"..line):Hide()
      end
    end
  elseif var == "subzones" then
    FauxScrollFrame_Update(ma_SubzoneScrollBar, 12, 12, 16)
    for line = 1, 12 do
      getglobal("ma_SubzoneScrollBarEntry"..line):Disable()
      if line == 1 then
        getglobal("ma_SubzoneScrollBarEntry"..line):SetText(Locale["ma_NoSubZones"])
        getglobal("ma_SubzoneScrollBarEntry"..line):Show()
      else
        getglobal("ma_SubzoneScrollBarEntry"..line):Hide()
      end
    end
  end
end
