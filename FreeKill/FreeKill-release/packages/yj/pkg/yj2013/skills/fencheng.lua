local fencheng = fk.CreateSkill {
  name = "fencheng",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["fencheng"] = "焚城",
  [":fencheng"] = "限定技，出牌阶段，你可以令所有其他角色依次选择一项：1.弃置至少X+1张牌（X为该角色的上家以此法弃置牌的数量）；"..
  "2.受到你造成的2点火焰伤害。",

  ["#fencheng"] = "焚城：令所有其他角色选择弃牌或你对其造成2点火焰伤害！",
  ["#fencheng-discard"] = "焚城：弃置至少%arg张牌，否则受到2点火焰伤害",

  ["$fencheng1"] = "我得不到的，你们也别想得到！",
  ["$fencheng2"] = "让这一切都灰飞烟灭吧！哼哼哼哼……",
}

fencheng:addEffect("active", {
  anim_type = "offensive",
  prompt = "#fencheng",
  card_num = 0,
  target_num = 0,
  card_filter = Util.FalseFunc,
  can_use = function(self, player)
    return player:usedSkillTimes(fencheng.name, Player.HistoryGame) == 0
  end,
  on_cost = function(self, player, data)
    return { tos = player.room:getOtherPlayers(player) }
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local targets = room:getOtherPlayers(player)
    local n = 0
    for _, target in ipairs(targets) do
      if not target.dead then
        local cards = room:askToDiscard(target, {
          min_num = n + 1,
          max_num = 999,
          include_equip = true,
          skill_name = fencheng.name,
          cancelable = true,
          prompt = "#fencheng-discard:::"..(n + 1),
        })
        if #cards == 0 then
          room:damage{
            from = player,
            to = target,
            damage = 2,
            damageType = fk.FireDamage,
            skillName = fencheng.name,
          }
          n = 0
        else
          n = #cards
        end
      end
    end
  end,
})

fencheng:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    local player = ai.player

    local memo = {}
    -- idx: 当前处理到第几个角色
    -- x: 上个角色“以此法弃置牌的数量”，即下个角色的X
    local function sim(idx, x)
      if idx > #ai.room:getOtherPlayers(player) then return 0 end
      local key = idx .. "_" .. x
      if memo[key] ~= nil then return memo[key] end

      local p = ai.room:getOtherPlayers(player)[idx]
      local need = x + 1
      local cards = table.filter(p:getCardIds("he"), function (id)
        return not p:prohibitDiscard(id)
      end)
      ai:sortCards(cards, "use_value")
      local enemy = player:isEnemy(p)

      local damage_benefit = ai:getBenefitOfEvents(function(logic)
        logic:damage{
          from = player,
          to = p,
          damage = 2,
          damageType = fk.FireDamage,
        }
      end)
      local total_benefit = damage_benefit + sim(idx + 1, 0)

      local best = total_benefit
      if #cards >= need then
        for k = need, #cards do
          local discard_benefit = ai:getBenefitOfEvents(function(logic)
            logic:throwCard(table.slice(cards, 1, k + 1), self.skill_name, p, p)
          end)
          local total = discard_benefit + sim(idx + 1, k)
          if enemy then
            if total <= best then
              best = total
            end
          else
            if total >= best then
              best = total
            end
          end
        end
      end
      memo[key] = best
      return best
    end

    local benefit = sim(1, 0)
    if benefit >= 200 then
      return { {}, {} }, benefit
    end
  end,
})

return fencheng
