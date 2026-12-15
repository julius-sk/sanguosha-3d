
local tanpai = fk.CreateSkill{
  name = "mini__tanpai",
}

Fk:loadTranslationTable{
  ["mini__tanpai"] = "摊牌",
  [":mini__tanpai"] = "你拼点后，你可以获得赢的角色两张牌，然后令其观看你的手牌并使用其中一张基本牌或普通锦囊牌。",

  ["#mini__tanpai-invoke"] = "摊牌：你可以获得 %dest 两张牌，然后其观看你的手牌并使用其中一张牌",
  ["#mini__tanpai-use"] = "摊牌：你可以使用 %src 的一张手牌",

  ["$mini__tanpai1"] = "呵呵，我摊牌了！",
  ["$mini__tanpai2"] = "明牌了，你随意！",
}

tanpai:addEffect(fk.PindianResultConfirmed, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tanpai.name) and
      (data.from == player or data.to == player) and
      data.winner and not data.winner:isNude()
  end,
  on_cost = function (self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = tanpai.name,
      prompt = "#mini__tanpai-invoke::"..data.winner.id,
    }) then
      event:setCostData(self, { tos = { data.winner } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if data.winner ~= player or #player:getCardIds("e") > 0 then
      local cards = room:askToChooseCards(player, {
        target = data.winner,
        min = 2,
        max = 2,
        flag = "he",
        skill_name = tanpai.name,
      })
      cards = table.filter(cards, function (id)
        return not table.contains(player:getCardIds("h"), id)
      end)
      if #cards > 0 then
        room:moveCardTo(cards, Card.PlayerHand, player, fk.ReasonPrey, tanpai.name, nil, false, player)
      end
    end
    if not player:isKongcheng() and not data.winner.dead then
      local cards = table.filter(player:getCardIds("h"), function (id)
        local card = Fk:getCardById(id)
        return card.type == Card.TypeBasic or card:isCommonTrick()
      end)
      room:askToUseRealCard(data.winner, {
        pattern = cards,
        skill_name = tanpai.name,
        prompt = "#mini__tanpai-use:"..player.id,
        cancelable = true,
        expand_pile = data.winner == player and {} or cards,
        extra_data = {
          bypass_times = true,
          extraUse = true,
        },
      })
    end
  end
})

return tanpai
