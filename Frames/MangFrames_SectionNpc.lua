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

function MangAdmin:CreateNpcSection()
  local transparency = {
    bg = TAConfig:GetTransparency("backgrounds"),
    btn = TAConfig:GetTransparency("buttons"),
    frm = TAConfig:GetTransparency("frames")
  }
  local color = TAConfig:GetStyleColors()

  local function BuildBtn(name, w, h, pos, offX, offY, text)
    FrameLib:BuildButton({
      name = name, group = "npc", parent = ma_midframe,
      texture = { name = name.."_texture", color = {color.btn.r, color.btn.g, color.btn.b, transparency.btn} },
      size = { width = w, height = h },
      setpoint = { pos = pos, offX = offX, offY = offY },
      text = text,
    })
  end

  -- Player model frame (top-left, enlarged)
  FrameLib:BuildFrame({
    type = "PlayerModel", name = "ma_npcmodelframe", group = "npc", parent = ma_midframe,
    size = { width = 160, height = 250 },
    setpoint = { pos = "TOPLEFT", offX = 0, offY = -8 },
  })

  -- Model rotate/zoom buttons (below model)
  local modelBtns = {
    { "ma_npcmodelrotatelbutton", 25, 15, 35, -260, "<<=" },
    { "ma_npcmodelrotaterbutton", 25, 15, 61, -260, "=>>" },
    { "ma_npcmodelzoominbutton",  15, 15, 88, -260, "+" },
    { "ma_npcmodelzoomoutbutton", 15, 15, 104, -260, "-" },
  }
  for _, def in ipairs(modelBtns) do
    BuildBtn(def[1], def[2], def[3], "TOPLEFT", def[4], def[5], def[6])
  end

  -- NPC action buttons organized into labeled groups
  local lblColor = TAConfig:GetColorCode("labeltext")

  local function BuildNpcGroup(header, offX, headerOffY, buttons)
    local fs = FrameLib:BuildFontString({
      name = "ma_npcgrid_"..header:lower():gsub("%s", "").."_header",
      group = "npc", parent = ma_midframe,
      text = lblColor..header.."|r",
      setpoint = { pos = "TOPLEFT", offX = offX, offY = headerOffY },
      justifyH = "CENTER",
    })
    fs:SetWidth(84)
    for _, def in ipairs(buttons) do
      BuildBtn(def[1], 84, 20, "TOPLEFT", offX, def[2], def[3])
    end
  end

  BuildNpcGroup("Actions", 160, -8, {
    { "ma_npckillbutton",           -28,  Locale["ma_NPCKillButton"] },
    { "ma_respawnbutton",           -52,  Locale["ma_Respawn"] },
    { "ma_npcdelbutton",            -76,  Locale["ma_NPCDel"] },
    { "ma_npcmovebutton",           -100, Locale["ma_NPCMove"] },
    { "ma_npcgobutton",             -124, Locale["ma_NPCGo"] },
  })

  BuildNpcGroup("Comms", 160, -176, {
    { "ma_npcsaybutton",            -196, Locale["ma_NPCSay"] },
    { "ma_npcyellbutton",           -220, Locale["ma_NPCYell"] },
  })

  BuildNpcGroup("Waypoints", 246, -8, {
    { "ma_npcunfreeze_addwaybutton",-28,  Locale["ma_WayAdd"] },
    { "ma_way_endaddbutton",        -52,  Locale["ma_WayEndAdd"] },
    { "ma_way_modifyaddbutton",     -76,  Locale["ma_WayMAdd"] },
    { "ma_way_modifydelbutton",     -100, Locale["ma_WayMDel"] },
    { "ma_way_showonbutton",        -124, Locale["ma_WayShow1"] },
    { "ma_way_showoffbutton",       -148, Locale["ma_WayShow0"] },
    { "ma_npcunfreeze_addway_showonbutton", -172, Locale["ma_WayShow"] },
  })

  BuildNpcGroup("Move Type", 332, -8, {
    { "ma_npcfreezebutton",         -28,  Locale["ma_NPCFreezeButton"] },
    { "ma_npcfreezedelbutton",      -52,  Locale["ma_WayAllDel"] },
    { "ma_npcunfreeze_waybutton",   -76,  Locale["ma_NPCUnFreeze_WayButton"] },
    { "ma_npcunfreeze_randombutton",-100, Locale["ma_NPCUnFreeze_RandomButton"] },
    { "ma_npccometomebutton",       -148, Locale["ma_NPCComeToMe"] },
    { "ma_movestackbutton",         -172, Locale["ma_MoveStackButton"] },
  })

  -- Wander distance editbox (paired with Wander button)
  FrameLib:BuildFrame({
    type = "EditBox", name = "ma_npcunfreeze_random_distancebutton", group = "npc", parent = ma_midframe,
    size = { width = 84, height = 20 },
    setpoint = { pos = "TOPLEFT", offX = 332, offY = -124 },
    inherits = "InputBoxTemplate",
  })

  BuildNpcGroup("Modify", 418, -8, {
    { "ma_npcpossessbutton",        -28,  Locale["ma_npcpossess"] },
    { "ma_npcunpossessbutton",      -52,  Locale["ma_npcunpossess"] },
    { "ma_npcbindsight",            -76,  Locale["ma_NPCBindsight"] },
    { "ma_npcunbindsight",          -100, Locale["ma_NPCUnBindsight"] },
    { "ma_npcmorphbutton",          -124, Locale["ma_NPCMorph"] },
    { "ma_npcdemorphbutton",        -148, Locale["ma_NPCDemorph"] },
    { "ma_npcaurabutton",           -172, Locale["ma_NPCAura"] },
    { "ma_npcunaurabutton",         -196, Locale["ma_NPCUnAura"] },
  })

  -- Unified "Identify" section
  local idCol = 504
  local fs = FrameLib:BuildFontString({
    name = "ma_npcgrid_identify_header", group = "npc", parent = ma_midframe,
    text = lblColor.."Identify|r",
    setpoint = { pos = "TOPLEFT", offX = idCol, offY = -8 },
    justifyH = "CENTER",
  })
  fs:SetWidth(170)

  -- Row 1: action buttons
  BuildBtn("ma_NPC_guidgetbutton", 84, 20, "TOPLEFT", idCol, -28, Locale["ma_getguid"])
  BuildBtn("ma_npcguidbutton",    84, 20, "TOPLEFT", idCol + 86, -28, Locale["ma_NPCGUIDButton"])

  -- Row 2: GUID label + editbox
  FrameLib:BuildFontString({
    name = "ma_npc_guid_label", group = "npc", parent = ma_midframe,
    text = lblColor.."GUID:|r",
    setpoint = { pos = "TOPLEFT", offX = idCol, offY = -56 },
  })
  FrameLib:BuildFrame({
    type = "EditBox", name = "ma_NPC_guidbutton", group = "npc", parent = ma_midframe,
    size = { width = 130, height = 20 },
    setpoint = { pos = "TOPLEFT", offX = idCol + 40, offY = -52 },
    inherits = "InputBoxTemplate",
  })

  -- Row 3: Entry label + editbox + Spawn + arrows
  FrameLib:BuildFontString({
    name = "ma_npc_entry_label", group = "npc", parent = ma_midframe,
    text = lblColor.."Entry:|r",
    setpoint = { pos = "TOPLEFT", offX = idCol, offY = -80 },
  })
  FrameLib:BuildFrame({
    type = "EditBox", name = "ma_NPC_idbutton", group = "npc", parent = ma_midframe,
    size = { width = 64, height = 20 },
    setpoint = { pos = "TOPLEFT", offX = idCol + 40, offY = -76 },
    inherits = "InputBoxTemplate",
  })
  BuildBtn("ma_NPC_addbutton",    44, 20, "TOPLEFT", idCol + 108, -76, Locale["ma_NPCAdd"])
  BuildBtn("ma_npcID_DOWNbutton", 25, 20, "TOPLEFT", idCol + 154, -76, "<<")
  BuildBtn("ma_npcID_UPbutton",   25, 20, "TOPLEFT", idCol + 181, -76, ">>")

  -- Row 4: Model label + editbox + arrows
  FrameLib:BuildFontString({
    name = "ma_npc_model_label", group = "npc", parent = ma_midframe,
    text = lblColor.."Model:|r",
    setpoint = { pos = "TOPLEFT", offX = idCol, offY = -104 },
  })
  FrameLib:BuildFrame({
    type = "EditBox", name = "ma_npcdisplayid", group = "npc", parent = ma_midframe,
    size = { width = 64, height = 20 },
    setpoint = { pos = "TOPLEFT", offX = idCol + 40, offY = -100 },
    inherits = "InputBoxTemplate",
  })
  BuildBtn("ma_npcdisplaydownbutton", 25, 20, "TOPLEFT", idCol + 108, -100, "<<")
  BuildBtn("ma_npcdisplayupbutton",   25, 20, "TOPLEFT", idCol + 135, -100, ">>")

  -- Row 5: Distance
  BuildBtn("ma_npcdistancebutton", 84, 20, "TOPLEFT", idCol, -128, Locale["ma_NPCDistanceButton"])

  -- Parameter edit box + clear button
  FrameLib:BuildFontString({
    name = "ma_npcparameterboxtext", group = "npc", parent = ma_midframe,
    text = Locale["ma_parameters"],
    setpoint = { pos = "TOPLEFT", offX = 265, offY = -248 },
  })
  FrameLib:BuildFrame({
    type = "EditBox", name = "ma_npccharactertarget", group = "npc", parent = ma_midframe,
    size = { width = 260, height = 20 },
    setpoint = { pos = "TOPLEFT", offX = 352, offY = -246 },
    inherits = "InputBoxTemplate",
  })
  BuildBtn("ma_npcclearbutton", 45, 20, "TOPLEFT", 615, -246, Locale["ma_GmClear"])

  -- Emote dropdowns horizontal row below parameter box
  FrameLib:BuildFrame({
    name = "ma_npcemotedropdown", group = "npc", parent = ma_midframe,
    size = { width = 80, height = 20 },
    setpoint = { pos = "TOPLEFT", offX = 200, offY = -307 },
    inherits = "UIDropDownMenuTemplate",
  })
  BuildBtn("ma_npcemotebutton", 50, 20, "TOPLEFT", 335, -311, Locale["ma_PlayEmote1"])

  FrameLib:BuildFrame({
    name = "ma_npcemotedropdown_a", group = "npc", parent = ma_midframe,
    size = { width = 80, height = 20 },
    setpoint = { pos = "TOPLEFT", offX = 395, offY = -307 },
    inherits = "UIDropDownMenuTemplate",
  })
  BuildBtn("ma_npcemotebutton_a", 50, 20, "TOPLEFT", 530, -311, Locale["ma_PlayEmote2"])
end
