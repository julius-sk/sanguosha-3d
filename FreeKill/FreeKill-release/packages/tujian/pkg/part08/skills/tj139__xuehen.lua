-- General: 关银屏 (tj139__guanyinping)
-- Skill: 雪恨 (tj139__xuehen)
-- adapted from ol/pkg/xinghe/skills/xuehen.lua

local xuehen = fk.CreateSkill{
  name = "tj139__xuehen",
}

Fk:loadTranslationTable{
  ["tj139__xuehen"] = "雪恨",
  [":tj139__xuehen"] = "出牌阶段限一次，你可以弃置一张牌，选择至多X+2名角色（X为你已损失的体力值），然后你横置这些角色，并对其中一名角色造成1点火焰伤害。",

  ["#tj139__xuehen"] = "雪恨：弃置一张牌并选择至多%arg名角色，横置这些角色，然后对其中一名角色造成1点火焰伤害",
  ["#tj139__xuehen-choose"] = "雪恨：对其中一名角色造成1点火焰伤害",

}

xuehen:addEffect("active", {
  anim_type = "offensive",
  prompt = function (self, player)
    return "#tj139__xuehen:::"..(player:getLostHp() + 2)
  end,
  card_num = 1,
  min_target_num = 1,
  max_target_num = function (self, player)
    return (player:getLostHp() + 2)
  end,
  can_use = function(self, player)
    return player:usedSkillTimes(xuehen.name, Player.HistoryTurn) == 0
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and not player:prohibitDiscard(to_select)
  end,
  target_filter = function(self, player, to_select, selected)
    return #selected < (player:getLostHp() + 2)
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local targets = table.simpleClone(effect.tos)
    room:sortByAction(targets)
    room:throwCard(effect.cards, xuehen.name, player, player)
    for _, p in ipairs(targets) do
      if not p.dead and not p.chained then
        p:setChainState(true)
      end
    end
    targets = table.filter(targets, function(p)
      return not p.dead
    end)
    if #targets == 0 or player.dead then return end
    local to = targets[1]
    if #targets > 1 then
      to = room:askToChoosePlayers(player, {
        min_num = 1,
        max_num = 1,
        targets = targets,
        skill_name = xuehen.name,
        prompt = "#tj139__xuehen-choose",
        cancelable = false,
      })[1]
    end
    room:damage{
      from = player,
      to = to,
      damage = 1,
      skillName = xuehen.name,
      damageType = fk.FireDamage,
    }
  end,
})

-- 弃最不值钱的一张牌，只横置敌人（火焰伤害会沿连环传导），体力最少的敌人吃伤害
xuehen:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux and aux ~= self then return aux:think(ai) end
      return nil
    end
    local player = ai.player
    -- 已横置的友方会被传导，有的话不用
    if table.find(ai.room.alive_players, function(p) return p.chained and ai:isFriend(p) end) then return end
    local cards = ai:getEnabledCards()
    if #cards == 0 then return end
    ai:sortCards(cards, "keep_value")
    local enemies = table.filter(ai.room.alive_players, function(p) return ai:isEnemy(p) end)
    table.sort(enemies, function(a, b) return a.hp < b.hp end)
    enemies = table.slice(enemies, 1, player:getLostHp() + 3)
    if #enemies == 0 then return end
    local v = ai:getBenefitOfEvents(function(logic)
      logic:throwCard({ cards[1] }, self.skill_name, player, player)
      for _, p in ipairs(enemies) do
        if not p.chained then logic:setChainState(p, true) end
      end
      logic:damage { from = player, to = enemies[1], damage = 1, damageType = fk.FireDamage, skillName = self.skill_name }
    end)
    return { { cards[1] }, enemies }, v
  end,
})
xuehen:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local targets = ai:getEnabledTargets()
    local best
    for _, p in ipairs(targets) do
      if ai:isEnemy(p) and (not best or p.hp < best.hp) then best = p end
    end
    return { best or targets[1] }, 1
  end,
})

return xuehen
