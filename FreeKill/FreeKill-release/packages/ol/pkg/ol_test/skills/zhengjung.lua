
local zhengjung = fk.CreateSkill {
  name = "zhengjung",
}

Fk:loadTranslationTable{
  ["zhengjung"] = "征郡",
  [":zhengjung"] = "每回合限一次，你使用红色牌时，可以获得手牌数大于你的一名角色一张牌，然后交给手牌数唯一最多的角色一张牌。",

  ["#zhengjung-choose"] = "征郡：你可以获得一名角色一张牌，然后交给手牌最多的角色一张牌",
  ["#zhengjung-give"] = "征郡：请交给 %dest 一张牌",

  ["$zhengjung1"] = "",
  ["$zhengjung2"] = "",
}

zhengjung:addEffect(fk.CardUsing, {
  anim_type = "control",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(zhengjung.name) and
      data.card.color == Card.Red and player:usedSkillTimes(zhengjung.name, Player.HistoryTurn) == 0 and
      table.find(player.room:getOtherPlayers(player, false), function (p)
        return p:getHandcardNum() > player:getHandcardNum()
      end)
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room:getOtherPlayers(player, false), function (p)
      return p:getHandcardNum() > player:getHandcardNum()
    end)
    local to = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      prompt = "#zhengjung-choose",
      skill_name = zhengjung.name,
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local card = room:askToChooseCard(player, {
      target = to,
      flag = "he",
      skill_name = zhengjung.name,
    })
    room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonJustMove, zhengjung.name, nil, false, player)
    if player:isNude() then return end
    to = table.find(room:getAlivePlayers(false), function (p)
      return table.every(room:getOtherPlayers(p, false), function (q)
        return p:getHandcardNum() > q:getHandcardNum()
      end)
    end)
    if to and to ~= player then
      card = room:askToCards(player, {
        min_num = 1,
        max_num = 1,
        include_equip = true,
        prompt = "#zhengjung-give::" .. to.id,
        skill_name = zhengjung.name,
        cancelable = false,
      })
      room:moveCardTo(card, Card.PlayerHand, to, fk.ReasonGive, zhengjung.name, nil, false, player)
    end
  end,
})

return zhengjung
