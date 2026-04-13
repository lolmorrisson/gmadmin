-------------------------------------------------------------------------------------------------------------
--
-- TrinityAdmin Version 3.x
-- Frames/MangFrames_SectionWho.lua - WHO tab layout
--
-------------------------------------------------------------------------------------------------------------

function MangAdmin:CreateWhoSection()
  local transparency = {
    bg = TAConfig:GetTransparency("backgrounds"),
    btn = TAConfig:GetTransparency("buttons"),
    frm = TAConfig:GetTransparency("frames")
  }
  local color = TAConfig:GetStyleColors()

  local PAD = 12
  local BTN_W = 80
  local BTN_H = 20
  local BTN_STEP = 22
  local BTN_GROUP_GAP = 5
  local ROW_COUNT = 17
  local ROW_H = 16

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
  -- Selected player header (Acct / Char / Map labels)
  ---------------------------------------------------------------------------
  local headerY = -(PAD + BTN_H + 14)

  FrameLib:BuildFontString({
    name = "ma_whoidlabel", group = "who", parent = ma_midframe,
    text = Locale["ma_acctdetail"],
    setpoint = { pos = "TOPLEFT", offX = PAD, offY = headerY },
  })
  FrameLib:BuildFontString({
    name = "ma_whoid", group = "who", parent = ma_midframe,
    text = "",
    setpoint = { pos = "TOPLEFT", offX = PAD + 34, offY = headerY },
  })
  FrameLib:BuildFontString({
    name = "ma_wholabel", group = "who", parent = ma_midframe,
    text = Locale["ma_chardetail"],
    setpoint = { pos = "TOPLEFT", offX = PAD + 100, offY = headerY },
  })
  FrameLib:BuildFontString({
    name = "ma_who", group = "who", parent = ma_midframe,
    text = "",
    setpoint = { pos = "TOPLEFT", offX = PAD + 134, offY = headerY },
  })
  FrameLib:BuildFontString({
    name = "ma_whowhere", group = "who", parent = ma_midframe,
    text = "",
    setpoint = { pos = "TOPLEFT", offX = PAD, offY = headerY - 16 },
  })
  FrameLib:BuildFontString({
    name = "ma_whophase", group = "who", parent = ma_midframe,
    text = "",
    setpoint = { pos = "TOPLEFT", offX = PAD, offY = headerY - 30 },
  })

  ---------------------------------------------------------------------------
  -- Left info panel (unified background behind two contiguous EditBoxes)
  ---------------------------------------------------------------------------
  local infoX = PAD
  local infoY = headerY - 72
  local infoW = 220
  local infoH1 = 75
  local infoGap = 14
  local infoH2 = 65
  local infoTotalH = infoH1 + infoGap + infoH2

  FrameLib:BuildFrame({
    name = "ma_who_infobg", group = "who", parent = ma_midframe,
    texture = { color = {0.1, 0.1, 0.1, 0.35} },
    size = { width = infoW, height = infoTotalH },
    setpoint = { pos = "TOPLEFT", offX = infoX, offY = infoY },
  })

  FrameLib:BuildFrame({
    type = "EditBox", name = "ma_whodetail", group = "who", parent = ma_midframe,
    size = { width = infoW, height = infoH1 },
    setpoint = { pos = "TOPLEFT", offX = infoX, offY = infoY - 2 },
    maxletters = 100000, multiline = true, textcolor = {1, 1, 1, 1.0},
  })

  FrameLib:BuildFrame({
    type = "EditBox", name = "ma_whodetail2", group = "who", parent = ma_midframe,
    size = { width = infoW, height = infoH2 },
    setpoint = { pos = "TOPLEFT", offX = infoX, offY = infoY - infoH1 - infoGap },
    maxletters = 100000, multiline = true, textcolor = {1, 1, 1, 1.0},
  })

  ---------------------------------------------------------------------------
  -- Online list (scroll frame + rows)
  ---------------------------------------------------------------------------
  local listX = PAD + infoW + 10
  local listY = -PAD
  local listW = 425
  local listH = 304
  local scrollW = listW - 4
  local rowPad = 3
  local rowW = scrollW - rowPad * 2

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
