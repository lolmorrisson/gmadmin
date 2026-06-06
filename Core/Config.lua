-------------------------------------------------------------------------------------------------------------
--
-- GMAdmin
-- Core/Config.lua - Centralized defaults and configuration accessors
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

TAConfig = TAConfig or {}

-------------------------------------------------------------------------------------------------------------
-- Default tables (extracted from GMAdmin.lua RegisterDefaults)
-------------------------------------------------------------------------------------------------------------

TAConfig.charDefaults = {
  functionQueue = {},
  requests = {
    tpinfo = false,
    ticket = false,
    ticketbody = 0,
    item = false,
    favitem = false,
    itemset = false,
    spell = false,
    skill = false,
    quest = false,
    creature = false,
    object = false,
    tele = false,
    event = false,
    favevent = false,
    toggle = false
  },
  nextGridWay = "ahead",
  selectedZone = nil,
  newTicketQueue = {},
  instantKillMode = false,
  msgDeltaTime = time(),
}

TAConfig.accountDefaults = {
  language = nil,
  localesearchstring = true,
  customTeleports = {},
  recordedLocations = {},
  favorites = {
    items = {},
    itemsets = {},
    spells = {},
    skills = {},
    quests = {},
    creatures = {},
    objects = {},
    teles = {},
    events = {}
  },
  buffer = {
    tickets = {},
    items = {},
    itemsets = {},
    spells = {},
    skills = {},
    quests = {},
    creatures = {},
    objects = {},
    teles = {},
    events = {},
    counter = 0
  },
  tickets = {
    selected = 0,
    count = 0,
    requested = 0,
    playerinfo = {},
    loading = false
  },
  logEntries = {},
  who = {
    filterBots = true,
    showGMsOnly = false
  },
  style = {
    updatedelay = "4000",
    showtooltips = true,
    showchat = false,
    showminimenu = true,
    transparency = {
      buttons = 0.85,
      frames = 0.65,
      backgrounds = 0.5
    },
    color = {
      buffer = {},
      buttons = {
        r = 60,
        g = 5,
        b = 0
      },
      frames = {
        r = 0,
        g = 0,
        b = 0
      },
      backgrounds = {
        r = 96,
        g = 0,
        b = 3
      },
      datarows = {
        r = 90,
        g = 30,
        b = 30
      },
      labeltext = {
        r = 222,
        g = 95,
        b = 36
      },
      linkifier = {
        r = 0.8705882352941177,
        g = 0.3725490196078432,
        b = 0.1411764705882353
      },
      selectedbutton = {
        r = 255,
        g = 209,
        b = 0
      },
      bodytext = {
        r = 255,
        g = 209,
        b = 0
      },
      valuetext = {
        r = 255,
        g = 255,
        b = 255
      }
    }
  }
}

-------------------------------------------------------------------------------------------------------------
-- Color normalization
-- The DB stores button/frame colors as 0-255 integers but WoW APIs expect 0-1 floats.
-- All consumers should use these accessors instead of reading raw DB values.
-------------------------------------------------------------------------------------------------------------

local function NormalizeComponent(v)
  v = tonumber(v) or 0
  if v > 1 then return v / 255 end
  return v
end

function TAConfig:NormalizeColor(raw)
  if not raw then return 0, 0, 0 end
  return NormalizeComponent(raw.r), NormalizeComponent(raw.g), NormalizeComponent(raw.b)
end

function TAConfig:GetColor(category)
  if not MangAdmin or not MangAdmin.db or not MangAdmin.db.account then
    local raw = self.accountDefaults.style.color[category]
    return self:NormalizeColor(raw)
  end
  local raw = MangAdmin.db.account.style.color[category]
  return self:NormalizeColor(raw)
end

function TAConfig:GetRawColor(category)
  if not MangAdmin or not MangAdmin.db or not MangAdmin.db.account then
    return self.accountDefaults.style.color[category]
  end
  return MangAdmin.db.account.style.color[category]
end

function TAConfig:GetTransparency(category)
  if not MangAdmin or not MangAdmin.db or not MangAdmin.db.account then
    return self.accountDefaults.style.transparency[category] or 1.0
  end
  return MangAdmin.db.account.style.transparency[category] or 1.0
end

function TAConfig:GetStyleColors()
  local br, bg, bb = self:GetColor("buttons")
  local fr, fg, fb = self:GetColor("frames")
  local bgr, bgg, bgb = self:GetColor("backgrounds")
  local drr, drg, drb = self:GetColor("datarows")
  local lr, lg, lb = self:GetColor("labeltext")
  return {
    btn  = { r = br, g = bg, b = bb },
    frm  = { r = fr, g = fg, b = fb },
    bg   = { r = bgr, g = bgg, b = bgb },
    drow = { r = drr, g = drg, b = drb },
    lbl  = { r = lr, g = lg, b = lb },
  }
end

function TAConfig:GetColorCode(category)
  local r, g, b = self:GetColor(category)
  local ri = math.floor(r * 255 + 0.5)
  local gi = math.floor(g * 255 + 0.5)
  local bi = math.floor(b * 255 + 0.5)
  return string.format("|cFF%02X%02X%02X", ri, gi, bi)
end

-- Re-apply current labeltext |c…|r around plain text. Use when a locale string may have been
-- built with GetColorCode before the DB existed (e.g. info_* at AceLocale register time).
function TAConfig:ApplyCurrentLabelColor(localeString)
  if not localeString or type(localeString) ~= "string" then return "" end
  local plain = localeString:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
  plain = plain:match("^%s*(.-)%s*$") or ""
  return self:GetColorCode("labeltext") .. plain .. "|r"
end

function TAConfig:GetStyleTransparency()
  return {
    buttons = self:GetTransparency("buttons"),
    frames = self:GetTransparency("frames"),
    backgrounds = self:GetTransparency("backgrounds"),
  }
end

-------------------------------------------------------------------------------------------------------------
-- Themed font objects
-- Creates addon-scoped copies of GameFontNormal / Highlight / Disable that inherit the bodytext color
-- from settings. These are used as FrameLib defaults so every button/FontString we build picks up the
-- user's chosen color. Locale strings with embedded |cFF…|r codes still override per character.
--
-- NOTE: CopyFontObject() is MoP+; on 4.3.4 we have to copy font properties manually.
-------------------------------------------------------------------------------------------------------------

local function cloneFontProperties(source, target)
  if not (source and target) then return end

  local font, size, flags = source:GetFont()
  if font then
    target:SetFont(font, size or 12, flags or "")
  end

  local sox, soy = source:GetShadowOffset()
  if sox and soy then target:SetShadowOffset(sox, soy) end

  local sr, sg, sb, sa = source:GetShadowColor()
  if sr then target:SetShadowColor(sr or 0, sg or 0, sb or 0, sa or 1) end

  local sp = source.GetSpacing and source:GetSpacing()
  if sp and target.SetSpacing then target:SetSpacing(sp) end

  local jh = source.GetJustifyH and source:GetJustifyH()
  if jh and target.SetJustifyH then target:SetJustifyH(jh) end

  local jv = source.GetJustifyV and source:GetJustifyV()
  if jv and target.SetJustifyV then target:SetJustifyV(jv) end
end

function TAConfig:InitThemedFonts()
  -- Two separate palettes:
  --   bodytext  -> Normal (labels, buttons, section headers — what WoW paints gold)
  --   valuetext -> Highlight (data values/list rows — what WoW paints white)
  -- Disable uses 50% of bodytext brightness.
  local br, bg, bb = self:GetColor("bodytext")
  local vr, vg, vb = self:GetColor("valuetext")

  if not _G.GMAdminFontNormal then
    CreateFont("GMAdminFontNormal")
  end
  cloneFontProperties(GameFontNormal, _G.GMAdminFontNormal)
  _G.GMAdminFontNormal:SetTextColor(br, bg, bb)

  if not _G.GMAdminFontHighlight then
    CreateFont("GMAdminFontHighlight")
  end
  cloneFontProperties(GameFontHighlight, _G.GMAdminFontHighlight)
  _G.GMAdminFontHighlight:SetTextColor(vr, vg, vb)

  if not _G.GMAdminFontDisable then
    CreateFont("GMAdminFontDisable")
  end
  cloneFontProperties(GameFontDisable, _G.GMAdminFontDisable)
  _G.GMAdminFontDisable:SetTextColor(br * 0.5, bg * 0.5, bb * 0.5)
end
