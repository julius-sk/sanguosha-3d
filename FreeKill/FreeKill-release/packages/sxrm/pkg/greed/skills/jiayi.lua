
local jiayi = fk.CreateSkill{
  name = "jiayi",
  related_skills = { "jueqing" },
  add_skills = { "jueqing" },
}

Fk:loadTranslationTable{
  ["jiayi"] = "嫁衣",
  [":jiayi"] = "准备阶段，你可以摸两张牌，然后使用游戏外或弃牌堆中拥有〖绝情〗的【女装】（至多存在一张）。",
}

jiayi:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jiayi.name) and player.phase == Player.Start
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:drawCards(2, jiayi.name)
    if not player.dead then
      local id = room:prepareDeriveCards({ { "women_dress", Card.Heart, 9 } }, jiayi.name)[1]
      if table.contains(room.void, id) or table.contains(room.discard_pile, id) then
        local card = Fk:getCardById(id)
        if player:canUseTo(card, player) then
          room:useCard{
            from = player,
            tos = { player },
            card = card,
          }
        end
      end
    end
  end,
})

jiayi:addEffect("filter", {
  skill_filter = function (self, player)
    for _, card in ipairs(player:getEquipCards(Card.SubtypeArmor)) do
      if card.name == "women_dress" and card:getMark(jiayi.name) > 0 then
        return { "jueqing" }
      end
    end
    return {}
  end,
})

jiayi:addAcquireEffect(function (self, player, is_start, src)
  local room = player.room
  local id = room:prepareDeriveCards({ { "women_dress", Card.Heart, 9 } }, jiayi.name)[1]
  room:setCardMark(Fk:getCardById(id), jiayi.name, 1)
end)

return jiayi
