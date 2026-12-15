-- General: 界李儒 (tj301__jieliru) / Skill: 焚城 (tj301__fencheng)
-- adapted from yj/pkg/yj2013/skills/fencheng.lua (FreeKill community package, GPL-3.0)
local tj301__fencheng = fk.CreateSkill {
  name = "tj301__fencheng",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["tj301__fencheng"] = "焚城",
  [":tj301__fencheng"] = "限定技，出牌阶段，你可以选择一名角色开始，令其他角色依次选择一项：1.弃置任意张牌（须比上家弃置的牌多）；2.受到你造成的2点火焰伤害。",

  ["#tj301__fencheng"] = "焚城：选择一名角色开始，令所有其他角色依次选择弃牌或受到你造成的2点火焰伤害！",
  ["#tj301__fencheng-discard"] = "焚城：弃置至少%arg张牌，否则受到2点火焰伤害",

}

tj301__fencheng:addEffect("active", {
  anim_type = "offensive",
  prompt = "#tj301__fencheng",
  card_num = 0,
  target_num = 1,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player
  end,
  can_use = function(self, player)
    return player:usedSkillTimes(tj301__fencheng.name, Player.HistoryGame) == 0
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local first = effect.tos[1]
    -- start from the chosen player, then go on in seat order (skipping yourself)
    local targets = {}
    local others = room:getOtherPlayers(first)
    table.insert(others, 1, first)
    for _, p in ipairs(others) do
      if p ~= player and not p.dead then
        table.insert(targets, p)
      end
    end
    room:doIndicate(player, targets)
    local n = 0
    for _, target in ipairs(targets) do
      if not target.dead then
        local cards = room:askToDiscard(target, {
          min_num = n + 1,
          max_num = 999,
          include_equip = true,
          skill_name = tj301__fencheng.name,
          cancelable = true,
          prompt = "#tj301__fencheng-discard:::"..(n + 1),
        })
        if #cards == 0 then
          room:damage{
            from = player,
            to = target,
            damage = 2,
            damageType = fk.FireDamage,
            skillName = tj301__fencheng.name,
          }
          n = 0
        else
          n = #cards
        end
      end
    end
  end,
})

-- AI (batch3): limited; fire when >= 2 enemies hold <= 2 cards, starting from the poorest enemy. Everyone asked to
-- discard pays when they can afford it (<= 4 cards or low hp) instead of taking 2 fire damage.
tj301__fencheng:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    local poor = table.filter(ai:getEnabledTargets(), function(p)
      return ai:isEnemy(p) and #p:getCardIds("he") <= 2
    end)
    if #poor < 2 then return nil end
    table.sort(poor, function(a, b) return #a:getCardIds("he") < #b:getCardIds("he") end)
    return { {}, { poor[1] } }, 200
  end,
})
tj301__fencheng:addAI(Fk.Ltk.AI.newDiscardStrategy {
  choose_cards = function(self, ai)
    local data = ai.data[4]
    if data.skillName ~= self.skill_name then return nil end
    local cards = ai:getEnabledCards()
    local n = data.min_num or 1
    if #cards < n or (n > 4 and ai.player.hp > 2) then return {}, 0 end
    ai:sortCards(cards, "keep_value")
    return table.slice(cards, 1, n + 1), 1
  end,
})

return tj301__fencheng
