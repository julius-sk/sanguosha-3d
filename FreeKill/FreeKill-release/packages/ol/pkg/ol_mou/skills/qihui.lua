
local qihui = fk.CreateSkill{
  name = "ol__qihui",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ol__qihui"] = "启慧",
  [":ol__qihui"] = "锁定技，你的基本或锦囊牌指定目标后，若目标数与你手牌中另一种类别牌的数量相同，你摸等量张牌。",

  ["$ol__qihui1"] = "",
  ["$ol__qihui2"] = "",
}

qihui:addEffect(fk.TargetSpecified, {
  anim_type = "drawcard",
  can_trigger = function (self, event, target, player, data)
    if target == player and player:hasSkill(qihui.name) and data.firstTarget then
      if data.card.type == Card.TypeBasic then
        return #table.filter(player:getCardIds("h"), function (id)
          return Fk:getCardById(id).type == Card.TypeTrick
        end) == #data.use.tos
      elseif data.card.type == Card.TypeTrick then
        return #table.filter(player:getCardIds("h"), function (id)
          return Fk:getCardById(id).type == Card.TypeBasic
        end) == #data.use.tos
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(#data.use.tos, qihui.name)
  end,
})

return qihui
