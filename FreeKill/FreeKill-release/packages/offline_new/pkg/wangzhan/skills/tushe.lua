
local tushe = fk.CreateSkill {
  name = "wzzz__tushe",
}

Fk:loadTranslationTable{
  ["wzzz__tushe"] = "图射",
  [":wzzz__tushe"] = "当你使用非装备牌指定目标后，你可以展示所有手牌，若其中没有基本牌，你可以摸两张牌"..
  "（若你的判定区里有牌，则改为摸一张牌）。",

  ["#wzzz__tushe-invoke"] = "图射：你可以展示所有手牌，若其中没有基本牌，则可以摸牌",
  ["#wzzz__tushe-draw"] = "图射：你可以摸%arg张牌",

  ["$wzzz__tushe1"] = "非英杰不图？吾既谋之且射毕！",
  ["$wzzz__tushe2"] = "汉室衰微，朝纲祸乱，必图后福。",
}

tushe:addEffect(fk.TargetSpecified, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tushe.name) and data.firstTarget and
      data.card.type ~= Card.TypeEquip
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = tushe.name,
      prompt = "#wzzz__tushe-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    local cards = table.simpleClone(player:getCardIds("h"))
    if not player:isKongcheng() then
      player:showCards(player:getCardIds("h"))
      if player.dead then return end
    end
    if not table.find(cards, function (id)
      return Fk:getCardById(id).type == Card.TypeBasic
    end) then
      local n = #player:getCardIds("j") > 0 and 1 or 2
      if player.room:askToSkillInvoke(player, {
        skill_name = tushe.name,
        prompt = "#wzzz__tushe-draw:::"..n,
      }) then
        player:drawCards(n, tushe.name)
      end
    end
  end,
})

return tushe
