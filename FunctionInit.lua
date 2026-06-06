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

local function BindButtons(entries)
  for _, e in ipairs(entries) do
    MangAdmin:PrepareScript(e[1], e[2], e[3])
  end
end

function InitControls()

  --[[ GM Tab ]]
  BindButtons({
    { ma_gmonbutton,            Locale["tt_GMOnButton"],          function() ToggleGMMode("on") end },
    { ma_gmoffbutton,           Locale["tt_GMOffButton"],         function() ToggleGMMode("off") end },
    { ma_godonbutton,           Locale["tt_GodOnButton"],         function() ToggleGodMode("on") end },
    { ma_godoffbutton,          Locale["tt_GodOffButton"],        function() ToggleGodMode("off") end },
    { ma_cooldownonbutton,      Locale["tt_CooldownOnButton"],    function() ToggleCooldownCheat("on") end },
    { ma_cooldownoffbutton,     Locale["tt_CooldownOffButton"],   function() ToggleCooldownCheat("off") end },
    { ma_casttimeonbutton,      Locale["tt_CastTimeOnButton"],    function() ToggleCastTimeCheat("on") end },
    { ma_casttimeoffbutton,     Locale["tt_CastTimeOffButton"],   function() ToggleCastTimeCheat("off") end },
    { ma_poweronbutton,         Locale["tt_PowerOnButton"],       function() TogglePowerCheat("on") end },
    { ma_poweroffbutton,        Locale["tt_PowerOffButton"],      function() TogglePowerCheat("off") end },
    { ma_flyonbutton,           Locale["tt_FlyOnButton"],         function() ToggleFlyMode("on") end },
    { ma_flyoffbutton,          Locale["tt_FlyOffButton"],        function() ToggleFlyMode("off") end },
    { ma_hoveronbutton,         Locale["tt_HoverOnButton"],       function() ToggleHoverMode("on") end },
    { ma_hoveroffbutton,        Locale["tt_HoverOffButton"],      function() ToggleHoverMode("off") end },
    { ma_whisperonbutton,       Locale["tt_WhispOnButton"],       function() ToggleWhisper("on") end },
    { ma_whisperoffbutton,      Locale["tt_WhispOffButton"],      function() ToggleWhisper("off") end },
    { ma_invisibleonbutton,     Locale["tt_InvisOnButton"],       function() ToggleVisible("off") end },
    { ma_invisibleoffbutton,    Locale["tt_InvisOffButton"],      function() ToggleVisible("on") end },
    { ma_taxicheatonbutton,     Locale["tt_TaxiOnButton"],        function() ToggleTaxicheat("on") end },
    { ma_taxicheatoffbutton,    Locale["tt_TaxiOffButton"],       function() ToggleTaxicheat("off") end },
    { ma_mapsonbutton,          Locale["tt_ShowMapsButton"],      function() ToggleMaps(1) end },
    { ma_instantkillbutton,     Locale["tt_instakill"],           function() InstantKill() end },
    { ma_speedslider,           Locale["tt_SpeedSlider"],         {{"OnMouseUp", function() SetSpeed() end}, {"OnValueChanged", function() ma_speedsliderText:SetText(TAConfig:GetColorCode("labeltext").."Speed:|r |cFFFFFF00"..string.format("%.1f", ma_speedslider:GetValue()).."|r") end}} },
    { ma_scaleslider,           Locale["tt_ScaleSlider"],         {{"OnMouseUp", function() SetScale() end}, {"OnValueChanged", function() ma_scalesliderText:SetText(TAConfig:GetColorCode("labeltext").."Scale:|r |cFFFFFF00"..string.format("%.1f", ma_scaleslider:GetValue()).."|r") end}} },
    { ma_bankbutton,            Locale["tt_BankButton"],          function() ShowBank() end },
    { ma_dismountbutton,        Locale["tt_Dismount"],            function() DismountPlayer() end },
    { ma_setjail_a_button,      Locale["tt_SetJail_A_Button"],    function() SetJail_A() end },
    { ma_setjail_h_button,      Locale["tt_SetJail_H_Button"],    function() SetJail_H() end },
    { ma_gridnaviaheadbutton,   Locale["tt_N"],                   function() GridNavigate(nil, nil); MangAdmin.db.char.nextGridWay = "north" end },
    { ma_gridnavibackbutton,    Locale["tt_S"],                   function() GridNavigate(nil, nil); MangAdmin.db.char.nextGridWay = "south" end },
    { ma_gridnavirightbutton,   Locale["tt_E"],                   function() GridNavigate(nil, nil); MangAdmin.db.char.nextGridWay = "east" end },
    { ma_gridnavileftbutton,    Locale["tt_W"],                   function() GridNavigate(nil, nil); MangAdmin.db.char.nextGridWay = "west" end },
    { ma_waterwalkonbutton,     Locale["tt_waterwalkonbutton"],   function() ToggleWaterwalk("on") end },
    { ma_waterwalkoffbutton,    Locale["tt_watewrwalkoffbutton"], function() ToggleWaterwalk("off") end },
    { ma_accountlockonbutton,   Locale["tt_accountlockonbutton"], function() ToggleAccountlock("on") end },
    { ma_accountlockoffbutton,  Locale["tt_accountlockoffbutton"], function() ToggleAccountlock("off") end },
    { ma_gmingamebutton,        Locale["tt_gmingamebutton"],      function() GMInGame() end },
    { ma_gmlistbutton,          Locale["tt_gmlistbutton"],        function() GMList() end },
    { ma_petcreatebutton,       Locale["tt_petcreatebutton"],     function() PetCreate() end },
    { ma_petlearnbutton,        Locale["tt_petlearnbutton"],      function() PetLearn() end },
    { ma_petunlearnbutton,      Locale["tt_petunlearnbutton"],    function() PetUnLearn() end },
    { ma_pettpbutton,           Locale["tt_pettpbutton"],         function() PetTP() end },
    { ma_lookuptaxibutton,      Locale["tt_lookuptaxibutton"],    function() LookupTaxi() end },
    { ma_gotaxinodebutton,      Locale["tt_gotaxinodebutton"],    function() GoTaxiNode() end },
    { ma_gotriggerbutton,       Locale["tt_gotriggerbutton"],     function() GoTrigger() end },
    { ma_goxybutton,            Locale["tt_goxybutton"],          function() GoXY() end },
    { ma_goxyzbutton,           Locale["tt_goxyzbutton"],         function() GoXYZ() end },
    { ma_gozonexybutton,        Locale["tt_gozonexybutton"],      function() GoZoneXY() end },
    { ma_lookupzonebutton,      Locale["tt_lookupzonebutton"],    function() LookupZone() end },
    { ma_castbutton,            Locale["tt_castbutton"],          function() Cast() end },
    { ma_castbackbutton,        Locale["tt_castbackbutton"],      function() CastBack() end },
    { ma_castdistbutton,        Locale["tt_castdistbutton"],      function() CastDist() end },
    { ma_castselfbutton,        Locale["tt_castselfbutton"],      function() CastSelf() end },
    { ma_casttargetbutton,      Locale["tt_casttargetbutton"],    function() CastTarget() end },
    { ma_listitembutton,        Locale["tt_listitembutton"],      function() ListItem() end },
    { ma_gmclearbutton,         Locale["tt_gmclearbutton"],       function() GmClear() end },
    { ma_acctcreatebutton,      Locale["tt_acctcreatebutton"],    function() AcctCreate() end },
    { ma_acctdeletebutton,      Locale["tt_acctdeletebutton"],    function() AcctDelete() end },
    { ma_acctaddonbutton,       Locale["tt_acctaddonbutton"],     function() AcctAddon() end },
    { ma_acctgmlvlbutton,       Locale["tt_acctgmlvlbutton"],    function() AcctGMLvl() end },
    { ma_acctpasswdbutton,      Locale["tt_acctpasswdbutton"],    function() AcctPasswd() end },
    { ma_gmnotifybutton,        Locale["tt_gmnotifybutton"],      function() GMNotify() end },
    { ma_teleaddbutton,         Locale["tt_teleaddbutton"],       function() TeleAddButton() end },
    { ma_teledelbutton,         Locale["tt_teledelbutton"],       function() TeleDelButton() end },
    { ma_speedsliderreset_button, Locale["tt_SpeedSliderReset"],  function() ResetSpeed() end },
    { ma_scalesliderreset_button, Locale["tt_ScaleSliderReset"],  function() ResetScale() end },
  })

  local sliderLbl = TAConfig:GetColorCode("labeltext")

  ma_speedslider:SetOrientation("HORIZONTAL")
  ma_speedslider:SetMinMaxValues(.5, 30)
  ma_speedslider:SetValueStep(0.5)
  ma_speedslider:SetValue(1)
  ma_speedsliderText:SetText(sliderLbl.."Speed:|r |cFFFFFF001.0|r")
  ma_speedsliderLow:SetText("")
  ma_speedsliderHigh:SetText("")

  ma_scaleslider:SetOrientation("HORIZONTAL")
  ma_scaleslider:SetMinMaxValues(0.1, 10)
  ma_scaleslider:SetValueStep(0.1)
  ma_scaleslider:SetValue(1)
  ma_scalesliderText:SetText(sliderLbl.."Scale:|r |cFFFFFF001.0|r")
  ma_scalesliderLow:SetText("")
  ma_scalesliderHigh:SetText("")

  --[[ Char Tab ]]
  InitModelFrame()
  BindButtons({
    { ma_modelrotatelbutton,    Locale["tt_RotateLeft"],          function() ModelRotateLeft() end },
    { ma_modelrotaterbutton,    Locale["tt_RotateRight"],         function() ModelRotateRight() end },
    { ma_killbutton,            Locale["tt_killbutton"],          function() KillSomething() end },
    { ma_revivebutton,          Locale["tt_reviveplayer"],        function() RevivePlayer() end },
    { ma_savebutton,            Locale["tt_saveplayer"],          function() SavePlayer() end },
    { ma_kickbutton,            Locale["tt_KickButton"],          function() KickPlayer() end },
    { ma_cooldownbutton,        Locale["tt_CooldownButton"],      function() Cooldown() end },
    { ma_guidbutton,            Locale["tt_GUIDButton"],          function() ShowGUID() end },
    { ma_pinfobutton,           Locale["tt_PinfoButton"],         function() Pinfo() end },
    { ma_distancebutton,        Locale["tt_DistanceButton"],      function() Distance() end },
    { ma_recallbutton,          Locale["tt_RecallButton"],        function() Recall() end },
    { ma_demorphbutton,         Locale["tt_DemorphButton"],       function() Demorph() end },
    { ma_showmapsbutton,        Locale["tt_ShowMapsCharButton"],  function() ToggleMapsChar(1) end },
    { ma_hidemapsbutton,        Locale["tt_HideMapsCharButton"],  function() ToggleMapsChar(0) end },
    { ma_gpsbutton,             Locale["tt_GPSButton"],           function() GPS() end },
    { ma_learnlangbutton,       Locale["tt_learnlangbutton"],     function() LearnSpell(UIDropDownMenu_GetSelectedValue(ma_learnlangdropdown)) end },
    { ma_modifybutton,          Locale["tt_modifybutton"],        function() Modify(UIDropDownMenu_GetSelectedValue(ma_modifydropdown), ma_modifyeditbox:GetText()) end },
    { ma_resetbutton,           Locale["tt_resetbutton"],         function() Reset(UIDropDownMenu_GetSelectedValue(ma_resetdropdown)) end },
    { ma_modelzoominbutton,     Locale["tt_modelzoominbutton"],   function() CharModelZoomIn() end },
    { ma_modelzoomoutbutton,    Locale["tt_modelzoomoutbutton"],  function() CharModelZoomOut() end },
    { ma_charbindsight,         Locale["tt_charbindsight"],       function() CharBindSight() end },
    { ma_charunbindsight,       Locale["tt_charunbindsight"],     function() CharUnBindSight() end },
    { ma_charrenamebutton,      Locale["tt_charrename"],          function() CharRename() end },
    { ma_charcustomizebutton,   Locale["tt_charcustomize"],       function() CharCustomize() end },
    { ma_charchangeracebutton,  Locale["tt_charchangerace"],      function() CharChangeRace() end },
    { ma_charchangefactionbutton, Locale["tt_charchnagefaction"], function() CharChangeFaction() end },
    { ma_charcombatstopbutton,  Locale["tt_charcombatstop"],      function() CharCombatStop() end },
    { ma_charmaxskillbutton,    Locale["tt_charmaxskill"],        function() CharMaxSkill() end },
    { ma_charfreezebutton,      Locale["tt_charfreeze"],          function() CharFreeze() end },
    { ma_charunfreezebutton,    Locale["tt_charunfreeze"],        function() CharUnFreeze() end },
    { ma_charlistfreezebutton,  Locale["tt_charlistfreeze"],      function() CharListFreeze() end },
    { ma_charpossessbutton,     Locale["tt_charpossess"],         function() CharPossess() end },
    { ma_charunpossessbutton,   Locale["tt_charunpossess"],       function() CharUnPossess() end },
    { ma_charrepairitemsbutton, Locale["tt_charrepair"],          function() CharRepair() end },
    { ma_charclearbutton,       Locale["tt_gmclearbutton"],       function() ma_charactertarget:SetText("") end },
  })

  LearnLangDropDownInitialize()
  UIDropDownMenu_Initialize(ma_learnlangdropdown, LearnLangDropDownInitialize)
  UIDropDownMenu_SetWidth(ma_learnlangdropdown, 100)
  UIDropDownMenu_SetButtonWidth(ma_learnlangdropdown, 20)
  ModifyDropDownInitialize()
  UIDropDownMenu_Initialize(ma_modifydropdown, ModifyDropDownInitialize)
  UIDropDownMenu_SetWidth(ma_modifydropdown, 100)
  UIDropDownMenu_SetButtonWidth(ma_modifydropdown, 20)
  ResetDropDownInitialize()
  UIDropDownMenu_Initialize(ma_resetdropdown, ResetDropDownInitialize)
  UIDropDownMenu_SetWidth(ma_resetdropdown, 100)
  UIDropDownMenu_SetButtonWidth(ma_resetdropdown, 20)

  --[[ Char Tab (continued) ]]
  BindButtons({
    { ma_banbutton,             Locale["tt_banbutton"],           function() BanButton() end },
    { ma_gonamebutton,          Locale["tt_gonamebutton"],        function() GoNameButton() end },
    { ma_createguildbutton,     Locale["tt_createguildbutton"],   function() CreateGuildButton() end },
    { ma_baninfobutton,         Locale["tt_baninfobutton"],       function() BanInfoButton() end },
    { ma_groupgobutton,         Locale["tt_groupgobutton"],       function() GroupGoButton() end },
    { ma_guildinvitebutton,     Locale["tt_guildinvitebutton"],   function() GuildInviteButton() end },
    { ma_banlistbutton,         Locale["tt_banlistbutton"],       function() BanlistButton() end },
    { ma_namegobutton,          Locale["tt_namegobutton"],        function() NameGoButton() end },
    { ma_guildrankbutton,       Locale["tt_guildrankbutton"],     function() GuildRankButton() end },
    { ma_telegroupbutton,       Locale["tt_telegroupbutton"],     function() TeleGroupButton() end },
    { ma_unbanbutton,           Locale["tt_unbanbutton"],         function() UnBanButton() end },
    { ma_guilddeletebutton,     Locale["tt_guilddeletebutton"],   function() GuildDeleteButton() end },
    { ma_guilduninvitebutton,   Locale["tt_guilduninvitebutton"], function() GuildUninviteButton() end },
    { ma_telenamebutton,        Locale["tt_telenamebutton"],      function() TeleNameButton() end },
    { ma_mutebutton,            Locale["tt_mutebutton"],          function() MuteButton() end },
    { ma_charmorphbutton,       Locale["tt_charmorphbutton"],     function() CharMorphButton() end },
    { ma_charaurabutton,        Locale["tt_charaurabutton"],      function() CharAuraButton() end },
    { ma_charunaurabutton,      Locale["tt_charunaurabutton"],    function() CharUnAuraButton() end },
    { ma_jailabutton,           Locale["tt_JailAButton"],         function() JailA() end },
    { ma_jailhbutton,           Locale["tt_JailHButton"],         function() JailH() end },
    { ma_unjailbutton,          Locale["tt_UnJailButton"],        function() UnJail() end },
    { ma_unmutebutton,          Locale["tt_UnMuteButton"],        function() UnMuteButton() end },
    { ma_questaddbutton,        Locale["tt_QuestAddButton"],      function() QuestAddButton() end },
    { ma_questcompletebutton,   Locale["tt_QuestCompleteButton"], function() QuestCompleteButton() end },
    { ma_questremovebutton,     Locale["tt_QuestRemoveButton"],   function() QuestRemoveButton() end },
    { ma_damagebutton,          Locale["tt_DamageButton"],        function() DamageButton() end },
    { ma_hideareabutton,        Locale["tt_HideAreaButton"],      function() HideAreaButton() end },
    { ma_showareabutton,        Locale["tt_ShowAreaButton"],      function() ShowAreaButton() end },
    { ma_honoraddbutton,        Locale["tt_HonorAddButton"],      function() HonorAddButton() end },
    { ma_honorupdatebutton,     Locale["tt_HonorUpdateButton"],   function() HonorUpdateButton() end },
  })

  --[[ NPC Tab ]]
  InitModelFrameNPC()
  BindButtons({
    { ma_npcmodelrotatelbutton, Locale["tt_NPCRotateLeft"],       function() NpcModelRotateLeft() end },
    { ma_npcmodelrotaterbutton, Locale["tt_NPCRotateRight"],      function() NpcModelRotateRight() end },
    { ma_npckillbutton,         Locale["tt_NPCKillButton"],       function() NPCKillSomething() end },
    { ma_respawnbutton,         Locale["tt_npcrespawn"],          function() Respawn() end },
    { ma_npcdistancebutton,     Locale["tt_NPCDistanceButton"],   function() NPCDistance() end },
    { ma_npcguidbutton,         Locale["tt_NPCGUIDButton"],       function() NPCShowGUID() end },
    { ma_npcdemorphbutton,      Locale["tt_NPCDemorph"],          function() NPCDemorph() end },
    { ma_npcmovebutton,         Locale["tt_NPCMove"],             function() NPCMove() end },
    { ma_npcdelbutton,          Locale["tt_NPCDel"],              function() NPCDel() end },
    { ma_NPC_guidgetbutton,     Locale["tt_getguid"],             function() NPC_GUID_Get() end },
    { ma_NPC_addbutton,         Locale["tt_NPCAdd"],              function() NPC_Add() end },
    { ma_npcgobutton,           Locale["tt_NPCGo"],               function() NPCGo() end },
    { ma_npcmorphbutton,        Locale["tt_NPCMorph"],            function() NPCMorph() end },
    { ma_npcsaybutton,          Locale["tt_NPCSay"],              function() NPCSay() end },
    { ma_npcyellbutton,         Locale["tt_NPCYell"],             function() NPCYell() end },
    { ma_npcaurabutton,         Locale["tt_NPCAura"],             function() NPCAura() end },
    { ma_npcunaurabutton,       Locale["tt_NPCUnaura"],           function() NPCUnaura() end },
    { ma_npcemotebutton,        Locale["tt_PlayEmote"],           function() NpcEmote(UIDropDownMenu_GetSelectedValue(ma_npcemotedropdown)) end },
    { ma_npcemotebutton_a,      Locale["tt_PlayEmote"],           function() NpcEmote(UIDropDownMenu_GetSelectedValue(ma_npcemotedropdown_a)) end },
    { ma_npcdisplayupbutton,    Locale["tt_DisplayUp"],           function() DisplayUP() end },
    { ma_npcdisplaydownbutton,  Locale["tt_DisplayDown"],         function() DisplayDown() end },
    { ma_npcID_UPbutton,        Locale["tt_IDUp"],                function() ID_UP() end },
    { ma_npcID_DOWNbutton,      Locale["tt_IDDown"],              function() ID_DOWN() end },
    { ma_npcmodelzoominbutton,  Locale["tt_npcmodelzoominbutton"], function() NPCModelZoomIn() end },
    { ma_npcmodelzoomoutbutton, Locale["tt_npcmodelzoomoutbutton"], function() NPCModelZoomOut() end },
    { ma_npcbindsight,          Locale["tt_npcbindsight"],        function() NPCBindSight() end },
    { ma_npcunbindsight,        Locale["tt_npcunbindsight"],      function() NPCUnBindSight() end },
    { ma_npccometomebutton,     Locale["tt_npccometome"],         function() NPCComeToMe() end },
    { ma_npcpossessbutton,      Locale["tt_npcpossess"],          function() NPCPossess() end },
    { ma_npcunpossessbutton,    Locale["tt_npcunpossess"],        function() NPCUnPossess() end },
    { ma_npcfreezebutton,       Locale["tt_NPCFreezeButton"],     function() NPCFreeze() end },
    { ma_npcfreezedelbutton,    Locale["tt_NPCFreezeDelButton"],  function() NPCFreezeDEL() end },
    { ma_way_endaddbutton,      Locale["tt_WayEndAdd"],           function() WayEndAdd() end },
    { ma_npcunfreeze_addwaybutton, Locale["tt_NPCAddWay"],        function() NPCAdd_Way() end },
    { ma_way_modifyaddbutton,   Locale["tt_WayMAdd"],             function() WayModifyAdd() end },
    { ma_way_modifydelbutton,   Locale["tt_WayModifyDel"],        function() WayModifyDel() end },
    { ma_way_showonbutton,      Locale["tt_WayShow1"],            function() WayShowOn() end },
    { ma_way_showoffbutton,     Locale["tt_WayShow0"],            function() WayShowOff() end },
    { ma_npcunfreeze_addway_showonbutton, Locale["tt_NPCAdd_WayShowOn"], function() NPCAdd_WayShowOn() end },
    { ma_npcunfreeze_waybutton, Locale["tt_NPCUnFreeze_WayButton"], function() NPCUnFreeze_Way() end },
    { ma_npcunfreeze_randombutton, Locale["tt_NPCUnFreeze_RandomButton"], function() NPCUnFreeze_Random() end },
    { ma_movestackbutton,       Locale["tt_MoveStackButton"],     function() ShowMove() end },
    { ma_npcclearbutton,        Locale["tt_gmclearbutton"],       function() ma_npccharactertarget:SetText("") end },
  })

  --[[ Gob Tab ]]
  BindButtons({
    { ma_objgobutton,           Locale["tt_ObjGo"],               function() OBJGo() end },
    { ma_objaddbutton,          Locale["tt_ObjAdd"],              function() OBJAdd() end },
    { ma_objmovebutton,         Locale["tt_ObjMove"],             function() OBJMove() end },
    { ma_objturnbutton,         Locale["tt_ObjTurn"],             function() OBJTurn() end },
    { ma_objdelbutton,          Locale["tt_ObjDel"],              function() OBJDel() end },
    { ma_objnearbutton,         Locale["tt_ObjNear"],             function() OBJNear() end },
    { ma_objtargetbutton,       Locale["tt_ObjTarget"],           function() OBJTarget() end },
    { ma_gobactivatebutton,     Locale["tt_ObjActivate"],         function() OBJActivate() end },
    { ma_gobaddtempbutton,      Locale["tt_ObjAddTemp"],          function() OBJAddTemp() end },
    { ma_gobinfobutton,         Locale["tt_ObjInfo"],             function() OBJInfo() end },
    { ma_gobsetphasebutton,     Locale["tt_ObjSetPhase"],         function() OBJSetPhase() end },
  })
  InitGobModelFrame()
  BindButtons({
    { ma_gobmodelrotatelbutton, Locale["tt_RotateLeft"],          function() GobModelRotateLeft() end },
    { ma_gobmodelrotaterbutton, Locale["tt_RotateRight"],         function() GobModelRotateRight() end },
    { ma_gobmodelzoominbutton,  Locale["tt_modelzoominbutton"],   function() GobModelZoomIn() end },
    { ma_gobmodelzoomoutbutton, Locale["tt_modelzoomoutbutton"],  function() GobModelZoomOut() end },
    { ma_gobmoveforwardbutton,  "Move forward",                   function() DMFront() end },
    { ma_gobmovebackbutton,     "Move back",                      function() DMBack() end },
    { ma_gobmoveleftbutton,     "Move left",                      function() DMLeft() end },
    { ma_gobmoverightbutton,    "Move right",                     function() DMRight() end },
    { ma_gobmoveupbutton,       "Move up",                        function() DMUP() end },
    { ma_gobmovedownbutton,     "Move down",                      function() DMDown() end },
    { ma_spawnonmovecheck,      "",                               function() CheckToggle("spawn") end },
    { ma_moveonmovecheck,       "",                               function() CheckToggle("move") end },
  })

  --[[ Tele Tab ]]
  for i, cont in ipairs(TeleContinents) do
    MangAdmin:PrepareScript(getglobal("ma_ContScrollBarEntry"..i), nil, function() SelectCont(cont.code) end)
  end

  BindButtons({
    { ma_tele_searchbtn, "Switch to Search tab with Teleports selected", function()
        MangAdmin:InstantGroupToggle("search")
        MangAdmin:SetSearchType("tele")
      end },
    { ma_tele_custombtn, "Show custom teleport locations", function()
        TeleService:EnsureState()
        MangAdmin.db.char.selectedCont = "OT"
        MangAdmin.db.char.selectedZone = "Custom"
        TeleScrollUpdate()
        SubzoneScrollUpdate()
      end },
    { ma_tele_addcustombtn, "Save your current GPS location with the given name", function()
        if not CustomTeleService then
          MangAdmin:LogAction("Custom teleport service not loaded. Please relog.")
          return
        end
        local name = ma_tele_customnamebox:GetText()
        if name and name ~= "" then
          CustomTeleService:SaveLocation(name)
          ma_tele_customnamebox:SetText("")
        end
      end },
    { ma_tele_recorderbtn, "Open the Location Recorder tool", function()
        if ma_recorderframe then
          if ma_recorderframe:IsVisible() then
            FrameLib:HandleGroup("recorder", function(frame) frame:Hide() end)
          else
            FrameLib:HandleGroup("recorder", function(frame) frame:Show() end)
            ma_recorder_closeexportbtn:Hide()
            ma_recorder_exportbg:Hide()
            ma_recorder_exportscroll:Hide()
            if LocationRecorderService and LocationRecorderService.RefreshList then
              LocationRecorderService:RefreshList()
            end
          end
        end
      end },
  })

  --[[ Recorder Popup ]]
  BindButtons({
    { ma_recorder_closebtn, "Close the recorder window", function()
        FrameLib:HandleGroup("recorder", function(frame) frame:Hide() end)
      end },
    { ma_recorder_recordbtn, "Capture your current GPS coordinates for this location", function()
        if not LocationRecorderService then
          MangAdmin:LogAction("Location Recorder service not loaded. Please relog.")
          return
        end
        local cont = UIDropDownMenu_GetSelectedValue(ma_recorder_continent)
        local zone = ma_recorder_zone:GetText()
        local name = ma_recorder_locname:GetText()
        LocationRecorderService:RecordLocation(cont, zone, name)
      end },
    { ma_recorder_deletebtn, "Delete the selected recorded location", function()
        if not LocationRecorderService then return end
        local sel = LocationRecorderService._selectedIndex
        if not sel then
          MangAdmin:LogAction("Recorder: no location selected.")
          return
        end
        local list = LocationRecorderService:GetFlatList()
        local entry = list[sel]
        if entry then
          LocationRecorderService:DeleteLocation(entry.continent, entry.zone, entry.name)
          LocationRecorderService._selectedIndex = nil
          LocationRecorderService:RefreshList()
        end
      end },
    { ma_recorder_deleteallbtn, "Delete all recorded locations (with confirmation)", function()
        StaticPopup_Show("GMADMIN_RECORDER_DELETE_ALL")
      end },
    { ma_recorder_exportbtn, "Show recorded locations as copyable Lua code", function()
        if not LocationRecorderService then return end
        local lua = LocationRecorderService:ExportAsLua()
        ma_recorder_exportbox:SetText(lua)
        ma_recorder_exportbg:Show()
        ma_recorder_exportscroll:Show()
        ma_recorder_closeexportbtn:Show()
        ma_recorder_listbg:Hide()
        ma_recorder_scrollframe:Hide()
        for i = 1, 10 do getglobal("ma_recorder_row" .. i):Hide() end
      end },
    { ma_recorder_closeexportbtn, "Close the export view and return to the list", function()
        ma_recorder_exportbg:Hide()
        ma_recorder_exportscroll:Hide()
        ma_recorder_closeexportbtn:Hide()
        ma_recorder_listbg:Show()
        ma_recorder_scrollframe:Show()
        if LocationRecorderService and LocationRecorderService.RefreshList then
          LocationRecorderService:RefreshList()
        end
      end },
  })

  --[[ Tickets Tab ]]
  BindButtons({
    { ma_tabbutton_ticket,      Locale["tt_TicketButton"],        function() ShowTicketTab() end },
    { ma_onlineonlycheck,       "Toggle between all tickets and online-only", function() LoadTickets() end },
    { ma_goticketbutton,        "Teleport to the ticket's location",                          function() Ticket("goticket") end },
    { ma_gocharticketbutton,    "Teleport to the player who created the ticket",              function() Ticket("gochar") end },
    { ma_getcharticketbutton,   "Summon the player to your location",                         function() Ticket("getchar") end },
    { ma_whisperticketbutton,   "Send a whisper to the player",                               function() Ticket("whisper") end },
    { ma_recallticketbutton,    "Return to your previous location, or send a summoned player back to theirs", function() Ticket("recall") end },
    { ma_respondticketbutton,   "Add a visible response the player will see",                 function() Ticket("respond") end },
    { ma_commentticketbutton,   "Add an internal GM-only comment to the ticket",              function() Ticket("comment") end },
    { ma_resolveticketbutton,   "Mark the ticket as complete and notify the player",          function() Ticket("resolve") end },
    { ma_closeticketbutton,     "Silently close the ticket without notifying the player",     function() Ticket("close") end },
  })

  --[[ Misc Tab ]]
  BindButtons({
    { ma_changeweatherbutton,  nil,                               function() ChangeWeather(UIDropDownMenu_GetSelectedValue(ma_weatherdropdown)) end },
  })

  --[[ Settings Tab ]]
  BindButtons({
    { ma_bgcolorshowbutton,    nil,                               function() ShowColorPicker("bg") end },
    { ma_frmcolorshowbutton,   nil,                               function() ShowColorPicker("frm") end },
    { ma_btncolorshowbutton,   nil,                               function() ShowColorPicker("btn") end },
    { ma_drowcolorshowbutton,  nil,                               function() ShowColorPicker("drow") end },
    { ma_lblcolorshowbutton,   nil,                               function() ShowColorPicker("lbl") end },
    { ma_linkifiercolorbutton, nil,                               function() ShowColorPicker("linkifier") end },
    { ma_selbtncolorbutton,    nil,                               function() ShowColorPicker("selbtn") end },
    { ma_bodytextcolorbutton,  nil,                               function() ShowColorPicker("body") end },
    { ma_valuetextcolorbutton, nil,                               function() ShowColorPicker("value") end },
    { ma_applystylebutton,     nil,                               function() ApplyStyleChanges() end },
  })

  --[[ Server Tab ]]
  BindButtons({
    { ma_announcebutton,       Locale["tt_AnnounceButton"],       function() Announce(ma_announceeditbox:GetText()) end },
    { ma_resetannouncebutton,  nil,                               function() ma_announceeditbox:SetText("") end },
    { ma_loadtablebutton,      nil,                               function() ReloadTable(UIDropDownMenu_GetSelectedValue(ma_reloadtabledropdown)) end },
    { ma_loadscriptsbutton,    nil,                               function() ReloadScripts() end },

    -- Server Lifecycle panel
    { ma_lifecycleshutdownbutton,    Locale["tt_ShutdownButton"], function()
      local val = ma_lifecycledelayeditbox:GetText()
      StaticPopupDialogs["GMADMIN_CONFIRM_SHUTDOWN"].OnAccept = function() Shutdown(val) end
      StaticPopup_Show("GMADMIN_CONFIRM_SHUTDOWN")
    end },
    { ma_lifecyclerestartbutton,     Locale["tt_RestartButton"], function()
      local val = ma_lifecycledelayeditbox:GetText()
      StaticPopupDialogs["GMADMIN_CONFIRM_RESTART"].OnAccept = function() ServerRestart(val) end
      StaticPopup_Show("GMADMIN_CONFIRM_RESTART")
    end },
    { ma_lifecycleidleshutdownbutton, Locale["tt_IdleShutdownButton"], function()
      local val = ma_lifecycledelayeditbox:GetText()
      StaticPopupDialogs["GMADMIN_CONFIRM_IDLE_SHUTDOWN"].OnAccept = function() IdleShutdown(val) end
      StaticPopup_Show("GMADMIN_CONFIRM_IDLE_SHUTDOWN")
    end },
    { ma_lifecycleidlerestartbutton, Locale["tt_IdleRestartButton"], function()
      local val = ma_lifecycledelayeditbox:GetText()
      StaticPopupDialogs["GMADMIN_CONFIRM_IDLE_RESTART"].OnAccept = function() IdleRestart(val) end
      StaticPopup_Show("GMADMIN_CONFIRM_IDLE_RESTART")
    end },
    { ma_lifecyclecancelbutton,      Locale["tt_CancelAllButton"],  function() CancelAll() end },

    -- Maintenance panel
    { ma_serverclosedonbutton,       Locale["tt_ServerClosedOnButton"],     function() StaticPopup_Show("GMADMIN_CONFIRM_SERVER_CLOSED") end },
    { ma_serverclosedoffbutton,      Locale["tt_ServerClosedOffButton"],    function() SetClosed(false) end },
    { ma_cleancorpsesbutton,         Locale["tt_CleanCorpsesButton"],       function() CleanCorpses() end },

    -- MOTD panel
    { ma_setmotdbutton,              Locale["tt_SetMotdButton"],            function() SetMotd(ma_motdeditbox:GetText()) end },
    { ma_showmotdbutton,             Locale["tt_ShowMotdButton"],           function() ShowMotd() end },
    { ma_setplimitbutton,            Locale["tt_SetPlayerLimitButton"],     function() SetPlayerLimit(ma_plimiteditbox:GetText()) end },
  })

  --[[ Bots Tab ]]
  BindButtons({
    { ma_botsattackbutton,       Locale["tt_BotsAttackButton"],       function() BotsAttack() end },
    { ma_botsaggressiveonbutton, Locale["tt_BotsAggressiveOnButton"], function() BotsAggressiveOn() end },
    { ma_botsaggressiveoffbutton, Locale["tt_BotsAggressiveOffButton"], function() BotsAggressiveOff() end },
    { ma_botsfollowonbutton,     Locale["tt_BotsFollowOnButton"],     function() BotsFollowOn() end },
    { ma_botsfollowoffbutton,    Locale["tt_BotsFollowOffButton"],    function() BotsFollowOff() end },
    { ma_botsrolebutton,         Locale["tt_BotsRoleButton"],         function() BotsSetRole(UIDropDownMenu_GetSelectedValue(ma_bots_roledropdown)) end },
    { ma_botsaddtogroupbutton,   Locale["tt_BotsAddToGroupButton"],   function() BotsAddToGroup(UIDropDownMenu_GetSelectedValue(ma_bots_roledropdown), ma_bots_addgroupamounteditbox:GetText()) end },
    { ma_botaddbutton,           Locale["tt_BotAddButton"],           function() BotAdd(UIDropDownMenu_GetSelectedValue(ma_bots_roledropdown), ma_bots_addamounteditbox:GetText()) end },
  })

  --[[ Who Tab ]]
  MangAdmin:PrepareScript(ma_whofilterbotsbutton, nil, function()
    if not MangAdmin.db.account.who then
      MangAdmin.db.account.who = { filterBots = true, showGMsOnly = false }
    end
    MangAdmin.db.account.who.filterBots = ma_whofilterbotsbutton:GetChecked() and true or false
    WhoUpdate()
  end)
  MangAdmin:PrepareScript(ma_whoshowgmsbutton, nil, function()
    if not MangAdmin.db.account.who then
      MangAdmin.db.account.who = { filterBots = true, showGMsOnly = false }
    end
    MangAdmin.db.account.who.showGMsOnly = ma_whoshowgmsbutton:GetChecked() and true or false
    WhoUpdate()
  end)
  BindButtons({
    { ma_resetwhobutton,        nil,                              function()
        if ma_whoid then ma_whoid:SetText("") end
        if ma_who then ma_who:SetText("") end
        if ma_whowhere then ma_whowhere:SetText("") end
        if ma_whophase then ma_whophase:SetText("") end
        if ma_whodetail then ma_whodetail:SetText("") end
        if ma_whodetail2 then ma_whodetail2:SetText("") end
      end },
    { ma_showwhobutton,         nil,                              function() ResetWho(); MangAdmin:ChatMsg(".account onlinelist") end },
    { ma_deletewhobutton,       nil,                              function() Who("delete") end },
    { ma_answerwhobutton,       nil,                              function() Who("answer") end },
    { ma_summonwhobutton,       nil,                              function() Who("getchar") end },
    { ma_gocharwhobutton,       nil,                              function() Who("gochar") end },
    { ma_whisperwhobutton,      nil,                              function() Who("whisper") end },
    { ma_who_customizebutton,   Locale["tt_who_customize"],       function() Who("customize") end },
    { ma_who_chardeletebutton,  Locale["tt_who_chardelete"],      function() Who("chardelete") end },
    { ma_who_charrenamebutton,  Locale["tt_who_charrename"],      function() Who("charrename") end },
    { ma_who_1daybanbutton,     Locale["tt_who_1daybanbutton"],   function() Who("1dayban") end },
    { ma_who_permbanbutton,     Locale["tt_who_permbanbutton"],   function() Who("permban") end },
    { ma_who_jailabutton,       Locale["tt_who_jailabutton"],     function() Who("jaila") end },
    { ma_who_jailhbutton,       Locale["tt_who_jailhbutton"],     function() Who("jailh") end },
    { ma_who_unjailbutton,      Locale["tt_who_unjailbutton"],    function() Who("unjail") end },
  })

end
