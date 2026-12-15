-- General: 柏灵筠 (tj080__bailingyun)
-- Skill: 黠策 (tj080__xiace)
-- adapted from tenyear/pkg/tenyear_huicui/skills/xiace.lua

local tj080__xiace = fk.CreateSkill {
  name = "tj080__xiace",
}

Fk:loadTranslationTable{
  ["tj080__xiace"] = "黠策",
  [":tj080__xiace"] = "每回合各限一次，当你受到伤害后，你可以令一名其他角色的所有非锁定技失效直到回合结束；当你造成伤害后，你可以弃置一张牌并回复1点体力。",

  ["#tj080__xiace-recover"] = "黠策：你可以弃置一张牌，回复1点体力",
  ["#tj080__xiace-control"] = "黠策：选择一名其他角色，令其本回合非锁定技失效",
  ["@@tj080__xiace-turn"] = "黠策",

}

tj080__xiace:addEffect(fk.Damage, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj080__xiace.name) and
      player:usedEffectTimes(self.name, Player.HistoryTurn) == 0 and not player:isNude()
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local card = room:askToDiscard(player, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      skill_name = tj080__xiace.name,
      cancelable = true,
      prompt = "#tj080__xiace-recover",
      skip = true,
    })
    if #card > 0 then
      event:setCostData(self, { cards = card })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:throwCard(event:getCostData(self).cards, tj080__xiace.name, player, player)
    if not player.dead then
      room:recover{
        who = player,
        num = 1,
        recoverBy = player,
        skillName = tj080__xiace.name,
      }
    end
  end,
})

tj080__xiace:addEffect(fk.Damaged, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj080__xiace.name) and
      player:usedEffectTimes(self.name, Player.HistoryTurn) == 0 and
      #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      targets = room:getOtherPlayers(player, false),
      min_num = 1,
      max_num = 1,
      prompt = "#tj080__xiace-control",
      skill_name = tj080__xiace.name,
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, {tos = to})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    room:setPlayerMark(to, "@@tj080__xiace-turn", 1)
    room:addPlayerMark(to, MarkEnum.UncompulsoryInvalidity .. "-turn")
  end,
})

tj080__xiace:addAI(Fk.Ltk.AI.newDiscardStrategy {
  choose_cards = function(self, ai)
    local data = ai.data[4]
    if data.skillName == self.skill_name then
      local available_cards = ai:getEnabledCards()
      ai:sortCards(available_cards, "keep_value")
      local benefit = ai:getBenefitOfEvents(function(logic)
        logic:moveCardTo(available_cards[1], Card.DiscardPile, nil, fk.ReasonDiscard, ai.data[1], nil, false, ai.player)
        logic:recover{
          who = ai.player,
          num = 1,
          recoverBy = ai.player,
        }
      end)
      if benefit >= 0 then
        return { available_cards[1] }, benefit
      end
    end
  end,
})

tj080__xiace:addAI(Fk.Ltk.AI.newChoosePlayersStrategy{
  choose_players = function(self, ai)
    local ret = ai:askToChoosePlayers({
      targets = ai:getEnabledTargets(),
      min_num = 0,
      max_num = 1,
      skill_name = self.skill_name,
      benefit_func = function (logic, p)
        if ai.player:isEnemy(p) then
          logic.benefit = math.abs(ai:needHelp(p))
        end
      end,
    })
    if ret then
      return ret
    end
  end,
})

return tj080__xiace
