local Act56SideDeployHotfixer =
    Class("Act56SideDeployHotfixer", HotfixBase)

function Act56SideDeployHotfixer:OnInit()
  self:Fix(CS.Torappu.Battle.Act56SideBattleManagerIter2, "_IsMoveLikeRespawn", function(_reason)
    return true
  end)
end

return Act56SideDeployHotfixer
