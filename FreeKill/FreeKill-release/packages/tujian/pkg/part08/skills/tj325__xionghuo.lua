-- General: 徐荣 (tj325__xurong)
-- Skill: 凶镬 (tj325__xionghuo)
-- adapted from tenyear/pkg/tenyear_sp/skills/xionghuo.lua

local tj325__xionghuo = fk.CreateSkill {
  name = "tj325__xionghuo",
}

Fk:loadTranslationTable{
  ["tj325__xionghuo"] = "凶镬",
  [":tj325__xionghuo"] = "游戏开始时，你获得3枚“暴戾”标记。出牌阶段，你可以交给一名其他角色1枚“暴戾”标记，你对有此标记的角色造成的伤害+1，且其出牌阶段开始时，移去“暴戾”标记并随机执行一项：1.受到1点火焰伤害且本回合不能对你使用【杀】；2.失去1点体力且本回合手牌上限-1；3.你随机获得其两张牌。",

  ["#tj325__xionghuo"] = "凶镬：将“暴戾”交给其他角色",
  ["@tj325__baoli"] = "暴戾",

}

tj325__xionghuo:addEffect("active", {
  anim_type = "offensive",
  prompt = "#tj325__xionghuo",
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return player:getMark("@tj325__baoli") > 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player and to_select:getMark("@tj325__baoli") == 0
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    room:removePlayerMark(player, "@tj325__baoli", 1)
    room:addPlayerMark(target, "@tj325__baoli", 1)
  end,
})

tj325__xionghuo:addEffect(fk.GameStart, {
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj325__xionghuo.name) and player:getMark("@tj325__baoli") < 3
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    player.room:setPlayerMark(player, "@tj325__baoli", 3)
  end,
})

tj325__xionghuo:addEffect(fk.DamageCaused, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj325__xionghuo.name) and data.to ~= player and data.to:getMark("@tj325__baoli") > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    data:changeDamage(1)
  end,
})

tj325__xionghuo:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target ~= player and player:hasSkill(tj325__xionghuo.name) and target.phase == Player.Play and
      target:getMark("@tj325__baoli") > 0
  end,
  on_cost = function (self, event, target, player, data)
    event:setCostData(self, {tos = {target}})
    return true
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    room:removePlayerMark(target, "@tj325__baoli", 1)
    local rand = math.random(1, target:isNude() and 2 or 3)
    if rand == 1 then
      room:addTableMark(target, "tj325__xionghuo_prohibit-turn", player.id)
      room:damage {
        from = player,
        to = target,
        damage = 1,
        damageType = fk.FireDamage,
        skillName = tj325__xionghuo.name,
      }
    elseif rand == 2 then
      room:addPlayerMark(target, "MinusMaxCards-turn", 1)
      room:loseHp(target, 1, tj325__xionghuo.name)
    elseif rand == 3 then
      room:moveCardTo(room:tableRandomPick(target:getCardIds("he"), 2), Player.Hand, player, fk.ReasonPrey, tj325__xionghuo.name, nil, false, player)
    end
  end,
})

tj325__xionghuo:addEffect("prohibit", {
  is_prohibited = function(self, from, to, card)
    return card and card.trueName == "slash" and from and table.contains(from:getTableMark("tj325__xionghuo_prohibit-turn"), to.id)
  end,
})

tj325__xionghuo:addLoseEffect(function (self, player)
  if
    table.every(player.room.alive_players, function (p)
      return not p:hasSkill(tj325__xionghuo.name, true)
    end)
  then
    for _, p in ipairs(player.room.alive_players) do
      if p:getMark("@tj325__baoli") > 0 then
        player.room:setPlayerMark(p, "@tj325__baoli", 0)
      end
    end
  end
end)

-- 把“暴戾”交给没有标记的敌人，体力最少的优先（伤害+1 更易致命）
tj325__xionghuo:addAI(Fk.Ltk.AI.newActiveStrategy {
  use_priority = 8,
  think = function(self, ai)
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) and (not best or p.hp < best.hp) then best = p end
    end
    if best then return { {}, { best } }, 100 end
  end,
})

return tj325__xionghuo
