-------------------------------------------------------------------------------------------------------------
--
-- TrinityAdmin Version 3.x
-- Core/StyleManager.lua - Style toggle functions (extracted from GMAdmin.lua)
--
-- Manages transparency, tooltip, and minimenu visibility toggles.
-- Also includes CheckButton initialization and NoResults display helpers.
--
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

function MangAdmin:NoResults(var)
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
  elseif var == "search" then
    ma_srch_resulttext:SetText(Locale["searchResults"].."0")
    local rows = SearchService and SearchService.INLINE_ROWS or 8
    FauxScrollFrame_Update(ma_srch_scrollbar, rows, rows, 40)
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
      if line == 1 then
        row:SetText(Locale["tt_SearchDefault"])
      else
        row:SetText("")
      end
      local rowTex = getglobal("ma_srch_row"..line.."_texture")
      if rowTex then
        local dr, dg, db = TAConfig:GetColor("datarows")
        rowTex:SetDrawLayer("ARTWORK")
        rowTex:SetTexture(dr, dg, db, 0.4)
      end
      row:Show()
    end
  elseif var == "favorites" then
    ma_srch_resulttext:SetText(Locale["favoriteResults"].."0")
    local rows = SearchService and SearchService.INLINE_ROWS or 8
    FauxScrollFrame_Update(ma_srch_scrollbar, rows, rows, 40)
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
      if line == 1 then
        row:SetText(Locale["ma_NoFavorites"])
      else
        row:SetText("")
      end
      local rowTex = getglobal("ma_srch_row"..line.."_texture")
      if rowTex then
        local dr, dg, db = TAConfig:GetColor("datarows")
        rowTex:SetDrawLayer("ARTWORK")
        rowTex:SetTexture(dr, dg, db, 0.4)
      end
      row:Show()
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
