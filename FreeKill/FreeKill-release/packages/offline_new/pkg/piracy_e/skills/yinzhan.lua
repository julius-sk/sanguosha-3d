
local yinzhan = fk.CreateSkill {
  name = "ofl__yinzhan",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable {
  ["ofl__yinzhan"] = "饮战",
  [":ofl__yinzhan"] = "锁定技，当你使用【杀】对一名角色造成伤害时，若你的体力值不大于其，此【杀】造成的伤害+1；" ..
  "若你的手牌数不大于其，你获得其一张牌。",

  ["#ofl__yinzhan-prey"] = "饮战：获得 %dest 一张牌",

  ["$ofl__yinzhan1"] = "当延之刀者，人马俱碎！",
  ["$ofl__yinzhan2"] = "延刀所诛所戮，岂止贼犬万千！",
  ["$ofl__yinzhan3"] = "吾尚未尽兴，汝还可拼死一搏！",
}

yinzhan:addEffect(fk.DamageCaused, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(yinzhan.name) and
      data.card and data.card.trueName == "slash" and
      (player.hp <= data.to.hp or player:getHandcardNum() <= data.to:getHandcardNum())
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if player.hp <= data.to.hp then
      data:changeDamage(1)
      local use_event = room.logic:getCurrentEvent():findParent(GameEvent.UseCard)
      if use_event and use_event.data.card == data.card then
        use_event.data.additionalDamage = (use_event.data.additionalDamage or 0) + 1
      end
    end
    if player:getHandcardNum() <= data.to:getHandcardNum() and not data.to:isNude() then
      local card = room:askToChooseCard(player, {
        target = data.to,
        flag = "he",
        skill_name = yinzhan.name,
        prompt = "#ofl__yinzhan-prey::"..data.to.id,
      })
      room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonPrey, yinzhan.name, nil, false, player)
    end
  end,
})

return yinzhan
