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
-- Foundation, Inc., 59 Temple Place, Suite 330, Boston, MA  02111-1397  USA
--
-- Official Forums: http://groups.google.com/group/trinityadmin
-- GoogleCode Website: http://code.google.com/p/trinityadmin/
-- Subversion Repository: http://trinityadmin.googlecode.com/svn/
-- Dev Blog: http://trinityadmin.blogspot.com/
-------------------------------------------------------------------------------------------------------------

function MangAdmin:CreateCharSection()
  local transparency = {
    bg = TAConfig:GetTransparency("backgrounds"),
    btn = TAConfig:GetTransparency("buttons"),
    frm = TAConfig:GetTransparency("frames")
  }
  local color = TAConfig:GetStyleColors()

  local function BuildBtn(name, w, h, pos, offX, offY, text)
    FrameLib:BuildButton({
      name = name, group = "char", parent = ma_midframe,
      texture = { name = name.."_texture", color = {color.btn.r, color.btn.g, color.btn.b, transparency.btn} },
      size = { width = w, height = h },
      setpoint = { pos = pos, offX = offX, offY = offY },
      text = text,
    })
  end

  -- Player model frame
  FrameLib:BuildFrame({
    type = "PlayerModel", name = "ma_modelframe", group = "char", parent = ma_midframe,
    size = { width = 160, height = 250 },
    setpoint = { pos = "TOPLEFT", offX = 0, offY = -8 },
  })

  -- Model rotate/zoom buttons (below model)
  local modelBtns = {
    { "ma_modelrotatelbutton", 25, 15, 35, -260, "<<=" },
    { "ma_modelrotaterbutton", 25, 15, 61, -260, "=>>" },
    { "ma_modelzoominbutton",  15, 15, 88, -260, "+" },
    { "ma_modelzoomoutbutton", 15, 15, 104, -260, "-" },
  }
  for _, def in ipairs(modelBtns) do
    BuildBtn(def[1], def[2], def[3], "TOPLEFT", def[4], def[5], def[6])
  end

  -- Dropdowns placeholder (moved below parameter box)

  -- Character action buttons organized into labeled groups
  local lblColor = TAConfig:GetColorCode("labeltext")

  local function BuildCharGroup(header, offX, headerOffY, buttons)
    local fs = FrameLib:BuildFontString({
      name = "ma_chargrid_"..header:lower():gsub("%s", "").."_header",
      group = "char", parent = ma_midframe,
      text = lblColor..header.."|r",
      setpoint = { pos = "TOPLEFT", offX = offX, offY = headerOffY },
      justifyH = "CENTER",
    })
    fs:SetWidth(84)
    for _, def in ipairs(buttons) do
      BuildBtn(def[1], 84, 20, "TOPLEFT", offX, def[2], def[3])
    end
  end

  BuildCharGroup("Actions", 160, -8, {
    { "ma_killbutton",              -28,  Locale["ma_KillButton"] },
    { "ma_revivebutton",            -52,  Locale["ma_ReviveButton"] },
    { "ma_savebutton",              -76,  Locale["ma_SaveButton"] },
    { "ma_kickbutton",              -100, Locale["ma_KickButton"] },
    { "ma_cooldownbutton",          -124, Locale["ma_CooldownButton"] },
    { "ma_charcombatstopbutton",    -148, Locale["ma_charcombatstop"] },
    { "ma_damagebutton",            -172, Locale["ma_DamageButton"] },
    { "ma_charrepairitemsbutton",   -196, Locale["ma_charrepair"] },
    { "ma_charmaxskillbutton",      -220, Locale["ma_charmaxskill"] },
  })

  BuildCharGroup("Customize", 246, -8, {
    { "ma_charcustomizebutton",     -28,  Locale["ma_charcustomize"] },
    { "ma_charrenamebutton",        -52,  Locale["ma_charrename"] },
    { "ma_charchangeracebutton",    -76,  Locale["ma_charchangerace"] },
    { "ma_charchangefactionbutton", -100, Locale["ma_charchnagefaction"] },
    { "ma_charmorphbutton",         -124, Locale["ma_Morph"] },
    { "ma_demorphbutton",           -148, Locale["ma_DemorphButton"] },
  })

  BuildCharGroup("Honor", 246, -176, {
    { "ma_honoraddbutton",          -196, Locale["ma_HonorAddButton"] },
    { "ma_honorupdatebutton",       -220, Locale["ma_HonorUpdateButton"] },
  })

  BuildCharGroup("Info", 332, -8, {
    { "ma_guidbutton",              -28,  Locale["ma_GUIDButton"] },
    { "ma_pinfobutton",             -52,  Locale["ma_PinfoButton"] },
    { "ma_gpsbutton",               -76,  Locale["ma_GPSButton"] },
    { "ma_distancebutton",          -100, Locale["ma_DistanceButton"] },
    { "ma_showmapsbutton",          -124, Locale["ma_ShowMapsCharButton"] },
    { "ma_hidemapsbutton",          -148, Locale["ma_HideMapsButton"] },
    { "ma_showareabutton",          -172, Locale["ma_ShowAreaButton"] },
    { "ma_hideareabutton",          -196, Locale["ma_HideAreaButton"] },
  })

  BuildCharGroup("Movement", 418, -8, {
    { "ma_gonamebutton",            -28,  Locale["ma_gonamebutton"] },
    { "ma_namegobutton",            -52,  Locale["ma_namegobutton"] },
    { "ma_groupgobutton",           -76,  Locale["ma_groupgobutton"] },
    { "ma_recallbutton",            -100, Locale["ma_RecallButton"] },
    { "ma_telegroupbutton",         -124, Locale["ma_telegroupbutton"] },
    { "ma_telenamebutton",          -148, Locale["ma_telenamebutton"] },
  })

  BuildCharGroup("Bans", 504, -8, {
    { "ma_banbutton",               -28,  Locale["ma_banbutton"] },
    { "ma_baninfobutton",           -52,  Locale["ma_baninfobutton"] },
    { "ma_banlistbutton",           -76,  Locale["ma_banlistbutton"] },
    { "ma_unbanbutton",             -100, Locale["ma_unbanbutton"] },
  })

  BuildCharGroup("Jail", 504, -128, {
    { "ma_jailabutton",             -148, Locale["ma_JailAButton"] },
    { "ma_jailhbutton",             -172, Locale["ma_JailHButton"] },
    { "ma_unjailbutton",            -196, Locale["ma_UnJailButton"] },
  })

  BuildCharGroup("Guild", 590, -8, {
    { "ma_createguildbutton",       -28,  Locale["ma_createguildbutton"] },
    { "ma_guildinvitebutton",       -52,  Locale["ma_guildinvitebutton"] },
    { "ma_guildrankbutton",         -76,  Locale["ma_guildrankbutton"] },
    { "ma_guilddeletebutton",       -100, Locale["ma_guilddeletebutton"] },
    { "ma_guilduninvitebutton",     -124, Locale["ma_guilduninvitebutton"] },
  })

  BuildCharGroup("Quests", 590, -152, {
    { "ma_questaddbutton",          -172, Locale["ma_QuestAddButton"] },
    { "ma_questremovebutton",       -196, Locale["ma_QuestRemoveButton"] },
    { "ma_questcompletebutton",     -220, Locale["ma_QuestCompleteButton"] },
  })

  BuildCharGroup("Control", 676, -8, {
    { "ma_charfreezebutton",        -28,  Locale["ma_charfreeze"] },
    { "ma_charunfreezebutton",      -52,  Locale["ma_charunfreeze"] },
    { "ma_charlistfreezebutton",    -76,  Locale["ma_charlistfreeze"] },
    { "ma_charpossessbutton",       -100, Locale["ma_charpossess"] },
    { "ma_charunpossessbutton",     -124, Locale["ma_charunpossess"] },
    { "ma_charbindsight",           -148, Locale["ma_CharBindsight"] },
    { "ma_charunbindsight",         -172, Locale["ma_CharUnBindsight"] },
    { "ma_mutebutton",              -196, Locale["ma_mutebutton"] },
    { "ma_unmutebutton",            -220, Locale["ma_UnMuteButton"] },
  })

  BuildCharGroup("Buffs", 418, -176, {
    { "ma_charaurabutton",          -196, Locale["ma_Aura"] },
    { "ma_charunaurabutton",        -220, Locale["ma_UnAura"] },
  })

  -- Parameter edit box + clear button (matching GM page layout)
  FrameLib:BuildFontString({
    name = "ma_parameterboxtext", group = "char", parent = ma_midframe,
    text = Locale["ma_parameters"],
    setpoint = { pos = "TOPLEFT", offX = 265, offY = -270 },
  })
  FrameLib:BuildFrame({
    type = "EditBox", name = "ma_charactertarget", group = "char", parent = ma_midframe,
    size = { width = 260, height = 20 },
    setpoint = { pos = "TOPLEFT", offX = 352, offY = -268 },
    inherits = "InputBoxTemplate",
  })
  BuildBtn("ma_charclearbutton", 45, 20, "TOPLEFT", 615, -268, Locale["ma_GmClear"])

  -- Dropdowns horizontal row below parameter box
  FrameLib:BuildFrame({
    name = "ma_learnlangdropdown", group = "char", parent = ma_midframe,
    size = { width = 80, height = 20 },
    setpoint = { pos = "TOPLEFT", offX = 143, offY = -307 },
    inherits = "UIDropDownMenuTemplate",
  })
  BuildBtn("ma_learnlangbutton", 40, 20, "TOPLEFT", 278, -311, Locale["ma_Learn"])

  FrameLib:BuildFrame({
    name = "ma_resetdropdown", group = "char", parent = ma_midframe,
    size = { width = 40, height = 20 },
    setpoint = { pos = "TOPLEFT", offX = 323, offY = -307 },
    inherits = "UIDropDownMenuTemplate",
  })
  BuildBtn("ma_resetbutton", 40, 20, "TOPLEFT", 458, -311, Locale["ma_Reset"])

  FrameLib:BuildFrame({
    name = "ma_modifydropdown", group = "char", parent = ma_midframe,
    size = { width = 80, height = 20 },
    setpoint = { pos = "TOPLEFT", offX = 503, offY = -307 },
    inherits = "UIDropDownMenuTemplate",
  })
  FrameLib:BuildFrame({
    type = "EditBox", name = "ma_modifyeditbox", group = "char", parent = ma_midframe,
    size = { width = 30, height = 20 },
    setpoint = { pos = "TOPLEFT", offX = 645, offY = -311 },
    inherits = "InputBoxTemplate",
  })
  BuildBtn("ma_modifybutton", 50, 20, "TOPLEFT", 683, -311, Locale["ma_Modify"])
end
