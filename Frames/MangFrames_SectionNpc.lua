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
    { "ma_npccometomebutton",       -148, Locale["ma_NPCComeToMe"] },
  })

  BuildNpcGroup("Waypoints", 246, -8, {
    { "ma_npcunfreeze_addwaybutton",-28,  Locale["ma_WayAdd"] },
    { "ma_way_endaddbutton",        -52,  Locale["ma_WayEndAdd"] },
    { "ma_way_modifyaddbutton",     -76,  Locale["ma_WayMAdd"] },
    { "ma_way_modifydelbutton",     -100, Locale["ma_WayMDel"] },
    { "ma_way_showonbutton",        -124, Locale["ma_WayShow1"] },
    { "ma_way_showoffbutton",       -148, Locale["ma_WayShow0"] },
    { "ma_npcunfreeze_addway_showonbutton", -172, Locale["ma_WayShow"] },
    { "ma_movestackbutton",         -196, Locale["ma_MoveStackButton"] },
  })

  BuildNpcGroup("Move Type", 332, -8, {
    { "ma_npcfreezebutton",         -28,  Locale["ma_NPCFreezeButton"] },
    { "ma_npcfreezedelbutton",      -52,  Locale["ma_WayAllDel"] },
    { "ma_npcunfreeze_waybutton",   -76,  Locale["ma_NPCUnFreeze_WayButton"] },
    { "ma_npcunfreeze_randombutton",-100, Locale["ma_NPCUnFreeze_RandomButton"] },
  })

  BuildNpcGroup("Comms", 332, -128, {
    { "ma_npcsaybutton",            -148, Locale["ma_NPCSay"] },
    { "ma_npcyellbutton",           -172, Locale["ma_NPCYell"] },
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
  local idCol = 534
  FrameLib:BuildFontString({
    name = "ma_npcgrid_identify_header", group = "npc", parent = ma_midframe,
    text = lblColor.."Identify|r",
    setpoint = { pos = "TOPLEFT", offX = idCol, offY = -8 },
  })

  -- Row 1: action buttons
  BuildBtn("ma_NPC_guidgetbutton", 84, 20, "TOPLEFT", idCol, -30, Locale["ma_getguid"])
  BuildBtn("ma_npcguidbutton",    84, 20, "TOPLEFT", idCol + 86, -30, Locale["ma_NPCGUIDButton"])

  -- Row 2: GUID label + editbox
  FrameLib:BuildFontString({
    name = "ma_npc_guid_label", group = "npc", parent = ma_midframe,
    text = lblColor.."GUID:|r",
    setpoint = { pos = "TOPLEFT", offX = idCol, offY = -60 },
  })
  FrameLib:BuildFrame({
    type = "EditBox", name = "ma_NPC_guidbutton", group = "npc", parent = ma_midframe,
    size = { width = 120, height = 20 },
    setpoint = { pos = "TOPLEFT", offX = idCol + 50, offY = -56 },
    inherits = "InputBoxTemplate",
  })

  -- Row 3: Entry label + editbox + Spawn + arrows
  FrameLib:BuildFontString({
    name = "ma_npc_entry_label", group = "npc", parent = ma_midframe,
    text = lblColor.."Entry:|r",
    setpoint = { pos = "TOPLEFT", offX = idCol, offY = -88 },
  })
  FrameLib:BuildFrame({
    type = "EditBox", name = "ma_NPC_idbutton", group = "npc", parent = ma_midframe,
    size = { width = 64, height = 20 },
    setpoint = { pos = "TOPLEFT", offX = idCol + 50, offY = -84 },
    inherits = "InputBoxTemplate",
  })
  BuildBtn("ma_npcID_DOWNbutton", 25, 20, "TOPLEFT", idCol + 118, -84, "<<")
  BuildBtn("ma_npcID_UPbutton",   25, 20, "TOPLEFT", idCol + 145, -84, ">>")
  BuildBtn("ma_NPC_addbutton",    44, 20, "TOPLEFT", idCol + 174, -84, Locale["ma_NPCAdd"])

  -- Row 4: Model label + editbox + arrows
  FrameLib:BuildFontString({
    name = "ma_npc_model_label", group = "npc", parent = ma_midframe,
    text = lblColor.."Model:|r",
    setpoint = { pos = "TOPLEFT", offX = idCol, offY = -116 },
  })
  FrameLib:BuildFrame({
    type = "EditBox", name = "ma_npcdisplayid", group = "npc", parent = ma_midframe,
    size = { width = 64, height = 20 },
    setpoint = { pos = "TOPLEFT", offX = idCol + 50, offY = -112 },
    inherits = "InputBoxTemplate",
  })
  BuildBtn("ma_npcdisplaydownbutton", 25, 20, "TOPLEFT", idCol + 118, -112, "<<")
  BuildBtn("ma_npcdisplayupbutton",   25, 20, "TOPLEFT", idCol + 145, -112, ">>")

  -- Row 5: Distance
  BuildBtn("ma_npcdistancebutton", 84, 20, "TOPLEFT", idCol, -148, Locale["ma_NPCDistanceButton"])

  -- Parameter edit box + clear button (under the four button columns)
  FrameLib:BuildFontString({
    name = "ma_npcparameterboxtext", group = "npc", parent = ma_midframe,
    text = Locale["ma_parameters"],
    setpoint = { pos = "TOPLEFT", offX = 160, offY = -262 },
  })
  FrameLib:BuildFrame({
    type = "EditBox", name = "ma_npccharactertarget", group = "npc", parent = ma_midframe,
    size = { width = 200, height = 20 },
    setpoint = { pos = "TOPLEFT", offX = 248, offY = -260 },
    inherits = "InputBoxTemplate",
  })
  BuildBtn("ma_npcclearbutton", 45, 20, "TOPLEFT", 457, -260, Locale["ma_GmClear"])

  -- Emotes section (under Identify, with clear separation)
  FrameLib:BuildFontString({
    name = "ma_npc_emotes_header", group = "npc", parent = ma_midframe,
    text = lblColor.."Emotes|r",
    setpoint = { pos = "TOPLEFT", offX = idCol, offY = -210 },
  })

  FrameLib:BuildFontString({
    name = "ma_npc_emotelabel_social", group = "npc", parent = ma_midframe,
    text = lblColor.."Social:|r",
    setpoint = { pos = "TOPLEFT", offX = idCol, offY = -234 },
  })
  FrameLib:BuildFrame({
    name = "ma_npcemotedropdown", group = "npc", parent = ma_midframe,
    size = { width = 120, height = 20 },
    setpoint = { pos = "TOPLEFT", offX = idCol + 50, offY = -228 },
    inherits = "UIDropDownMenuTemplate",
  })
  BuildBtn("ma_npcemotebutton", 45, 20, "TOPLEFT", idCol + 186, -232, "Play")

  FrameLib:BuildFontString({
    name = "ma_npc_emotelabel_combat", group = "npc", parent = ma_midframe,
    text = lblColor.."Combat:|r",
    setpoint = { pos = "TOPLEFT", offX = idCol, offY = -262 },
  })
  FrameLib:BuildFrame({
    name = "ma_npcemotedropdown_a", group = "npc", parent = ma_midframe,
    size = { width = 120, height = 20 },
    setpoint = { pos = "TOPLEFT", offX = idCol + 50, offY = -256 },
    inherits = "UIDropDownMenuTemplate",
  })
  BuildBtn("ma_npcemotebutton_a", 45, 20, "TOPLEFT", idCol + 186, -260, "Play")
end
