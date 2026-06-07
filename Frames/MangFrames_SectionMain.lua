-------------------------------------------------------------------------------------------------------------
--
-- GMAdmin
-- Fork of TrinityAdmin / MangAdmin. See CREDITS.md.
--
-- Copyright (C) 2018-2026 GMAdmin contributors
-- License GPLv3+: GNU GPL version 3 or later <http://gnu.org/licenses/gpl.html>
-- This is free software: you are free to change and redistribute it.
-- There is NO WARRANTY, to the extent permitted by law.
--
-- You should have received a copy of the GNU General Public License
-- along with this program; if not, write to the Free Software
-- Foundation, Inc., 59 Temple Place, Suite 330, Boston, MA  02111-1307  USA
--
-------------------------------------------------------------------------------------------------------------


-- Initializing dynamic frames with LUA and FrameLib
-- This script must be listed in the .toc after "MangFrames_PopupFrames.lua"
-- Also some variables are globally taken from MangAdmin.lua

function MangAdmin:CreateMainSection()
  local transparency = {
    bg = TAConfig:GetTransparency("backgrounds"),
    btn = TAConfig:GetTransparency("buttons"),
    frm = TAConfig:GetTransparency("frames")
  }
  local color = TAConfig:GetStyleColors()
  local btnColor = {color.btn.r, color.btn.g, color.btn.b, transparency.btn}

  local NUDGE = 15
  local toggleColX = 10 + NUDGE
  local toggleOnX = 100 + NUDGE
  local toggleOffX = 139 + NUDGE

  local function BuildBtn(name, w, h, pos, offX, offY, text)
    FrameLib:BuildButton({
      name = name, group = "main", parent = ma_midframe,
      texture = { name = name.."_texture", color = btnColor },
      size = { width = w, height = h },
      setpoint = { pos = pos, offX = offX, offY = offY },
      text = text,
    })
  end

  local onLabel = Locale["ma_OnButton"]
  local offLabel = Locale["ma_OffButton"]

  local lblColor = TAConfig:GetColorCode("labeltext")

  local function BuildToggleGroup(header, headerOffY, items)
    FrameLib:BuildFontString({
      name = "ma_"..header:lower():gsub("%s", "").."_header",
      group = "main", parent = ma_midframe,
      text = lblColor..header.."|r",
      setpoint = { pos = "TOPLEFT", offX = toggleColX, offY = headerOffY },
    })
    for _, def in ipairs(items) do
      local base, offY, label = def[1], def[2], def[3]
      FrameLib:BuildFontString({
        name = base.."_label", group = "main", parent = ma_midframe,
        text = label,
        setpoint = { pos = "TOPLEFT", offX = toggleColX, offY = offY - 3 },
      })
      BuildBtn(base.."onbutton",  35, 20, "TOPLEFT", toggleOnX, offY, onLabel)
      BuildBtn(base.."offbutton", 35, 20, "TOPLEFT", toggleOffX, offY, offLabel)
    end
  end

  BuildToggleGroup("GM Settings", -10, {
    { "ma_gm",          -30,  Locale["ma_GMLabel"] },
    { "ma_fly",         -50,  Locale["ma_FlyLabel"] },
    { "ma_hover",       -70,  Locale["ma_HoverLabel"] },
    { "ma_whisper",     -90,  Locale["ma_WhisperLabel"] },
    { "ma_invisible",   -110, Locale["ma_InvisLabel"] },
    { "ma_accountlock", -130, Locale["ma_AccountLockLabel"] },
  })

  BuildToggleGroup("Cheats", -160, {
    { "ma_god",         -180, Locale["ma_GodLabel"] },
    { "ma_cooldown",    -200, Locale["ma_CooldownLabel"] },
    { "ma_casttime",    -220, Locale["ma_CastTimeLabel"] },
    { "ma_power",       -240, Locale["ma_PowerLabel"] },
    { "ma_taxicheat",   -260, Locale["ma_TaxiLabel"] },
    { "ma_waterwalk",   -280, Locale["ma_WaterwalkLabel"] },
  })

  -- Grid buttons (85x20) organized into labeled groups
  local function BuildGridGroup(header, offX, headerOffY, buttons)
    local fs = FrameLib:BuildFontString({
      name = "ma_grid_"..header:lower():gsub("%s", "").."_header",
      group = "main", parent = ma_midframe,
      text = lblColor..header.."|r",
      setpoint = { pos = "TOPLEFT", offX = offX, offY = headerOffY },
      justifyH = "CENTER",
    })
    fs:SetWidth(88)
    for _, def in ipairs(buttons) do
      BuildBtn(def[1], 88, 20, "TOPLEFT", offX, def[2], def[3])
    end
  end

  BuildGridGroup("Account", 210 + NUDGE, -8, {
    { "ma_acctcreatebutton",  -28,  Locale["ma_acctcreate"] },
    { "ma_acctdeletebutton",  -52,  Locale["ma_acctdelete"] },
    { "ma_acctaddonbutton",   -76,  Locale["ma_acctaddon"] },
    { "ma_acctgmlvlbutton",   -100, Locale["ma_acctgmlvl"] },
    { "ma_acctpasswdbutton",  -124, Locale["ma_acctpasswd"] },
    { "ma_teleaddbutton",     -148, Locale["ma_teleaddbutton"] },
    { "ma_teledelbutton",     -172, Locale["ma_teledelbutton"] },
  })

  BuildGridGroup("Cast", 301 + NUDGE, -8, {
    { "ma_castbutton",        -28,  Locale["ma_cast"] },
    { "ma_castbackbutton",    -52,  Locale["ma_castback"] },
    { "ma_castdistbutton",    -76,  Locale["ma_castdist"] },
    { "ma_castselfbutton",    -100, Locale["ma_castself"] },
    { "ma_casttargetbutton",  -124, Locale["ma_casttarget"] },
  })

  BuildGridGroup("Navigation", 392 + NUDGE, -8, {
    { "ma_lookuptaxibutton",  -28,  Locale["ma_lookuptaxi"] },
    { "ma_gotaxinodebutton",  -52,  Locale["ma_gotaxinode"] },
    { "ma_gotriggerbutton",   -76,  Locale["ma_gotrigger"] },
    { "ma_goxybutton",        -100, Locale["ma_goxy"] },
    { "ma_goxyzbutton",       -124, Locale["ma_goxyz"] },
    { "ma_lookupzonebutton",  -148, Locale["ma_lookupzone"] },
    { "ma_gozonexybutton",    -172, Locale["ma_gozonexy"] },
  })

  BuildGridGroup("Pets", 483 + NUDGE, -8, {
    { "ma_petcreatebutton",   -28,  Locale["ma_petcreate"] },
    { "ma_petlearnbutton",    -52,  Locale["ma_petlearn"] },
    { "ma_petunlearnbutton",  -76,  Locale["ma_petunlearn"] },
    { "ma_pettpbutton",       -100, Locale["ma_pettp"] },
  })

  BuildGridGroup("GM Admin", 574 + NUDGE, -8, {
    { "ma_gmnotifybutton",    -28,  Locale["ma_gmnotify"] },
    { "ma_gmingamebutton",    -52,  Locale["ma_gmingame"] },
    { "ma_gmlistbutton",      -76,  Locale["ma_gmlist"] },
  })

  BuildGridGroup("Utility", 665 + NUDGE, -8, {
    { "ma_bankbutton",        -28,  Locale["ma_BankButton"] },
    { "ma_dismountbutton",    -52,  Locale["ma_DismountButton"] },
    { "ma_mapsonbutton",      -76,  Locale["ma_MapsLabel"] },
    { "ma_listitembutton",    -100, Locale["ma_listitem"] },
    { "ma_setjail_a_button",  -124, Locale["ma_SetJail_A_Button"] },
    { "ma_setjail_h_button",  -148, Locale["ma_SetJail_H_Button"] },
  })

  -- Instant kill checkbox (below Cheats)
  FrameLib:BuildButton({
    type = "CheckButton", name = "ma_instantkillbutton", group = "main",
    parent = ma_midframe, setpoint = { pos = "TOPLEFT", offX = toggleColX, offY = -316 },
    text = Locale["ma_instakill"], inherits = "OptionsCheckButtonTemplate",
  })

  -- Speed / Scale sliders with reset buttons (beside insta-kill checkbox)
  FrameLib:BuildFrame({
    type = "Slider", name = "ma_speedslider", group = "main", parent = ma_midframe,
    size = { width = 80 }, setpoint = { pos = "TOPLEFT", offX = 190 + NUDGE, offY = -321 },
    inherits = "OptionsSliderTemplate",
  })
  BuildBtn("ma_speedsliderreset_button", 15, 15, "TOPLEFT", 273 + NUDGE, -321, "R")

  FrameLib:BuildFrame({
    type = "Slider", name = "ma_scaleslider", group = "main", parent = ma_midframe,
    size = { width = 80 }, setpoint = { pos = "TOPLEFT", offX = 305 + NUDGE, offY = -321 },
    inherits = "OptionsSliderTemplate",
  })
  BuildBtn("ma_scalesliderreset_button", 15, 15, "TOPLEFT", 388 + NUDGE, -321, "R")

  -- Grid navigator
  FrameLib:BuildFontString({
    name = "ma_gridnavigatortext", group = "main", parent = ma_midframe,
    text = Locale["gridnavigator"], setpoint = { pos = "BOTTOMRIGHT", offX = -5, offY = 12 },
  })
  FrameLib:BuildFrame({
    type = "EditBox", name = "ma_gridnavieditbox", group = "main", parent = ma_midframe,
    size = { width = 20, height = 20 }, setpoint = { pos = "BOTTOMRIGHT", offX = -39, offY = 56 },
    maxLetters = 2, inherits = "InputBoxTemplate",
  })
  local navButtons = {
    { "ma_gridnaviaheadbutton", -42, 77, Locale["N"] },
    { "ma_gridnavibackbutton",  -42, 35, Locale["S"] },
    { "ma_gridnavirightbutton", -65, 56, Locale["E"] },
    { "ma_gridnavileftbutton",  -18, 56, Locale["W"] },
  }
  for _, def in ipairs(navButtons) do
    BuildBtn(def[1], 20, 20, "BOTTOMRIGHT", def[2], def[3], def[4])
  end

  -- Parameter edit box
  FrameLib:BuildFontString({
    name = "ma_parametertext", group = "main", parent = ma_midframe,
    text = Locale["ma_parameters"], setpoint = { pos = "TOPLEFT", offX = 265 + NUDGE, offY = -230 },
  })
  FrameLib:BuildFrame({
    type = "EditBox", name = "ma_parameter", group = "main", parent = ma_midframe,
    size = { width = 260, height = 20 }, setpoint = { pos = "TOPLEFT", offX = 352 + NUDGE, offY = -228 },
    inherits = "InputBoxTemplate",
  })
  BuildBtn("ma_gmclearbutton", 45, 20, "TOPLEFT", 615 + NUDGE, -228, Locale["ma_GmClear"])
end
