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
GMCommands = GMCommands or {}

function GMCommands.ApplyStyleChanges()
  if MangAdmin.db.account.style.color.buffer.backgrounds then
    MangAdmin.db.account.style.color.backgrounds = MangAdmin.db.account.style.color.buffer.backgrounds
  end
  if MangAdmin.db.account.style.color.buffer.frames then
    MangAdmin.db.account.style.color.frames = MangAdmin.db.account.style.color.buffer.frames
  end
  if MangAdmin.db.account.style.color.buffer.buttons then
    MangAdmin.db.account.style.color.buttons = MangAdmin.db.account.style.color.buffer.buttons
  end
  if MangAdmin.db.account.style.color.buffer.datarows then
    MangAdmin.db.account.style.color.datarows = MangAdmin.db.account.style.color.buffer.datarows
  end
  if MangAdmin.db.account.style.color.buffer.labeltext then
    MangAdmin.db.account.style.color.labeltext = MangAdmin.db.account.style.color.buffer.labeltext
  end
  if MangAdmin.db.account.style.color.buffer.linkifier then
    MangAdmin.db.account.style.color.linkifier = MangAdmin.db.account.style.color.buffer.linkifier
  end
  if MangAdmin.db.account.style.color.buffer.selectedbutton then
    MangAdmin.db.account.style.color.selectedbutton = MangAdmin.db.account.style.color.buffer.selectedbutton
  end
  if MangAdmin.db.account.style.color.buffer.bodytext then
    MangAdmin.db.account.style.color.bodytext = MangAdmin.db.account.style.color.buffer.bodytext
  end
  if MangAdmin.db.account.style.color.buffer.valuetext then
    MangAdmin.db.account.style.color.valuetext = MangAdmin.db.account.style.color.buffer.valuetext
  end
  if ma_checktransparencybutton:GetChecked() then
    MangAdmin.db.account.style.transparency.backgrounds = 0.5
  else
    MangAdmin.db.account.style.transparency.backgrounds = 1.0
  end
  if ma_checklocalsearchstringsbutton:GetChecked() then
    MangAdmin.db.account.localesearchstring = true
  else
    MangAdmin.db.account.localesearchstring = false
  end
  if ma_showtooltipsbutton:GetChecked() then
    MangAdmin.db.account.style.showtooltips = true
  else
    MangAdmin.db.account.style.showtooltips = false
  end
  if ma_showchatoutputbutton:GetChecked() then
    MangAdmin.db.account.style.showchat = true
  else
    MangAdmin.db.account.style.showchat = false
  end
  if ma_showminimenubutton:GetChecked() then
    MangAdmin.db.account.style.showminimenu = true
  else
    MangAdmin.db.account.style.showminimenu = false
  end
  if ma_delayparam then
    MangAdmin.db.account.style.delayparam = ma_delayparam:GetText()
  else
  end
  ReloadUI()
end

local colorPickerConfig = {
  bg        = { dbKey = "backgrounds",    texture = "ma_bgcolorshowbutton_texture" },
  frm       = { dbKey = "frames",         texture = "ma_frmcolorshowbutton_texture" },
  btn       = { dbKey = "buttons",        texture = "ma_btncolorshowbutton_texture" },
  drow      = { dbKey = "datarows",       texture = "ma_drowcolorshowbutton_texture" },
  lbl       = { dbKey = "labeltext",      texture = "ma_lblcolorshowbutton_texture" },
  linkifier = { dbKey = "linkifier",      texture = "ma_linkifiercolorbutton_texture" },
  selbtn    = { dbKey = "selectedbutton", texture = "ma_selbtncolorbutton_texture" },
  body      = { dbKey = "bodytext",       texture = "ma_bodytextcolorbutton_texture" },
  value     = { dbKey = "valuetext",      texture = "ma_valuetextcolorbutton_texture" },
}

function GMCommands.ShowColorPicker(t)
  local cfg = colorPickerConfig[t]
  if not cfg then return end

  local db = MangAdmin.db.account.style.color
  local src = db.buffer[cfg.dbKey] or db[cfg.dbKey]
  local r, g, b = src.r, src.g, src.b
  local tex = getglobal(cfg.texture)

  ColorPickerFrame.cancelFunc = function(prev)
    local pr, pg, pb = unpack(prev)
    tex:SetTexture(pr, pg, pb)
  end
  ColorPickerFrame.func = function()
    local nr, ng, nb = ColorPickerFrame:GetColorRGB()
    tex:SetTexture(nr, ng, nb)
    db.buffer[cfg.dbKey] = { r = nr, g = ng, b = nb }
  end
  ColorPickerFrame:SetColorRGB(r, g, b)
  ColorPickerFrame.previousValues = {r, g, b}
  ColorPickerFrame.hasOpacity = false
  ColorPickerFrame:Show()
end

function GMCommands.ChangeWeather(status)
  if not (status == "") then
    MangAdmin:ChatMsg(".wchange "..status)
    MangAdmin:LogAction("Changed weather ("..status..").")
  end
end

-- Global aliases for backwards compatibility with FunctionInit.lua
ApplyStyleChanges = GMCommands.ApplyStyleChanges
ShowColorPicker = GMCommands.ShowColorPicker
ChangeWeather = GMCommands.ChangeWeather
