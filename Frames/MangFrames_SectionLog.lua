-------------------------------------------------------------------------------------------------------------
--
-- GMAdmin
-- Frames/MangFrames_SectionLog.lua - Action log with filtering, persistence, and category colors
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

function MangAdmin:CreateLogSection()
  local transparency = {
    bg = TAConfig:GetTransparency("backgrounds"),
    btn = TAConfig:GetTransparency("buttons"),
    frm = TAConfig:GetTransparency("frames")
  }
  local color = TAConfig:GetStyleColors()

  local PAD = 12
  local TOP_BAR_H = 22
  local BOTTOM_BAR_H = 18
  local FRAME_W = 790 - PAD * 2
  local LOG_W = FRAME_W
  local LOG_H = 355 - PAD * 2 - TOP_BAR_H - BOTTOM_BAR_H - 8
  local LOG_TOP = -(PAD + TOP_BAR_H + 4)

  ---------------------------------------------------------------------------
  -- Filter buttons (top bar)
  ---------------------------------------------------------------------------
  local filterDefs = {
    { key = "gob",    locale = "ma_log_filter_gob",    colorHex = "33ff33" },
    { key = "npc",    locale = "ma_log_filter_npc",    colorHex = "33ccff" },
    { key = "tele",   locale = "ma_log_filter_tele",   colorHex = "cc66ff" },
    { key = "ticket", locale = "ma_log_filter_ticket", colorHex = "ffaa33" },
    { key = "server", locale = "ma_log_filter_server", colorHex = "ff4444" },
    { key = "search", locale = "ma_log_filter_search", colorHex = "44ffff" },
    { key = "system", locale = "ma_log_filter_system", colorHex = "999999" },
    { key = "other",  locale = "ma_log_filter_other",  colorHex = "ffff00" },
  }

  local btnW = 42
  local btnH = 18
  local btnGap = 3
  local btnX = PAD

  for i, def in ipairs(filterDefs) do
    local name = "ma_log_filter_" .. def.key .. "_btn"
    FrameLib:BuildButton({
      name = name,
      group = "log",
      parent = ma_midframe,
      texture = {
        name = name .. "_texture",
        color = { color.btn.r, color.btn.g, color.btn.b, transparency.btn },
      },
      size = { width = btnW, height = btnH },
      setpoint = { pos = "TOPLEFT", offX = btnX, offY = -(PAD) },
      text = "|cff" .. def.colorHex .. (Locale[def.locale] or def.key) .. "|r",
    })
    btnX = btnX + btnW + btnGap
  end

  -- "All" button
  FrameLib:BuildButton({
    name = "ma_log_show_all_btn",
    group = "log",
    parent = ma_midframe,
    texture = {
      name = "ma_log_show_all_btn_texture",
      color = { color.btn.r, color.btn.g, color.btn.b, transparency.btn },
    },
    size = { width = 30, height = btnH },
    setpoint = { pos = "TOPLEFT", offX = btnX, offY = -(PAD) },
    text = Locale["ma_log_show_all"] or "All",
  })

  -- "Clear Log" button (right-aligned)
  local clearW = 60
  FrameLib:BuildButton({
    name = "ma_log_clear_btn",
    group = "log",
    parent = ma_midframe,
    texture = {
      name = "ma_log_clear_btn_texture",
      color = { color.btn.r, color.btn.g, color.btn.b, transparency.btn },
    },
    size = { width = clearW, height = btnH },
    setpoint = { pos = "TOPRIGHT", offX = -(PAD), offY = -(PAD) },
    text = Locale["ma_log_clear"] or "Clear Log",
  })

  ---------------------------------------------------------------------------
  -- Main log message frame (flat dark background, no gradient)
  ---------------------------------------------------------------------------
  FrameLib:BuildFrame({
    type = "ScrollingMessageFrame",
    name = "ma_logframe",
    group = "log",
    parent = ma_midframe,
    texture = {
      color = { 0.04, 0.04, 0.04, 0.75 },
    },
    size = {
      width = LOG_W,
      height = LOG_H,
    },
    setpoint = {
      pos = "TOPLEFT",
      offX = PAD,
      offY = LOG_TOP,
    },
    justify = {
      h = "LEFT",
      v = "TOP",
    },
    fading = false,
    scrollMouseWheel = true,
  })

  ---------------------------------------------------------------------------
  -- Status text (bottom-right)
  ---------------------------------------------------------------------------
  FrameLib:BuildFontString({
    name = "ma_log_status",
    group = "log",
    parent = ma_midframe,
    text = "|cffaaaaaa0 entries|r",
    setpoint = {
      pos = "BOTTOMRIGHT",
      offX = -(PAD),
      offY = PAD,
    },
  })
end
