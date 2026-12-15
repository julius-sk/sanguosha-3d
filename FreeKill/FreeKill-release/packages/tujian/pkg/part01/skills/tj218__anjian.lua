-- General: tj218__moupanzhangmazhong (谋潘璋&马忠)  Skill: tj218__anjian (暗箭)
-- adapted from tenyear/pkg/tenyear_ex/skills/anjian.lua (GPL-3.0)
local anjian = fk.CreateSkill {
  name = "tj218__anjian",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj218__anjian"] = "暗箭",
  [":tj218__anjian"] = "锁定技，当你使用【杀】指定一名角色为目标后，若你不在其攻击范围内，此【杀】对其造成的基础伤害值+1，无视其防具且不能被响应，然后若该角色因此进入濒死状态，其不能使用【桃】直到此次濒死结算结束。此【杀】结算完成后，你摸此【杀】造成总伤害数量的牌。",

}

anjian:addEffect(fk.TargetSpecified, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(anjian.name) and data.card.trueName == "slash" and
      not data.to:inMyAttackRange(player)
  end,
  on_use = function(self, event, target, player, data)
    data.additionalDamage = (data.additionalDamage or 0) + 1
    data.to:addQinggangTag(data)
    data:setDisresponsive(data.to)
    data.extra_data = data.extra_data or {}
    data.extra_data.tj218__anjian_draw = player.id
    data.extra_data = data.extra_data or {}
    data.extra_data.tj218__anjian = data.extra_data.tj218__anjian or {}
    data.extra_data.tj218__anjian[data.to] = (data.extra_data.tj218__anjian[data.to] or 0) + 1
  end,
})

local spec = {
  can_refresh = function(self, event, target, player, data)
    if target == player then
      local e = player.room.logic:getCurrentEvent():findParent(GameEvent.CardEffect)
      if e then
        local use = e.data
        if use.extra_data and use.extra_data.tj218__anjian and use.extra_data.tj218__anjian[target] then
          return true
        end
      end
    end
  end,
}
anjian:addEffect(fk.EnterDying, {
  can_refresh = spec.can_refresh,
  on_refresh = function(self, event, target, player, data)
    player.room:addPlayerMark(player, anjian.name)
  end,
})
anjian:addEffect(fk.AfterDying, {
  can_refresh = spec.can_refresh,
  on_refresh = function(self, event, target, player, data)
    player.room:removePlayerMark(player, anjian.name)
  end,
})

anjian:addEffect("prohibit", {
  prohibit_use = function(self, player, card)
    return card and card.name == "peach" and player:getMark(anjian.name) > 0
  end,
})

-- After the slash resolves, draw cards equal to the total damage it dealt.
anjian:addEffect(fk.CardUseFinished, {
  anim_type = "drawcard",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    if target == player and not player.dead and data.extra_data and
      data.extra_data.tj218__anjian_draw == player.id and data.damageDealt then
      local n = 0
      for _, v in pairs(data.damageDealt) do
        n = n + v
      end
      if n > 0 then
        event:setCostData(self, { choice = n })
        return true
      end
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local n = 0
    for _, v in pairs(data.damageDealt or {}) do
      n = n + v
    end
    if n > 0 then
      player:drawCards(n, anjian.name)
    end
  end,
})

return anjian
