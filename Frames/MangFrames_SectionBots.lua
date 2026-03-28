function MangAdmin:CreateBotsSection()
  local transparency = {
    bg = MangAdmin.db.account.style.transparency.backgrounds,
    btn = MangAdmin.db.account.style.transparency.buttons,
    frm = MangAdmin.db.account.style.transparency.frames
  }
  local color = {
    bg = MangAdmin.db.account.style.color.backgrounds,
    btn = MangAdmin.db.account.style.color.buttons,
    frm = MangAdmin.db.account.style.color.frames
  }

  -- Row 1: Quick actions
  FrameLib:BuildButton({
    name = "ma_botsattackbutton",
    group = "bots",
    parent = ma_midframe,
    texture = {
      name = "ma_botsattackbutton_texture",
      color = {color.btn.r, color.btn.g, color.btn.b, transparency.btn}
    },
    size = {
      width = 100,
      height = 20
    },
    setpoint = {
      pos = "TOPLEFT",
      offX = 10,
      offY = -10
    },
    text = Locale["ma_BotsAttackButton"]
  })

  FrameLib:BuildButton({
    name = "ma_botsaggressiveonbutton",
    group = "bots",
    parent = ma_midframe,
    texture = {
      name = "ma_botsaggressiveonbutton_texture",
      color = {color.btn.r, color.btn.g, color.btn.b, transparency.btn}
    },
    size = {
      width = 110,
      height = 20
    },
    setpoint = {
      pos = "TOPLEFT",
      offX = 120,
      offY = -10
    },
    text = Locale["ma_BotsAggressiveOnButton"]
  })

  FrameLib:BuildButton({
    name = "ma_botsaggressiveoffbutton",
    group = "bots",
    parent = ma_midframe,
    texture = {
      name = "ma_botsaggressiveoffbutton_texture",
      color = {color.btn.r, color.btn.g, color.btn.b, transparency.btn}
    },
    size = {
      width = 110,
      height = 20
    },
    setpoint = {
      pos = "TOPLEFT",
      offX = 240,
      offY = -10
    },
    text = Locale["ma_BotsAggressiveOffButton"]
  })

  FrameLib:BuildButton({
    name = "ma_botsfollowonbutton",
    group = "bots",
    parent = ma_midframe,
    texture = {
      name = "ma_botsfollowonbutton_texture",
      color = {color.btn.r, color.btn.g, color.btn.b, transparency.btn}
    },
    size = {
      width = 110,
      height = 20
    },
    setpoint = {
      pos = "TOPLEFT",
      offX = 360,
      offY = -10
    },
    text = Locale["ma_BotsFollowOnButton"]
  })

  FrameLib:BuildButton({
    name = "ma_botsfollowoffbutton",
    group = "bots",
    parent = ma_midframe,
    texture = {
      name = "ma_botsfollowoffbutton_texture",
      color = {color.btn.r, color.btn.g, color.btn.b, transparency.btn}
    },
    size = {
      width = 110,
      height = 20
    },
    setpoint = {
      pos = "TOPLEFT",
      offX = 480,
      offY = -10
    },
    text = Locale["ma_BotsFollowOffButton"]
  })

  -- Row 2: Role selector
  FrameLib:BuildFontString({
    name = "ma_bots_rolelabel",
    group = "bots",
    parent = ma_midframe,
    text = "|cFF00FF00Role:|r",
    setpoint = {
      pos = "TOPLEFT",
      offX = 10,
      offY = -48
    }
  })

  FrameLib:BuildFrame({
    name = "ma_bots_roledropdown",
    group = "bots",
    parent = ma_midframe,
    size = {
      width = 80,
      height = 20
    },
    setpoint = {
      pos = "TOPLEFT",
      offX = 30,
      offY = -42
    },
    inherits = "UIDropDownMenuTemplate"
  })

  -- Row 3: Set Role
  FrameLib:BuildButton({
    name = "ma_botsrolebutton",
    group = "bots",
    parent = ma_midframe,
    texture = {
      name = "ma_botsrolebutton_texture",
      color = {color.btn.r, color.btn.g, color.btn.b, transparency.btn}
    },
    size = {
      width = 100,
      height = 20
    },
    setpoint = {
      pos = "TOPLEFT",
      offX = 10,
      offY = -80
    },
    text = Locale["ma_BotsRoleButton"]
  })

  -- Row 4: Add To Group
  FrameLib:BuildFontString({
    name = "ma_bots_addgroupamountlabel",
    group = "bots",
    parent = ma_midframe,
    text = "Amount:",
    setpoint = {
      pos = "TOPLEFT",
      offX = 10,
      offY = -113
    }
  })

  FrameLib:BuildFrame({
    type = "EditBox",
    name = "ma_bots_addgroupamounteditbox",
    group = "bots",
    parent = ma_midframe,
    size = {
      width = 40,
      height = 20
    },
    setpoint = {
      pos = "TOPLEFT",
      offX = 70,
      offY = -113
    },
    inherits = "InputBoxTemplate"
  })

  FrameLib:BuildButton({
    name = "ma_botsaddtogroupbutton",
    group = "bots",
    parent = ma_midframe,
    texture = {
      name = "ma_botsaddtogroupbutton_texture",
      color = {color.btn.r, color.btn.g, color.btn.b, transparency.btn}
    },
    size = {
      width = 100,
      height = 20
    },
    setpoint = {
      pos = "TOPLEFT",
      offX = 125,
      offY = -113
    },
    text = Locale["ma_BotsAddToGroupButton"]
  })

  -- Row 5: Add Bot
  FrameLib:BuildFontString({
    name = "ma_bots_addamountlabel",
    group = "bots",
    parent = ma_midframe,
    text = "Amount:",
    setpoint = {
      pos = "TOPLEFT",
      offX = 10,
      offY = -143
    }
  })

  FrameLib:BuildFrame({
    type = "EditBox",
    name = "ma_bots_addamounteditbox",
    group = "bots",
    parent = ma_midframe,
    size = {
      width = 40,
      height = 20
    },
    setpoint = {
      pos = "TOPLEFT",
      offX = 70,
      offY = -143
    },
    inherits = "InputBoxTemplate"
  })

  FrameLib:BuildButton({
    name = "ma_botaddbutton",
    group = "bots",
    parent = ma_midframe,
    texture = {
      name = "ma_botaddbutton_texture",
      color = {color.btn.r, color.btn.g, color.btn.b, transparency.btn}
    },
    size = {
      width = 100,
      height = 20
    },
    setpoint = {
      pos = "TOPLEFT",
      offX = 125,
      offY = -143
    },
    text = Locale["ma_BotAddButton"]
  })
end
