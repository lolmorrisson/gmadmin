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

local ROW_COUNT  = 12
local ROW_HEIGHT = 20

function MangAdmin:CreateTicketSection()
  local transparency = {
    bg = TAConfig:GetTransparency("backgrounds"),
    btn = TAConfig:GetTransparency("buttons"),
    frm = TAConfig:GetTransparency("frames")
  }
  local color = TAConfig:GetStyleColors()
  local lblColor = TAConfig:GetColorCode("labeltext")

  local function BuildRows(parentName, entryPrefix, entryWidth, rows)
    for i = 1, rows do
      local entryName = entryPrefix .. i
      local sp
      if i == 1 then
        sp = { pos = "TOPLEFT", relTo = parentName, relPos = "TOPLEFT", offX = 2, offY = -2 }
      else
        sp = { pos = "TOPLEFT", relTo = entryPrefix .. (i - 1), relPos = "BOTTOMLEFT", offY = -2 }
      end
      FrameLib:BuildButton({
        name = entryName,
        group = "ticket",
        parent = ma_midframe,
        setpoint = sp,
        texture = {
          name = entryName .. "_texture",
          color = {color.btn.r, color.btn.g, color.btn.b, 0.35}
        },
        text = "",
        size = { width = entryWidth, height = ROW_HEIGHT },
        script = {{"OnShow", function(self) self:RegisterForClicks("LeftButtonDown", "RightButtonDown") end}}
      })
    end
  end

  ---------------------------------------------------------------------------
  -- Top controls: Online Only checkbox
  ---------------------------------------------------------------------------
  local btnH  = 20
  local topY  = -5

  FrameLib:BuildButton({
    type = "CheckButton",
    name = "ma_onlineonlycheck",
    group = "ticket",
    parent = ma_midframe,
    setpoint = { pos = "TOPLEFT", offX = 10, offY = topY + 2 },
    text = "Online Only",
    inherits = "OptionsCheckButtonTemplate",
  })

  ---------------------------------------------------------------------------
  -- Left panel: Ticket list (scrollable)
  ---------------------------------------------------------------------------
  local listX = 10
  local listW = 280

  FrameLib:BuildFrame({
    type = "Frame",
    name = "ma_ticketlistbg",
    group = "ticket",
    parent = ma_midframe,
    texture = { color = {0, 0, 0, 0.7} },
    size = { width = listW, height = 270 },
    setpoint = { pos = "TOPLEFT", offX = listX, offY = -34 },
  })

  FrameLib:BuildFrame({
    type = "ScrollFrame",
    name = "ma_ticketscrollframe",
    group = "ticket",
    parent = ma_midframe,
    texture = { color = {0, 0, 0, 0} },
    size = { width = listW + 20, height = 260 },
    setpoint = { pos = "TOPLEFT", offX = listX, offY = -38 },
    inherits = "FauxScrollFrameTemplate"
  })

  BuildRows("ma_ticketlistbg", "ma_ticketscrollframe", listW - 4, ROW_COUNT)

  ---------------------------------------------------------------------------
  -- Right panel: Ticket detail
  ---------------------------------------------------------------------------
  local detailX = listX + listW + 10
  local detailW = 480
  local headerY = topY - 3

  FrameLib:BuildFontString({
    name = "ma_ticketidlabel",
    group = "ticket",
    parent = ma_midframe,
    text = lblColor.."ID:|r",
    setpoint = { pos = "TOPLEFT", offX = detailX, offY = headerY }
  })

  FrameLib:BuildFontString({
    name = "ma_ticketid",
    group = "ticket",
    parent = ma_midframe,
    text = "",
    setpoint = { pos = "TOPLEFT", offX = detailX + 22, offY = headerY }
  })

  FrameLib:BuildFontString({
    name = "ma_ticketwholabel",
    group = "ticket",
    parent = ma_midframe,
    text = lblColor.."Who:|r",
    setpoint = { pos = "TOPLEFT", offX = detailX + 70, offY = headerY }
  })

  FrameLib:BuildFontString({
    name = "ma_ticketwho",
    group = "ticket",
    parent = ma_midframe,
    text = "",
    setpoint = { pos = "TOPLEFT", offX = detailX + 105, offY = headerY }
  })

  FrameLib:BuildFontString({
    name = "ma_ticketwhenlabel",
    group = "ticket",
    parent = ma_midframe,
    text = lblColor.."When:|r",
    setpoint = { pos = "TOPLEFT", offX = detailX + 310, offY = headerY }
  })

  FrameLib:BuildFontString({
    name = "ma_ticketwhen",
    group = "ticket",
    parent = ma_midframe,
    text = "",
    setpoint = { pos = "TOPLEFT", offX = detailX + 355, offY = headerY }
  })

  FrameLib:BuildFrame({
    type = "EditBox",
    name = "ma_ticketdetail",
    group = "ticket",
    parent = ma_midframe,
    texture = {
      name = "ma_ticketdetail_texture",
      color = {0, 0, 0, 0}
    },
    size = { width = detailW, height = 238 },
    setpoint = { pos = "TOPLEFT", offX = detailX, offY = -40 },
    maxletters = 100000,
    multiline = true,
    textcolor = {1, 1, 1, 1.0}
  })

  ---------------------------------------------------------------------------
  -- Bottom action buttons (full width, single row)
  ---------------------------------------------------------------------------
  local actionY = -322
  local allBtns = {
    { name = "ma_goticketbutton",       text = "Go Ticket" },
    { name = "ma_gocharticketbutton",   text = "Go Player" },
    { name = "ma_getcharticketbutton",  text = "Summon" },
    { name = "ma_recallticketbutton",   text = "Recall" },
    { name = "ma_whisperticketbutton",  text = "Whisper" },
    { name = "ma_respondticketbutton",  text = "Respond" },
    { name = "ma_commentticketbutton",  text = "Comment" },
    { name = "ma_resolveticketbutton",  text = "Resolve" },
    { name = "ma_closeticketbutton",    text = "Close" },
  }

  local totalWidth = detailX + detailW - listX
  local btnCount = #allBtns
  local btnGap = 4
  local btnW = math.floor((totalWidth - (btnCount - 1) * btnGap) / btnCount)
  local btnX = listX
  for _, btn in ipairs(allBtns) do
    FrameLib:BuildButton({
      name = btn.name,
      group = "ticket",
      parent = ma_midframe,
      texture = {
        name = btn.name .. "_texture",
        color = {color.btn.r, color.btn.g, color.btn.b, transparency.btn}
      },
      size = { width = btnW, height = btnH },
      setpoint = { pos = "TOPLEFT", offX = btnX, offY = actionY },
      text = btn.text,
    })
    btnX = btnX + btnW + btnGap
  end

  ---------------------------------------------------------------------------
  -- Right panel: Inline compose (hidden by default, shared by mail/respond/comment)
  ---------------------------------------------------------------------------
  local composeY = headerY - 5

  FrameLib:BuildFontString({
    name = "ma_compose_header",
    group = "ticket",
    parent = ma_midframe,
    text = "",
    setpoint = { pos = "TOPLEFT", offX = detailX, offY = composeY }
  })

  FrameLib:BuildFontString({
    name = "ma_mail_tolabel",
    group = "ticket",
    parent = ma_midframe,
    text = lblColor.."To:|r",
    setpoint = { pos = "TOPLEFT", offX = detailX, offY = composeY }
  })

  FrameLib:BuildFrame({
    type = "EditBox",
    name = "ma_mail_to",
    group = "ticket",
    parent = ma_midframe,
    size = { width = 160, height = 20 },
    setpoint = { pos = "TOPLEFT", offX = detailX + 28, offY = composeY + 3 },
    inherits = "InputBoxTemplate"
  })

  FrameLib:BuildFontString({
    name = "ma_mail_sublabel",
    group = "ticket",
    parent = ma_midframe,
    text = lblColor.."Subject:|r",
    setpoint = { pos = "TOPLEFT", offX = detailX + 196, offY = composeY }
  })

  FrameLib:BuildFrame({
    type = "EditBox",
    name = "ma_mail_subject",
    group = "ticket",
    parent = ma_midframe,
    size = { width = 230, height = 20 },
    setpoint = { pos = "TOPLEFT", offX = detailX + 250, offY = composeY + 3 },
    inherits = "InputBoxTemplate"
  })

  local bodyH = 256

  FrameLib:BuildFrame({
    type = "Frame",
    name = "ma_mail_bodybg",
    group = "ticket",
    parent = ma_midframe,
    texture = { color = {0, 0, 0, 0.5} },
    size = { width = detailW, height = bodyH },
    setpoint = { pos = "TOPLEFT", offX = detailX, offY = -40 },
  })

  FrameLib:BuildFrame({
    type = "ScrollFrame",
    name = "ma_mail_bodyscroll",
    group = "ticket",
    parent = ma_mail_bodybg,
    texture = { color = {0, 0, 0, 0} },
    size = { width = detailW - 4, height = bodyH - 4 },
    setpoint = { pos = "TOPLEFT", offX = 2, offY = -2 },
    inherits = "UIPanelScrollFrameTemplate"
  })

  FrameLib:BuildFrame({
    type = "EditBox",
    name = "ma_mail_body",
    group = "ticket",
    parent = ma_mail_bodyscroll,
    texture = { color = {0, 0, 0, 0} },
    size = { width = detailW - 30 },
    setpoint = { pos = "TOPLEFT", offX = 0, offY = 0 },
    maxletters = 100000,
    multiline = true,
    textcolor = {1, 1, 1, 1.0}
  })

  ma_mail_bodyscroll:SetScrollChild(ma_mail_body)

  local composeRightEdge = detailX + detailW - 4

  FrameLib:BuildButton({
    name = "ma_mail_cancelbtn",
    group = "ticket",
    parent = ma_midframe,
    texture = {
      name = "ma_mail_cancelbtn_texture",
      color = {color.btn.r, color.btn.g, color.btn.b, transparency.btn}
    },
    size = { width = 76, height = btnH },
    setpoint = { pos = "TOPLEFT", offX = composeRightEdge - 156, offY = actionY },
    text = "Cancel",
  })

  FrameLib:BuildButton({
    name = "ma_mail_sendbtn",
    group = "ticket",
    parent = ma_midframe,
    texture = {
      name = "ma_mail_sendbtn_texture",
      color = {color.btn.r, color.btn.g, color.btn.b, transparency.btn}
    },
    size = { width = 76, height = btnH },
    setpoint = { pos = "TOPLEFT", offX = composeRightEdge - 76, offY = actionY },
    text = "Send",
  })

  do
    local br, bg, bb = 1, 1, 1
    if TAConfig and TAConfig.GetColor then
      br, bg, bb = TAConfig:GetColor("valuetext")
    end
    ma_mail_body:SetTextColor(br, bg, bb, 1)
  end

  -- Hide compose elements by default
  ma_compose_header:Hide()
  ma_mail_tolabel:Hide()
  ma_mail_to:Hide()
  ma_mail_sublabel:Hide()
  ma_mail_subject:Hide()
  ma_mail_bodybg:Hide()
  ma_mail_sendbtn:Hide()
  ma_mail_cancelbtn:Hide()
end
