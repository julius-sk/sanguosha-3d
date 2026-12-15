local miniXiaohu = fk.CreateSkill {
  name = "mini__xiaohu"
}

Fk:loadTranslationTable{
  ["mini__xiaohu"] = "虓虎",
  [":mini__xiaohu"] = "你使用【杀】可以额外指定一个目标。出牌阶段开始时，你可以弃置一张手牌，获得一张【杀】。",

  ["#mini__xiaohu-invoke"] = "虓虎：你可以弃置一张手牌，获得一张【杀】",

  ["$mini__xiaohu1"] = "趁势争利，所得远胜遵礼守义。",
  ["$mini__xiaohu2"] = "时合当取之，岂能踌躇不行？",
}

miniXiaohu:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return
      target == player and
      player:hasSkill(miniXiaohu.name) and
      player.phase == Player.Play and
      not player:isKongcheng()
  end,
  on_cost = function(self, event, target, player, data)
    local card = player.room:askToDiscard(
      player,
      {
        min_num = 1,
        max_num = 1,
        skill_name = miniXiaohu.name,
        prompt = "#mini__xiaohu-invoke",
        skip = true,
      }
    )
    if #card > 0 then
      event:setCostData(self, {cards = card})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    ---@type string
    local skillName = miniXiaohu.name
    local room = player.room
    room:throwCard(event:getCostData(self).cards, skillName, player, player)
    if player:isAlive() then
      local card = room:getCardsFromPileByRule("slash", 1, "allPiles")
      if #card > 0 then
        room:moveCards({
          ids = card,
          to = player,
          toArea = Card.PlayerHand,
          moveReason = fk.ReasonJustMove,
          proposer = player,
          skillName = skillName,
        })
      end
    end
  end,
})

miniXiaohu:addEffect("targetmod", {
  extra_target_func = function(self, player, skill)
    if player:hasSkill(miniXiaohu.name) and skill.trueName == "slash_skill" then
      return 1
    end
  end,
})

return miniXiaohu
