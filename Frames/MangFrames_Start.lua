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

-- Initializing dynamic frames with LUA and FrameLib
-- This script must be listed in the .toc after "MangAdmin.lua"
-- Also some variables are globally taken from MangAdmin.lua

-- Header band height (title row below tabs). Original 80; 72 trims top gap slightly.
local TOP_FRAME_HEIGHT = 72
local TOP_FRAME_TOP_OFFSET = -2
local MID_FRAME_TOP_OFFSET = -(math.abs(TOP_FRAME_TOP_OFFSET) + TOP_FRAME_HEIGHT + 1)
local MID_FRAME_HEIGHT = 355 + (80 - TOP_FRAME_HEIGHT)

-- Extra multiplier on top of the largest Blizzard header font (1.0 = no scale).
local HEADER_TITLE_SCALE = 1.55

local TITLE_FONT_CANDIDATES = {
  "QuestFont_Outline_Huge",
  "SystemFont_Shadow_Huge1",
  "GameFontHighlightHuge",
  "GameFontNormalHuge",
  "GameFontNormalLarge",
}

local function GetTitleFontName()
  for i = 1, #TITLE_FONT_CANDIDATES do
    local name = TITLE_FONT_CANDIDATES[i]
    if _G[name] then
      return name
    end
  end
  return "GameFontNormalLarge"
end

function MangAdmin:ApplyHeaderTitleStyle()
  if not ma_logotext then return end
  local fontObj = _G[GetTitleFontName()]
  local fontPath, fontSize = fontObj:GetFont()
  if not fontPath or fontPath == "" then
    fontPath = select(1, GameFontNormal:GetFont()) or STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF"
  end
  if not fontSize or fontSize < 1 then
    fontSize = 24
  end
  ma_logotext:SetFont(fontPath, fontSize, "OUTLINE")
  if ma_logotextHolder then
    ma_logotextHolder:SetScale(HEADER_TITLE_SCALE)
  end
end

function MangAdmin:CreateStartFrames()
  local transparency = {
    bg = TAConfig:GetTransparency("backgrounds"),
    btn = TAConfig:GetTransparency("buttons"),
    frm = TAConfig:GetTransparency("frames")
  }
  local color = TAConfig:GetStyleColors()

  -- [[ Main Elements ]]
  FrameLib:BuildFrame({ --Main Window Frame
    name = "ma_bgframe",
    group = "bg",
    parent = UIParent,
    texture = {
      color = {color.bg.r, color.bg.g, color.bg.b, transparency.bg}
    },
    draggable = true,
    size = {
      width = 790,
      height = 440 --Original 440
    },
    setpoint = {
      pos = "CENTER"
    },
    inherits = nil
  })

  FrameLib:BuildFrame({ --Main Window Menu Frame
    name = "ma_menubgframe",
    group = "bg",
    parent = ma_bgframe,
    texture = {
      color = {color.frm.r, color.frm.g, color.frm.b, transparency.frm}
    },
    size = {
      width = 790,
      height = 22 --Original 22
    },
    setpoint = {
      pos = "TOPLEFT",
      offY = 22,
      offX = 0
    },
    inherits = nil
  })
  -- Use the top menu bar as a reliable drag handle for the main window.
  ma_menubgframe:EnableMouse(true)
  ma_menubgframe:RegisterForDrag("LeftButton")
  ma_menubgframe:SetScript("OnDragStart", function() ma_bgframe:StartMoving() end)
  ma_menubgframe:SetScript("OnDragStop", function() ma_bgframe:StopMovingOrSizing() end)

  FrameLib:BuildFrame({ --Top Window Frame (title + session info)
    name = "ma_topframe",
    group = "bg",
    parent = ma_bgframe,
    texture = {
      color = {color.frm.r, color.frm.g, color.frm.b, transparency.frm}
    },
    size = {
      width = 790,
      height = TOP_FRAME_HEIGHT
    },
    setpoint = {
      pos = "TOP",
      offY = TOP_FRAME_TOP_OFFSET
    },
    inherits = nil
  })

  FrameLib:BuildFrame({ --Middle Main Window Frame
    name = "ma_midframe",
    group = "bg",
    parent = ma_bgframe,
    texture = {
      color = {color.frm.r, color.frm.g, color.frm.b, transparency.frm}
    },
    size = {
      width = 790,
      height = MID_FRAME_HEIGHT
    },
    setpoint = {
      pos = "TOP",
      offY = MID_FRAME_TOP_OFFSET
    },
    inherits = nil
  })

  ma_toptext = FrameLib:BuildFontString({
    name = "ma_toptext",
    group = "bg",
    parent = ma_topframe,
    text = "toptext, you should not see this!",
    setpoint = {
      pos = "BOTTOMRIGHT",
      offX = -10,
      offY = 34
    }
  })

  ma_top2text = FrameLib:BuildFontString({
    name = "ma_top2text",
    group = "bg",
    parent = ma_topframe,
    text = "toptext, you should not see this!",
    setpoint = {
      pos = "BOTTOMRIGHT",
      offX = -10,
      offY = 20
    }
  })

  ma_logotextHolder = CreateFrame("Frame", "ma_logotextHolder", ma_topframe)
  FrameLib:AddGroupFrame("bg", ma_logotextHolder)
  ma_logotextHolder:SetSize(220, 32)
  ma_logotextHolder:SetPoint("BOTTOMLEFT", ma_topframe, "BOTTOMLEFT", 6, 12)

  ma_logotext = ma_logotextHolder:CreateFontString("ma_logotext", "ARTWORK", GetTitleFontName())
  FrameLib:AddGroupFrame("bg", ma_logotext)
  ma_logotext:SetPoint("BOTTOMLEFT", ma_logotextHolder, "BOTTOMLEFT", 0, 0)
  ma_logotext:SetJustifyH("LEFT")
  MangAdmin:ApplyHeaderTitleStyle()
  ma_logotext:SetText(TAConfig:GetColorCode("labeltext").."GMAdmin|r")

end
