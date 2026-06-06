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

local ROW_COUNT  = 14
local SB_WIDTH   = 20

function MangAdmin:CreateTeleSection()
  local transparency = {
    bg = TAConfig:GetTransparency("backgrounds"),
    btn = TAConfig:GetTransparency("buttons"),
    frm = TAConfig:GetTransparency("frames")
  }
  local color = TAConfig:GetStyleColors()
  local lblColor = TAConfig:GetColorCode("labeltext")

  local function BuildRows(parentName, entryPrefix, entryWidth, rows, labels)
    for i = 1, rows do
      local entryName = entryPrefix .. i
      local sp
      if i == 1 then
        sp = { pos = "TOPLEFT", relTo = parentName, relPos = "TOPLEFT", offX = 2, offY = -2 }
      else
        sp = { pos = "TOPLEFT", relTo = entryPrefix .. (i - 1), relPos = "BOTTOMLEFT", offY = -2 }
      end

      FrameLib:BuildButton({
        name = entryName,
        group = "tele",
        parent = ma_midframe,
        setpoint = sp,
        texture = {
          name = entryName .. "_texture",
          color = {color.btn.r, color.btn.g, color.btn.b, transparency.btn}
        },
        text = labels and labels[i] or "",
        size = { width = entryWidth, height = 16 },
        script = {{"OnShow", function(self) self:RegisterForClicks("LeftButtonDown", "RightButtonDown") end}}
      })
    end
  end

  ---------------------------------------------------------------------------
  -- Column 1: Continent (fixed list, plain frame)
  ---------------------------------------------------------------------------
  local col1X = 15
  local col1W = 190

  FrameLib:BuildFontString({
    name = "ma_teleconttext",
    group = "tele",
    parent = ma_midframe,
    text = lblColor.."Continent|r",
    setpoint = { pos = "TOPLEFT", offX = col1X, offY = -10 }
  })

  FrameLib:BuildFrame({
    name = "ma_ContScrollBar",
    group = "tele",
    parent = ma_midframe,
    texture = { color = {0, 0, 0, 0.7} },
    size = { width = col1W, height = 256 },
    setpoint = { pos = "TOPLEFT", offX = col1X, offY = -30 },
  })

  local contLabels = {}
  for i, cont in ipairs(TeleContinents) do
    contLabels[i] = cont.label
  end
  BuildRows("ma_ContScrollBar", "ma_ContScrollBarEntry", col1W - 4, ROW_COUNT, contLabels)

  ---------------------------------------------------------------------------
  -- Column 2: Zone (scrollable)
  ---------------------------------------------------------------------------
  local col2X = col1X + col1W + 15
  local col2W = 195

  FrameLib:BuildFontString({
    name = "ma_telezonetext",
    group = "tele",
    parent = ma_midframe,
    text = lblColor.."Zone|r",
    setpoint = { pos = "TOPLEFT", offX = col2X, offY = -10 }
  })

  FrameLib:BuildFrame({
    name = "ma_ZoneBG",
    group = "tele",
    parent = ma_midframe,
    texture = { color = {0, 0, 0, 0.7} },
    size = { width = col2W, height = 256 },
    setpoint = { pos = "TOPLEFT", offX = col2X, offY = -30 },
  })

  FrameLib:BuildFrame({
    type = "ScrollFrame",
    name = "ma_ZoneScrollBar",
    group = "tele",
    parent = ma_midframe,
    texture = { color = {0, 0, 0, 0} },
    size = { width = col2W + SB_WIDTH, height = 224 },
    setpoint = { pos = "TOPLEFT", offX = col2X, offY = -46 },
    inherits = "FauxScrollFrameTemplate"
  })

  BuildRows("ma_ZoneBG", "ma_ZoneScrollBarEntry", col2W - 4, ROW_COUNT)

  ---------------------------------------------------------------------------
  -- Column 3: Area (scrollable, fills remaining space)
  ---------------------------------------------------------------------------
  local col3X = col2X + col2W + 35
  local col3W = 755 - col3X

  FrameLib:BuildFontString({
    name = "ma_telesubzonetext",
    group = "tele",
    parent = ma_midframe,
    text = lblColor.."Area|r",
    setpoint = { pos = "TOPLEFT", offX = col3X, offY = -10 }
  })

  FrameLib:BuildFrame({
    name = "ma_SubzoneBG",
    group = "tele",
    parent = ma_midframe,
    texture = { color = {0, 0, 0, 0.7} },
    size = { width = col3W, height = 256 },
    setpoint = { pos = "TOPLEFT", offX = col3X, offY = -30 },
  })

  FrameLib:BuildFrame({
    type = "ScrollFrame",
    name = "ma_SubzoneScrollBar",
    group = "tele",
    parent = ma_midframe,
    texture = { color = {0, 0, 0, 0} },
    size = { width = col3W + SB_WIDTH, height = 224 },
    setpoint = { pos = "TOPLEFT", offX = col3X, offY = -46 },
    inherits = "FauxScrollFrameTemplate"
  })

  BuildRows("ma_SubzoneBG", "ma_SubzoneScrollBarEntry", col3W - 4, ROW_COUNT)

  ---------------------------------------------------------------------------
  -- Style scrollbar tracks so they blend with their parent frames
  ---------------------------------------------------------------------------
  local SB_OFFSET = 1
  local scrollbars = { "ma_ZoneScrollBarScrollBar", "ma_SubzoneScrollBarScrollBar" }
  for _, sbName in ipairs(scrollbars) do
    local sb = getglobal(sbName)
    if sb then
      sb:ClearAllPoints()
      sb:SetPoint("TOPRIGHT", sb:GetParent(), "TOPRIGHT", SB_OFFSET, 0)
      sb:SetPoint("BOTTOMRIGHT", sb:GetParent(), "BOTTOMRIGHT", SB_OFFSET, 0)

      local bg = sb:CreateTexture(nil, "BACKGROUND")
      bg:SetTexture(0, 0, 0, 0.5)
      bg:SetPoint("TOPLEFT", sb, "TOPLEFT", -5, 17)
      bg:SetPoint("BOTTOMRIGHT", sb, "BOTTOMRIGHT", 0, -17)
    end
  end

  ---------------------------------------------------------------------------
  -- Restyle rows: light font, no solid texture, config-driven highlight
  ---------------------------------------------------------------------------
  local lightFont = _G.GMAdminFontHighlight or GameFontHighlight
  local dimFont   = _G.GMAdminFontDisable or GameFontDisable
  local dr, dg, db = TAConfig:GetColor("datarows")

  local prefixes = {
    { name = "ma_ContScrollBarEntry",    count = ROW_COUNT },
    { name = "ma_ZoneScrollBarEntry",    count = ROW_COUNT },
    { name = "ma_SubzoneScrollBarEntry", count = ROW_COUNT },
  }

  for _, grp in ipairs(prefixes) do
    for i = 1, grp.count do
      local row = getglobal(grp.name .. i)
      if row then
        row:SetNormalFontObject(lightFont)
        row:SetHighlightFontObject(lightFont)
        row:SetDisabledFontObject(dimFont)

        local tex = getglobal(grp.name .. i .. "_texture")
        if tex then tex:Hide() end

        local hltex = row:CreateTexture(nil, "HIGHLIGHT")
        hltex:SetTexture(dr, dg, db, 0.3)
        hltex:SetAllPoints(row)
      end
    end
  end

  ---------------------------------------------------------------------------
  -- Bottom row: Search DB / Custom buttons + Add Custom location controls
  ---------------------------------------------------------------------------
  local bottomY = -305

  FrameLib:BuildButton({
    name = "ma_tele_searchbtn",
    group = "tele",
    parent = ma_midframe,
    setpoint = { pos = "TOPLEFT", offX = col1X, offY = bottomY },
    texture = {
      name = "ma_tele_searchbtn_texture",
      color = {color.btn.r, color.btn.g, color.btn.b, transparency.btn}
    },
    text = "Search DB",
    size = { width = 80, height = 22 },
  })

  FrameLib:BuildButton({
    name = "ma_tele_custombtn",
    group = "tele",
    parent = ma_midframe,
    setpoint = { pos = "TOPLEFT", offX = col1X + 85, offY = bottomY },
    texture = {
      name = "ma_tele_custombtn_texture",
      color = {color.btn.r, color.btn.g, color.btn.b, transparency.btn}
    },
    text = "Custom",
    size = { width = 70, height = 22 },
  })

  FrameLib:BuildButton({
    name = "ma_tele_recorderbtn",
    group = "tele",
    parent = ma_midframe,
    setpoint = { pos = "TOPLEFT", offX = col1X + 160, offY = bottomY },
    texture = {
      name = "ma_tele_recorderbtn_texture",
      color = {color.btn.r, color.btn.g, color.btn.b, transparency.btn}
    },
    text = "Recorder",
    size = { width = 70, height = 22 },
  })

  FrameLib:BuildFontString({
    name = "ma_tele_customlabel",
    group = "tele",
    parent = ma_midframe,
    text = lblColor.."Name:|r",
    setpoint = { pos = "TOPLEFT", offX = 265, offY = bottomY - 4 }
  })

  FrameLib:BuildFrame({
    type = "EditBox",
    name = "ma_tele_customnamebox",
    group = "tele",
    parent = ma_midframe,
    size = { width = 330, height = 22 },
    setpoint = { pos = "TOPLEFT", offX = 310, offY = bottomY },
    inherits = "InputBoxTemplate"
  })

  FrameLib:BuildButton({
    name = "ma_tele_addcustombtn",
    group = "tele",
    parent = ma_midframe,
    setpoint = { pos = "TOPLEFT", offX = 660, offY = bottomY },
    texture = {
      name = "ma_tele_addcustombtn_texture",
      color = {color.btn.r, color.btn.g, color.btn.b, transparency.btn}
    },
    text = "Save Custom",
    size = { width = 115, height = 22 },
  })
end
