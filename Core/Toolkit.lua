-------------------------------------------------------------------------------------------------------------
--
-- GMAdmin
-- Core/Toolkit.lua - Centralized theming, templates, and widget styling
--
-- Inspired by ElvUI's Toolkit. Provides named templates (Default,
-- Transparent, Panel, Header) and helper functions that apply consistent
-- styling across all addon frames and controls.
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

TAToolkit = TAToolkit or {}

-------------------------------------------------------------------------------------------------------------
-- Media / shared resources
-------------------------------------------------------------------------------------------------------------

TAToolkit.media = {
  font       = "Fonts\\FRIZQT__.TTF",
  fontSize   = 11,
  fontStyle  = "OUTLINE",
  blankTex   = "Interface\\Buttons\\WHITE8X8",

  backdropColor    = { 0.10, 0.10, 0.10, 0.85 },
  borderColor      = { 0.30, 0.30, 0.30, 1.0  },
  accentColor      = { 0.13, 0.64, 0.82, 1.0  },
  highlightColor   = { 1.00, 1.00, 1.00, 0.10 },
  textColor        = { 1.00, 0.82, 0.00, 1.0  },
  textColorWhite   = { 1.00, 1.00, 1.00, 1.0  },
  textColorLabel   = { 0.84, 0.78, 0.65, 1.0  },
}

-------------------------------------------------------------------------------------------------------------
-- Template definitions
--
-- Each template defines backdrop, background color, and border color.
-- Consumers call TAToolkit:SetTemplate(frame, "Default") and get a
-- consistent look without knowing the raw values.
-------------------------------------------------------------------------------------------------------------

local templates = {
  Default = {
    bgColor     = { 0.10, 0.10, 0.10, 0.85 },
    borderColor = { 0.30, 0.30, 0.30, 1.0  },
  },
  Transparent = {
    bgColor     = { 0.10, 0.10, 0.10, 0.50 },
    borderColor = { 0.30, 0.30, 0.30, 1.0  },
  },
  Panel = {
    bgColor     = { 0.06, 0.06, 0.06, 0.92 },
    borderColor = { 0.20, 0.20, 0.20, 1.0  },
  },
  Header = {
    bgColor     = { 0.15, 0.15, 0.15, 0.95 },
    borderColor = { 0.40, 0.40, 0.40, 1.0  },
  },
  Accent = {
    bgColor     = { 0.13, 0.64, 0.82, 0.25 },
    borderColor = { 0.13, 0.64, 0.82, 0.80 },
  },
  NoBackdrop = nil,
}

local sharedBackdrop = {
  bgFile   = TAToolkit.media.blankTex,
  edgeFile = TAToolkit.media.blankTex,
  tile     = false,
  tileSize = 0,
  edgeSize = 1,
  insets   = { left = 0, right = 0, top = 0, bottom = 0 },
}

-------------------------------------------------------------------------------------------------------------
-- SetTemplate: apply a named template to any frame
-------------------------------------------------------------------------------------------------------------

function TAToolkit:SetTemplate(frame, templateName)
  if not frame then return end
  templateName = templateName or "Default"
  local tpl = templates[templateName]

  if not tpl then
    frame:SetBackdrop(nil)
    return
  end

  frame:SetBackdrop(sharedBackdrop)
  frame:SetBackdropColor(unpack(tpl.bgColor))
  frame:SetBackdropBorderColor(unpack(tpl.borderColor))
  frame.taTemplate = templateName
end

-------------------------------------------------------------------------------------------------------------
-- CreateBackdrop: create a child frame behind `frame` with the given template
-------------------------------------------------------------------------------------------------------------

function TAToolkit:CreateBackdrop(frame, templateName)
  if not frame then return end
  templateName = templateName or "Default"

  local parent = frame
  if frame.IsObjectType and frame:IsObjectType("Texture") then
    parent = frame:GetParent()
  end

  if not frame.backdrop then
    frame.backdrop = CreateFrame("Frame", nil, parent)
  end

  local bd = frame.backdrop
  bd:SetPoint("TOPLEFT", frame, "TOPLEFT", -1, 1)
  bd:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 1, -1)

  local level = parent.GetFrameLevel and parent:GetFrameLevel() or 0
  if level > 0 then
    bd:SetFrameLevel(level - 1)
  else
    bd:SetFrameLevel(0)
  end

  self:SetTemplate(bd, templateName)
end

-------------------------------------------------------------------------------------------------------------
-- Font helpers
-------------------------------------------------------------------------------------------------------------

function TAToolkit:SetFont(fontString, size, style)
  if not fontString then return end
  size = size or self.media.fontSize
  style = style or self.media.fontStyle
  fontString:SetFont(self.media.font, size, style)
  if style == "NONE" or style == "" then
    fontString:SetShadowOffset(1, -1)
    fontString:SetShadowColor(0, 0, 0, 1)
  else
    fontString:SetShadowOffset(0, 0)
    fontString:SetShadowColor(0, 0, 0, 0)
  end
end

-------------------------------------------------------------------------------------------------------------
-- StyleButton: consistent hover/pushed/checked textures for buttons
-------------------------------------------------------------------------------------------------------------

function TAToolkit:StyleButton(button)
  if not button then return end

  if button.SetHighlightTexture and not button._taHover then
    local hover = button:CreateTexture(nil, "HIGHLIGHT")
    hover:SetAllPoints(button)
    hover:SetTexture(1, 1, 1, 0.15)
    hover:SetBlendMode("ADD")
    button:SetHighlightTexture(hover)
    button._taHover = hover
  end

  if button.SetPushedTexture and not button._taPushed then
    local pushed = button:CreateTexture(nil, "OVERLAY")
    pushed:SetAllPoints(button)
    pushed:SetTexture(0.9, 0.8, 0.1, 0.20)
    button:SetPushedTexture(pushed)
    button._taPushed = pushed
  end
end

-------------------------------------------------------------------------------------------------------------
-- StyleCheckBox: clean up a checkbox inheriting OptionsCheckButtonTemplate
-------------------------------------------------------------------------------------------------------------

function TAToolkit:StyleCheckBox(checkbox)
  if not checkbox then return end
  self:StyleButton(checkbox)
end

-------------------------------------------------------------------------------------------------------------
-- StyleEditBox: clean border/background for edit boxes
-------------------------------------------------------------------------------------------------------------

function TAToolkit:StyleEditBox(editbox)
  if not editbox then return end

  local name = editbox.GetName and editbox:GetName()
  if name then
    local left = _G[name.."Left"]
    local mid  = _G[name.."Mid"] or _G[name.."Middle"]
    local right = _G[name.."Right"]
    if left  then left:SetTexture(nil)  end
    if mid   then mid:SetTexture(nil)   end
    if right then right:SetTexture(nil) end
  end

  self:CreateBackdrop(editbox, "Default")
end

-------------------------------------------------------------------------------------------------------------
-- StyleScrollBar: skin a FauxScrollFrame's scrollbar
-------------------------------------------------------------------------------------------------------------

function TAToolkit:StyleScrollBar(scrollbar)
  if not scrollbar then return end

  local name = scrollbar.GetName and scrollbar:GetName()
  if not name then return end

  local track = _G[name.."Track"]
  local top   = _G[name.."Top"]
  local bot   = _G[name.."Bottom"]
  local mid   = _G[name.."Middle"]
  if track then track:SetTexture(nil) end
  if top   then top:SetTexture(nil)   end
  if bot   then bot:SetTexture(nil)   end
  if mid   then mid:SetTexture(nil)   end
end

-------------------------------------------------------------------------------------------------------------
-- StripTextures: remove all textures from a frame (useful when reskinning)
-------------------------------------------------------------------------------------------------------------

function TAToolkit:StripTextures(frame)
  if not frame or not frame.GetNumRegions then return end
  for i = 1, frame:GetNumRegions() do
    local region = select(i, frame:GetRegions())
    if region and region.IsObjectType and region:IsObjectType("Texture") then
      region:SetTexture(nil)
    end
  end
end

-------------------------------------------------------------------------------------------------------------
-- Color helpers (delegate to TAConfig when available)
-------------------------------------------------------------------------------------------------------------

function TAToolkit:GetAccentColor()
  if TAConfig and TAConfig.GetColor then
    return TAConfig:GetColor("buttons")
  end
  return unpack(self.media.accentColor)
end

function TAToolkit:GetFrameColor()
  if TAConfig and TAConfig.GetColor then
    return TAConfig:GetColor("frames")
  end
  return 0.4, 0.4, 0.4
end

function TAToolkit:GetBackgroundColor()
  if TAConfig and TAConfig.GetColor then
    return TAConfig:GetColor("backgrounds")
  end
  return 0.1, 0.1, 0.1
end
