-------------------------------------------------------------------------------------------------------------
--
-- GMAdmin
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
--
-------------------------------------------------------------------------------------------------------------

function MangAdmin:CreateBotsSection()
  local transparency = {
    bg = TAConfig:GetTransparency("backgrounds"),
    btn = TAConfig:GetTransparency("buttons"),
    frm = TAConfig:GetTransparency("frames")
  }
  local color = TAConfig:GetStyleColors()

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
    text = TAConfig:GetColorCode("labeltext").."Role:|r",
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
