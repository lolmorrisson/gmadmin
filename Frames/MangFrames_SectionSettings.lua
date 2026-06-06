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

function MangAdmin:CreateSettingsSection()
  local transparency = {
    bg = TAConfig:GetTransparency("backgrounds"),
    btn = TAConfig:GetTransparency("buttons"),
    frm = TAConfig:GetTransparency("frames")
  }
  local color = TAConfig:GetStyleColors()
  color.linkifier = MangAdmin.db.account.style.color.linkifier
  do
    local sr, sg, sb = TAConfig:GetColor("selectedbutton")
    color.selbtn = { r = sr, g = sg, b = sb }
    local br, bg, bb = TAConfig:GetColor("bodytext")
    color.body = { r = br, g = bg, b = bb }
    local vr, vg, vb = TAConfig:GetColor("valuetext")
    color.value = { r = vr, g = vg, b = vb }
  end

  -- Layout tuning (even distribution: left column inset, checkbox gap, diff-frequency block, save at bottom).
  local c1x, c1y = 34, -12
  local c2x = 252

  FrameLib:BuildButton({
    type = "CheckButton",
    name = "ma_checktransparencybutton",
    group = "settings",
    parent = ma_midframe,
    setpoint = {
      pos = "TOPLEFT",
      offX = 6 + c1x,
      offY = -4 + c1y
    },
    text = "Enable Transparency",
    inherits = "OptionsCheckButtonTemplate"
  })

  FrameLib:BuildButton({
    type = "CheckButton",
    name = "ma_checklocalsearchstringsbutton",
    group = "settings",
    parent = ma_midframe,
    setpoint = {
      pos = "TOPLEFT",
      offX = c2x,
      offY = -4 + c1y
    },
    text = "Enable Localized Search Strings",
    inherits = "OptionsCheckButtonTemplate"
  })

  FrameLib:BuildButton({
    type = "CheckButton",
    name = "ma_showminimenubutton",
    group = "settings",
    parent = ma_midframe,
    setpoint = {
      pos = "TOPLEFT",
      offX = c2x,
      offY = -34 + c1y
    },
    text = "Enable Minimenu/Toolbar",
    inherits = "OptionsCheckButtonTemplate"
  })

  FrameLib:BuildButton({
    type = "CheckButton",
    name = "ma_showtooltipsbutton",
    group = "settings",
    parent = ma_midframe,
    setpoint = {
      pos = "TOPLEFT",
      offX = c2x,
      offY = -64 + c1y
    },
    text = "Enable Tooltips",
    inherits = "OptionsCheckButtonTemplate"
  })

  FrameLib:BuildButton({
    type = "CheckButton",
    name = "ma_showchatoutputbutton",
    group = "settings",
    parent = ma_midframe,
    setpoint = {
      pos = "TOPLEFT",
      offX = c2x,
      offY = -94 + c1y
    },
    text = "Show Chat Output",
    inherits = "OptionsCheckButtonTemplate",
    script = {{"OnClick", function(self)
      if MangAdmin and MangAdmin.db and MangAdmin.db.account and MangAdmin.db.account.style then
        MangAdmin.db.account.style.showchat = self:GetChecked() == 1
      end
    end}},
  })

  -- Midway between last checkbox row (-94+c1y) and previous label row (-248+c1y); wider label + one line of copy.
  local delayLabelY = -171 + c1y
  FrameLib:BuildFontString({
    name = "ma_delayparamlabel2",
    group = "settings",
    parent = ma_midframe,
    text = "Specifies update frequency of Diff graph on Server tab. 4000 = ~1 minute, 20000 = ~5 minutes",
    justifyH = "LEFT",
    setpoint = {
      pos = "TOPLEFT",
      offX = c2x,
      offY = delayLabelY
    }
  })
  ma_delayparamlabel2:SetWidth(350)
  ma_delayparamlabel2:SetJustifyV("TOP")

  FrameLib:BuildFrame({
    type = "EditBox",
    name = "ma_delayparam",
    group = "settings",
    parent = ma_midframe,
    size = {
      width = 80,
      height = 20
    },
    setpoint = {
      pos = "TOPLEFT",
      relTo = ma_delayparamlabel2,
      relPos = "BOTTOMLEFT",
      offX = 0,
      offY = -6
    },
    inherits = "InputBoxTemplate"
  })

  FrameLib:BuildButton({
    name = "ma_applystylebutton",
    group = "settings",
    parent = ma_midframe,
    texture = {
      name = "ma_applystylebutton_texture",
      color = {color.btn.r, color.btn.g, color.btn.b, transparency.btn}
    },
    size = {
      width = 120,
      height = 22
    },
    setpoint = {
      pos = "BOTTOM",
      relTo = ma_midframe,
      relPos = "BOTTOM",
      offX = 0,
      offY = 34
    },
    text = "Save Settings"
  })

  FrameLib:BuildFrame({
    type = "Slider",
    name = "ma_frmtrslider",
    group = "settings",
    parent = ma_midframe,
    size = {
      width = 80
    },
    setpoint = {
      pos = "TOPLEFT",
      offX = 15 + c1x,
      offY = -40 + c1y
    },
    inherits = "OptionsSliderTemplate"
  })

  FrameLib:BuildFrame({
    type = "Slider",
    name = "ma_btntrslider",
    group = "settings",
    parent = ma_midframe,
    size = {
      width = 80
    },
    setpoint = {
      pos = "TOPLEFT",
      offX = 15 + c1x,
      offY = -80 + c1y
    },
    inherits = "OptionsSliderTemplate"
  })

  FrameLib:BuildButton({
    name = "ma_bgcolorshowbutton",
    group = "settings",
    parent = ma_midframe,
    texture = {
      name = "ma_bgcolorshowbutton_texture",
      color = {color.bg.r, color.bg.g, color.bg.b, 1.0}
    },
    size = {
      width = 20,
      height = 20
    },
    setpoint = {
      pos = "TOPLEFT",
      offX = 10 + c1x,
      offY = -114 + c1y
    }
  })

  FrameLib:BuildFontString({
    name = "ma_bgcolorshowtext",
    group = "settings",
    parent = ma_midframe,
    text = "Backgroundcolor",
    setpoint = {
      pos = "TOPLEFT",
      offX = 35 + c1x,
      offY = -114 + c1y
    }
  })

  FrameLib:BuildButton({
    name = "ma_frmcolorshowbutton",
    group = "settings",
    parent = ma_midframe,
    texture = {
      name = "ma_frmcolorshowbutton_texture",
      color = {color.frm.r, color.frm.g, color.frm.b, 1.0}
    },
    size = {
      width = 20,
      height = 20
    },
    setpoint = {
      pos = "TOPLEFT",
      offX = 10 + c1x,
      offY = -138 + c1y
    }
  })

  FrameLib:BuildFontString({
    name = "ma_frmcolorshowtext",
    group = "settings",
    parent = ma_midframe,
    text = "Framecolor",
    setpoint = {
      pos = "TOPLEFT",
      offX = 35 + c1x,
      offY = -138 + c1y
    }
  })

  FrameLib:BuildButton({
    name = "ma_btncolorshowbutton",
    group = "settings",
    parent = ma_midframe,
    texture = {
      name = "ma_btncolorshowbutton_texture",
      color = {color.btn.r, color.btn.g, color.btn.b, 1.0}
    },
    size = {
      width = 20,
      height = 20
    },
    setpoint = {
      pos = "TOPLEFT",
      offX = 10 + c1x,
      offY = -162 + c1y
    }
  })

  FrameLib:BuildFontString({
    name = "ma_btncolorshowtext",
    group = "settings",
    parent = ma_midframe,
    text = "Buttoncolor",
    setpoint = {
      pos = "TOPLEFT",
      offX = 35 + c1x,
      offY = -162 + c1y
    }
  })

  FrameLib:BuildButton({
    name = "ma_drowcolorshowbutton",
    group = "settings",
    parent = ma_midframe,
    texture = {
      name = "ma_drowcolorshowbutton_texture",
      color = {color.drow.r, color.drow.g, color.drow.b, 1.0}
    },
    size = {
      width = 20,
      height = 20
    },
    setpoint = {
      pos = "TOPLEFT",
      offX = 10 + c1x,
      offY = -186 + c1y
    }
  })

  FrameLib:BuildFontString({
    name = "ma_drowcolorshowtext",
    group = "settings",
    parent = ma_midframe,
    text = "Data Row color",
    setpoint = {
      pos = "TOPLEFT",
      offX = 35 + c1x,
      offY = -186 + c1y
    }
  })

  FrameLib:BuildButton({
    name = "ma_lblcolorshowbutton",
    group = "settings",
    parent = ma_midframe,
    texture = {
      name = "ma_lblcolorshowbutton_texture",
      color = {color.lbl.r, color.lbl.g, color.lbl.b, 1.0}
    },
    size = {
      width = 20,
      height = 20
    },
    setpoint = {
      pos = "TOPLEFT",
      offX = 10 + c1x,
      offY = -210 + c1y
    }
  })

  FrameLib:BuildFontString({
    name = "ma_lblcolorshowtext",
    group = "settings",
    parent = ma_midframe,
    text = "Label Text color",
    setpoint = {
      pos = "TOPLEFT",
      offX = 35 + c1x,
      offY = -210 + c1y
    }
  })

  FrameLib:BuildButton({
    name = "ma_linkifiercolorbutton",
    group = "settings",
    parent = ma_midframe,
    texture = {
      name = "ma_linkifiercolorbutton_texture",
      color = {color.linkifier.r, color.linkifier.g, color.linkifier.b, 1.0}
    },
    size = {
      width = 20,
      height = 20
    },
    setpoint = {
      pos = "TOPLEFT",
      offX = 10 + c1x,
      offY = -234 + c1y
    }
  })

  FrameLib:BuildFontString({
    name = "ma_linkifiercolortext",
    group = "settings",
    parent = ma_midframe,
    text = "MangLinkifier",
    setpoint = {
      pos = "TOPLEFT",
      offX = 35 + c1x,
      offY = -234 + c1y
    }
  })

  FrameLib:BuildButton({
    name = "ma_selbtncolorbutton",
    group = "settings",
    parent = ma_midframe,
    texture = {
      name = "ma_selbtncolorbutton_texture",
      color = {color.selbtn.r, color.selbtn.g, color.selbtn.b, 1.0}
    },
    size = {
      width = 20,
      height = 20
    },
    setpoint = {
      pos = "TOPLEFT",
      offX = 10 + c1x,
      offY = -258 + c1y
    }
  })

  FrameLib:BuildFontString({
    name = "ma_selbtncolortext",
    group = "settings",
    parent = ma_midframe,
    text = "Selected Button",
    setpoint = {
      pos = "TOPLEFT",
      offX = 35 + c1x,
      offY = -258 + c1y
    }
  })

  FrameLib:BuildButton({
    name = "ma_bodytextcolorbutton",
    group = "settings",
    parent = ma_midframe,
    texture = {
      name = "ma_bodytextcolorbutton_texture",
      color = {color.body.r, color.body.g, color.body.b, 1.0}
    },
    size = {
      width = 20,
      height = 20
    },
    setpoint = {
      pos = "TOPLEFT",
      offX = 10 + c1x,
      offY = -282 + c1y
    }
  })

  FrameLib:BuildFontString({
    name = "ma_bodytextcolortext",
    group = "settings",
    parent = ma_midframe,
    text = "Body Text",
    setpoint = {
      pos = "TOPLEFT",
      offX = 35 + c1x,
      offY = -282 + c1y
    }
  })

  FrameLib:BuildButton({
    name = "ma_valuetextcolorbutton",
    group = "settings",
    parent = ma_midframe,
    texture = {
      name = "ma_valuetextcolorbutton_texture",
      color = {color.value.r, color.value.g, color.value.b, 1.0}
    },
    size = {
      width = 20,
      height = 20
    },
    setpoint = {
      pos = "TOPLEFT",
      offX = 10 + c1x,
      offY = -306 + c1y
    }
  })

  FrameLib:BuildFontString({
    name = "ma_valuetextcolortext",
    group = "settings",
    parent = ma_midframe,
    text = "Value Text",
    setpoint = {
      pos = "TOPLEFT",
      offX = 35 + c1x,
      offY = -306 + c1y
    }
  })

  FrameLib:BuildFrame({
    name = "ma_languagedropdown",
    group = "settings",
    parent = ma_midframe,
    size = {
      width = 80,
      height = 20
    },
    setpoint = {
      pos = "TOPLEFT",
      offX = 498,
      offY = -8 + c1y
    },
    inherits = "UIDropDownMenuTemplate"
  })

  FrameLib:BuildButton({
    name = "ma_languagebutton",
    group = "settings",
    parent = ma_midframe,
    texture = {
      name = "ma_languagebutton_texture",
      color = {color.btn.r, color.btn.g, color.btn.b, transparency.btn}
    },
    size = {
      width = 120,
      height = 20
    },
    setpoint = {
      pos = "TOPLEFT",
      offX = 658,
      offY = -10 + c1y
    },
    text = Locale["ma_LanguageButton"]
  })

  FrameLib:BuildFontString({
    name = "ma_settingsversiontext",
    group = "settings",
    parent = ma_midframe,
    text = MAJOR_VERSION.." v"..MINOR_VERSION,
    setpoint = {
      pos = "BOTTOMRIGHT",
      offX = -10,
      offY = 10
    }
  })
end
