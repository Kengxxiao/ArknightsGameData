local eutil = CS.Torappu.Lua.Util
local Manager = CS.Torappu.Battle.Act47SideBattleManager
local Card = CS.Torappu.Battle.Deck.Card


local Act47SideBattleManagerHotfixer = Class("Act47SideBattleManagerHotfixer", HotfixBase)

local s_pending = {}

local function _LogError(method, err)
  eutil.LogHotfixError("[Act47SideBattleManagerHotfixer] " .. method .. ": " .. tostring(err))
end

local function _SettleForces(holder)
  local force = s_pending[holder]
  if force then
    holder.upForce = holder.upForce + force.upForce
    holder.downForce = holder.downForce + force.downForce
    s_pending[holder] = nil
  end
end

local function _SettleDroppingAreas(manager)
  local holders = manager.m_areasHolder
  for i = 0, holders.Count - 1 do
    local holder = holders[i]
    if not holder.isFloating then
      _SettleForces(holder)
    end
  end
end

local function _ApplyCachedForce(manager, tile, isUpForce, forceValue, entity)
  if entity == nil then
    return false
  end
  local found, index = manager.m_tileAreaReverseDic:TryGetValue(tile)
  if not found then
    return false
  end
  local holder = manager.m_areasHolder[index]
  local caches = holder.buildCaches
  for i = 0, caches.Count - 1 do
    local cache = caches[i]
    if cache.cardUid == entity.cardUid or
        (entity.isBuiltPredefined and cache.isPredifined and cache.position:Equals(entity.gridPosition)) then

      
      local target = holder
      if holder.isFloating or not manager.m_isInGroundNotValidMode then
        target = s_pending[holder]
        if not target then
          target = {upForce = 0, downForce = 0}
          s_pending[holder] = target
        end
      end
      if isUpForce then
        target.upForce = target.upForce + forceValue
      else
        target.downForce = target.downForce + forceValue
      end
      return true
    end
  end
  return false
end

local function _CreateRebuildCardBuff(manager, card)
  if card == nil then
    return
  end

  
  local modifierType = Card.RuntimeRespawnTimeModifier
  local original = modifierType.CreateRuntimeModifierRespawnCostMultCnt()
  local modifier = modifierType.CreateRuntimeModifier(original.value, true, false, false, false, false)
  card:CreateCardBuff(manager.system.id, Card.CardBuff.LifeType.UNTIL_NEXT_SPAWN, "", modifier)
end

local function _Spawn(deck, card, cache, tile)
  return deck:SpawnCharacterOrToken(card, cache.dir, tile, false, false, true)
end

function Act47SideBattleManagerHotfixer:OnInit()
  if not HOTFIX_ENABLE then
    return
  end
  xlua.private_accessible(Manager)
  xlua.private_accessible(CS.Torappu.Battle.GlobalEnvSystem.Behaviour)

  self:Fix_ex(Manager, "OnGameStart", function(manager, arg)
    s_pending = {}
    manager:OnGameStart(arg)
  end)

  self:Fix_ex(Manager, "AddAreaForce", function(manager, tile, isUpForce, forceValue, entity)
    local ok, handled = xpcall(_ApplyCachedForce, debug.traceback, manager, tile, isUpForce, forceValue, entity)
    if not ok then
      _LogError("AddAreaForce", handled)
    end
    if not ok or not handled then
      manager:AddAreaForce(tile, isUpForce, forceValue, entity)
    end
  end)

  
  self:Fix_ex(Manager, "_RebuildArea", function(manager, holder, map, controller)
    local ok, err = xpcall(manager._RebuildArea, debug.traceback, manager, holder, map, controller)
    if not ok then
      _LogError("_RebuildArea", err)
    end

    
    ok, err = xpcall(_SettleForces, debug.traceback, holder)
    if not ok then
      _LogError("_SettleForces", err)
    end
  end)

  self:Fix_ex(Manager, "SwitchToBanGroundMode", function(manager)
    manager:SwitchToBanGroundMode()
    local ok, err = xpcall(_SettleDroppingAreas, debug.traceback, manager)
    if not ok then
      _LogError("SwitchToBanGroundMode", err)
    end
  end)

  self:Fix_ex(Manager, "_CreateRebuildCardBuff", function(manager, card)
    local ok, err = xpcall(_CreateRebuildCardBuff, debug.traceback, manager, card)
    if not ok then
      _LogError("_CreateRebuildCardBuff", err)
      manager:_CreateRebuildCardBuff(card)
    end
  end)

  self:Fix_ex(Manager, "_RebuildCard", function(manager, card, deck, cache, tile)

    
    local ok, spawned, character = xpcall(_Spawn, debug.traceback, deck, card, cache, tile)
    if not ok then
      _LogError("_RebuildCard", spawned)
    elseif spawned and character ~= nil then
      local updated, err = xpcall(manager._UpdateBuildModifier, debug.traceback, manager, cache, character)
      if not updated then
        _LogError("_UpdateBuildModifier", err)
      end
    end
    local notified, err = xpcall(deck.OnCardListChanged, debug.traceback, deck, card)
    if not notified then
      _LogError("OnCardListChanged", err)
    end
  end)
end

function Act47SideBattleManagerHotfixer:OnDispose()
  s_pending = {}
end

return Act47SideBattleManagerHotfixer
