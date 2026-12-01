

local HomeCharRotationHotfixer = Class("HomeCharRotationHotfixer", HotfixBase)

local HomeCharRotationViewModel = CS.Torappu.UI.Home.HomeCharRotationViewModel
local SelectSkinStrategy = CS.Torappu.UI.Home.HomeCharRotationViewModel.SelectSkinStrategy
local PlayerData = CS.Torappu.PlayerData


local function _ShouldSkipRefresh()
  local playerCharRotation = PlayerData.instance.data.charRotation
  return playerCharRotation == nil or playerCharRotation.presets == nil
end

function HomeCharRotationHotfixer:OnInit()
  xlua.private_accessible(HomeCharRotationViewModel)

  self:Fix_ex(HomeCharRotationViewModel, "RefreshData", function(self, selectPresetInstId, selectSkinStrategy)
    if _ShouldSkipRefresh() then
      self:RefreshData(selectPresetInstId, selectSkinStrategy)
      return
    end
    
    local prevDisplayPresetInstId = self.displayPresetInstId
    self:RefreshData(selectPresetInstId, selectSkinStrategy)

    local hasSpecifiedTarget = selectPresetInstId ~= nil and selectPresetInstId ~= ""
    local targetPresetInstId = hasSpecifiedTarget and selectPresetInstId or prevDisplayPresetInstId
    local targetStrategy = selectSkinStrategy
    if not self.presets:ContainsKey(targetPresetInstId) then
      targetPresetInstId = self.appliedPresetInstId
      targetStrategy = SelectSkinStrategy.USE_NOW_PREVIEWING
    end
    self:_SetDisplayPreset(targetPresetInstId, targetStrategy)
  end)
end

return HomeCharRotationHotfixer
