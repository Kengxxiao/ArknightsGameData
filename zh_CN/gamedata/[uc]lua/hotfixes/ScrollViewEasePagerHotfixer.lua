
local ScrollViewEasePagerHotfixer = Class("ScrollViewEasePagerHotfixer", HotfixBase)

local ScrollViewEasePager = CS.Torappu.UI.ScrollViewEasePager

local function _IsNull(obj)
  return obj == nil or obj:Equals(nil)
end

function ScrollViewEasePagerHotfixer:OnInit()
  xlua.private_accessible(ScrollViewEasePager)

  self:Fix_ex(ScrollViewEasePager, "_SwitchToPage", function(self, targetLogicPage, useTween)
    if self.m_isTweening then
      self:_NormalizeInterruptedDisplayPagePositionIfNeeded(self:_GetDisplayPagePosition())
    end
    self:_SwitchToPage(targetLogicPage, useTween)
  end)
end

return ScrollViewEasePagerHotfixer
