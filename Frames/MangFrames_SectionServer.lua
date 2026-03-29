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
  -- ZONE 1: Server Controls Row (top bar, one line)
  ---------------------------------------------------------------------------
  FrameLib:BuildFrame({
    name = "ma_reloadtabledropdown",
    group = "server",
    parent = ma_midframe,
    size = { width = 80, height = 20 },
    setpoint = { pos = "TOPLEFT", offX = 2, offY = -2 },
    inherits = "UIDropDownMenuTemplate"
  })

  FrameLib:BuildButton({
    name = "ma_loadtablebutton",
    group = "server",
    parent = ma_midframe,
    texture = BtnTex("ma_loadtablebutton_texture"),
    size = { width = 90, height = 20 },
    setpoint = { pos = "TOPLEFT", offX = 170, offY = -6 },
    text = "Reload Table"
  })

  FrameLib:BuildButton({
    name = "ma_loadscriptsbutton",
    group = "server",
    parent = ma_midframe,
    texture = BtnTex("ma_loadscriptsbutton_texture"),
    size = { width = 90, height = 20 },
    setpoint = { pos = "TOPLEFT", offX = 265, offY = -6 },
    text = "Reload Scripts"
  })

  FrameLib:BuildFrame({
    type = "EditBox",
    name = "ma_shutdowneditbox",
    group = "server",
    parent = ma_midframe,
    size = { width = 30, height = 20 },
    setpoint = { pos = "TOPRIGHT", offX = -115, offY = -6 },
    inherits = "InputBoxTemplate"
  })

  FrameLib:BuildButton({
    name = "ma_shutdownbutton",
    group = "server",
    parent = ma_midframe,
    texture = BtnTex("ma_shutdownbutton_texture"),
    size = { width = 100, height = 20 },
    setpoint = { pos = "TOPRIGHT", offX = -10, offY = -6 },
    text = Locale["ma_ShutdownButton"]
  })

  ---------------------------------------------------------------------------
  -- ZONE 2: Graphs (left) + Announce (below graphs)
  ---------------------------------------------------------------------------
  local graphY = -32
  local graphSize = 120

  FrameLib:BuildFrame({
    name = "ma_netgraphframe",
    group = "server",
    parent = ma_midframe,
    texture = { color = {0,0,0,0.7} },
    size = { width = graphSize + 2, height = graphSize + 2 },
    setpoint = { pos = "TOPLEFT", offX = 10, offY = graphY },
    inherits = nil
  })

  FrameLib:BuildFontString({
    name = "ma_lagmetertext",
    group = "server",
    parent = ma_midframe,
    text = "^Server Latency",
    setpoint = { pos = "TOPLEFT", offX = 10, offY = graphY - graphSize - 6 }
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
    ma_lagmetertext:SetText("^Server Latency: "..lag.." ms")
    lagTimer.NextUpdate = lagTimer.NextUpdate + 1
  end)
  lagTimer:Show()

  FrameLib:BuildFrame({
    name = "ma_netgraphframe2",
    group = "server",
    parent = ma_midframe,
    texture = { color = {0,0,0,0.7} },
    size = { width = graphSize + 2, height = graphSize + 2 },
    setpoint = { pos = "TOPLEFT", offX = 140, offY = graphY },
    inherits = nil
  })

  FrameLib:BuildFontString({
    name = "ma_lagmetertext2",
    group = "server",
    parent = ma_midframe,
    text = "^Update Diff",
    setpoint = { pos = "TOPLEFT", offX = 140, offY = graphY - graphSize - 6 }
  })

  FrameLib:BuildFontString({
    name = "ma_difftext",
    group = "server",
    parent = ma_midframe,
    text = "",
    setpoint = { pos = "TOPLEFT", offX = 140, offY = graphY - graphSize - 20 }
  })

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
      local s = ma_difftext:GetText() or "0"
      local sNum = tonumber(s) or 0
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

  -- Announce area (below graphs, matching combined graph width)
  local announceY = graphY - graphSize - 38

  FrameLib:BuildFrame({
    type = "EditBox",
    name = "ma_announceeditbox",
    group = "server",
    parent = ma_midframe,
    size = { width = 255, height = 20 },
    setpoint = { pos = "TOPLEFT", offX = 10, offY = announceY },
    inherits = "InputBoxTemplate"
  })

  FrameLib:BuildButton({
    name = "ma_announcebutton",
    group = "server",
    parent = ma_midframe,
    texture = BtnTex("ma_announcebutton_texture"),
    size = { width = 120, height = 20 },
    setpoint = { pos = "TOPLEFT", offX = 10, offY = announceY - 24 },
    text = Locale["ma_AnnounceButton"]
  })

  FrameLib:BuildButton({
    name = "ma_resetannouncebutton",
    group = "server",
    parent = ma_midframe,
    texture = BtnTex("ma_resetannouncebutton_texture"),
    size = { width = 120, height = 20 },
    setpoint = { pos = "TOPLEFT", offX = 140, offY = announceY - 24 },
    text = Locale["ma_ResetButton"]
  })

  ---------------------------------------------------------------------------
  -- ZONE 2 RIGHT: Event controls (to the right of graphs)
  ---------------------------------------------------------------------------
  local evtX = 280

  FrameLib:BuildFontString({
    name = "ma_eventslabel",
    group = "server",
    parent = ma_midframe,
    text = "Game Events",
    setpoint = { pos = "TOPLEFT", offX = evtX, offY = graphY }
  })

  FrameLib:BuildButton({
    name = "ma_evt_refreshbtn",
    group = "server",
    parent = ma_midframe,
    texture = BtnTex("ma_evt_refreshbtn_texture"),
    size = { width = 100, height = 20 },
    setpoint = { pos = "TOPLEFT", offX = evtX + 380, offY = graphY },
    text = "Refresh"
  })

  ---------------------------------------------------------------------------
  -- ZONE 3: Events scroll list (right of graphs, below header)
  ---------------------------------------------------------------------------
  local evtScrollY = graphY - 18
  local evtScrollW = 490
  local evtScrollH = 220

  FrameLib:BuildFrame({
    type = "ScrollFrame",
    name = "ma_evt_scrollbar",
    group = "server",
    parent = ma_midframe,
    texture = { color = {0, 0, 0, 0.5} },
    size = { width = evtScrollW, height = evtScrollH },
    setpoint = { pos = "TOPLEFT", offX = evtX, offY = evtScrollY },
    inherits = "FauxScrollFrameTemplate"
  })

  local EVT_ROWS = 8
  local EVT_ROW_H = 24
  local EVT_ROW_GAP = 3

  for i = 1, EVT_ROWS do
    local sp
    if i == 1 then
      sp = { pos = "TOPLEFT", relTo = "ma_evt_scrollbar", relPos = "TOPLEFT", offX = 4, offY = -4 }
    else
      sp = { pos = "TOPLEFT", relTo = "ma_evt_row"..tostring(i - 1), relPos = "BOTTOMLEFT", offY = -EVT_ROW_GAP }
    end

    FrameLib:BuildButton({
      name = "ma_evt_row"..i,
      group = "server",
      parent = ma_midframe,
      setpoint = sp,
      texture = BtnTex("ma_evt_row"..i.."_texture"),
      size = { width = evtScrollW - 30, height = EVT_ROW_H },
    })

    FrameLib:BuildButton({
      name = "ma_evt_start"..i,
      group = "server",
      parent = getglobal("ma_evt_row"..i),
      texture = BtnTex("ma_evt_start"..i.."_texture"),
      size = { width = 40, height = EVT_ROW_H - 2 },
      setpoint = { pos = "RIGHT", offX = -46 },
      text = "Start"
    })

    FrameLib:BuildButton({
      name = "ma_evt_stop"..i,
      group = "server",
      parent = getglobal("ma_evt_row"..i),
      texture = BtnTex("ma_evt_stop"..i.."_texture"),
      size = { width = 40, height = EVT_ROW_H - 2 },
      setpoint = { pos = "RIGHT", offX = -2 },
      text = "Stop"
    })
  end

  ---------------------------------------------------------------------------
  -- ZONE 4: Server info bar (bottom)
  ---------------------------------------------------------------------------
  FrameLib:BuildFrame({
    name = "ma_serverinfobar",
    group = "server",
    parent = ma_midframe,
    texture = { color = {0, 0, 0, 0.4} },
    size = { width = 770, height = 45 },
    setpoint = { pos = "BOTTOMLEFT", offX = 10, offY = 5 },
    inherits = nil
  })

  FrameLib:BuildFontString({
    name = "ma_infoonlinetext",
    group = "server",
    parent = ma_serverinfobar,
    text = "Players Online: ...",
    setpoint = { pos = "TOPLEFT", offX = 10, offY = -6 }
  })

  FrameLib:BuildFontString({
    name = "ma_infomaxonlinetext",
    group = "server",
    parent = ma_serverinfobar,
    text = "Maximum Online: ...",
    setpoint = { pos = "TOPLEFT", offX = 180, offY = -6 }
  })

  FrameLib:BuildButton({
    name = "ma_inforefreshbutton",
    group = "server",
    parent = ma_serverinfobar,
    texture = BtnTex("ma_inforefreshbutton_texture"),
    size = { width = 60, height = 18 },
    setpoint = { pos = "TOPRIGHT", offX = -10, offY = -4 },
    text = "Refresh"
  })

  FrameLib:BuildFontString({
    name = "ma_infouptimetext",
    group = "server",
    parent = ma_serverinfobar,
    text = "Server Uptime: ...",
    setpoint = { pos = "TOPLEFT", offX = 10, offY = -24 }
  })

  FrameLib:BuildFontString({
    name = "ma_inforevisiontext",
    group = "server",
    parent = ma_serverinfobar,
    text = "TrinityCore Revision: ...",
    nonSpaceWrap = true,
    setpoint = { pos = "TOPRIGHT", offX = -10, offY = -24 }
  })
  ma_inforevisiontext:SetWidth(450)
  ma_inforevisiontext:SetJustifyH("RIGHT")

end
