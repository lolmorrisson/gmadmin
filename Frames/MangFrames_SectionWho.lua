-------------------------------------------------------------------------------------------------------------
--
-- GMAdmin
-- Frames/MangFrames_SectionWho.lua - WHO tab layout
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

function MangAdmin:CreateWhoSection()
  local transparency = {
    bg = TAConfig:GetTransparency("backgrounds"),
    btn = TAConfig:GetTransparency("buttons"),
    frm = TAConfig:GetTransparency("frames")
  }
  local color = TAConfig:GetStyleColors()
  local lblColor = TAConfig:GetColorCode("labeltext")

  local PAD = 12
  local BTN_W = 80
  local BTN_H = 20
  local BTN_STEP = 22
  local BTN_GROUP_GAP = 5
  local ROW_COUNT = 15
  local ROW_H = 16
  local LIST_TOP_GAP = 8  -- gap below Clear/Refresh/search row

  local function BuildBtn(name, w, h, pos, offX, offY, text)
    FrameLib:BuildButton({
      name = name, group = "who", parent = ma_midframe,
      texture = { name = name .. "_texture", color = {color.btn.r, color.btn.g, color.btn.b, transparency.btn} },
      size = { width = w, height = h },
      setpoint = { pos = pos, offX = offX, offY = offY },
      text = text,
    })
  end

  ---------------------------------------------------------------------------
  -- Top bar: Refresh + Reset
  ---------------------------------------------------------------------------
  BuildBtn("ma_resetwhobutton", 100, BTN_H, "TOPLEFT", PAD, -PAD, Locale["ma_resetwhobutton"])
  BuildBtn("ma_showwhobutton", 100, BTN_H, "TOPLEFT", PAD + 108, -PAD, Locale["ma_ShowWhoButton"])

  ---------------------------------------------------------------------------
  -- Selected player detail column.
  -- Layout (top→bottom) groups each label with its own data block:
  --   Acct: LOL
  --   [account info: GUID / AccID / GM Level / IP / Login / Latency]
  --   Char: Lol
  --   [char info: Race / Class / Level / Money / Played]
  --   Map / Area / Zone
  --   Phase
  ---------------------------------------------------------------------------
  local infoX = PAD
  local infoW = 220
  local infoH1 = 75   -- account editbox height
  local infoH2 = 65   -- char editbox height
  local LBL_ROW_H  = 16  -- vertical slot reserved for a label line
  local SECTION_PAD = 6  -- gap between a data block and the next label
  local WORLD_GAP  = 10  -- gap before the Map/Phase lines

  local acctLabelY = -(PAD + BTN_H + 14)
  local acctBoxY   = acctLabelY - LBL_ROW_H
  local charLabelY = acctBoxY - infoH1 - SECTION_PAD
  local charBoxY   = charLabelY - LBL_ROW_H
  local whereY     = charBoxY - infoH2 - WORLD_GAP
  local phaseY     = whereY - LBL_ROW_H

  ---------------------------------------------------------------------------
  -- Acct: <name>   + account-level detail box
  ---------------------------------------------------------------------------
  FrameLib:BuildFontString({
    name = "ma_whoidlabel", group = "who", parent = ma_midframe,
    text = lblColor..Locale["ma_acctdetail"].."|r",
    setpoint = { pos = "TOPLEFT", offX = infoX, offY = acctLabelY },
  })
  FrameLib:BuildFontString({
    name = "ma_whoid", group = "who", parent = ma_midframe,
    text = "",
    setpoint = { pos = "TOPLEFT", offX = infoX + 34, offY = acctLabelY },
  })

  FrameLib:BuildFrame({
    name = "ma_who_acctbg", group = "who", parent = ma_midframe,
    texture = { color = {0.1, 0.1, 0.1, 0.35} },
    size = { width = infoW, height = infoH1 + 4 },
    setpoint = { pos = "TOPLEFT", offX = infoX, offY = acctBoxY + 2 },
  })

  -- Display-only FontString (was an EditBox; the panel isn't user-editable).
  FrameLib:BuildFontString({
    name = "ma_whodetail", group = "who", parent = ma_midframe,
    text = "", justifyH = "LEFT",
    setpoint = { pos = "TOPLEFT", offX = infoX + 4, offY = acctBoxY - 2 },
  })
  ma_whodetail:SetWidth(infoW - 8)
  ma_whodetail:SetJustifyV("TOP")

  ---------------------------------------------------------------------------
  -- Char: <name>  + character-level detail box
  ---------------------------------------------------------------------------
  FrameLib:BuildFontString({
    name = "ma_wholabel", group = "who", parent = ma_midframe,
    text = lblColor..Locale["ma_chardetail"].."|r",
    setpoint = { pos = "TOPLEFT", offX = infoX, offY = charLabelY },
  })
  FrameLib:BuildFontString({
    name = "ma_who", group = "who", parent = ma_midframe,
    text = "",
    setpoint = { pos = "TOPLEFT", offX = infoX + 34, offY = charLabelY },
  })

  FrameLib:BuildFrame({
    name = "ma_who_charbg", group = "who", parent = ma_midframe,
    texture = { color = {0.1, 0.1, 0.1, 0.35} },
    size = { width = infoW, height = infoH2 + 4 },
    setpoint = { pos = "TOPLEFT", offX = infoX, offY = charBoxY + 2 },
  })

  -- Display-only FontString (was an EditBox; the panel isn't user-editable).
  FrameLib:BuildFontString({
    name = "ma_whodetail2", group = "who", parent = ma_midframe,
    text = "", justifyH = "LEFT",
    setpoint = { pos = "TOPLEFT", offX = infoX + 4, offY = charBoxY - 2 },
  })
  ma_whodetail2:SetWidth(infoW - 8)
  ma_whodetail2:SetJustifyV("TOP")

  ---------------------------------------------------------------------------
  -- World location (logically belongs with the character, so it sits below)
  ---------------------------------------------------------------------------
  FrameLib:BuildFontString({
    name = "ma_whowhere", group = "who", parent = ma_midframe,
    text = "",
    setpoint = { pos = "TOPLEFT", offX = infoX, offY = whereY },
  })
  FrameLib:BuildFontString({
    name = "ma_whophase", group = "who", parent = ma_midframe,
    text = "",
    setpoint = { pos = "TOPLEFT", offX = infoX, offY = phaseY },
  })

  ---------------------------------------------------------------------------
  -- Online list column (search bar row + scroll frame + rows)
  ---------------------------------------------------------------------------
  local listX = PAD + infoW + 10
  local listW = 425
  local listY = -(PAD + BTN_H + LIST_TOP_GAP)
  local listH = ROW_COUNT * ROW_H + 32  -- two fewer rows than the old 17-row layout
  local scrollW = listW - 4
  local rowPad = 3
  local rowW = scrollW - rowPad * 2
  local SEARCH_LABEL_W = 42
  local SEARCH_GAP = 10
  local SEARCH_RIGHT_PAD = 8
  local searchBoxX = listX + SEARCH_LABEL_W + SEARCH_GAP
  local searchBoxW = listW - SEARCH_LABEL_W - SEARCH_GAP - SEARCH_RIGHT_PAD
  -- Align with the vertical center of the Clear/Refresh button row.
  local btnTextCenterY = -(PAD + BTN_H / 2)
  local searchLabelY = btnTextCenterY - 1
  local searchBoxY = btnTextCenterY + 1

  FrameLib:BuildFontString({
    name = "ma_whosearchlabel", group = "who", parent = ma_midframe,
    text = lblColor..Locale["ma_who_search"].."|r",
    setpoint = { pos = "LEFT", relTo = ma_midframe, relPos = "TOPLEFT", offX = listX, offY = searchLabelY },
  })

  FrameLib:BuildFrame({
    type = "EditBox", name = "ma_whosearchbox", group = "who", parent = ma_midframe,
    size = { width = searchBoxW, height = BTN_H },
    setpoint = { pos = "LEFT", relTo = ma_midframe, relPos = "TOPLEFT", offX = searchBoxX, offY = searchBoxY },
    inherits = "InputBoxTemplate",
    maxletters = 64,
  })

  FrameLib:BuildFrame({
    name = "ma_who_listbg", group = "who", parent = ma_midframe,
    texture = { color = {0, 0, 0, 0.7} },
    size = { width = listW, height = listH },
    setpoint = { pos = "TOPLEFT", offX = listX, offY = listY },
  })

  FrameLib:BuildFrame({
    type = "ScrollFrame", name = "ma_whoscrollframe", group = "who", parent = ma_midframe,
    size = { width = scrollW, height = listH },
    setpoint = { pos = "TOPLEFT", offX = listX, offY = listY },
    inherits = "FauxScrollFrameTemplate",
  })

  for i = 1, ROW_COUNT do
    local relTo = (i == 1) and "ma_whoscrollframe" or ("ma_whoscrollframe" .. (i - 1))
    local relPos = (i == 1) and "TOPLEFT" or "BOTTOMLEFT"
    local offX = (i == 1) and (rowPad + 2) or 0
    local offY = (i == 1) and -6 or -1

    FrameLib:BuildButton({
      name = "ma_whoscrollframe" .. i,
      group = "who", parent = ma_midframe,
      setpoint = { pos = "TOPLEFT", relTo = relTo, relPos = relPos, offX = offX, offY = offY },
      texture = { name = "ma_whoscrollframe_texture", color = {color.btn.r, color.btn.g, color.btn.b, transparency.btn} },
      text = "", size = { width = rowW, height = ROW_H },
      script = {{"OnShow", function(self) self:RegisterForClicks("LeftButtonDown", "RightButtonDown") end}},
    })
  end

  ---------------------------------------------------------------------------
  -- Filter checkboxes (below list)
  ---------------------------------------------------------------------------
  local filterY = listY - listH - 6

  FrameLib:BuildButton({
    type = "CheckButton", name = "ma_whofilterbotsbutton", group = "who", parent = ma_midframe,
    setpoint = { pos = "TOPLEFT", offX = listX, offY = filterY },
    text = Locale["ma_who_filterbots"],
    inherits = "OptionsCheckButtonTemplate",
  })

  FrameLib:BuildButton({
    type = "CheckButton", name = "ma_whoshowgmsbutton", group = "who", parent = ma_midframe,
    setpoint = { pos = "TOPLEFT", offX = listX + 120, offY = filterY },
    text = Locale["ma_who_showgms"],
    inherits = "OptionsCheckButtonTemplate",
  })

  ---------------------------------------------------------------------------
  -- Right action buttons (grouped with visual spacing)
  ---------------------------------------------------------------------------
  local btnX = -PAD
  local btnY = -(PAD)

  local buttonGroups = {
    {
      { "ma_whisperwhobutton",      Locale["ma_whisperbutton"] },
      { "ma_summonwhobutton",       Locale["ma_SummonWhoButton"] },
      { "ma_gocharwhobutton",       Locale["ma_GoCharWhoButton"] },
      { "ma_answerwhobutton",       Locale["ma_AnswerWhoButton"] },
    },
    {
      { "ma_who_customizebutton",   Locale["ma_who_customize"] },
      { "ma_who_charrenamebutton",  Locale["ma_who_charrename"] },
    },
    {
      { "ma_deletewhobutton",       Locale["ma_DeleteWhoButton"] },
      { "ma_who_1daybanbutton",     Locale["ma_who_1daybanbutton"] },
      { "ma_who_permbanbutton",     Locale["ma_who_permbanbutton"] },
    },
    {
      { "ma_who_jailabutton",       Locale["ma_who_jailabutton"] },
      { "ma_who_jailhbutton",       Locale["ma_who_jailhbutton"] },
      { "ma_who_unjailbutton",      Locale["ma_who_unjailbutton"] },
    },
    {
      { "ma_who_chardeletebutton",  Locale["ma_who_chardelete"] },
    },
  }

  local curY = btnY
  for gi, group in ipairs(buttonGroups) do
    if gi > 1 then curY = curY - BTN_GROUP_GAP end
    for _, def in ipairs(group) do
      BuildBtn(def[1], BTN_W, BTN_H, "TOPRIGHT", btnX, curY, def[2])
      curY = curY - BTN_STEP
    end
  end
end
