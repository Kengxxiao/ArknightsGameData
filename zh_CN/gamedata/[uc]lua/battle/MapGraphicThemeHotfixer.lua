local MapGraphicThemeHotfixer = Class("MapGraphicThemeHotfixer", HotfixBase)
local isDestroyed = CS.Torappu.Lua.Util.IsDestroyed

local function RefreshTiles(mapGraphic)
  local tiles = mapGraphic.graphics
  if tiles == nil then
    return
  end
  for i = 0, tiles.Length - 1 do
    local tile = tiles[i]
    if not isDestroyed(tile) then
      tile:RefreshThemeConfig()
    end
  end
end

function MapGraphicThemeHotfixer:OnInit()
  local mapGraphicType = typeof(CS.Torappu.Battle.MapGraphic)
  self:Fix_ex(CS.Torappu.Battle.Map, "RefreshMeshThemeConfig", function(map)
    map:RefreshMeshThemeConfig()

    
    local mainGraphic = map.graphic
    local boards = map.graphicContainer:GetComponentsInChildren(mapGraphicType, true)
    for i = 0, boards.Length - 1 do
      local board = boards[i]
      if board ~= mainGraphic and not isDestroyed(board) then
        RefreshTiles(board)
      end
    end
  end)
end

return MapGraphicThemeHotfixer
