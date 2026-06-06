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

function MangAdmin:CreateGOSection()
  local transparency = {
    bg = TAConfig:GetTransparency("backgrounds"),
    btn = TAConfig:GetTransparency("buttons"),
    frm = TAConfig:GetTransparency("frames")
  }
  local color = TAConfig:GetStyleColors()
  local lblColor = TAConfig:GetColorCode("labeltext")

  local NEARBY_ROWS = 10
  local NEARBY_ROW_H = 18

  local function BuildBtn(name, w, h, pos, offX, offY, text)
    FrameLib:BuildButton({
      name = name, group = "go", parent = ma_midframe,
      texture = { name = name.."_texture", color = {color.btn.r, color.btn.g, color.btn.b, transparency.btn} },
      size = { width = w, height = h },
      setpoint = { pos = pos, offX = offX, offY = offY },
      text = text,
    })
  end

  local function BuildGroup(header, offX, headerOffY, buttons)
    FrameLib:BuildFontString({
      name = "ma_gobgrid_"..header:lower():gsub("%s", "").."_header",
      group = "go", parent = ma_midframe,
      text = lblColor..header.."|r",
      setpoint = { pos = "TOPLEFT", offX = offX, offY = headerOffY },
    })
    for _, def in ipairs(buttons) do
      BuildBtn(def[1], 84, 20, "TOPLEFT", offX, def[2], def[3])
    end
  end

  ---------------------------------------------------------------------------
  -- MODEL PREVIEW (left)
  ---------------------------------------------------------------------------
  FrameLib:BuildFrame({
    type = "PlayerModel", name = "ma_gobjectmodel", group = "go", parent = ma_midframe,
    size = { width = 160, height = 250 },
    setpoint = { pos = "TOPLEFT", offX = 0, offY = -8 },
  })

  local ctrlBtns = {
    { "ma_gobmodelrotatelbutton", 25, 35,  "<<=" },
    { "ma_gobmodelrotaterbutton", 25, 61,  "=>>" },
    { "ma_gobmodelzoominbutton",  15, 88,  "+" },
    { "ma_gobmodelzoomoutbutton", 15, 104, "-" },
  }
  for _, def in ipairs(ctrlBtns) do
    BuildBtn(def[1], def[2], 15, "TOPLEFT", def[3], -260, def[4])
  end

  ---------------------------------------------------------------------------
  -- IDENTIFY (below model controls) — labels stacked above boxes
  ---------------------------------------------------------------------------
  local col1 = 174
  local idBoxW = 70

  FrameLib:BuildFontString({
    name = "ma_gobgrid_identify_header", group = "go", parent = ma_midframe,
    text = lblColor.."Identify|r",
    setpoint = { pos = "TOPLEFT", offX = col1, offY = -8 },
  })

  local idRows = {
    { "ma_gobguidlabel",      "GUID",    "ma_Obj_guidbutton",   -28 },
    { "ma_gobentrylabel",     "Entry",   "ma_Obj_idbutton",     -72 },
    { "ma_gobdisplayidlabel", "Display", "ma_gobdisplayid",     -116 },
    { "ma_gobphaselabel",     "Phase",   "ma_gobsetphaseinput", -160 },
  }
  for _, row in ipairs(idRows) do
    FrameLib:BuildFontString({
      name = row[1], group = "go", parent = ma_midframe,
      text = lblColor..row[2].."|r",
      setpoint = { pos = "TOPLEFT", offX = col1, offY = row[4] },
    })
    FrameLib:BuildFrame({
      type = "EditBox", name = row[3], group = "go", parent = ma_midframe,
      size = { width = idBoxW, height = 20 },
      setpoint = { pos = "TOPLEFT", offX = col1, offY = row[4] - 12 },
      inherits = "InputBoxTemplate",
    })
  end

  ---------------------------------------------------------------------------
  -- ACTIONS (column right of Identify)
  ---------------------------------------------------------------------------
  local col2 = 258

  BuildGroup("Object Actions", col2, -8, {
    { "ma_objgobutton",        -28,  Locale["ma_OBJGo"] },
    { "ma_objaddbutton",       -52,  Locale["ma_OBJAdd"] },
    { "ma_gobaddtempbutton",   -76,  Locale["ma_OBJAddTemp"] },
    { "ma_objmovebutton",      -100, Locale["ma_OBJMove"] },
    { "ma_objturnbutton",      -124, Locale["ma_OBJTurn"] },
    { "ma_objdelbutton",       -148, Locale["ma_OBJDel"] },
    { "ma_gobactivatebutton",  -172, Locale["ma_OBJActivate"] },
    { "ma_gobinfobutton",      -196, Locale["ma_OBJInfo"] },
    { "ma_gobsetphasebutton",  -220, Locale["ma_OBJSetPhase"] },
  })

  ---------------------------------------------------------------------------
  -- NEARBY OBJECTS (center, scrollable list)
  ---------------------------------------------------------------------------
  local nearbyX = 366
  local nearbyW = 248
  local nearbyListH = NEARBY_ROWS * (NEARBY_ROW_H + 2) + 4

  FrameLib:BuildFontString({
    name = "ma_gobgrid_nearby_header", group = "go", parent = ma_midframe,
    text = lblColor.."Nearby Objects|r",
    setpoint = { pos = "TOPLEFT", offX = nearbyX, offY = -8 },
  })

  -- List Near / distance / Target row — centered across nearbyW
  local nbBtnW = 96
  local nbDistW = 36
  local nbGap = 6
  local nbTotalW = nbBtnW + nbGap + nbDistW + nbGap + nbBtnW
  local nbStartX = nearbyX + (nearbyW - nbTotalW) / 2

  BuildBtn("ma_objnearbutton", nbBtnW, 20, "TOPLEFT", nbStartX, -26, Locale["ma_OBJNear"])

  FrameLib:BuildFrame({
    type = "EditBox", name = "ma_gobnear_dist", group = "go", parent = ma_midframe,
    size = { width = nbDistW, height = 20 },
    setpoint = { pos = "TOPLEFT", offX = nbStartX + nbBtnW + nbGap + 3, offY = -22 },
    inherits = "InputBoxTemplate",
  })

  BuildBtn("ma_objtargetbutton", nbBtnW, 20, "TOPLEFT", nbStartX + nbBtnW + nbGap + nbDistW + nbGap, -26, Locale["ma_OBJTarget"])

  local rowW = nearbyW - 4

  -- Scroll frame background
  FrameLib:BuildFrame({
    name = "ma_gobnearby_bg", group = "go", parent = ma_midframe,
    texture = { name = "ma_gobnearby_bg_texture", color = {0, 0, 0, 0.7} },
    size = { width = nearbyW, height = nearbyListH },
    setpoint = { pos = "TOPLEFT", offX = nearbyX, offY = -50 },
  })

  FrameLib:BuildFrame({
    type = "ScrollFrame",
    name = "ma_gobnearby_scroll", group = "go", parent = ma_midframe,
    texture = { color = {0, 0, 0, 0} },
    size = { width = nearbyW + 20, height = nearbyListH },
    setpoint = { pos = "TOPLEFT", offX = nearbyX, offY = -50 },
    inherits = "FauxScrollFrameTemplate",
  })

  -- Pull scrollbar back inside the visible background area
  local sb = getglobal("ma_gobnearby_scrollScrollBar")
  if sb then
    sb:ClearAllPoints()
    sb:SetPoint("TOPRIGHT", ma_gobnearby_bg, "TOPRIGHT", -2, -16)
    sb:SetPoint("BOTTOMRIGHT", ma_gobnearby_bg, "BOTTOMRIGHT", -2, 16)
  end

  -- List rows
  for i = 1, NEARBY_ROWS do
    local entryName = "ma_gobnearby_row" .. i
    local sp
    if i == 1 then
      sp = { pos = "TOPLEFT", relTo = "ma_gobnearby_bg", relPos = "TOPLEFT", offX = 2, offY = -2 }
    else
      sp = { pos = "TOPLEFT", relTo = "ma_gobnearby_row" .. (i - 1), relPos = "BOTTOMLEFT", offY = -2 }
    end
    FrameLib:BuildButton({
      name = entryName, group = "go", parent = ma_midframe,
      setpoint = sp,
      texture = { name = entryName .. "_texture", color = {color.btn.r, color.btn.g, color.btn.b, 0.35} },
      text = "",
      size = { width = rowW, height = NEARBY_ROW_H },
      -- Data-row list: use highlight (valuetext) slot for both normal and hover
      -- so these entries track "value" color alongside teleport/search rows.
      NormalFontObject = _G.GMAdminFontHighlight or GameFontHighlight,
      HighlightFontObject = _G.GMAdminFontHighlight or GameFontHighlight,
      script = {{"OnShow", function(self) self:RegisterForClicks("LeftButtonDown") end}},
    })
  end

  -- Status line below the list
  FrameLib:BuildFontString({
    name = "ma_gobnearby_status", group = "go", parent = ma_midframe,
    text = "",
    setpoint = { pos = "TOPLEFT", offX = nearbyX, offY = -50 - nearbyListH - 4 },
  })

  ---------------------------------------------------------------------------
  -- PLACEMENT (far right): directional pad + distance settings
  ---------------------------------------------------------------------------
  local padCol = 625
  local padTop = -8

  -- D-pad dimensions
  local btnW = 48
  local btnGap = 4
  local dpadW = btnW * 3 + btnGap * 2
  local padCenter = padCol + dpadW / 2

  FrameLib:BuildFontString({
    name = "ma_gobgrid_placement_header", group = "go", parent = ma_midframe,
    text = lblColor.."Placement|r",
    setpoint = { pos = "TOPLEFT", offX = padCenter - 30, offY = padTop },
  })

  -- D-pad: XY cross
  local crossLeft = padCol
  local crossCenter = padCol + btnW + btnGap
  local crossRight = padCol + (btnW + btnGap) * 2

  BuildBtn("ma_gobmoveforwardbutton", btnW, 20, "TOPLEFT", crossCenter,  -38, "FWD")
  BuildBtn("ma_gobmoveleftbutton",    btnW, 20, "TOPLEFT", crossLeft,    -62, "LEFT")
  BuildBtn("ma_gobmoverightbutton",   btnW, 20, "TOPLEFT", crossRight,   -62, "RIGHT")
  BuildBtn("ma_gobmovebackbutton",    btnW, 20, "TOPLEFT", crossCenter,  -86, "BACK")

  -- Z axis: UP/DOWN pair centered below cross
  local zLeft = crossLeft + 26
  local zRight = zLeft + btnW + btnGap
  BuildBtn("ma_gobmoveupbutton",      btnW, 20, "TOPLEFT", zLeft,  -120, "UP")
  BuildBtn("ma_gobmovedownbutton",    btnW, 20, "TOPLEFT", zRight, -120, "DOWN")

  -- Checkboxes centered under the d-pad
  local cbX = padCenter - 62
  FrameLib:BuildButton({
    type = "CheckButton", name = "ma_spawnonmovecheck", group = "go", parent = ma_midframe,
    setpoint = { pos = "TOPLEFT", offX = cbX, offY = -162 },
    text = "Add On Move", inherits = "OptionsCheckButtonTemplate",
  })
  FrameLib:BuildButton({
    type = "CheckButton", name = "ma_moveonmovecheck", group = "go", parent = ma_midframe,
    setpoint = { pos = "TOPLEFT", offX = cbX, offY = -190 },
    text = "Move on Move", inherits = "OptionsCheckButtonTemplate",
  })

  -- Move Distance centered under checkboxes
  local distTotalW = 88
  local distX = padCenter - distTotalW / 2 - 10
  FrameLib:BuildFontString({
    name = "ma_gobmovedistlabel", group = "go", parent = ma_midframe,
    text = "Dist:",
    setpoint = { pos = "TOPLEFT", offX = distX, offY = -226 },
  })
  FrameLib:BuildFrame({
    type = "EditBox", name = "ma_gobmovedist", group = "go", parent = ma_midframe,
    size = { width = 50, height = 20 },
    setpoint = { pos = "TOPLEFT", offX = distX + 38, offY = -222 },
    inherits = "InputBoxTemplate",
  })

end
