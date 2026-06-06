-------------------------------------------------------------------------------------------------------------
--
-- GMAdmin
-- Shared list rendering/styling helpers for FauxScroll-style row lists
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

ListViewService = ListViewService or {}

local function NormalizeColorComponent(v)
  v = tonumber(v) or 0
  if v > 1 then return v / 255 end
  return v
end

local function GetOrCreateRowTexture(row)
  if not row then return nil end
  if not row._maListBg then
    row._maListBg = row:CreateTexture(nil, "BACKGROUND")
    row._maListBg:SetAllPoints(row)
  end
  return row._maListBg
end

local function ClearForeignRowTextures(row, keepTexture)
  if not row or not row.GetRegions then return end
  local regionCount = select("#", row:GetRegions())
  for i = 1, regionCount do
    local region = select(i, row:GetRegions())
    if region and region.GetObjectType and region:GetObjectType() == "Texture" and region ~= keepTexture then
      region:SetTexture(nil)
      region:Hide()
    end
  end
end

function ListViewService:StyleRow(row)
  if not row then return end

  row:SetNormalTexture(nil)
  row:SetDisabledTexture(nil)
  row:SetHighlightTexture(nil)
  row:SetPushedTexture(nil)
  row:SetButtonState("NORMAL")
  row:Enable()
  if row.GetNormalTexture and row:GetNormalTexture() then row:GetNormalTexture():Hide() end
  if row.GetDisabledTexture and row:GetDisabledTexture() then row:GetDisabledTexture():Hide() end
  if row.GetHighlightTexture and row:GetHighlightTexture() then row:GetHighlightTexture():Hide() end
  if row.GetPushedTexture and row:GetPushedTexture() then row:GetPushedTexture():Hide() end
  -- Row text is "data" text, tracks the valuetext slot (originally GameFontHighlight white).
  local tr, tg, tb = 1, 1, 1
  if TAConfig and TAConfig.GetColor then
    tr, tg, tb = TAConfig:GetColor("valuetext")
  end
  if row.SetNormalTextColor then row:SetNormalTextColor(tr, tg, tb) end
  if row.SetHighlightTextColor then row:SetHighlightTextColor(tr, tg, tb) end
  if row.SetDisabledTextColor then row:SetDisabledTextColor(tr, tg, tb) end

  if row.GetName then
    local legacy = getglobal(row:GetName().."_texture")
    if legacy then
      legacy:SetTexture(nil)
      legacy:Hide()
    end
  end

  local fs = row:GetFontString()
  if fs then
    fs:SetTextColor(tr, tg, tb)
  end

  local tex = GetOrCreateRowTexture(row)
  ClearForeignRowTextures(row, tex)
  if tex then
    local br, bg, bb, alpha
    if TAConfig and TAConfig.GetColor then
      br, bg, bb = TAConfig:GetColor("buttons")
      alpha = TAConfig:GetTransparency("buttons")
    elseif MangAdmin and MangAdmin.db and MangAdmin.db.account and MangAdmin.db.account.style then
      local btnColor = MangAdmin.db.account.style.color.buttons
      br = NormalizeColorComponent(btnColor.r)
      bg = NormalizeColorComponent(btnColor.g)
      bb = NormalizeColorComponent(btnColor.b)
      alpha = MangAdmin.db.account.style.transparency.buttons
    else
      br, bg, bb, alpha = 0.13, 0.64, 0.82, 1.0
    end
    tex:SetTexture(br, bg, bb, alpha)
    tex:SetBlendMode("BLEND")
    tex:SetAlpha(alpha)
    tex:SetAllPoints(row)
    tex:Show()
  end
end

function ListViewService:ApplyStyleToPrefix(rowPrefix, rowCount)
  for i = 1, rowCount do
    local row = getglobal(rowPrefix..i)
    self:StyleRow(row)
  end
end

function ListViewService:HideRows(rowPrefix, rowCount)
  for i = 1, rowCount do
    local row = getglobal(rowPrefix..i)
    if row then row:Hide() end
  end
end

function ListViewService:RenderFauxScrollList(config)
  local scrollFrame = config.scrollFrame
  local rowPrefix = config.rowPrefix
  local rowCount = config.rowCount or 12
  local rowHeight = config.rowHeight or 16
  local items = config.items or {}
  local count = #items
  local noDataText = config.noDataText or ""
  local getText = config.getText
  local onClick = config.onClick

  FauxScrollFrame_Update(scrollFrame, count > 0 and count or rowCount, rowCount, rowHeight)
  local offset = FauxScrollFrame_GetOffset(scrollFrame)

  if count == 0 then
    for line = 1, rowCount do
      local row = getglobal(rowPrefix..line)
      if row then
        self:StyleRow(row)
        row:SetScript("OnClick", nil)
        if line == 1 and noDataText ~= "" then
          row:SetText(noDataText)
          row:Disable()
          row:Show()
        else
          row:Hide()
        end
      end
    end
    return
  end

  for line = 1, rowCount do
    local row = getglobal(rowPrefix..line)
    if row then
      self:StyleRow(row)
      local idx = line + offset
      if idx <= count then
        local item = items[idx]
        if getText then
          row:SetText(getText(item, idx) or "")
        else
          row:SetText(tostring(item or ""))
        end
        if onClick then
          row:SetScript("OnClick", function() onClick(item, idx) end)
        else
          row:SetScript("OnClick", nil)
        end
        row:Show()
      else
        row:SetScript("OnClick", nil)
        row:Hide()
      end
    end
  end
end
