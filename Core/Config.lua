-------------------------------------------------------------------------------------------------------------
--
-- TrinityAdmin Version 3.x
-- Core/Config.lua - Centralized defaults and configuration accessors
--
-------------------------------------------------------------------------------------------------------------

TAConfig = TAConfig or {}

-------------------------------------------------------------------------------------------------------------
-- Default tables (extracted from TrinityAdmin.lua RegisterDefaults)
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
        r = 0,
        g = 255,
        b = 0
      },
      linkifier = {
        r = 0.8705882352941177,
        g = 0.3725490196078432,
        b = 0.1411764705882353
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

function TAConfig:GetStyleTransparency()
  return {
    buttons = self:GetTransparency("buttons"),
    frames = self:GetTransparency("frames"),
    backgrounds = self:GetTransparency("backgrounds"),
  }
end
