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
  favorites = {
    items = {},
    itemsets = {},
    spells = {},
    skills = {},
    quests = {},
    creatures = {},
    objects = {},
    teles = {}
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
    counter = 0
  },
  tickets = {
    selected = 0,
    count = 0,
    requested = 0,
    playerinfo = {},
    loading = false
  },
  who = {
    filterBots = true
  },
  style = {
    updatedelay = "4000",
    showtooltips = true,
    showchat = false,
    showminimenu = true,
    transparency = {
      buttons = 1.0,
      frames = 0.7,
      backgrounds = 0.5
    },
    color = {
      buffer = {},
      buttons = {
        r = 33,
        g = 164,
        b = 210
      },
      frames = {
        r = 102,
        g = 102,
        b = 102
      },
      backgrounds = {
        r = 0,
        g = 0,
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
  return {
    btn = { r = br, g = bg, b = bb },
    frm = { r = fr, g = fg, b = fb },
    bg  = { r = bgr, g = bgg, b = bgb },
  }
end

function TAConfig:GetStyleTransparency()
  return {
    buttons = self:GetTransparency("buttons"),
    frames = self:GetTransparency("frames"),
    backgrounds = self:GetTransparency("backgrounds"),
  }
end
