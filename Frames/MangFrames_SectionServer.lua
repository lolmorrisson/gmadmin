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

function MangAdmin:CreateServerSection()
  local transparency = {
    bg = TAConfig:GetTransparency("backgrounds"),
    btn = TAConfig:GetTransparency("buttons"),
    frm = TAConfig:GetTransparency("frames")
  }
  local color = TAConfig:GetStyleColors()

  local function BtnTex(n)
    return { name = n, color = {color.btn.r, color.btn.g, color.btn.b, transparency.btn} }
  end

  ---------------------------------------------------------------------------
  -- ZONE 1: Graphs (top-left, bigger) + Reload controls (top-right)
  ---------------------------------------------------------------------------
  local graphY    = -4
  local graphSize = 150
  local graphGap  = 8
  local graphFrm  = graphSize + 2

  FrameLib:BuildFrame({
    name = "ma_netgraphframe",
    group = "server",
    parent = ma_midframe,
    texture = { color = {0,0,0,0.7} },
    size = { width = graphFrm, height = graphFrm },
    setpoint = { pos = "TOPLEFT", offX = 6, offY = graphY },
    inherits = nil
  })

  FrameLib:BuildFontString({
    name = "ma_lagmetertext",
    group = "server",
    parent = ma_midframe,
    text = "Server Latency",
    setpoint = { pos = "TOPLEFT", offX = 6, offY = graphY - graphFrm - 4 }
  })

  RealGraph = Graph:CreateGraphRealtime("ma_netgraph_lag", ma_netgraphframe, "CENTER", "CENTER", 0, 0, graphSize, graphSize)
  local g = RealGraph
  g:SetAutoScale(false)
  g:SetGridSpacing(1.0, 10.0)
  g:SetYMax(120)
  g:SetXAxis(-10, 0)
  g:SetMode("RAW")
  g:SetBarColors({0.2, 0.0, 0.0, 0.4}, {1.0, 0.0, 0.0, 1.0})
  local lagTimer = CreateFrame("Frame", nil, ma_midframe)
  lagTimer.NextUpdate = GetTime()
  lagTimer:SetScript("OnUpdate", function()
    if lagTimer.NextUpdate > GetTime() then return end
    local down, up, lag = GetNetStats()
    g:AddBar(lag)
    ma_lagmetertext:SetText("Server Latency: "..lag.." ms")
    lagTimer.NextUpdate = lagTimer.NextUpdate + 1
  end)
  lagTimer:Show()

  local graph2X = 6 + graphFrm + graphGap
  local graphCaptionLine1Y = graphY - graphFrm - 4
  local graphCaptionLine2Y = graphY - graphFrm - 18
  local graph2TextW = graphFrm + 40

  FrameLib:BuildFrame({
    name = "ma_netgraphframe2",
    group = "server",
    parent = ma_midframe,
    texture = { color = {0,0,0,0.7} },
    size = { width = graphFrm, height = graphFrm },
    setpoint = { pos = "TOPLEFT", offX = graph2X, offY = graphY },
    inherits = nil
  })

  FrameLib:BuildFontString({
    name = "ma_lagmetertext2",
    group = "server",
    parent = ma_midframe,
    text = "Update Diff: ...",
    setpoint = { pos = "TOPLEFT", offX = graph2X, offY = graphCaptionLine1Y }
  })
  ma_lagmetertext2:SetWidth(graph2TextW)
  ma_lagmetertext2:SetJustifyH("LEFT")

  FrameLib:BuildFontString({
    name = "ma_difftext",
    group = "server",
    parent = ma_midframe,
    text = "Average Diff: ...",
    setpoint = { pos = "TOPLEFT", offX = graph2X, offY = graphCaptionLine2Y }
  })
  ma_difftext:SetWidth(graph2TextW)
  ma_difftext:SetJustifyH("LEFT")

  RealGraph = Graph:CreateGraphRealtime("ma_netgraph_diff", ma_netgraphframe2, "CENTER", "CENTER", 0, 0, graphSize, graphSize)
  local z = RealGraph
  z:SetAutoScale(false)
  z:SetGridSpacing(1.0, 10.0)
  z:SetYMax(300)
  z:SetXAxis(-10, 0)
  z:SetMode("RAW")
  z:SetBarColors({0.2, 0.0, 0.0, 0.4}, {0.0, 0.0, 1.0, 1.0})
  local diffTimer = CreateFrame("Frame", nil, ma_midframe)
  diffTimer.NextUpdate = GetTime()
  local diffCounter = 0
  diffTimer:SetScript("OnUpdate", function()
    diffCounter = diffCounter + 1
    if diffCounter > (tonumber(ma_delayparam:GetText()) or 20000) then
      MangAdmin:ChatMsg(".server info")
      diffCounter = 0
      local sNum = (ServerService and ServerService.GetUpdateDiffForGraph and ServerService:GetUpdateDiffForGraph()) or 0
      if sNum > 100 then
        z:SetBarColors({1.0, 0.0, 0.0, 1.0}, {1.0, 0.0, 0.0, 1.0})
      else
        z:SetBarColors({0.0, 1.0, 0.0, 1.0}, {0.0, 1.0, 0.0, 1.0})
      end
      z:AddBar(sNum)
    end
    if diffTimer.NextUpdate > GetTime() then return end
    diffTimer.NextUpdate = diffTimer.NextUpdate + 1
  end)
  diffTimer:Show()

  -- Reload controls (top-right, beside graphs)
  FrameLib:BuildFrame({
    name = "ma_reloadtabledropdown",
    group = "server",
    parent = ma_midframe,
    size = { width = 80, height = 20 },
    setpoint = { pos = "TOPLEFT", offX = 450, offY = -2 },
    inherits = "UIDropDownMenuTemplate"
  })

  FrameLib:BuildButton({
    name = "ma_loadtablebutton",
    group = "server",
    parent = ma_midframe,
    texture = BtnTex("ma_loadtablebutton_texture"),
    size = { width = 90, height = 20 },
    setpoint = { pos = "TOPLEFT", offX = 598, offY = -6 },
    text = "Reload Table"
  })

  FrameLib:BuildButton({
    name = "ma_loadscriptsbutton",
    group = "server",
    parent = ma_midframe,
    texture = BtnTex("ma_loadscriptsbutton_texture"),
    size = { width = 90, height = 20 },
    setpoint = { pos = "TOPLEFT", offX = 693, offY = -6 },
    text = "Reload Scripts"
  })

  ---------------------------------------------------------------------------
  -- ZONE 2: Announce (below graph captions — extra gap so it is not squished)
  ---------------------------------------------------------------------------
  local graphBottomX = graph2X + graphFrm
  local announceGapBelowCaptions = 28
  local announceY = graphCaptionLine2Y - 14 - announceGapBelowCaptions

  FrameLib:BuildFrame({
    type = "EditBox",
    name = "ma_announceeditbox",
    group = "server",
    parent = ma_midframe,
    size = { width = graphBottomX - 6, height = 20 },
    setpoint = { pos = "TOPLEFT", offX = 6, offY = announceY },
    inherits = "InputBoxTemplate"
  })

  FrameLib:BuildButton({
    name = "ma_announcebutton",
    group = "server",
    parent = ma_midframe,
    texture = BtnTex("ma_announcebutton_texture"),
    size = { width = 120, height = 20 },
    setpoint = { pos = "TOPLEFT", offX = 6, offY = announceY - 24 },
    text = Locale["ma_AnnounceButton"]
  })

  FrameLib:BuildButton({
    name = "ma_resetannouncebutton",
    group = "server",
    parent = ma_midframe,
    texture = BtnTex("ma_resetannouncebutton_texture"),
    size = { width = 120, height = 20 },
    setpoint = { pos = "TOPLEFT", offX = 132, offY = announceY - 24 },
    text = Locale["ma_ResetButton"]
  })

  ---------------------------------------------------------------------------
  -- ZONE 3: Right-side panels
  ---------------------------------------------------------------------------
  local panelX  = 325
  local panelW  = 455
  local pad     = 6
  local rowH    = 22
  local innerW  = panelW - pad * 2
  local lblClr  = "|cffffd200"
  local gap     = 5
  local editW   = 40

  -- Group 1: Server Lifecycle ----------------------------------------------
  local g1Y = -32
  local g1H = 68
  local actionW = 84

  FrameLib:BuildFrame({
    name = "ma_srv_lifecyclepanel",
    group = "server",
    parent = ma_midframe,
    texture = { color = {0, 0, 0, 0} },
    size = { width = panelW, height = g1H },
    setpoint = { pos = "TOPLEFT", offX = panelX, offY = g1Y },
    inherits = nil
  })

  FrameLib:BuildFontString({
    name = "ma_srv_lifecycle_header",
    group = "server",
    parent = ma_srv_lifecyclepanel,
    text = lblClr.."Server Lifecycle|r",
    setpoint = { pos = "TOPLEFT", offX = pad, offY = -4 }
  })

  -- Row 1: "Delay (sec):" label + shared editbox
  local lc1y = -18
  FrameLib:BuildFontString({
    name = "ma_srv_delay_label",
    group = "server",
    parent = ma_srv_lifecyclepanel,
    text = "Delay (sec):",
    setpoint = { pos = "TOPLEFT", offX = pad, offY = lc1y - 3 }
  })

  FrameLib:BuildFrame({
    type = "EditBox",
    name = "ma_lifecycledelayeditbox",
    group = "server",
    parent = ma_srv_lifecyclepanel,
    size = { width = 60, height = 20 },
    setpoint = { pos = "TOPLEFT", offX = pad + 75, offY = lc1y },
    inherits = "InputBoxTemplate"
  })

  -- Row 2: [Shutdown] [Restart] [Idle Shutdown] [Idle Restart] [Cancel All]
  local lc2y = lc1y - rowH - 4
  FrameLib:BuildButton({
    name = "ma_lifecycleshutdownbutton",
    group = "server",
    parent = ma_srv_lifecyclepanel,
    texture = BtnTex("ma_lifecycleshutdownbutton_texture"),
    size = { width = actionW, height = 20 },
    setpoint = { pos = "TOPLEFT", offX = pad, offY = lc2y },
    text = Locale["ma_ShutdownButton"]
  })

  FrameLib:BuildButton({
    name = "ma_lifecyclerestartbutton",
    group = "server",
    parent = ma_srv_lifecyclepanel,
    texture = BtnTex("ma_lifecyclerestartbutton_texture"),
    size = { width = actionW, height = 20 },
    setpoint = { pos = "TOPLEFT", offX = pad + (actionW + gap) * 1, offY = lc2y },
    text = Locale["ma_RestartButton"]
  })

  FrameLib:BuildButton({
    name = "ma_lifecycleidleshutdownbutton",
    group = "server",
    parent = ma_srv_lifecyclepanel,
    texture = BtnTex("ma_lifecycleidleshutdownbutton_texture"),
    size = { width = actionW, height = 20 },
    setpoint = { pos = "TOPLEFT", offX = pad + (actionW + gap) * 2, offY = lc2y },
    text = Locale["ma_IdleShutdownButton"]
  })

  FrameLib:BuildButton({
    name = "ma_lifecycleidlerestartbutton",
    group = "server",
    parent = ma_srv_lifecyclepanel,
    texture = BtnTex("ma_lifecycleidlerestartbutton_texture"),
    size = { width = actionW, height = 20 },
    setpoint = { pos = "TOPLEFT", offX = pad + (actionW + gap) * 3, offY = lc2y },
    text = Locale["ma_IdleRestartButton"]
  })

  FrameLib:BuildButton({
    name = "ma_lifecyclecancelbutton",
    group = "server",
    parent = ma_srv_lifecyclepanel,
    texture = BtnTex("ma_lifecyclecancelbutton_texture"),
    size = { width = actionW, height = 20 },
    setpoint = { pos = "TOPLEFT", offX = pad + (actionW + gap) * 4, offY = lc2y },
    text = Locale["ma_CancelAllButton"]
  })

  -- Group 2: Maintenance ---------------------------------------------------
  local g2Y = g1Y - g1H - 6
  local g2H = 46
  local mBtnW = 110

  FrameLib:BuildFrame({
    name = "ma_srv_maintpanel",
    group = "server",
    parent = ma_midframe,
    texture = { color = {0, 0, 0, 0} },
    size = { width = panelW, height = g2H },
    setpoint = { pos = "TOPLEFT", offX = panelX, offY = g2Y },
    inherits = nil
  })

  FrameLib:BuildFontString({
    name = "ma_srv_maint_header",
    group = "server",
    parent = ma_srv_maintpanel,
    text = lblClr.."Maintenance|r",
    setpoint = { pos = "TOPLEFT", offX = pad, offY = -4 }
  })

  -- Row 1: [Closed: ON] [Closed: OFF] [Clean Corpses]
  local m1y = -18
  FrameLib:BuildButton({
    name = "ma_serverclosedonbutton",
    group = "server",
    parent = ma_srv_maintpanel,
    texture = BtnTex("ma_serverclosedonbutton_texture"),
    size = { width = mBtnW, height = 20 },
    setpoint = { pos = "TOPLEFT", offX = pad, offY = m1y },
    text = Locale["ma_ServerClosedOnButton"]
  })

  FrameLib:BuildButton({
    name = "ma_serverclosedoffbutton",
    group = "server",
    parent = ma_srv_maintpanel,
    texture = BtnTex("ma_serverclosedoffbutton_texture"),
    size = { width = mBtnW, height = 20 },
    setpoint = { pos = "TOPLEFT", offX = pad + mBtnW + gap, offY = m1y },
    text = Locale["ma_ServerClosedOffButton"]
  })

  FrameLib:BuildButton({
    name = "ma_cleancorpsesbutton",
    group = "server",
    parent = ma_srv_maintpanel,
    texture = BtnTex("ma_cleancorpsesbutton_texture"),
    size = { width = mBtnW, height = 20 },
    setpoint = { pos = "TOPLEFT", offX = pad + (mBtnW + gap) * 2, offY = m1y },
    text = Locale["ma_CleanCorpsesButton"]
  })

  -- Group 3: Message of the Day --------------------------------------------
  local g3Y = g2Y - g2H - 6
  local g3H = 68

  FrameLib:BuildFrame({
    name = "ma_srv_motdpanel",
    group = "server",
    parent = ma_midframe,
    texture = { color = {0, 0, 0, 0} },
    size = { width = panelW, height = g3H },
    setpoint = { pos = "TOPLEFT", offX = panelX, offY = g3Y },
    inherits = nil
  })

  FrameLib:BuildFontString({
    name = "ma_srv_motd_header",
    group = "server",
    parent = ma_srv_motdpanel,
    text = lblClr.."Message of the Day|r",
    setpoint = { pos = "TOPLEFT", offX = pad, offY = -4 }
  })

  -- Row 1: MOTD editbox
  local t1y = -18
  FrameLib:BuildFrame({
    type = "EditBox",
    name = "ma_motdeditbox",
    group = "server",
    parent = ma_srv_motdpanel,
    size = { width = innerW, height = 20 },
    setpoint = { pos = "TOPLEFT", offX = pad, offY = t1y },
    inherits = "InputBoxTemplate"
  })

  -- Row 2: [Set MOTD] [Show MOTD] ... [Player Limit: [___] [Set Limit]]
  local t2y = t1y - rowH - 4
  FrameLib:BuildButton({
    name = "ma_setmotdbutton",
    group = "server",
    parent = ma_srv_motdpanel,
    texture = BtnTex("ma_setmotdbutton_texture"),
    size = { width = 90, height = 20 },
    setpoint = { pos = "TOPLEFT", offX = pad, offY = t2y },
    text = Locale["ma_SetMotdButton"]
  })

  FrameLib:BuildButton({
    name = "ma_showmotdbutton",
    group = "server",
    parent = ma_srv_motdpanel,
    texture = BtnTex("ma_showmotdbutton_texture"),
    size = { width = 90, height = 20 },
    setpoint = { pos = "TOPLEFT", offX = pad + 90 + gap, offY = t2y },
    text = Locale["ma_ShowMotdButton"]
  })

  FrameLib:BuildFontString({
    name = "ma_srv_plimit_label",
    group = "server",
    parent = ma_srv_motdpanel,
    text = "Player Limit:",
    setpoint = { pos = "TOPLEFT", offX = pad + 250, offY = t2y - 3 }
  })

  FrameLib:BuildFrame({
    type = "EditBox",
    name = "ma_plimiteditbox",
    group = "server",
    parent = ma_srv_motdpanel,
    size = { width = editW, height = 20 },
    setpoint = { pos = "TOPLEFT", offX = pad + 330, offY = t2y },
    inherits = "InputBoxTemplate"
  })

  FrameLib:BuildButton({
    name = "ma_setplimitbutton",
    group = "server",
    parent = ma_srv_motdpanel,
    texture = BtnTex("ma_setplimitbutton_texture"),
    size = { width = 70, height = 20 },
    setpoint = { pos = "TOPLEFT", offX = pad + 330 + editW + gap, offY = t2y },
    text = Locale["ma_SetPlayerLimitButton"]
  })

  ---------------------------------------------------------------------------
  -- Server info bar (bottom) — created before weather so weather can anchor above it
  ---------------------------------------------------------------------------
  FrameLib:BuildFrame({
    name = "ma_serverinfobar",
    group = "server",
    parent = ma_midframe,
    texture = { color = {0, 0, 0, 0.4} },
    size = { width = 770, height = 52 },
    setpoint = { pos = "BOTTOMLEFT", offX = 10, offY = 5 },
    inherits = nil
  })

  FrameLib:BuildFontString({
    name = "ma_infouptimetext",
    group = "server",
    parent = ma_serverinfobar,
    text = "Server Uptime: ...",
    setpoint = { pos = "TOPLEFT", offX = 10, offY = -6 }
  })

  FrameLib:BuildFontString({
    name = "ma_infoonlinetext",
    group = "server",
    parent = ma_serverinfobar,
    text = "Players Online: ...",
    setpoint = { pos = "TOPLEFT", offX = 300, offY = -6 }
  })

  FrameLib:BuildFontString({
    name = "ma_infomaxonlinetext",
    group = "server",
    parent = ma_serverinfobar,
    text = "Maximum Online: ...",
    setpoint = { pos = "TOPLEFT", offX = 455, offY = -6 }
  })

  local revLabelGap = 6
  FrameLib:BuildFontString({
    name = "ma_inforevisionlabel",
    group = "server",
    parent = ma_serverinfobar,
    text = "",
    setpoint = { pos = "TOPLEFT", offX = 10, offY = -28 }
  })
  ma_inforevisionlabel:SetJustifyH("LEFT")
  ma_inforevisionlabel:SetJustifyV("TOP")
  ma_inforevisionlabel:SetText(TAConfig:ApplyCurrentLabelColor(Locale["info_revision"]))
  FrameLib:BuildFontString({
    name = "ma_inforevisionvalue",
    group = "server",
    parent = ma_serverinfobar,
    text = "...",
    nonSpaceWrap = true,
    setpoint = { pos = "TOPLEFT", relTo = ma_inforevisionlabel, relPos = "TOPRIGHT", offX = revLabelGap, offY = 0 }
  })
  ma_inforevisionvalue:SetJustifyH("LEFT")
  ma_inforevisionvalue:SetJustifyV("TOP")

  FrameLib:BuildButton({
    name = "ma_inforefreshbutton",
    group = "server",
    parent = ma_serverinfobar,
    texture = BtnTex("ma_inforefreshbutton_texture"),
    size = { width = 60, height = 20 },
    setpoint = { pos = "CENTER", relPos = "RIGHT", offX = -40, offY = 0 },
    text = "Refresh"
  })

  -- Group 4: Weather — single row anchored in the gap above the info bar
  local g4H = 28
  local weatherAboveInfo = 14
  local weatherRowY = -10
  local weatherLabelW = 58
  local weatherDropdownW = 120
  local weatherDropdownLayoutW = 142
  local weatherGap = 16
  local weatherDropdownX = pad + weatherLabelW
  local weatherBtnX = weatherDropdownX + weatherDropdownLayoutW + weatherGap - 10
  local weatherLabelX = pad + 8
  local weatherLabelY = weatherRowY + 3
  local weatherBtnY = weatherRowY + 2

  FrameLib:BuildFrame({
    name = "ma_srv_weatherpanel",
    group = "server",
    parent = ma_midframe,
    texture = { color = {0, 0, 0, 0} },
    size = { width = panelW, height = g4H },
    setpoint = { pos = "BOTTOMLEFT", relTo = ma_serverinfobar, relPos = "TOPLEFT", offX = panelX - 10, offY = weatherAboveInfo },
    inherits = nil
  })

  FrameLib:BuildFontString({
    name = "ma_srv_weather_label",
    group = "server",
    parent = ma_srv_weatherpanel,
    text = lblClr..Locale["ma_WeatherLabel"].."|r",
    setpoint = { pos = "LEFT", relTo = ma_srv_weatherpanel, relPos = "TOPLEFT", offX = weatherLabelX, offY = weatherLabelY },
  })

  FrameLib:BuildFrame({
    name = "ma_weatherdropdown",
    group = "server",
    parent = ma_srv_weatherpanel,
    size = { width = weatherDropdownW, height = 20 },
    setpoint = { pos = "LEFT", relTo = ma_srv_weatherpanel, relPos = "TOPLEFT", offX = weatherDropdownX, offY = weatherRowY },
    inherits = "UIDropDownMenuTemplate",
  })

  FrameLib:BuildButton({
    name = "ma_changeweatherbutton",
    group = "server",
    parent = ma_srv_weatherpanel,
    texture = BtnTex("ma_changeweatherbutton_texture"),
    size = { width = 110, height = 20 },
    setpoint = { pos = "LEFT", relTo = ma_srv_weatherpanel, relPos = "TOPLEFT", offX = weatherBtnX, offY = weatherBtnY },
    text = Locale["ma_ApplyWeatherButton"],
  })

end
