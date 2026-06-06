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
-- This script must be listed in the .toc after "MangFrames_Tabs.lua"
-- Also some variables are globally taken from MangAdmin.lua

function MangAdmin:CreateLookupButtons()
  local transparency = {
    bg = TAConfig:GetTransparency("backgrounds"),
    btn = TAConfig:GetTransparency("buttons"),
    frm = TAConfig:GetTransparency("frames")
  }
  local color = TAConfig:GetStyleColors()

  local function BtnTex()
    return {color = {color.btn.r, color.btn.g, color.btn.b, transparency.btn}}
  end

  ---------------------------------------------------------------------------
  -- LEFT COLUMN: search type buttons (120px wide, stacked vertically)
  ---------------------------------------------------------------------------
  FrameLib:BuildFontString({
    name = "ma_srch_typelabel",
    group = "search",
    parent = ma_midframe,
    text = "Search for:",
    setpoint = { pos = "TOPLEFT", offX = 35, offY = -11 }
  })

  local typeButtons = {
    { name = "ma_itembutton",       text = Locale["ma_ItemButton"],       offY = -32  },
    { name = "ma_itemsetbutton",    text = Locale["ma_ItemSetButton"],    offY = -56  },
    { name = "ma_spellbutton",      text = Locale["ma_SpellButton"],      offY = -80  },
    { name = "ma_skillbutton",      text = Locale["ma_SkillButton"],      offY = -104 },
    { name = "ma_questbutton",      text = Locale["ma_QuestButton"],      offY = -128 },
    { name = "ma_creaturebutton",   text = Locale["ma_CreatureButton"],   offY = -152 },
    { name = "ma_objectbutton",     text = Locale["ma_ObjectButton"],     offY = -176 },
    { name = "ma_telesearchbutton", text = Locale["ma_TeleSearchButton"], offY = -200 },
    { name = "ma_eventbutton",      text = Locale["ma_EventButton"],      offY = -224 },
  }

  for _, btn in ipairs(typeButtons) do
    FrameLib:BuildButton({
      name = btn.name,
      group = "search",
      parent = ma_midframe,
      texture = {
        name = btn.name.."_texture",
        color = {color.btn.r, color.btn.g, color.btn.b, transparency.btn}
      },
      size = { width = 120, height = 20 },
      setpoint = { pos = "TOPLEFT", offX = 10, offY = btn.offY },
      text = btn.text
    })
  end

  ---------------------------------------------------------------------------
  -- RIGHT COLUMN: search controls (130px wide, horizontally centered in the
  -- space between the right edge of the results box (x=610) and the right
  -- edge of the midframe (x=790). Vertically aligned so Reset's top matches
  -- the top of the first left-column type button (offY = -32).
  ---------------------------------------------------------------------------
  local rcX = 635

  FrameLib:BuildButton({
    name = "ma_srch_resetbtn",
    group = "search",
    parent = ma_midframe,
    texture = { name = "ma_srch_resetbtn_texture", color = {color.btn.r, color.btn.g, color.btn.b, transparency.btn} },
    size = { width = 130, height = 20 },
    setpoint = { pos = "TOPLEFT", offX = rcX, offY = -32 },
    text = Locale["ma_ResetButton"]
  })

  FrameLib:BuildButton({
    name = "ma_srch_activeevtbtn",
    group = "search",
    parent = ma_midframe,
    texture = { name = "ma_srch_activeevtbtn_texture", color = {color.btn.r, color.btn.g, color.btn.b, transparency.btn} },
    size = { width = 130, height = 20 },
    setpoint = { pos = "TOPLEFT", offX = rcX, offY = -56 },
    text = "Active Events"
  })
  ma_srch_activeevtbtn:Hide()

  FrameLib:BuildFontString({
    name = "ma_srch_var1text",
    group = "search",
    parent = ma_midframe,
    text = "",
    setpoint = { pos = "TOPLEFT", offX = rcX, offY = -60 }
  })

  FrameLib:BuildFrame({
    type = "EditBox",
    name = "ma_srch_var1box",
    group = "search",
    parent = ma_midframe,
    size = { width = 130, height = 20 },
    setpoint = { pos = "TOPLEFT", offX = rcX, offY = -74 },
    inherits = "InputBoxTemplate"
  })

  FrameLib:BuildFontString({
    name = "ma_srch_var2text",
    group = "search",
    parent = ma_midframe,
    text = "",
    setpoint = { pos = "TOPLEFT", offX = rcX, offY = -100 }
  })

  FrameLib:BuildFrame({
    type = "EditBox",
    name = "ma_srch_var2box",
    group = "search",
    parent = ma_midframe,
    size = { width = 130, height = 20 },
    setpoint = { pos = "TOPLEFT", offX = rcX, offY = -114 },
    inherits = "InputBoxTemplate"
  })

  -- Hide var fields by default
  ma_srch_var1text:Hide()
  ma_srch_var1box:Hide()
  ma_srch_var2text:Hide()
  ma_srch_var2box:Hide()

  FrameLib:BuildButton({
    name = "ma_srch_favbtn",
    group = "search",
    parent = ma_midframe,
    texture = { name = "ma_srch_favbtn_texture", color = {color.btn.r, color.btn.g, color.btn.b, transparency.btn} },
    size = { width = 130, height = 20 },
    setpoint = { pos = "TOPLEFT", offX = rcX, offY = -212 },
    text = "Favorites"
  })

  FrameLib:BuildButton({
    name = "ma_srch_addfavbtn",
    group = "search",
    parent = ma_midframe,
    texture = { name = "ma_srch_addfavbtn_texture", color = {color.btn.r, color.btn.g, color.btn.b, transparency.btn} },
    size = { width = 130, height = 20 },
    setpoint = { pos = "TOPLEFT", offX = rcX, offY = -236 },
    text = Locale["ma_FavAdd"]
  })

  FrameLib:BuildButton({
    name = "ma_srch_selectallbtn",
    group = "search",
    parent = ma_midframe,
    texture = { name = "ma_srch_selectallbtn_texture", color = {color.btn.r, color.btn.g, color.btn.b, transparency.btn} },
    size = { width = 130, height = 20 },
    setpoint = { pos = "TOPLEFT", offX = rcX, offY = -260 },
    text = Locale["ma_SelectAllButton"]
  })

  FrameLib:BuildButton({
    name = "ma_srch_deselectbtn",
    group = "search",
    parent = ma_midframe,
    texture = { name = "ma_srch_deselectbtn_texture", color = {color.btn.r, color.btn.g, color.btn.b, transparency.btn} },
    size = { width = 130, height = 20 },
    setpoint = { pos = "TOPLEFT", offX = rcX, offY = -284 },
    text = Locale["ma_DeselectAllButton"]
  })

  FrameLib:BuildFontString({
    name = "ma_srch_resulttext",
    group = "search",
    parent = ma_midframe,
    text = Locale["searchResults"].."0",
    setpoint = { pos = "TOPLEFT", offX = rcX, offY = -322 }
  })

  ---------------------------------------------------------------------------
  -- CENTER: search form (top strip) + inline scroll frame with 7 result rows
  ---------------------------------------------------------------------------
  -- Top strip holds the search editbox and Search button, above the
  -- results list. Results area is shortened by one row (40px) to make
  -- room for the form.
  local SEARCH_STRIP_H = 40
  local RESULTS_H = 330 - SEARCH_STRIP_H
  local RESULTS_Y = -10 - SEARCH_STRIP_H

  -- Search button is right-aligned to the right edge of the results box
  -- (bg at offX=140, width=470 -> right edge at x=610). The editbox fills
  -- the remaining horizontal space with a small gap to the button.
  local RESULTS_LEFT  = 140
  local RESULTS_RIGHT = RESULTS_LEFT + 470
  local FORM_BTN_W    = 100
  local FORM_GAP      = 10
  local FORM_EDIT_LEFT = 180
  local FORM_EDIT_W    = (RESULTS_RIGHT - FORM_BTN_W - FORM_GAP) - FORM_EDIT_LEFT
  local FORM_BTN_LEFT  = RESULTS_RIGHT - FORM_BTN_W
  local FORM_Y         = -20 -- vertical centering within the 40px strip for a 20px tall control

  FrameLib:BuildFrame({
    type = "EditBox",
    name = "ma_srch_editbox",
    group = "search",
    parent = ma_midframe,
    size = { width = FORM_EDIT_W, height = 20 },
    setpoint = { pos = "TOPLEFT", offX = FORM_EDIT_LEFT, offY = FORM_Y },
    inherits = "InputBoxTemplate"
  })

  FrameLib:BuildButton({
    name = "ma_srch_searchbtn",
    group = "search",
    parent = ma_midframe,
    texture = { name = "ma_srch_searchbtn_texture", color = {color.btn.r, color.btn.g, color.btn.b, transparency.btn} },
    size = { width = FORM_BTN_W, height = 20 },
    setpoint = { pos = "TOPLEFT", offX = FORM_BTN_LEFT, offY = FORM_Y },
    text = Locale["ma_SearchButton"]
  })

  FrameLib:BuildFrame({
    name = "ma_srch_bg",
    group = "search",
    parent = ma_midframe,
    texture = { color = {0, 0, 0, 0.7} },
    size = { width = 470, height = RESULTS_H },
    setpoint = { pos = "TOPLEFT", offX = 140, offY = RESULTS_Y },
  })

  FrameLib:BuildFrame({
    type = "ScrollFrame",
    name = "ma_srch_scrollbar",
    group = "search",
    parent = ma_midframe,
    size = { width = 470, height = RESULTS_H },
    setpoint = { pos = "TOPLEFT", offX = 132, offY = RESULTS_Y },
    inherits = "FauxScrollFrameTemplate"
  })

  local INLINE_ROWS = 7
  local ROW_HEIGHT  = 38
  local ROW_GAP     = 2

  for i = 1, INLINE_ROWS do
    local prevName = (i == 1) and nil or ("ma_srch_row"..tostring(i - 1))
    local sp
    if i == 1 then
      sp = { pos = "TOPLEFT", relTo = "ma_srch_bg", relPos = "TOPLEFT", offX = 10, offY = -6 }
    else
      sp = { pos = "TOPLEFT", relTo = prevName, relPos = "BOTTOMLEFT", offY = -ROW_GAP }
    end

    FrameLib:BuildButton({
      name = "ma_srch_row"..i,
      group = "search",
      parent = ma_midframe,
      setpoint = sp,
      texture = {
        name = "ma_srch_row"..i.."_texture",
        color = {color.btn.r, color.btn.g, color.btn.b, transparency.btn}
      },
      size = { width = 450, height = ROW_HEIGHT },
      script = {{"OnShow", function(self) self:RegisterForClicks("LeftButtonDown", "RightButtonDown") end}}
    })

    FrameLib:BuildButton({
      name = "ma_srch_icon"..i,
      group = "search",
      parent = getglobal("ma_srch_row"..i),
      setpoint = { pos = "LEFT", offX = 2 },
      size = { width = 37, height = 37 },
      inherits = "ItemButtonTemplate"
    })

    FrameLib:BuildButton({
      name = "ma_srch_start"..i,
      group = "search",
      parent = getglobal("ma_srch_row"..i),
      texture = { name = "ma_srch_start"..i.."_texture", color = {0.2, 0.6, 0.2, 0.9} },
      size = { width = 18, height = 18 },
      setpoint = { pos = "LEFT", offX = 2 },
      text = "|cFF00FF00 > |r"
    })
    getglobal("ma_srch_start"..i):GetFontString():SetShadowOffset(0, 0)

    FrameLib:BuildButton({
      name = "ma_srch_stop"..i,
      group = "search",
      parent = getglobal("ma_srch_row"..i),
      texture = { name = "ma_srch_stop"..i.."_texture", color = {0.6, 0.2, 0.2, 0.9} },
      size = { width = 18, height = 18 },
      setpoint = { pos = "LEFT", offX = 22 },
      text = "|cFFFF4444x|r"
    })
    getglobal("ma_srch_stop"..i):GetFontString():SetShadowOffset(0, 0)

    FrameLib:BuildButton({
      type = "CheckButton",
      name = "ma_srch_row"..i.."chk",
      group = "search",
      parent = getglobal("ma_srch_row"..i),
      setpoint = { pos = "RIGHT", offX = -4 },
      inherits = "UICheckButtonTemplate"
    })
  end

  ---------------------------------------------------------------------------
  -- CLOSE BUTTON (bg group, always visible)
  ---------------------------------------------------------------------------
  FrameLib:BuildButton({
    name = "ma_closebutton",
    group = "bg",
    parent = ma_topframe,
    texture = {
      name = "ma_closebutton_texture",
      color = {color.btn.r, color.btn.g, color.btn.b, transparency.btn},
      gradient = {
        orientation = "vertical",
        min = {102,102,102,1},
        max = {color.btn.r, color.btn.g, color.btn.b, transparency.btn}
      }
    },
    size = { width = 20, height = 20 },
    setpoint = {
      pos = "TOPRIGHT",
      relTo = "ma_menubgframe",
      relPos = "TOPRIGHT",
      offX = 0,
      offY = -1
    },
    text = "X"
  })
end
