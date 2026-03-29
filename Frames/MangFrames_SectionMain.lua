-------------------------------------------------------------------------------------------------------------
--
-- MangAdmin Version 1.0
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
-- Official Forums: http://www.manground.org/forum/
-- GoogleCode Website: http://code.google.com/p/mangadmin/
-- Subversion Repository: http://mangadmin.googlecode.com/svn/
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

  local function BuildBtn(name, w, h, pos, offX, offY, text)
    FrameLib:BuildButton({
      name = name, group = "main", parent = ma_midframe,
      texture = { name = name.."_texture", color = btnColor },
      size = { width = w, height = h },
      setpoint = { pos = pos, offX = offX, offY = offY },
      text = text,
    })
  end

  -- Left column: label + on/off toggle pairs
  local onLabel = Locale["ma_OnButton"]
  local offLabel = Locale["ma_OffButton"]
  local togglePairs = {
    { "ma_gm",          -10,  Locale["ma_GMLabel"] },
    { "ma_god",         -30,  Locale["ma_GodLabel"] },
    { "ma_cooldown",    -50,  Locale["ma_CooldownLabel"] },
    { "ma_casttime",    -70,  Locale["ma_CastTimeLabel"] },
    { "ma_power",       -90,  Locale["ma_PowerLabel"] },
    { "ma_fly",         -110, Locale["ma_FlyLabel"] },
    { "ma_hover",       -130, Locale["ma_HoverLabel"] },
    { "ma_whisper",     -150, Locale["ma_WhisperLabel"] },
    { "ma_invisible",   -170, Locale["ma_InvisLabel"] },
    { "ma_taxicheat",   -190, Locale["ma_TaxiLabel"] },
    { "ma_waterwalk",   -210, Locale["ma_WaterwalkLabel"] },
    { "ma_accountlock", -230, Locale["ma_AccountLockLabel"] },
  }
  for _, def in ipairs(togglePairs) do
    local base, offY, label = def[1], def[2], def[3]
    FrameLib:BuildFontString({
      name = base.."_label", group = "main", parent = ma_midframe,
      text = label,
      setpoint = { pos = "TOPLEFT", offX = 10, offY = offY - 3 },
    })
    BuildBtn(base.."onbutton",  35, 20, "TOPLEFT", 100, offY, onLabel)
    BuildBtn(base.."offbutton", 35, 20, "TOPLEFT", 139, offY, offLabel)
  end

  -- Grid buttons (80×20) — { offX, offY, name, text }
  local gridButtons = {
    { 333, -10,  "ma_acctcreatebutton",  Locale["ma_acctcreate"] },
    { 333, -32,  "ma_acctdeletebutton",  Locale["ma_acctdelete"] },
    { 333, -54,  "ma_acctaddonbutton",   Locale["ma_acctaddon"] },
    { 333, -75,  "ma_acctgmlvlbutton",   Locale["ma_acctgmlvl"] },
    { 333, -97,  "ma_acctpasswdbutton",  Locale["ma_acctpasswd"] },
    { 333, -119, "ma_gmnotifybutton",    Locale["ma_gmnotify"] },
    { 333, -140, "ma_teleaddbutton",     Locale["ma_teleaddbutton"] },
    { 415, -10,  "ma_castbutton",        Locale["ma_cast"] },
    { 415, -32,  "ma_castbackbutton",    Locale["ma_castback"] },
    { 415, -54,  "ma_castdistbutton",    Locale["ma_castdist"] },
    { 415, -75,  "ma_castselfbutton",    Locale["ma_castself"] },
    { 415, -97,  "ma_casttargetbutton",  Locale["ma_casttarget"] },
    { 415, -119, "ma_listitembutton",    Locale["ma_listitem"] },
    { 415, -140, "ma_teledelbutton",     Locale["ma_teledelbutton"] },
    { 497, -10,  "ma_lookuptaxibutton",  Locale["ma_lookuptaxi"] },
    { 497, -32,  "ma_gotaxinodebutton",  Locale["ma_gotaxinode"] },
    { 497, -54,  "ma_gotriggerbutton",   Locale["ma_gotrigger"] },
    { 497, -75,  "ma_goxybutton",        Locale["ma_goxy"] },
    { 497, -97,  "ma_goxyzbutton",       Locale["ma_goxyz"] },
    { 497, -119, "ma_gozonexybutton",    Locale["ma_gozonexy"] },
    { 497, -140, "ma_lookupzonebutton",  Locale["ma_lookupzone"] },
    { 578, -10,  "ma_gmingamebutton",    Locale["ma_gmingame"] },
    { 578, -32,  "ma_gmlistbutton",      Locale["ma_gmlist"] },
    { 578, -54,  "ma_petcreatebutton",   Locale["ma_petcreate"] },
    { 578, -75,  "ma_petlearnbutton",    Locale["ma_petlearn"] },
    { 578, -97,  "ma_petunlearnbutton",  Locale["ma_petunlearn"] },
    { 578, -119, "ma_pettpbutton",       Locale["ma_pettp"] },
    { 578, -140, "ma_gmclearbutton",     Locale["ma_GmClear"] },
    { 660, -10,  "ma_screenshotbutton",  Locale["ma_ScreenshotButton"] },
    { 660, -32,  "ma_bankbutton",        Locale["ma_BankButton"] },
    { 660, -54,  "ma_dismountbutton",    Locale["ma_DismountButton"] },
    { 660, -75,  "ma_setjail_a_button",  Locale["ma_SetJail_A_Button"] },
    { 660, -97,  "ma_setjail_h_button",  Locale["ma_SetJail_H_Button"] },
    { 660, -119, "ma_mapsonbutton",      Locale["ma_MapsLabel"] },
  }
  for _, def in ipairs(gridButtons) do
    BuildBtn(def[3], 80, 20, "TOPLEFT", def[1], def[2], def[4])
  end

  -- Instant kill checkbox
  FrameLib:BuildButton({
    type = "CheckButton", name = "ma_instantkillbutton", group = "main",
    parent = ma_midframe, setpoint = { pos = "TOPLEFT", offX = 186, offY = -10 },
    text = Locale["ma_instakill"], inherits = "OptionsCheckButtonTemplate",
  })

  -- Speed / Scale sliders with reset buttons
  FrameLib:BuildFrame({
    type = "Slider", name = "ma_speedslider", group = "main", parent = ma_midframe,
    size = { width = 80 }, setpoint = { pos = "TOPLEFT", offX = 205, offY = -50 },
    inherits = "OptionsSliderTemplate",
  })
  BuildBtn("ma_speedsliderreset_button", 15, 15, "TOPLEFT", 288, -50, "R")

  FrameLib:BuildFrame({
    type = "Slider", name = "ma_scaleslider", group = "main", parent = ma_midframe,
    size = { width = 80 }, setpoint = { pos = "TOPLEFT", offX = 205, offY = -95 },
    inherits = "OptionsSliderTemplate",
  })
  BuildBtn("ma_scalesliderreset_button", 15, 15, "TOPLEFT", 288, -95, "R")

  -- Grid navigator
  FrameLib:BuildFontString({
    name = "ma_gridnavigatortext", group = "main", parent = ma_midframe,
    text = Locale["gridnavigator"], setpoint = { pos = "BOTTOMRIGHT", offX = -5, offY = 5 },
  })
  FrameLib:BuildFrame({
    type = "EditBox", name = "ma_gridnavieditbox", group = "main", parent = ma_midframe,
    size = { width = 20, height = 20 }, setpoint = { pos = "BOTTOMRIGHT", offX = -29, offY = 41 },
    maxLetters = 2, inherits = "InputBoxTemplate",
  })
  local navButtons = {
    { "ma_gridnaviaheadbutton", -32, 62, Locale["N"] },
    { "ma_gridnavibackbutton",  -32, 20, Locale["S"] },
    { "ma_gridnavirightbutton", -55, 41, Locale["E"] },
    { "ma_gridnavileftbutton",   -8, 41, Locale["W"] },
  }
  for _, def in ipairs(navButtons) do
    BuildBtn(def[1], 20, 20, "BOTTOMRIGHT", def[2], def[3], def[4])
  end

  -- Parameter edit box
  FrameLib:BuildFontString({
    name = "ma_parametertext", group = "main", parent = ma_midframe,
    text = Locale["ma_parameters"], setpoint = { pos = "TOPLEFT", offX = 345, offY = -181 },
  })
  FrameLib:BuildFrame({
    type = "EditBox", name = "ma_parameter", group = "main", parent = ma_midframe,
    size = { width = 260, height = 20 }, setpoint = { pos = "TOPLEFT", offX = 432, offY = -179 },
    inherits = "InputBoxTemplate",
  })
end
