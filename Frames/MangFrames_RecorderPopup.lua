-------------------------------------------------------------------------------------------------------------
--
-- GMAdmin
-- Frames/MangFrames_RecorderPopup.lua - Location Recorder popup window
--
--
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
-------------------------------------------------------------------------------------------------------------

local LIST_ROWS = 10
local ROW_HEIGHT = 18

function MangAdmin:CreateRecorderPopup()
  local transparency = {
    bg = TAConfig:GetTransparency("backgrounds"),
    btn = TAConfig:GetTransparency("buttons"),
    frm = TAConfig:GetTransparency("frames")
  }
  local color = TAConfig:GetStyleColors()
  local lblColor = TAConfig:GetColorCode("labeltext")

  local W, H = 520, 420
  local pad = 10
  local inputH = 20
  local btnH = 22

  ---------------------------------------------------------------------------
  -- Main draggable frame
  ---------------------------------------------------------------------------
  FrameLib:BuildFrame({
    name = "ma_recorderframe",
    group = "recorder",
    parent = UIParent,
    texture = { color = {color.bg.r, color.bg.g, color.bg.b, transparency.bg} },
    draggable = true,
    size = { width = W, height = H },
    setpoint = { pos = "CENTER" },
    frameStrata = "HIGH",
  })
  ma_recorderframe:Hide()
  ma_recorderframe:EnableKeyboard(false)

  ---------------------------------------------------------------------------
  -- Title bar
  ---------------------------------------------------------------------------
  FrameLib:BuildFontString({
    name = "ma_recorder_title",
    group = "recorder",
    parent = ma_recorderframe,
    text = "|cffffffffLocation Recorder|r",
    setpoint = { pos = "TOPLEFT", offX = pad, offY = -pad },
  })

  FrameLib:BuildButton({
    name = "ma_recorder_closebtn",
    group = "recorder",
    parent = ma_recorderframe,
    texture = {
      name = "ma_recorder_closebtn_texture",
      color = {color.btn.r, color.btn.g, color.btn.b, transparency.btn}
    },
    size = { width = 20, height = 20 },
    setpoint = { pos = "TOPRIGHT", offX = -pad, offY = -pad },
    text = "X",
  })

  ---------------------------------------------------------------------------
  -- Input row 1: Continent + Zone
  ---------------------------------------------------------------------------
  local row1Y = -(pad + 26)

  FrameLib:BuildFontString({
    name = "ma_recorder_contlabel",
    group = "recorder",
    parent = ma_recorderframe,
    text = lblColor .. "Continent:|r",
    setpoint = { pos = "TOPLEFT", offX = pad, offY = row1Y - 3 },
  })

  FrameLib:BuildFrame({
    name = "ma_recorder_continent",
    group = "recorder",
    parent = ma_recorderframe,
    size = { width = 80, height = inputH },
    setpoint = { pos = "TOPLEFT", offX = pad + 50, offY = row1Y + 4 },
    inherits = "UIDropDownMenuTemplate",
  })

  local contItems = {}
  for _, entry in ipairs(TeleContinents) do
    table.insert(contItems, { entry.code .. " - " .. entry.label, entry.code })
  end
  local function RecorderContDropDownInit()
    local info = UIDropDownMenu_CreateInfo()
    for _, v in ipairs(contItems) do
      info.text = v[1]; info.value = v[2]; info.checked = nil
      info.func = function(self) UIDropDownMenu_SetSelectedValue(ma_recorder_continent, self.value) end
      info.icon = nil; info.keepShownOnClick = nil
      UIDropDownMenu_AddButton(info, 1)
    end
    UIDropDownMenu_SetSelectedValue(ma_recorder_continent, contItems[1][2])
  end
  UIDropDownMenu_Initialize(ma_recorder_continent, RecorderContDropDownInit)
  UIDropDownMenu_SetWidth(ma_recorder_continent, 140)
  UIDropDownMenu_SetButtonWidth(ma_recorder_continent, 20)

  FrameLib:BuildFontString({
    name = "ma_recorder_zonelabel",
    group = "recorder",
    parent = ma_recorderframe,
    text = lblColor .. "Zone:|r",
    setpoint = { pos = "TOPLEFT", offX = pad + 230, offY = row1Y - 3 },
  })

  FrameLib:BuildFrame({
    type = "EditBox",
    name = "ma_recorder_zone",
    group = "recorder",
    parent = ma_recorderframe,
    size = { width = 210, height = inputH },
    setpoint = { pos = "TOPLEFT", offX = pad + 265, offY = row1Y },
    inherits = "InputBoxTemplate",
  })

  ---------------------------------------------------------------------------
  -- Input row 2: Location name
  ---------------------------------------------------------------------------
  local row2Y = row1Y - 28

  FrameLib:BuildFontString({
    name = "ma_recorder_namelabel",
    group = "recorder",
    parent = ma_recorderframe,
    text = lblColor .. "Location:|r",
    setpoint = { pos = "TOPLEFT", offX = pad, offY = row2Y - 3 },
  })

  FrameLib:BuildFrame({
    type = "EditBox",
    name = "ma_recorder_locname",
    group = "recorder",
    parent = ma_recorderframe,
    size = { width = 390, height = inputH },
    setpoint = { pos = "TOPLEFT", offX = pad + 60, offY = row2Y },
    inherits = "InputBoxTemplate",
  })

  local recorderEditBoxes = { ma_recorder_zone, ma_recorder_locname }
  for _, box in ipairs(recorderEditBoxes) do
    box:SetAutoFocus(false)
    box:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    box:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    box:SetScript("OnShow", function(self) self:ClearFocus() end)
  end

  local function UpdateRecorderFields()
    local zone = GetZoneText()
    if zone and zone ~= "" then
      ma_recorder_zone:SetText(zone)
    end
    local subzone = GetSubZoneText()
    if subzone and subzone ~= "" then
      ma_recorder_locname:SetText(subzone)
    end
  end

  ma_recorderframe:SetScript("OnShow", function()
    for _, box in ipairs(recorderEditBoxes) do box:ClearFocus() end
    UpdateRecorderFields()
  end)

  local zoneUpdateFrame = CreateFrame("Frame", nil, ma_recorderframe)
  zoneUpdateFrame:RegisterEvent("ZONE_CHANGED_NEW_AREA")
  zoneUpdateFrame:RegisterEvent("ZONE_CHANGED")
  zoneUpdateFrame:RegisterEvent("ZONE_CHANGED_INDOORS")
  zoneUpdateFrame:SetScript("OnEvent", function()
    if ma_recorderframe:IsVisible() then
      UpdateRecorderFields()
    end
  end)

  ---------------------------------------------------------------------------
  -- Action buttons
  ---------------------------------------------------------------------------
  local btnY = row2Y - 30

  FrameLib:BuildButton({
    name = "ma_recorder_recordbtn",
    group = "recorder",
    parent = ma_recorderframe,
    texture = {
      name = "ma_recorder_recordbtn_texture",
      color = {color.btn.r, color.btn.g, color.btn.b, transparency.btn}
    },
    size = { width = 120, height = btnH },
    setpoint = { pos = "TOPLEFT", offX = pad, offY = btnY },
    text = "Record Location",
  })

  FrameLib:BuildButton({
    name = "ma_recorder_deleteallbtn",
    group = "recorder",
    parent = ma_recorderframe,
    texture = {
      name = "ma_recorder_deleteallbtn_texture",
      color = {color.btn.r, color.btn.g, color.btn.b, transparency.btn}
    },
    size = { width = 120, height = btnH },
    setpoint = { pos = "TOPLEFT", offX = pad + 260, offY = btnY },
    text = "Delete All",
  })

  FrameLib:BuildButton({
    name = "ma_recorder_deletebtn",
    group = "recorder",
    parent = ma_recorderframe,
    texture = {
      name = "ma_recorder_deletebtn_texture",
      color = {color.btn.r, color.btn.g, color.btn.b, transparency.btn}
    },
    size = { width = 120, height = btnH },
    setpoint = { pos = "TOPLEFT", offX = pad + 130, offY = btnY },
    text = "Delete Selected",
  })

  ---------------------------------------------------------------------------
  -- Recorded locations list (scrollable)
  ---------------------------------------------------------------------------
  local listY = btnY - 30
  local listW = W - 2 * pad
  local listH = LIST_ROWS * (ROW_HEIGHT + 2) + 4

  FrameLib:BuildFrame({
    type = "Frame",
    name = "ma_recorder_listbg",
    group = "recorder",
    parent = ma_recorderframe,
    texture = { color = {0, 0, 0, 0.6} },
    size = { width = listW, height = listH },
    setpoint = { pos = "TOPLEFT", offX = pad, offY = listY },
  })

  FrameLib:BuildFrame({
    type = "ScrollFrame",
    name = "ma_recorder_scrollframe",
    group = "recorder",
    parent = ma_recorderframe,
    texture = { color = {0, 0, 0, 0} },
    size = { width = listW + 20, height = listH - 4 },
    setpoint = { pos = "TOPLEFT", offX = pad, offY = listY - 2 },
    inherits = "FauxScrollFrameTemplate",
  })

  for i = 1, LIST_ROWS do
    local entryName = "ma_recorder_row" .. i
    local sp
    if i == 1 then
      sp = { pos = "TOPLEFT", relTo = "ma_recorder_listbg", relPos = "TOPLEFT", offX = 2, offY = -2 }
    else
      sp = { pos = "TOPLEFT", relTo = "ma_recorder_row" .. (i - 1), relPos = "BOTTOMLEFT", offY = -2 }
    end
    FrameLib:BuildButton({
      name = entryName,
      group = "recorder",
      parent = ma_recorderframe,
      setpoint = sp,
      texture = {
        name = entryName .. "_texture",
        color = {color.btn.r, color.btn.g, color.btn.b, 0.35}
      },
      text = "",
      size = { width = listW - 24, height = ROW_HEIGHT },
    })
  end

  ---------------------------------------------------------------------------
  -- Export button + export text area
  ---------------------------------------------------------------------------
  local exportBtnY = listY - listH - 8

  FrameLib:BuildButton({
    name = "ma_recorder_exportbtn",
    group = "recorder",
    parent = ma_recorderframe,
    texture = {
      name = "ma_recorder_exportbtn_texture",
      color = {color.btn.r, color.btn.g, color.btn.b, transparency.btn}
    },
    size = { width = 100, height = btnH },
    setpoint = { pos = "TOPLEFT", offX = pad, offY = exportBtnY },
    text = "Export Lua",
  })

  FrameLib:BuildButton({
    name = "ma_recorder_closeexportbtn",
    group = "recorder",
    parent = ma_recorderframe,
    texture = {
      name = "ma_recorder_closeexportbtn_texture",
      color = {color.btn.r, color.btn.g, color.btn.b, transparency.btn}
    },
    size = { width = 100, height = btnH },
    setpoint = { pos = "TOPLEFT", offX = pad + 110, offY = exportBtnY },
    text = "Close Export",
  })
  ma_recorder_closeexportbtn:Hide()

  FrameLib:BuildFrame({
    type = "Frame",
    name = "ma_recorder_exportbg",
    group = "recorder",
    parent = ma_recorderframe,
    texture = { color = {0, 0, 0, 0.8} },
    size = { width = listW, height = listH + 50 },
    setpoint = { pos = "TOPLEFT", offX = pad, offY = listY },
  })
  ma_recorder_exportbg:Hide()

  local exportScroll = CreateFrame("ScrollFrame", "ma_recorder_exportscroll", ma_recorderframe, "UIPanelScrollFrameTemplate")
  exportScroll:SetPoint("TOPLEFT", ma_recorder_exportbg, "TOPLEFT", 4, -4)
  exportScroll:SetPoint("BOTTOMRIGHT", ma_recorder_exportbg, "BOTTOMRIGHT", -24, 4)
  exportScroll:Hide()

  local exportBox = CreateFrame("EditBox", "ma_recorder_exportbox", exportScroll)
  exportBox:SetMultiLine(true)
  exportBox:SetAutoFocus(false)
  exportBox:SetFontObject(GameFontHighlightSmall)
  exportBox:SetWidth(listW - 32)
  do
    local br, bg, bb = 1, 1, 1
    if TAConfig and TAConfig.GetColor then
      br, bg, bb = TAConfig:GetColor("valuetext")
    end
    exportBox:SetTextColor(br, bg, bb, 1)
  end
  exportBox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
  exportScroll:SetScrollChild(exportBox)

end
