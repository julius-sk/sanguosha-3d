
local lieyan = fk.CreateSkill{
  name = "mini__lieyan",
}

Fk:loadTranslationTable{
  ["mini__lieyan"] = "烈焰",
  [":mini__lieyan"] = "出牌阶段开始时，你选择获得<a href=':fire_dart'>【烈焰镖】</a>"..
  "<a href=':fire_blade'>【烈焰刀】</a><a href=':fire_bow'>【烈焰弓】</a>中的一张。以上装备牌离开你的区域时销毁。",

  ["#mini__lieyan-prey"] = "烈焰：获得一张专属装备",

  ["$mini__lieyan1"] = "炎龙铠甲，合体！",
  ["$mini__lieyan2"] = "那就来试试这个吧，能量升级！",
}

local weapons = {
  { "fire_dart", Card.Heart, 5 },
  { "fire_blade", Card.Heart, 10 },
  { "fire_bow", Card.Heart, 13 },
}

lieyan:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(lieyan.name) and player.phase == Player.Play and
      table.find(player.room:prepareDeriveCards(weapons, lieyan.name), function (id)
        return player.room:getCardArea(id) == Card.Void
      end)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = table.filter(room:prepareDeriveCards(weapons, lieyan.name), function (id)
      return room:getCardArea(id) == Card.Void
    end)
    local card = room:askToChooseCard(player, {
      target = player,
      flag = { card_data = { { "equip", cards } } },
      skill_name = lieyan.name,
      prompt = "#mini__lieyan-prey",
    })
    room:setCardMark(Fk:getCardById(card), MarkEnum.DestructOutMyArea, 1)
    room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonJustMove, lieyan.name, nil, false, player)
  end,
})

return lieyan
