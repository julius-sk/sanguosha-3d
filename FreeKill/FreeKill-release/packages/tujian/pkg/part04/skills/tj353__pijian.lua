-- General: tj353__zhugejing (诸葛京)  Skill: 辟剑
-- adapted from tenyear/pkg/tenyear_huicui/skills/pijian.lua (FreeKill community package, GPL-3.0)

local tj353__pijian = fk.CreateSkill {
  name = "tj353__pijian",
}

Fk:loadTranslationTable{
  ["tj353__pijian"] = "辟剑",
  [":tj353__pijian"] = "结束阶段，若你的武将牌上的牌数不小于你的体力上限，你可以将你的体力上限张武将牌上的牌置入弃牌堆，然后对一名角色造成2点伤害。",

  ["#tj353__pijian-invoke"] = "辟剑：你可以将%arg张“研作”牌置入弃牌堆，然后对一名角色造成2点伤害",
  ["#tj353__pijian-choose"] = "辟剑：请选择一名角色，对其造成2点伤害",

}

tj353__pijian:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj353__pijian.name) and player.phase == Player.Finish and
      #player:getPile("tj353__yanzuo") >= player.maxHp
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local n = player.maxHp
    local cards = room:askToCards(player, {
      min_num = n,
      max_num = n,
      include_equip = false,
      skill_name = tj353__pijian.name,
      pattern = ".|.|.|tj353__yanzuo",
      prompt = "#tj353__pijian-invoke:::" .. n,
      expand_pile = "tj353__yanzuo",
      cancelable = true,
    })
    if #cards == n then
      event:setCostData(self, { cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:moveCardTo(event:getCostData(self).cards, Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, tj353__pijian.name, nil, true, player)
    if player.dead then return end
    local to = room:askToChoosePlayers(player, {
      targets = room.alive_players,
      min_num = 1,
      max_num = 1,
      prompt = "#tj353__pijian-choose",
      skill_name = tj353__pijian.name,
      cancelable = false,
    })
    room:damage{
      from = player,
      to = to[1],
      damage = 2,
      skillName = tj353__pijian.name,
    }
  end,
})

-- AI：有敌人时发动，先移去与他人常用牌不重名的“研作”牌（【杀】最后移去，留着挡杀）；2点伤害打收益最高的敌人
tj353__pijian:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    if not table.find(ai.room.alive_players, function(p) return ai:isEnemy(p) end) then return {}, 0 end
    local cards = ai:getEnabledCards()
    table.sort(cards, function(a, b)
      return (Fk:getCardById(a).trueName == "slash" and 1 or 0) < (Fk:getCardById(b).trueName == "slash" and 1 or 0)
    end)
    return table.slice(cards, 1, ai.data[4].num + 1), 1
  end,
})
tj353__pijian:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local tos = ai:askToChoosePlayers {
      targets = ai:getEnabledTargets(),
      min_num = 1,
      max_num = 1,
      skill_name = self.skill_name,
      benefit_func = function(logic, p)
        logic:damage { from = ai.player, to = p, damage = 2, skillName = self.skill_name }
      end,
    }
    if not tos or #tos == 0 then
      local to = table.find(ai:getEnabledTargets(), function(p) return not ai:isFriend(p) end) or ai:getEnabledTargets()[1]
      return { to }, 0
    end
    return tos, 1
  end,
})

return tj353__pijian
